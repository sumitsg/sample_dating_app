import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose(); _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _signInEmail() async {
    final notifier = ref.read(authNotifierProvider.notifier);
    final ok = await notifier.signInWithEmail(
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
    );
    if (ok && mounted) context.go('/home');
  }

  Future<void> _signInGoogle() async {
    final notifier = ref.read(authNotifierProvider.notifier);
    final ok = await notifier.signInWithGoogle();
    if (ok && mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState.isLoading;
    final error = authState.hasError
        ? ref.read(authNotifierProvider.notifier).friendlyError(authState.error!)
        : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              Row(children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.favorite_rounded,
                      color: AppColors.accent, size: 18),
                ),
                const SizedBox(width: 10),
                Text('TrustMatch',
                    style: GoogleFonts.cormorantGaramond(
                        fontSize: 22, fontWeight: FontWeight.w600,
                        color: AppColors.primary)),
              ]),
              const SizedBox(height: 48),
              Text('Welcome\nback.',
                  style: Theme.of(context).textTheme.displayMedium),
              const SizedBox(height: 8),
              Text('Sign in to continue',
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 32),

              // Error banner
              if (error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(children: [
                    Icon(Icons.error_outline_rounded,
                        color: Colors.red.shade700, size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: Text(error,
                        style: GoogleFonts.dmSans(
                            fontSize: 13, color: Colors.red.shade700))),
                  ]),
                ),
                const SizedBox(height: 16),
              ],

              // Google button
              _SocialButton(
                color: Colors.white,
                borderColor: AppColors.divider,
                icon: const _GoogleIcon(),
                label: 'Continue with Google',
                textColor: AppColors.textPrimary,
                onTap: isLoading ? null : _signInGoogle,
              ),
              const SizedBox(height: 10),

              // LinkedIn button
              _SocialButton(
                color: const Color(0xFF0077B5),
                label: 'Continue with LinkedIn',
                icon: _LinkedInIcon(),
                onTap: isLoading ? null : () => context.go('/phone-auth'),
              ),
              const SizedBox(height: 10),

              // Phone button
              _SocialButton(
                color: AppColors.surfaceWarm,
                borderColor: AppColors.divider,
                icon: const Icon(Icons.phone_outlined,
                    size: 20, color: AppColors.primary),
                label: 'Continue with Phone',
                textColor: AppColors.textPrimary,
                onTap: isLoading ? null : () => context.go('/phone-auth'),
              ),

              const SizedBox(height: 24),
              Row(children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('or email',
                      style: GoogleFonts.dmSans(
                          fontSize: 12, color: AppColors.textHint)),
                ),
                const Expanded(child: Divider()),
              ]),
              const SizedBox(height: 24),

              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'Email address',
                  prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  hintText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_off_outlined
                               : Icons.visibility_outlined,
                      size: 20, color: AppColors.textHint,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: Text('Forgot password?',
                      style: GoogleFonts.dmSans(
                          fontSize: 13, color: AppColors.accent,
                          fontWeight: FontWeight.w500)),
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: isLoading ? null : _signInEmail,
                child: isLoading
                    ? const SizedBox(height: 20, width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Sign In'),
              ),
              const SizedBox(height: 24),
              Center(
                child: GestureDetector(
                  onTap: () => context.go('/signup'),
                  child: RichText(text: TextSpan(
                    text: "Don't have an account? ",
                    style: GoogleFonts.dmSans(
                        color: AppColors.textSecond, fontSize: 14),
                    children: [TextSpan(
                      text: 'Join TrustMatch',
                      style: GoogleFonts.dmSans(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w600, fontSize: 14),
                    )],
                  )),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final Color color;
  final Color? borderColor;
  final Widget icon;
  final String label;
  final Color textColor;
  final VoidCallback? onTap;
  const _SocialButton({
    required this.color, this.borderColor,
    required this.icon, required this.label,
    this.textColor = Colors.white, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          border: borderColor != null
              ? Border.all(color: borderColor!, width: 1.5) : null,
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          icon,
          const SizedBox(width: 10),
          Text(label,
              style: GoogleFonts.dmSans(
                  color: textColor, fontSize: 15,
                  fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon();
  @override
  Widget build(BuildContext context) => Container(
    width: 22, height: 22,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white,
      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 2)],
    ),
    child: const Center(
      child: Text('G',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
              color: Color(0xFFDB4437))),
    ),
  );
}

class _LinkedInIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: 22, height: 22,
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(4),
    ),
    child: const Center(
      child: Text('in',
          style: TextStyle(color: Color(0xFF0077B5),
              fontSize: 11, fontWeight: FontWeight.w900)),
    ),
  );
}
