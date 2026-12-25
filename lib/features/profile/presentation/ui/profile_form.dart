part of 'profile_page.dart';

class _ProfileForm extends StatelessWidget {
  const _ProfileForm();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final profile = state.store.profile;
        final isEditMode = state.store.isEditMode;
        final bloc = getBloc<ProfileBloc>(context);

        return AppRefreshIndicator(
          onRefresh: () async {
            bloc.started(noParams);
            getBloc<ProfileSettingsBloc>(context).started(noParams);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            children: [
              _ProfileHeader(
                profile: profile,
                onAvatarPicked: bloc.updateAvatar,
              ),
              const SizedBox(height: AppSpacing.xl),

              // Profile Details Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText.titleMedium(
                    context.strings.profileDetails,
                    color: context.colorScheme.onSurface,
                  ),
                  if (!isEditMode)
                    AppIconButton(
                      icon: Icons.edit_outlined,
                      onPressed: bloc.editModeToggled,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard.outlined(
                child: !isEditMode
                    ? Column(
                        children: [
                          AppListTile(
                            leadingIcon: Icons.person_outline,
                            title: context.strings.fullName,
                            subtitle: profile?.name?.isNotEmpty == true
                                ? profile!.name!
                                : '—',
                          ),
                          const AppDivider.horizontal(),
                          AppListTile(
                            leadingIcon: Icons.email_outlined,
                            title: context.strings.emailAddress,
                            subtitle: profile?.email?.isNotEmpty == true
                                ? profile!.email!
                                : '—',
                          ),
                          const AppDivider.horizontal(),
                          AppListTile(
                            leadingIcon: Icons.payments_outlined,
                            title: context.strings.defaultCurrency,
                            subtitle:
                                profile?.defaultCurrency?.isNotEmpty == true
                                ? profile!.defaultCurrency!
                                : 'INR',
                          ),
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              initialValue: state.store.form?.name,
                              labelText: context.strings.fullName,
                              hintText: context.strings.enterYourFullName,
                              prefixIcon: const AppIcon.md(
                                Icons.person_outline,
                              ),
                              onChanged: bloc.nameChanged,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              initialValue: state.store.form?.currency,
                              labelText: context.strings.defaultCurrency,
                              hintText: context.strings.currencyHintText,
                              prefixIcon: const AppIcon.md(
                                Icons.payments_outlined,
                              ),
                              onChanged: bloc.currencyChanged,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Row(
                              children: [
                                Expanded(
                                  child: AppButton.secondary(
                                    text: context.strings.cancel,
                                    onPressed: bloc.editModeToggled,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child:
                                      BlocSelector<
                                        ProfileBloc,
                                        ProfileState,
                                        bool
                                      >(
                                        selector: (state) =>
                                            state.store.canSave,
                                        builder: (context, canSave) {
                                          return AppButton.primary(
                                            text: context.strings.saveChanges,
                                            onPressed: canSave
                                                ? bloc.updateProfile
                                                : null,
                                          );
                                        },
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Preferences Section
              AppText.titleMedium(
                context.strings.preferences,
                color: context.colorScheme.onSurface,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard.outlined(
                child: BlocBuilder<ProfileSettingsBloc, ProfileSettingsState>(
                  builder: (context, settingsState) {
                    final settings = settingsState.store.settings;
                    return AppListTile(
                      leadingIcon: Icons.person_add_outlined,
                      title: context.strings.autoAcceptFriendRequests,
                      subtitle:
                          context.strings.autoAcceptFriendRequestsSubtitle,
                      trailingWidget: AppSwitch(
                        value: settings?.autoAcceptFriendRequests ?? false,
                        onChanged: (val) {
                          getBloc<ProfileSettingsBloc>(context).updateSettings(
                            autoAcceptFriendRequests: val,
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Danger Zone Section
              AppText.labelMedium(
                context.strings.dangerZone,
                color: context.colorScheme.error,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard.outlined(
                child: AppListTile(
                  leadingIcon: Icons.delete_forever_outlined,
                  title: context.strings.deleteAccount,
                  subtitle: context.strings.deleteAccountSubtitle,
                  onTap: () => _confirmDeleteAccount(context),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteAccount(BuildContext context) {
    unawaited(
      AppDialog.show<void>(
        context: context,
        title: context.strings.deleteAccountConfirmTitle,
        description: context.strings.deleteAccountConfirmMessage,
        actions: [
          AppButton.text(
            text: context.strings.cancel,
            onPressed: () => RouteHandler.pop<void>(context),
          ),
          AppButton.primary(
            text: context.strings.delete,
            onPressed: () {
              RouteHandler.pop<void>(context);
              getBloc<ProfileBloc>(context).deleteAccount();
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.profile,
    required this.onAvatarPicked,
  });

  final Profile? profile;
  final ValueChanged<File> onAvatarPicked;

  Future<void> _pickAvatar(BuildContext context) async {
    final file = await AppMediaPicker.show(
      context,
      sheetTitle: context.strings.changePhoto,
    );
    if (file != null) {
      onAvatarPicked(file);
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageProvider = switch (profile?.avatarUrl) {
      final url? when url.isNotEmpty => NetworkImage(url),
      _ => null,
    };

    return Column(
      children: [
        GestureDetector(
          onTap: () => _pickAvatar(context),
          child: AppAvatar.icon(
            icon: Icons.person,
            radius: AppRadius.xxl,
            backgroundImage: imageProvider,
            onBackgroundImageError: imageProvider != null ? (_, _) {} : null,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        AppButton.text(
          text: context.strings.changePhoto,
          onPressed: () => _pickAvatar(context),
        ),
        const SizedBox(height: AppSpacing.md),
        AppText.headlineSmall(
          profile?.name?.isNotEmpty == true
              ? profile!.name!
              : context.strings.user,
          color: context.colorScheme.onSurface,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppText.bodyMedium(
          profile?.email?.isNotEmpty == true ? profile!.email! : '—',
          color: context.colorScheme.onSurfaceVariant,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
