import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_providers.dart';

class PhoneAuthScreen extends ConsumerStatefulWidget {
  const PhoneAuthScreen({super.key});
  @override
  ConsumerState<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends ConsumerState<PhoneAuthScreen> {
  final _phoneCtrl = TextEditingController();
  final _otpCtrl   = TextEditingController();
  String? _verificationId;
  bool _otpSent = false;

  @override
  void dispose() {
    _phoneCtrl.dispose(); _otpCtrl.dispose(); super.dispose();
  }

  Future<void> _sendOTP() async {
    final phone = '+91${_phoneCtrl.text.trim()}';
    final notifier = ref.read(phoneAuthProvider.notifier);
    await notifier.sendOTP(phone);
    final state = ref.read(phoneAuthProvider);
    if (state.codeSent) {
      setState(() {
        _verificationId = state.verificationId;
        _otpSent = true;
      });
    }
  }

  Future<void> _verifyOTP() async {
    if (_verificationId == null) return;
    final notifier = ref.read(phoneAuthProvider.notifier);
    final ok = await notifier.verifyOTP(
      verificationId: _verificationId!,
      smsCode: _otpCtrl.text.trim(),
    );
    if (ok && mounted) context.go('/profile-setup');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(phoneAuthProvider);
    final isLoading = state.isLoading;
    final error = state.error;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/login')),
        title: Text('Phone Verification',
            style: GoogleFonts.cormorantGaramond(
                fontSize: 20, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_otpSent ? 'Enter the OTP\nwe sent you.' : 'What\'s your\nphone number?',
                  style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 8),
              Text(
                _otpSent
                    ? 'Sent to +91 ${_phoneCtrl.text}'
                    : 'We\'ll send a 6-digit code to verify your number.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),

              if (error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(error, style: GoogleFonts.dmSans(
                      fontSize: 13, color: Colors.red.shade700)),
                ),
                const SizedBox(height: 16),
              ],

              if (!_otpSent) ...[
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWarm,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Text('+91', style: GoogleFonts.dmSans(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      hintText: '10-digit mobile number',
                      counterText: '',
                    ),
                  )),
                ]),
              ] else ...[
                TextField(
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                      fontSize: 28, fontWeight: FontWeight.w700,
                      letterSpacing: 12),
                  decoration: const InputDecoration(
                    hintText: '------', counterText: '',
                  ),
                ),
              ],

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : (_otpSent ? _verifyOTP : _sendOTP),
                child: isLoading
                    ? const SizedBox(height: 20, width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(_otpSent ? 'Verify OTP' : 'Send OTP'),
              ),

              if (_otpSent) ...[
                const SizedBox(height: 16),
                Center(child: TextButton(
                  onPressed: isLoading ? null : () {
                    setState(() => _otpSent = false);
                    _otpCtrl.clear();
                  },
                  child: Text('Change number',
                      style: GoogleFonts.dmSans(
                          color: AppColors.accent, fontSize: 13)),
                )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
