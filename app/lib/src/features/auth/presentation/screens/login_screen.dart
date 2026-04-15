import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:margalia_app/src/core/theme/app_colors.dart';
import 'package:margalia_app/src/core/theme/app_spacing.dart';
import 'package:margalia_app/src/core/theme/app_typography.dart';
import 'package:margalia_app/src/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:margalia_app/src/features/auth/presentation/cubit/auth_state.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (prev, curr) => prev.message != curr.message,
      listener: (context, state) {
        final message = state.message;
        if (message == null || message.isEmpty) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      },
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.calmGradient),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: AppSpacing.screenPadding,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - AppSpacing.screenV * 2,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Spacer(flex: 2),
                          // ── Brand mark ──
                          Text('Margalia', style: AppTypography.brandMark),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Your reading journey, shared.',
                            style: AppTypography.tagline,
                          ),
                          const SizedBox(height: AppSpacing.xxxl),
                          // ── Sign-in card ──
                          _SignInCard(),
                          const Spacer(flex: 3),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SignInCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Sign in to continue',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Choose the quickest path back into your reading life. We only ask for enough to remember who you are and where you left off.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.inkSoft(0.72),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // Google
                FilledButton.icon(
                  onPressed: state.isBusy
                      ? null
                      : () => context.read<AuthCubit>().signInWithGoogle(),
                  icon: const Icon(Icons.g_mobiledata_rounded, size: 22),
                  label: const Text('Continue with Google'),
                ),
                const SizedBox(height: AppSpacing.md),

                // Apple
                OutlinedButton.icon(
                  onPressed: state.isBusy
                      ? null
                      : () => context.read<AuthCubit>().signInWithApple(),
                  icon: const Icon(Icons.apple_rounded, size: 20),
                  label: const Text('Continue with Apple'),
                ),

                if (state.isBusy) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.deepSea.withValues(alpha: 0.65),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Connecting your reader identity...',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.inkSoft(0.68),
                        ),
                      ),
                    ],
                  ),
                ],

                // Preview auth (dev only)
                if (state.previewAuthEnabled) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: TextButton(
                      onPressed: state.isBusy
                          ? null
                          : () =>
                                context.read<AuthCubit>().continueWithPreview(),
                      child: Text(
                        'Preview mode',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.copper,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
