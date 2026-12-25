part of 'verify_email_page.dart';

class _VerifyEmailForm extends StatelessWidget {
  const _VerifyEmailForm();

  @override
  Widget build(BuildContext context) {
    final bloc = getBloc<VerifyEmailBloc>(context);

    return AppScrollView(
      footer: AppButton.text(
        text: context.strings.wrongEmailSignOut,
        onPressed: bloc.logoutClicked,
      ),
      children: [
        const SizedBox(height: AppSpacing.xl),
        AppCard.outlined(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: context.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: AppIcon.lg(
                    Icons.mark_email_unread_outlined,
                    color: context.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppText.titleLarge(
                  context.strings.checkYourInbox,
                  color: context.colorScheme.onSurface,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppText.bodyMedium(
                  context.strings.verifyEmailSubtitle,
                  color: context.colorScheme.onSurfaceVariant,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                BlocSelector<VerifyEmailBloc, VerifyEmailState, String>(
                  selector: (state) => state.store.email,
                  builder: (context, email) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: context.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppSpacing.md),
                      ),
                      child: AppText.labelLarge(
                        email.isEmpty ? '—' : email,
                        color: context.colorScheme.onSurface,
                        textAlign: TextAlign.center,
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppText.bodySmall(
                  context.strings.verifyEmailInstruction,
                  color: context.colorScheme.onSurfaceVariant,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton.primary(
          text: context.strings.iHaveVerifiedEmail,
          onPressed: bloc.checkVerifiedClicked,
        ),
        const SizedBox(height: AppSpacing.md),
        _ResendEmailRow(onResend: bloc.resendEmailClicked),
      ],
    );
  }
}

class _ResendEmailRow extends StatefulWidget {
  const _ResendEmailRow({required this.onResend});

  final VoidCallback onResend;

  @override
  State<_ResendEmailRow> createState() => _ResendEmailRowState();
}

class _ResendEmailRowState extends State<_ResendEmailRow> {
  static const int _cooldownSeconds = 30;

  Timer? _timer;
  int _remainingSeconds = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _handleTap() {
    if (_remainingSeconds > 0) return;

    widget.onResend();
    setState(() => _remainingSeconds = _cooldownSeconds);

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() => _remainingSeconds = 0);
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCoolingDown = _remainingSeconds > 0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AppText.bodyMedium(
          context.strings.didntReceiveEmail,
          color: context.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.xs),
        AppButton.text(
          text: isCoolingDown
              ? context.strings.resendInSeconds(_remainingSeconds)
              : context.strings.resend,
          onPressed: isCoolingDown ? null : _handleTap,
        ),
      ],
    );
  }
}
