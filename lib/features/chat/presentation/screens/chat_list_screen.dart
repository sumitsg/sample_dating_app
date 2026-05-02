import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_providers.dart';
import '../../../../core/models/user_model.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  String _formatTime(Timestamp? ts) {
    if (ts == null) return '';
    final dt = ts.toDate();
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsStream =
        ref.watch(userServiceProvider).conversationsStream();
    final currentUid =
        ref.read(authServiceProvider).currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 20,
        centerTitle: false,
        title: Text('Messages',
            style: GoogleFonts.cormorantGaramond(
                fontSize: 24, fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
              icon: const Icon(Icons.edit_outlined, size: 22),
              onPressed: () {}),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search conversations...',
              prefixIcon: const Icon(Icons.search_rounded,
                  size: 20, color: AppColors.textHint),
              filled: true,
              fillColor: AppColors.surfaceWarm,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.divider, width: 1)),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: conversationsStream,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final convos = snap.data ?? [];
              if (convos.isEmpty) return _EmptyState();

              return ListView.separated(
                itemCount: convos.length,
                separatorBuilder: (_, __) =>
                    const Divider(indent: 82, endIndent: 20, height: 1),
                itemBuilder: (context, i) {
                  final conv = convos[i];
                  final convId = conv['id'] as String;
                  final participants =
                      List<String>.from(conv['participants'] ?? []);
                  final otherUid = participants
                      .firstWhere((p) => p != currentUid, orElse: () => '');
                  final lastMsg = conv['lastMessage'] as String? ?? '';
                  final lastMsgAt = conv['lastMessageAt'] as Timestamp?;

                  return _ConvoTile(
                    convId: convId,
                    otherUid: otherUid,
                    lastMessage: lastMsg,
                    timeStr: _formatTime(lastMsgAt),
                    onTap: () => context.push('/chats/$convId'),
                  );
                },
              );
            },
          ),
        ),
      ]),
    );
  }
}

// Loads other user's profile for each conversation tile
class _ConvoTile extends ConsumerWidget {
  final String convId, otherUid, lastMessage, timeStr;
  final VoidCallback onTap;
  const _ConvoTile({
    required this.convId, required this.otherUid,
    required this.lastMessage, required this.timeStr,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(_userTileProvider(otherUid));

    return userAsync.when(
      loading: () => const ListTile(
        leading: CircleAvatar(child: CircularProgressIndicator(strokeWidth: 2)),
        title: Text('Loading...'),
      ),
      error: (_, __) => const SizedBox(),
      data: (user) {
        if (user == null) return const SizedBox();
        final photoUrl =
            user.photoUrls.isNotEmpty ? user.photoUrls.first : null;

        return InkWell(
          onTap: onTap,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(children: [
              Stack(children: [
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.divider, width: 1.5),
                  ),
                  child: ClipOval(
                    child: photoUrl != null
                        ? Image.network(photoUrl, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                                Icons.person_rounded,
                                color: AppColors.textHint))
                        : Container(color: AppColors.surfaceWarm,
                            child: const Icon(Icons.person_rounded,
                                color: AppColors.textHint)),
                  ),
                ),
                if (user.isOnline)
                  Positioned(right: 1, bottom: 1,
                    child: Container(
                      width: 11, height: 11,
                      decoration: BoxDecoration(
                        color: AppColors.online, shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.background, width: 2),
                      ),
                    ),
                  ),
              ]),
              const SizedBox(width: 14),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: Text(user.displayName,
                        style: GoogleFonts.dmSans(
                            fontSize: 15, fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary))),
                    Text(timeStr, style: GoogleFonts.dmSans(
                        fontSize: 12, color: AppColors.textHint)),
                  ]),
                  const SizedBox(height: 3),
                  Text(lastMessage,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(
                        fontSize: 13, color: AppColors.textSecond)),
                ],
              )),
            ]),
          ),
        );
      },
    );
  }
}

final _userTileProvider =
    FutureProvider.family<UserModel?, String>((ref, uid) {
  return ref.watch(userServiceProvider).getUserById(uid);
});

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.chat_bubble_outline_rounded,
          size: 56, color: AppColors.textHint),
      const SizedBox(height: 16),
      Text('No conversations yet',
          style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 6),
      Text('Like someone to start chatting',
          style: Theme.of(context).textTheme.bodyMedium),
    ]),
  );
}
