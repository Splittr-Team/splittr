part of 'login_page.dart';

class _LoginForm extends StatelessWidget {
  const _LoginForm();

  @override
  Widget build(BuildContext context) {
    return AppScrollView(
      crossAxisAlignment: .center,
      footer: AppButton.text(
        text: context.strings.guestLogin,
        icon: Icons.person_outline,
        onPressed: () => getBloc<LoginBloc>(context).guestLoginClicked(),
      ),
      children: [
        const SizedBox(height: AppSpacing.md),
        AppText.titleLarge(
          context.strings.welcomeBack,
          color: context.colorScheme.onSurface,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppText.bodyMedium(
          context.strings.signInToContinue,
          color: context.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: AppSpacing.xl),
        Column(
          crossAxisAlignment: .stretch,
          spacing: AppSpacing.sm,
          children: [
            GoogleSignInButton(
              isPrimary: true,
              onPressed: () =>
                  getBloc<LoginBloc>(context).googleSignInClicked(),
            ),
            AppleSignInButton(onPressed: () {}),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        const OrDivider(),
        const SizedBox(height: AppSpacing.lg),
        AuthFormCard(
          children: [
            EmailTextField(
              onChanged: (email) =>
                  getBloc<LoginBloc>(context).emailChanged(email: email),
            ),
            PasswordTextField(
              onChanged: (password) => getBloc<LoginBloc>(
                context,
              ).passwordChanged(password: password),
            ),
            BlocSelector<LoginBloc, LoginState, bool>(
              selector: (state) =>
                  (state.store.emailAddress?.isValid() ?? false) &&
                  (state.store.password?.isValid() ?? false),
              builder: (context, isValid) {
                return AppButton.secondary(
                  text: context.strings.login,
                  onPressed: isValid
                      ? () => getBloc<LoginBloc>(context).loginClicked()
                      : null,
                );
              },
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        const _DoNotHaveAccountSection(),
      ],
    );
  }
}

class _DoNotHaveAccountSection extends StatefulWidget {
  const _DoNotHaveAccountSection();

  @override
  State<_DoNotHaveAccountSection> createState() =>
      _DoNotHaveAccountSectionState();
}

class _DoNotHaveAccountSectionState extends State<_DoNotHaveAccountSection> {
  late final GestureRecognizer _signUpTapRecognizer;

  @override
  void initState() {
    super.initState();
    _signUpTapRecognizer = TapGestureRecognizer()
      ..onTap = () => const SignUpRoute().push<void>(context);
  }

  @override
  void dispose() {
    _signUpTapRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppRichText(
      spans: [
        AppTextSpan.bodyMedium(context.strings.doNotHaveAccount),
        const AppTextSpan.bodyMedium(' '),
        AppTextSpan.labelLarge(
          context.strings.signUpWithEmail,
          color: context.colorScheme.primary,
          recognizer: _signUpTapRecognizer,
        ),
      ],
    );
  }
}
