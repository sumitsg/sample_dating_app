import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notifMatches  = true;
  bool _notifMessages = true;
  bool _showOnline    = true;
  bool _profileVisible = true;

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 20, centerTitle: false,
        title: Text('My Profile', style: GoogleFonts.cormorantGaramond(
            fontSize: 24, fontWeight: FontWeight.w600)),
        actions: [
          TextButton(onPressed: () {},
              child: Text('Edit', style: GoogleFonts.dmSans(
                  fontSize: 14, fontWeight: FontWeight.w600,
                  color: AppColors.accent))),
          const SizedBox(width: 8),
        ],
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (me) {
          if (me == null) return const Center(child: Text('No profile found'));
          final photoUrl = me.photoUrls.isNotEmpty ? me.photoUrls.first : null;

          return SingleChildScrollView(child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(children: [
                  Stack(children: [
                    Container(
                      width: 72, height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.accent.withOpacity(0.3), width: 2.5),
                      ),
                      child: ClipOval(child: photoUrl != null
                          ? CachedNetworkImage(imageUrl: photoUrl, fit: BoxFit.cover)
                          : Container(color: AppColors.surfaceWarm,
                              child: const Icon(Icons.person_rounded,
                                  size: 36, color: AppColors.textHint))),
                    ),
                    Positioned(right: 0, bottom: 0, child: Container(
                      width: 22, height: 22,
                      decoration: BoxDecoration(color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.surface, width: 2)),
                      child: const Icon(Icons.camera_alt_rounded,
                          size: 12, color: Colors.white),
                    )),
                  ]),
                  const SizedBox(width: 16),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text('${me.displayName}, ${me.age}',
                            style: GoogleFonts.dmSans(fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary)),
                        if (me.isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.verified_rounded,
                              size: 16, color: Color(0xFF0077B5)),
                        ],
                      ]),
                      Text(me.jobTitle, style: GoogleFonts.dmSans(
                          fontSize: 13, color: AppColors.textSecond)),
                      Text(me.company, style: GoogleFonts.dmSans(
                          fontSize: 12, color: AppColors.textHint)),
                    ],
                  )),
                ]),
              ),
            ),

            if (me.interests.isNotEmpty) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.divider)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('My Interests', style: GoogleFonts.dmSans(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, runSpacing: 8,
                        children: me.interests.map((t) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: AppColors.accentSoft,
                              borderRadius: BorderRadius.circular(20)),
                          child: Text(t, style: GoogleFonts.dmSans(
                              fontSize: 12, color: AppColors.accent,
                              fontWeight: FontWeight.w500)),
                        )).toList()),
                  ]),
                ),
              ),
            ],

            const SizedBox(height: 20),
            _SectionHeader('Notifications'),
            _ToggleTile(icon: Icons.people_outline_rounded,
                label: 'New match alerts',
                sublabel: 'Get notified for new daily matches',
                value: _notifMatches,
                onChanged: (v) => setState(() => _notifMatches = v)),
            _ToggleTile(icon: Icons.chat_bubble_outline_rounded,
                label: 'Message notifications',
                sublabel: 'Get notified for new messages',
                value: _notifMessages,
                onChanged: (v) => setState(() => _notifMessages = v)),

            const SizedBox(height: 8),
            _SectionHeader('Privacy'),
            _ToggleTile(icon: Icons.visibility_outlined,
                label: 'Show online status', sublabel: 'Let matches see when you\'re active',
                value: _showOnline,
                onChanged: (v) {
                  setState(() => _showOnline = v);
                  ref.read(userServiceProvider).updateProfile({'isOnline': v});
                }),
            _ToggleTile(icon: Icons.public_rounded,
                label: 'Profile visible', sublabel: 'Appear in daily match selections',
                value: _profileVisible,
                onChanged: (v) => setState(() => _profileVisible = v)),

            const SizedBox(height: 8),
            _SectionHeader('Account'),
            _ActionTile(icon: Icons.help_outline_rounded,
                label: 'Help & Support', onTap: () {}),
            _ActionTile(icon: Icons.shield_outlined,
                label: 'Privacy Policy', onTap: () {}),
            _ActionTile(icon: Icons.info_outline_rounded,
                label: 'About TrustMatch', onTap: () {}),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: OutlinedButton(
                onPressed: () async {
                  await ref.read(authNotifierProvider.notifier).signOut();
                  if (context.mounted) context.go('/onboarding');
                },
                style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFE57373), width: 1.5),
                    foregroundColor: const Color(0xFFD32F2F)),
                child: Row(mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                  const Icon(Icons.logout_rounded, size: 18,
                      color: Color(0xFFD32F2F)),
                  const SizedBox(width: 8),
                  Text('Sign Out', style: GoogleFonts.dmSans(
                      color: const Color(0xFFD32F2F),
                      fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
            const SizedBox(height: 32),
            Text('TrustMatch v1.0.0', style: GoogleFonts.dmSans(
                fontSize: 12, color: AppColors.textHint)),
            const SizedBox(height: 24),
          ]));
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
    child: Text(title.toUpperCase(), style: GoogleFonts.dmSans(
        fontSize: 11, fontWeight: FontWeight.w600,
        color: AppColors.textHint, letterSpacing: 1.0)),
  );
}

class _ToggleTile extends StatelessWidget {
  final IconData icon; final String label, sublabel;
  final bool value; final ValueChanged<bool> onChanged;
  const _ToggleTile({required this.icon, required this.label,
      required this.sublabel, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider)),
      child: Row(children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Text(label, style: GoogleFonts.dmSans(
              fontSize: 14, fontWeight: FontWeight.w500)),
          Text(sublabel, style: GoogleFonts.dmSans(
              fontSize: 12, color: AppColors.textHint)),
        ])),
        Switch(value: value, onChanged: onChanged, activeColor: AppColors.primary),
      ]),
    ),
  );
}

class _ActionTile extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider)),
        child: Row(children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: GoogleFonts.dmSans(
              fontSize: 14, fontWeight: FontWeight.w500))),
          const Icon(Icons.chevron_right_rounded,
              size: 20, color: AppColors.textHint),
        ]),
      ),
    ),
  );
}
