import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sky_architecture/sky_architecture.dart' hide State;
import 'package:sky_bloc/sky_bloc.dart';
import 'package:sky_design_system/sky_design_system.dart';
import 'package:splittr/di/injection.dart';
import 'package:splittr/features/auth/presentation/blocs/verify_email/verify_email_bloc.dart';
import 'package:splittr/utils/extensions/extensions.dart';

part 'verify_email_form.dart';

class VerifyEmailPage extends BasePage<VerifyEmailBloc, VerifyEmailState> {
  const VerifyEmailPage({super.key});

  @override
  VerifyEmailBloc createBloc() => getIt<VerifyEmailBloc>()..started(noParams);

  @override
  bool showLoading(VerifyEmailState state) => state.store.loading;

  @override
  Widget buildPage(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(
        title: context.strings.appName,
        centerTitle: true,
        titleColor: context.colorScheme.primary,
      ),
      body: const _VerifyEmailForm(),
    );
  }

  @override
  void handleStateChange(BuildContext context, VerifyEmailState state) {
    return switch (state) {
      OnVerificationEmailSent _ => AppSnackBar.show(
        context,
        message: context.strings.verificationEmailSent,
      ),
      OnFailure(:final failure) => AppSnackBar.show(
        context,
        message: failure.message,
      ),
      _ => () {},
    };
  }
}
