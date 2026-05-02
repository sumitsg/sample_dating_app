import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_providers.dart';
import '../../../../core/models/user_model.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String conversationId;
  const ChatScreen({super.key, required this.conversationId});
  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _inputCtrl  = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _hasText = false;
  UserModel? _otherUser;

  @override
  void initState() {
    super.initState();
    _loadOtherUser();
  }

  Future<void> _loadOtherUser() async {
    final svc = ref.read(userServiceProvider);
    final currentUid = ref.read(authServiceProvider).currentUser?.uid;
    final conv = await FirebaseFirestore.instance
        .collection('conversations')
        .doc(widget.conversationId)
        .get();
    if (!conv.exists) return;
    final participants = List<String>.from(conv['participants'] ?? []);
    final otherUid = participants.firstWhere(
      (id) => id != currentUid,
      orElse: () => '',
    );
    if (otherUid.isNotEmpty) {
      final user = await svc.getUserById(otherUid);
      if (mounted) setState(() => _otherUser = user);
    }
  }

  @override
  void dispose() {
    _inputCtrl.dispose(); _scrollCtrl.dispose(); super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send() async {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;
    _inputCtrl.clear();
    setState(() => _hasText = false);
    await ref.read(userServiceProvider).sendMessage(
      conversationId: widget.conversationId, text: text,
    );
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final messagesStream = ref.watch(userServiceProvider)
        .messagesStream(widget.conversationId);
    final currentUid = ref.read(authServiceProvider).currentUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: _otherUser == null
            ? const Text('Chat')
            : GestureDetector(
                onTap: () => context.push('/profile/${_otherUser!.uid}'),
                child: Row(children: [
                  CircleAvatar(radius: 18,
                      backgroundImage: _otherUser!.photoUrls.isNotEmpty
                          ? NetworkImage(_otherUser!.photoUrls.first) : null,
                      child: _otherUser!.photoUrls.isEmpty
                          ? const Icon(Icons.person_rounded) : null),
                  const SizedBox(width: 10),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_otherUser!.displayName,
                        style: GoogleFonts.dmSans(
                            fontSize: 15, fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary)),
                    Text(_otherUser!.isOnline ? 'Online' : _otherUser!.jobTitle,
                        style: GoogleFonts.dmSans(fontSize: 12,
                            color: _otherUser!.isOnline
                                ? AppColors.online : AppColors.textHint)),
                  ]),
                ]),
              ),
      ),
      body: Column(children: [
        Expanded(child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: messagesStream,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final msgs = snap.data ?? [];
            if (msgs.isEmpty) {
              return Center(child: Text('Start the conversation!',
                  style: GoogleFonts.dmSans(color: AppColors.textHint)));
            }
            _scrollToBottom();
            return ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: msgs.length,
              itemBuilder: (_, i) {
                final msg = msgs[i];
                final isMe = msg['senderId'] == currentUid;
                return _Bubble(text: msg['text'] ?? '', isMe: isMe,
                    avatarUrl: !isMe && _otherUser?.photoUrls.isNotEmpty == true
                        ? _otherUser!.photoUrls.first : null);
              },
            );
          },
        )),
        Container(
          padding: EdgeInsets.fromLTRB(
              16, 10, 16, MediaQuery.of(context).padding.bottom + 10),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.divider)),
          ),
          child: Row(children: [
            Expanded(child: TextField(
              controller: _inputCtrl,
              onChanged: (v) => setState(() => _hasText = v.trim().isNotEmpty),
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Say something...',
                fillColor: AppColors.surfaceWarm,
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppColors.divider)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(
                        color: AppColors.primary, width: 1.5)),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
              ),
            )),
            const SizedBox(width: 10),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: _hasText ? AppColors.primary : AppColors.divider,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: _hasText ? _send : null,
                icon: const Icon(Icons.send_rounded,
                    color: Colors.white, size: 18),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Bubble extends StatelessWidget {
  final String text; final bool isMe; final String? avatarUrl;
  const _Bubble({required this.text, required this.isMe, this.avatarUrl});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            avatarUrl != null
                ? CircleAvatar(radius: 14,
                    backgroundImage: NetworkImage(avatarUrl!))
                : const CircleAvatar(radius: 14,
                    child: Icon(Icons.person_rounded, size: 14)),
            const SizedBox(width: 8),
          ],
          Flexible(child: Container(
            constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isMe ? AppColors.primary : AppColors.surface,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(isMe ? 18 : 4),
                bottomRight: Radius.circular(isMe ? 4 : 18),
              ),
              border: isMe ? null
                  : Border.all(color: AppColors.divider),
            ),
            child: Text(text, style: GoogleFonts.dmSans(
                fontSize: 14,
                color: isMe ? Colors.white : AppColors.textPrimary,
                height: 1.45)),
          )),
        ],
      ),
    );
  }
}
