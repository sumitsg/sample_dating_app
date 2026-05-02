import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/providers/auth_providers.dart';

class ProfileDetailScreen extends ConsumerWidget {
  final String userId;
  const ProfileDetailScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(_userByIdProvider(userId));
    return userAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Error: $e')),
      ),
      data: (user) => user == null
          ? Scaffold(appBar: AppBar(), body: const Center(child: Text('User not found')))
          : _ProfileBody(user: user),
    );
  }
}

final _userByIdProvider = FutureProvider.family<UserModel?, String>((ref, uid) {
  return ref.watch(userServiceProvider).getUserById(uid);
});

class _ProfileBody extends ConsumerWidget {
  final UserModel user;
  const _ProfileBody({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photoUrl = user.photoUrls.isNotEmpty ? user.photoUrls.first : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 420, pinned: true,
          backgroundColor: AppColors.background,
          elevation: 0, scrolledUnderElevation: 0,
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back_rounded,
                    color: Colors.white, size: 20),
              ),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(fit: StackFit.expand, children: [
              photoUrl != null
                  ? CachedNetworkImage(
                      imageUrl: photoUrl, fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: AppColors.surfaceWarm),
                      errorWidget: (_, __, ___) => Container(color: AppColors.surfaceWarm,
                          child: const Icon(Icons.person_rounded,
                              size: 80, color: AppColors.textHint)),
                    )
                  : Container(color: AppColors.surfaceWarm,
                      child: const Icon(Icons.person_rounded,
                          size: 80, color: AppColors.textHint)),
              DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.65)],
                  stops: const [0.5, 1.0],
                ),
              )),
              Positioned(left: 20, right: 20, bottom: 20, child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text('${user.displayName}, ${user.age}',
                        style: GoogleFonts.cormorantGaramond(
                            fontSize: 30, fontWeight: FontWeight.w600,
                            color: Colors.white)),
                    if (user.isVerified) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.verified_rounded,
                          size: 20, color: Color(0xFF4FC3F7)),
                    ],
                    if (user.isOnline) ...[
                      const SizedBox(width: 8),
                      Container(width: 8, height: 8,
                          decoration: const BoxDecoration(
                              color: AppColors.online, shape: BoxShape.circle)),
                    ],
                  ]),
                  Text('${user.jobTitle} · ${user.company}',
                      style: GoogleFonts.dmSans(fontSize: 14, color: Colors.white70)),
                ],
              )),
            ]),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (user.bio.isNotEmpty) ...[
                  Text('About', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 10),
                  Text(user.bio, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 24),
                ],
                Text('Details', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 12),
                if (user.jobTitle.isNotEmpty)
                  _DetailRow(icon: Icons.work_outline_rounded,
                      label: '${user.jobTitle} at ${user.company}'),
                if (user.education.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _DetailRow(icon: Icons.school_outlined, label: user.education),
                ],
                if (user.city.isNotEmpty && user.showLocation) ...[
                  const SizedBox(height: 8),
                  _DetailRow(icon: Icons.location_on_outlined,
                      label: '${user.city}, ${user.state}'),
                ],
                if (user.relationshipGoal.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _DetailRow(icon: Icons.favorite_outline_rounded,
                      label: user.relationshipGoal),
                ],
                if (user.interests.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text('Interests', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8,
                      children: user.interests.take(12).map((i) =>
                          _Chip(label: i)).toList()),
                ],
                const SizedBox(height: 32),
                Row(children: [
                  Expanded(child: OutlinedButton.icon(
                    onPressed: () async {
                      await ref.read(userServiceProvider).passUser(user.uid);
                      if (context.mounted) context.pop();
                    },
                    icon: const Icon(Icons.close_rounded, size: 18,
                        color: AppColors.textSecond),
                    label: Text('Pass', style: GoogleFonts.dmSans(
                        color: AppColors.textSecond, fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.divider)),
                  )),
                  const SizedBox(width: 12),
                  Expanded(flex: 2, child: ElevatedButton.icon(
                    onPressed: () async {
                      final isMutual = await ref
                          .read(userServiceProvider).likeUser(user.uid);
                      if (context.mounted) {
                        if (isMutual) {
                          _showMatchDialog(context, user.displayName);
                        } else {
                          context.pop();
                        }
                      }
                    },
                    icon: const Icon(Icons.favorite_rounded, size: 18),
                    label: const Text('Like'),
                  )),
                ]),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ]),
    );
  }

  void _showMatchDialog(BuildContext context, String name) {
    showDialog(context: context, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('🎉', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        Text("It's a Match!", style: GoogleFonts.cormorantGaramond(
            fontSize: 28, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text('You and $name both liked each other.',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(color: AppColors.textSecond)),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            context.go('/chats');
          },
          child: const Text('Start Chatting'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Later', style: GoogleFonts.dmSans(
              color: AppColors.textHint)),
        ),
      ]),
    ));
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon; final String label;
  const _DetailRow({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, size: 17, color: AppColors.textSecond),
    const SizedBox(width: 10),
    Expanded(child: Text(label, style: GoogleFonts.dmSans(
        fontSize: 14, color: AppColors.textPrimary))),
  ]);
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip({required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    decoration: BoxDecoration(
      color: AppColors.surfaceWarm,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.divider),
    ),
    child: Text(label, style: GoogleFonts.dmSans(
        fontSize: 13, fontWeight: FontWeight.w500)),
  );
}
