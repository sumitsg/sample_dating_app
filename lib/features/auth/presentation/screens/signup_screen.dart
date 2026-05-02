import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_providers.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});
  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _jobCtrl   = TextEditingController();
  final _companyCtrl = TextEditingController();
  bool _obscure = true;
  int _step = 0;
  String? _selectedAge;

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _passCtrl.dispose();
    _jobCtrl.dispose(); _companyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_step == 0) { setState(() => _step = 1); return; }

    final notifier = ref.read(authNotifierProvider.notifier);
    final ok = await notifier.signUpWithEmail(
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
      name: _nameCtrl.text.trim(),
    );
    if (ok && mounted) context.go('/profile-setup');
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
      appBar: AppBar(
        leading: BackButton(onPressed: () {
          if (_step == 1) setState(() => _step = 0);
          else context.go('/login');
        }),
        title: Text(_step == 0 ? 'Create Account' : 'Your Profile',
            style: GoogleFonts.cormorantGaramond(
                fontSize: 20, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step indicator
              Row(children: [
                _StepDot(active: _step >= 0, done: _step > 0, label: '1'),
                Expanded(child: Container(height: 1,
                    color: _step > 0 ? AppColors.primary : AppColors.divider)),
                _StepDot(active: _step >= 1, done: false, label: '2'),
              ]),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Account', style: GoogleFonts.dmSans(
                    fontSize: 11, color: AppColors.textHint)),
                Text('Professional', style: GoogleFonts.dmSans(
                    fontSize: 11, color: AppColors.textHint)),
              ]),
              const SizedBox(height: 28),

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

              if (_step == 0) ...[
                Text('Nice to meet you.', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 6),
                Text('Let\'s set up your account.',
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 28),
                TextField(controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(hintText: 'Full name',
                        prefixIcon: Icon(Icons.person_outline_rounded, size: 20))),
                const SizedBox(height: 12),
                TextField(controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(hintText: 'Email address',
                        prefixIcon: Icon(Icons.mail_outline_rounded, size: 20))),
                const SizedBox(height: 12),
                TextField(controller: _passCtrl, obscureText: _obscure,
                    decoration: InputDecoration(hintText: 'Create password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                              size: 20, color: AppColors.textHint),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ))),
              ] else ...[
                Text('Tell us about\nyour work.',
                    style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 6),
                Text('This helps us find your best matches.',
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 28),
                TextField(controller: _jobCtrl,
                    decoration: const InputDecoration(hintText: 'Job title',
                        prefixIcon: Icon(Icons.work_outline_rounded, size: 20))),
                const SizedBox(height: 12),
                TextField(controller: _companyCtrl,
                    decoration: const InputDecoration(hintText: 'Company',
                        prefixIcon: Icon(Icons.business_outlined, size: 20))),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedAge,
                  decoration: const InputDecoration(hintText: 'Your age',
                      prefixIcon: Icon(Icons.cake_outlined, size: 20)),
                  items: List.generate(18, (i) => DropdownMenuItem(
                      value: '${23 + i}', child: Text('${23 + i} years'))),
                  onChanged: (v) => setState(() => _selectedAge = v),
                ),
              ],
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: isLoading ? null : _submit,
                child: isLoading
                    ? const SizedBox(height: 20, width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(_step == 0 ? 'Continue' : 'Create My Account'),
              ),
              if (_step == 0) ...[
                const SizedBox(height: 20),
                Center(child: GestureDetector(
                  onTap: () => context.go('/login'),
                  child: RichText(text: TextSpan(
                    text: 'Already have an account? ',
                    style: GoogleFonts.dmSans(
                        color: AppColors.textSecond, fontSize: 14),
                    children: [TextSpan(text: 'Sign In',
                        style: GoogleFonts.dmSans(color: AppColors.accent,
                            fontWeight: FontWeight.w600, fontSize: 14))],
                  )),
                )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  final bool active, done;
  final String label;
  const _StepDot({required this.active, required this.done, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    width: 28, height: 28,
    decoration: BoxDecoration(shape: BoxShape.circle,
        color: active ? AppColors.primary : AppColors.divider),
    child: Center(child: done
        ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
        : Text(label, style: GoogleFonts.dmSans(fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.textHint))),
  );
}
