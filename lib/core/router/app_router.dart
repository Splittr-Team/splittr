import 'package:flutter/material.dart';
import 'package:sky_design_system/sky_design_system.dart';
import 'package:sky_router/sky_router.dart';
import 'package:sky_telemetry/sky_telemetry.dart';
import 'package:splittr/core/router/app_routes.dart';
import 'package:splittr/core/router/route_error_page.dart';
import 'package:splittr/features/activities/presentation/ui/activities_page.dart';
import 'package:splittr/features/app_config/domain/stores/app_config_store.dart';
import 'package:splittr/features/app_config/presentation/ui/force_update_page.dart';
import 'package:splittr/features/app_config/presentation/ui/maintenance_page.dart';
import 'package:splittr/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:splittr/features/auth/presentation/pages/login/login_page.dart';
import 'package:splittr/features/auth/presentation/pages/sign_up/sign_up_page.dart';
import 'package:splittr/features/auth/presentation/pages/verify_email/verify_email_page.dart';
import 'package:splittr/features/dashboard/presentation/ui/animated_branch_container.dart';
import 'package:splittr/features/dashboard/presentation/ui/dashboard_page.dart';
import 'package:splittr/features/dashboard/presentation/ui/dashboard_shell.dart';
import 'package:splittr/features/expenses/presentation/ui/pages/add_expense_page.dart';
import 'package:splittr/features/expenses/presentation/ui/pages/expense_details_page.dart';
import 'package:splittr/features/expenses/presentation/ui/pages/settle_up_page.dart';
import 'package:splittr/features/friends/presentation/ui/friend_details/friend_details_page.dart';
import 'package:splittr/features/friends/presentation/ui/friends_page.dart';
import 'package:splittr/features/groups/presentation/ui/group/group_page.dart';
import 'package:splittr/features/groups/presentation/ui/groups_page.dart';
import 'package:splittr/features/groups/presentation/ui/pages/add_members_page.dart';
import 'package:splittr/features/groups/presentation/ui/pages/group_settings_page.dart';
import 'package:splittr/features/groups/presentation/ui/widgets/accept_invite_bottom_sheet.dart';
import 'package:splittr/features/notifications/presentation/ui/notifications_page.dart';
import 'package:splittr/features/profile/presentation/ui/profile_page.dart';
import 'package:splittr/features/quick_settle/presentation/ui/quick_settle_page.dart';
import 'package:splittr/features/quick_split/presentation/ui/quick_split_page.dart';
import 'package:splittr/features/quick_split/presentation/ui/split_history_page.dart';
import 'package:splittr/features/splash/presentation/ui/splash_page.dart';

/// Routes that do not require authentication.
const List<String> _publicRoutes = [
  SplashRoute.pathTemplate,
  LoginRoute.pathTemplate,
  SignUpRoute.pathTemplate,
  VerifyEmailRoute.pathTemplate,
  ForceUpdateRoute.pathTemplate,
  MaintenanceRoute.pathTemplate,
];

/// Routes accessible only by guest users.
const List<String> _guestRoutes = [
  QuickSplitRoute.pathTemplate,
  QuickSettleRoute.pathTemplate,
  SplitHistoryRoute.pathTemplate,
];

/// Root navigator key for the application.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Creates and configures the application's [GoRouter] instance.
GoRouter createAppRouter({
  required AuthBloc authBloc,
  required AppConfigStore appConfigStore,
  required AppLogger logger,
}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: SplashRoute.pathTemplate,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    observers: [
      CustomNavigatorObserver(logger: logger),
    ],
    redirect: (context, state) => _redirect(authBloc, appConfigStore, state),
    routes: _routes,
    errorBuilder: (context, state) {
      final errorMsg =
          state.error?.message ?? state.error?.toString() ?? 'Page not found.';
      return RouteErrorPage(
        errorMessage: errorMsg
            .replaceFirst('Exception: ', '')
            .replaceFirst('GoException: ', ''),
      );
    },
  );
}

/// Redirect logic based on the current [AuthBloc] state and [AppConfigStore].
String? _redirect(
  AuthBloc authBloc,
  AppConfigStore appConfigStore,
  GoRouterState state,
) {
  final currentLocation = state.matchedLocation;

  // Rule 1: Maintenance Check
  if (appConfigStore.inMaintenance &&
      currentLocation != MaintenanceRoute.pathTemplate) {
    return const MaintenanceRoute().path;
  }

  // Rule 2: Force Update Check
  if (appConfigStore.isForceUpdateRequired &&
      currentLocation != ForceUpdateRoute.pathTemplate) {
    return const ForceUpdateRoute().path;
  }

  final authState = authBloc.state;

  // During initial state (splash screen is resolving), do not redirect.
  if (authState case Loading _) return null;

  // Email verification check
  if (authState.isEmailVerificationRequired) {
    if (currentLocation != VerifyEmailRoute.pathTemplate) {
      return const VerifyEmailRoute().path;
    }
    return null;
  }

  // If user is on verify email page but verification is not required
  if (currentLocation == VerifyEmailRoute.pathTemplate) {
    if (authState.isAuthenticated) {
      return const DashboardRoute().path;
    }
    return LoginRoute.pathTemplate;
  }

  final isOnPublicRoute = _publicRoutes.contains(currentLocation);
  final isOnSplash = currentLocation == SplashRoute.pathTemplate;

  // User is authenticated.
  if (authState case OnUserAuthenticated _) {
    if (isOnPublicRoute) {
      final redirectTarget = LoginRoute.fromState(state)?.redirect;
      if (redirectTarget != null) {
        return Uri.decodeComponent(redirectTarget);
      }
      return const DashboardRoute().path;
    }
    return null;
  }

  // User is a guest (unauthenticated but using app in guest mode).
  if (authState is Guest) {
    if (isOnPublicRoute) return const SplitHistoryRoute().path;

    final isOnGuestRoute = _guestRoutes.contains(currentLocation);
    if (!isOnGuestRoute) return const SplitHistoryRoute().path;

    return null;
  }

  // User is unauthenticated or logged out.
  if (authState is OnUserUnauthenticated || authState is OnLogout) {
    if (isOnPublicRoute) {
      if (isOnSplash) return LoginRoute.pathTemplate;
      return null;
    }
    final target = state.uri.toString();
    return LoginRoute(redirect: target).path;
  }

  return null;
}

final List<RouteBase> _routes = [
  GoRoute(
    path: SplashRoute.pathTemplate,
    builder: (context, state) => const SplashPage(),
  ),
  GoRoute(
    path: ForceUpdateRoute.pathTemplate,
    builder: (context, state) => const ForceUpdatePage(),
  ),
  GoRoute(
    path: MaintenanceRoute.pathTemplate,
    builder: (context, state) => const MaintenancePage(),
  ),
  GoRoute(
    path: LoginRoute.pathTemplate,
    builder: (context, state) => const LoginPage(),
  ),
  GoRoute(
    path: SignUpRoute.pathTemplate,
    builder: (context, state) => const SignUpPage(),
  ),
  GoRoute(
    path: ProfileRoute.pathTemplate,
    builder: (context, state) => const ProfilePage(),
  ),
  GoRoute(
    path: VerifyEmailRoute.pathTemplate,
    builder: (context, state) => const VerifyEmailPage(),
  ),
  GoRoute(
    path: AddMembersRoute.pathTemplate,
    builder: (context, state) {
      final route = AddMembersRoute.fromState(state);

      if (route == null) {
        throw GoException(
          'Invalid or missing group identifier.',
        );
      }

      return AddMembersPage(
        groupId: route.groupId,
      );
    },
  ),
  GoRoute(
    path: GroupSettingsRoute.pathTemplate,
    builder: (context, state) {
      final route = GroupSettingsRoute.fromState(state);

      if (route == null) {
        throw GoException(
          'Invalid or missing group identifier.',
        );
      }

      return GroupSettingsPage(
        groupId: route.groupId,
      );
    },
  ),
  StatefulShellRoute(
    builder: (context, state, navigationShell) => DashboardShell(
      navigationShell: navigationShell,
    ),
    navigatorContainerBuilder: (context, navigationShell, children) =>
        AnimatedBranchContainer(
          currentIndex: navigationShell.currentIndex,
          children: children,
        ),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: DashboardRoute.pathTemplate,
            builder: (context, state) => const _TabBackRedirectGuard(
              isDashboard: true,
              child: DashboardPage(),
            ),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: GroupsRoute.pathTemplate,
            builder: (context, state) => const _TabBackRedirectGuard(
              child: GroupsPage(),
            ),
            routes: [
              GoRoute(
                path: GroupRoute.relativePathTemplate,
                builder: (context, state) {
                  final route = GroupRoute.fromState(state);

                  if (route == null) {
                    throw GoException('Invalid or missing group identifier.');
                  }

                  return GroupPage(
                    groupId: route.groupId,
                  );
                },
              ),
              GoRoute(
                parentNavigatorKey: rootNavigatorKey,
                path: JoinGroupRoute.relativePathTemplate,
                pageBuilder: (context, state) {
                  final route = JoinGroupRoute.fromState(state);

                  if (route == null) {
                    throw GoException('Invalid or missing invite code.');
                  }

                  return AppBottomSheetPage<void>(
                    key: state.pageKey,
                    title: 'Join Group',
                    child: AcceptInviteBottomSheet(code: route.code),
                  );
                },
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: FriendsRoute.pathTemplate,
            builder: (context, state) => const _TabBackRedirectGuard(
              child: FriendsPage(),
            ),
            routes: [
              GoRoute(
                path: FriendDetailsRoute.relativePathTemplate,
                builder: (context, state) {
                  final route = FriendDetailsRoute.fromState(state);

                  if (route == null) {
                    throw GoException('Invalid or missing friend identifier.');
                  }

                  return FriendDetailsPage(
                    friendId: route.friendId,
                    friend: route.friend,
                  );
                },
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: ActivitiesRoute.pathTemplate,
            builder: (context, state) => const _TabBackRedirectGuard(
              child: ActivitiesPage(),
            ),
          ),
        ],
      ),
    ],
  ),
  GoRoute(
    path: QuickSettleRoute.pathTemplate,
    builder: (context, state) {
      final route = QuickSettleRoute.fromState(state);

      if (route == null) {
        throw GoException('Invalid or missing settlement arguments.');
      }

      return QuickSettlePage(args: route.args);
    },
  ),
  GoRoute(
    path: QuickSplitRoute.pathTemplate,
    builder: (context, state) => const QuickSplitPage(),
  ),
  GoRoute(
    path: SplitHistoryRoute.pathTemplate,
    builder: (context, state) => const SplitHistoryPage(),
  ),
  GoRoute(
    path: ActivitiesRoute.pathTemplate,
    builder: (context, state) => const ActivitiesPage(),
  ),
  GoRoute(
    path: NotificationsRoute.pathTemplate,
    builder: (context, state) => const NotificationsPage(),
  ),
  GoRoute(
    path: AddExpenseRoute.pathTemplate,
    builder: (context, state) => AddExpensePage(
      args: AddExpenseRoute.fromState(state)?.args,
    ),
  ),
  GoRoute(
    path: ExpenseDetailsRoute.pathTemplate,
    builder: (context, state) {
      final route = ExpenseDetailsRoute.fromState(state);
      if (route == null) {
        throw GoException('Invalid or missing expense identifier.');
      }
      return ExpenseDetailsPage(
        expenseId: route.expenseId,
        expense: route.expense,
      );
    },
  ),
  GoRoute(
    path: SettleUpRoute.pathTemplate,
    builder: (context, state) => SettleUpPage(
      args: SettleUpRoute.fromState(state)?.args,
    ),
  ),
];

class _TabBackRedirectGuard extends StatelessWidget {
  const _TabBackRedirectGuard({
    required this.child,
    this.isDashboard = false,
  });

  final Widget child;
  final bool isDashboard;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: isDashboard,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        const DashboardRoute().go(context);
      },
      child: child,
    );
  }
}
