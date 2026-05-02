import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_providers.dart';
import '../../../../core/models/user_model.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentUserProfileProvider);
    final matchesAsync = ref.watch(_dailyMatchesProvider);

    final now = DateTime.now();
    final greeting = now.hour < 12 ? 'Good morning'
        : now.hour < 17 ? 'Good afternoon' : 'Good evening';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          floating: true, pinned: false,
          backgroundColor: AppColors.background,
          elevation: 0, scrolledUnderElevation: 0,
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: profileAsync.when(
              loading: () => const SizedBox(),
              error: (_, __) => const SizedBox(),
              data: (me) => Row(children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$greeting,', style: GoogleFonts.dmSans(
                      fontSize: 13, color: AppColors.textSecond)),
                  Text(me?.displayName.split(' ').first ?? 'there',
                      style: GoogleFonts.cormorantGaramond(
                          fontSize: 22, fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary)),
                ]),
                const Spacer(),
                GestureDetector(
                  onTap: () => context.go('/settings'),
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.divider, width: 1.5),
                    ),
                    child: ClipOval(child: me?.photoUrls.isNotEmpty == true
                        ? CachedNetworkImage(
                            imageUrl: me!.photoUrls.first,
                            fit: BoxFit.cover)
                        : Container(color: AppColors.surfaceWarm,
                            child: const Icon(Icons.person_rounded,
                                color: AppColors.textHint, size: 22))),
                  ),
                ),
              ]),
            ),
          ),
        ),

        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: _HeaderCard(),
        )),

        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
          child: Row(children: [
            Text("Today's Matches",
                style: Theme.of(context).textTheme.headlineMedium),
            const Spacer(),
            matchesAsync.when(
              loading: () => const SizedBox(),
              error: (_, __) => const SizedBox(),
              data: (matches) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.accentSoft,
                    borderRadius: BorderRadius.circular(20)),
                child: Text('${matches.length} selected',
                    style: GoogleFonts.dmSans(fontSize: 12,
                        color: AppColors.accent, fontWeight: FontWeight.w500)),
              ),
            ),
          ]),
        )),

        matchesAsync.when(
          loading: () => const SliverToBoxAdapter(
            child: Center(child: Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(),
            )),
          ),
          error: (e, _) => SliverToBoxAdapter(
            child: _EmptyMatches(),
          ),
          data: (matches) => matches.isEmpty
              ? SliverToBoxAdapter(child: _EmptyMatches())
              : SliverList(delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final user = matches[i];
                    return Padding(
                      padding: EdgeInsets.fromLTRB(20, 0, 20,
                          i == matches.length - 1 ? 24 : 12),
                      child: _MatchCard(user: user),
                    );
                  },
                  childCount: matches.length,
                )),
        ),
      ]),
    );
  }
}

// Provider for daily matches
final _dailyMatchesProvider = FutureProvider<List<UserModel>>((ref) async {
  return ref.watch(userServiceProvider).getDailyMatches();
});

class _HeaderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(children: [
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your daily matches\nare ready ✦',
                style: GoogleFonts.cormorantGaramond(
                    fontSize: 20, fontWeight: FontWeight.w500,
                    color: Colors.white, height: 1.3)),
            const SizedBox(height: 8),
            Text('Refreshes in 14h 22m', style: GoogleFonts.dmSans(
                fontSize: 12, color: Colors.white54)),
          ],
        )),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: AppColors.accent,
              borderRadius: BorderRadius.circular(12)),
          child: Text('5 / 5', style: GoogleFonts.cormorantGaramond(
              fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white)),
        ),
      ]),
    );
  }
}

class _MatchCard extends StatelessWidget {
  final UserModel user;
  const _MatchCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final photoUrl = user.photoUrls.isNotEmpty ? user.photoUrls.first : null;
    return GestureDetector(
      onTap: () => context.push('/profile/${user.uid}'),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.divider),
          boxShadow: const [BoxShadow(
              color: AppColors.cardShadow, blurRadius: 12,
              offset: Offset(0, 4))],
        ),
        child: Row(children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(17)),
            child: photoUrl != null
                ? CachedNetworkImage(imageUrl: photoUrl,
                    width: 100, height: 110, fit: BoxFit.cover)
                : Container(width: 100, height: 110,
                    color: AppColors.surfaceWarm,
                    child: const Icon(Icons.person_rounded,
                        color: AppColors.textHint, size: 40)),
          ),
          Expanded(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Row(children: [
                Text('${user.displayName}, ${user.age}',
                    style: GoogleFonts.dmSans(fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                if (user.isVerified) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.verified_rounded,
                      size: 15, color: Color(0xFF0077B5)),
                ],
              ]),
              const SizedBox(height: 2),
              Text(user.jobTitle, style: GoogleFonts.dmSans(
                  fontSize: 13, color: AppColors.textSecond,
                  fontWeight: FontWeight.w500)),
              Text(user.company, style: GoogleFonts.dmSans(
                  fontSize: 12, color: AppColors.textHint)),
              const SizedBox(height: 8),
              Row(children: [
                if (user.city.isNotEmpty) ...[
                  const Icon(Icons.location_on_outlined,
                      size: 12, color: AppColors.textHint),
                  const SizedBox(width: 2),
                  Text(user.city, style: GoogleFonts.dmSans(
                      fontSize: 11, color: AppColors.textHint)),
                ],
                const Spacer(),
                if (user.isOnline)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.online.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('Online', style: GoogleFonts.dmSans(
                        fontSize: 11, fontWeight: FontWeight.w600,
                        color: AppColors.online)),
                  ),
              ]),
            ]),
          )),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(Icons.chevron_right_rounded,
                color: AppColors.textHint, size: 20),
          ),
        ]),
      ),
    );
  }
}

class _EmptyMatches extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.people_outline_rounded,
            size: 56, color: AppColors.textHint),
        const SizedBox(height: 16),
        Text("No matches yet", style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text("Complete your profile to start getting\ncurated daily matches",
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium),
      ]),
    );
  }
}
