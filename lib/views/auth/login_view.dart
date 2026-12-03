import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common_widgets.dart';
import '../../viewmodels/auth_viewmodel.dart';

class LoginView extends StatelessWidget {
  final AuthViewModel viewModel;

  const LoginView({super.key, required this.viewModel});

  Future<void> _onGoogleLoginPressed(BuildContext context) async {
    await viewModel.signInWithGoogle();
    if (!context.mounted) return;
    final error = viewModel.errorMessage;
    if (error != null) {
      await AppPrompt.showError(
        context,
        title: viewModel.isDomainError
            ? 'UST Account Required'
            : 'Sign-In Failed',
        message: error,
        buttonLabel: viewModel.isDomainError ? 'Use @ust.edu.ph Account' : 'OK',
      );
      viewModel.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        const SizedBox(height: 50),
                        Image.asset(
                          'assets/images/ICS Search Default_nobg.png',
                          width: 204,
                          height: 164,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 64,
                          height: 3.5,
                          decoration: BoxDecoration(
                            color: AppColors.accentGold,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'CICS Lost & Found Directory',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6C757D),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 26),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: AppColors.borderLight,
                                width: 0.8,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  'Welcome, Thomasian!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.mainTexts,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  "Lost something? Let's help you find it.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: AppColors.subText,
                                  ),
                                ),
                                const SizedBox(height: 22),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minWidth: 244,
                                    maxWidth: 300,
                                  ),
                                  child: SizedBox(
                                    height: 48,
                                    child: ElevatedButton(
                                      onPressed: viewModel.isSigningIn
                                          ? null
                                          : () => _onGoogleLoginPressed(context),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.mainRed,
                                        foregroundColor: Colors.white,
                                        elevation: 1,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(13),
                                        ),
                                      ),
                                      child: viewModel.isSigningIn
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                CircleAvatar(
                                                  radius: 11,
                                                  backgroundColor: Colors.white,
                                                  child: Text(
                                                    'G',
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: AppColors.mainRed,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(width: 10),
                                                Flexible(
                                                  child: Text(
                                                    'Login with Google',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 15.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.scaffoldBackground,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.verified_user_outlined,
                                        size: 14,
                                        color: AppColors.mainRed,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        'UST accounts only (@ust.edu.ph)',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.subText,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 236,
                          width: double.infinity,
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              Positioned.fill(
                                child: ShaderMask(
                                  shaderCallback: (bounds) =>
                                      const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black54,
                                      Colors.black,
                                    ],
                                    stops: [0.0, 0.35, 0.85],
                                  ).createShader(bounds),
                                  blendMode: BlendMode.dstIn,
                                  child: Opacity(
                                    opacity: 0.78,
                                    child: Image.asset(
                                      'assets/images/frasati.png',
                                      fit: BoxFit.cover,
                                      alignment: Alignment.topCenter,
                                    ),
                                  ),
                                ),
                              ),
                              const Positioned(
                                top: 8,
                                left: 24,
                                right: 24,
                                child: Text(
                                  'Your campus, your belongings',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: Color(0xFF6C757D),
                                  ),
                                ),
                              ),
                              const Positioned(
                                bottom: 52,
                                left: 24,
                                right: 24,
                                child: Text(
                                  'UST College of Information &\nComputing Sciences',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF1E2022),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  height: 36,
                                  decoration: const BoxDecoration(
                                    color: AppColors.mainRed,
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
