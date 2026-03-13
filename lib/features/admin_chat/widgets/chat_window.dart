import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../fire_store_collections.dart';
import '../../models/chat_model.dart';
import '../../models/message_model.dart';
import 'message_bubble.dart';
import 'message_input.dart';
import 'user_info_panel.dart';

class ChatWindow extends StatefulWidget {
  final ChatModel chat;
  final VoidCallback? onBack;

  const ChatWindow({Key? key, required this.chat, this.onBack})
    : super(key: key);

  @override
  State<ChatWindow> createState() => _ChatWindowState();
}

class _ChatWindowState extends State<ChatWindow> {
  final ScrollController _scrollController = ScrollController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();
  final _picker = ImagePicker();

  bool _isUploading = false;
  double _uploadProgress = 0;

  // في الـ production استبدل 'admin' بـ FirebaseAuth.instance.currentUser!.uid
  static const String _adminId = 'admin';

  final List<String> _quickReplies = [
    'تواصل معك',
    'إرسال صورة',
    'تم استلام طلبك',
  ];

  @override
  void initState() {
    super.initState();
    _markAsRead();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // ── Mark messages as read ──────────────────────────────────

  Future<void> _markAsRead() async {
    try {
      await _chatRef().update({FireStoreCollections.chatUnreadCount: 0});

      final unread = await _firestore
          .collection(FireStoreCollections.chats)
          .doc(widget.chat.id)
          .collection(FireStoreCollections.messages)
          .where(FireStoreCollections.messageIsAdmin, isEqualTo: false)
          .where(FireStoreCollections.messageStatus, whereNotIn: ['read'])
          .get();

      if (unread.docs.isEmpty) return;
      final batch = _firestore.batch();
      for (final doc in unread.docs) {
        batch.update(doc.reference, {
          FireStoreCollections.messageStatus: 'read',
        });
      }
      await batch.commit();
    } catch (_) {}
  }

  // ── Send text ──────────────────────────────────────────────

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    final now = DateTime.now();
    final msgId = _uuid.v4();

    final msg = MessageModel(
      id: msgId,
      senderId: _adminId,
      content: text.trim(),
      timestamp: now,
      isAdmin: true,
      status: MessageStatus.sent,
    );

    final batch = _firestore.batch();
    batch.set(_msgRef(msgId), msg.toFirestore());
    batch.update(_chatRef(), {
      FireStoreCollections.chatLastMessage: text.trim(),
      FireStoreCollections.chatLastMessageTime: Timestamp.fromDate(now),
    });
    await batch.commit();
    _scrollToBottom();
  }

  // ── Pick image ─────────────────────────────────────────────

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    await _uploadAndSend(File(picked.path), MessageType.image);
  }

  // ── Pick file ──────────────────────────────────────────────

  Future<void> _pickFile() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    await _uploadAndSend(File(picked.path), MessageType.file);
  }

  // ── Upload → Storage → Firestore ──────────────────────────

  Future<void> _uploadAndSend(File file, MessageType type) async {
    setState(() {
      _isUploading = true;
      _uploadProgress = 0;
    });

    try {
      final ext = file.path.split('.').last;
      final fileName = '${_uuid.v4()}.$ext';
      final folder = type == MessageType.image ? 'images' : 'files';
      final ref = _storage.ref('chats/${widget.chat.id}/$folder/$fileName');

      final task = ref.putFile(file);
      task.snapshotEvents.listen((snap) {
        if (!mounted) return;
        setState(
          () => _uploadProgress = snap.bytesTransferred / snap.totalBytes,
        );
      });

      await task;
      final url = await ref.getDownloadURL();
      final bytes = await file.length();
      final sizeStr = _formatSize(bytes);
      final displayName = file.path.split('/').last;
      final now = DateTime.now();
      final msgId = _uuid.v4();

      final msg = MessageModel(
        id: msgId,
        senderId: _adminId,
        content: displayName,
        timestamp: now,
        isAdmin: true,
        type: type,
        status: MessageStatus.sent,
        fileName: displayName,
        fileSize: sizeStr,
        fileUrl: url,
      );

      final batch = _firestore.batch();
      batch.set(_msgRef(msgId), msg.toFirestore());
      batch.update(_chatRef(), {
        FireStoreCollections.chatLastMessage: type == MessageType.image
            ? '📷 Image'
            : '📎 $displayName',
        FireStoreCollections.chatLastMessageTime: Timestamp.fromDate(now),
      });
      await batch.commit();
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل الرفع: $e'),
            backgroundColor: Colors.red.shade400,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  // ── Update chat status ─────────────────────────────────────

  Future<void> _updateStatus(ChatStatus status) async {
    await _chatRef().update({FireStoreCollections.chatStatus: status.value});
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم التحديث إلى ${status.value}'),
          backgroundColor: AppColors.primary,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // ── Helpers ────────────────────────────────────────────────

  DocumentReference _chatRef() =>
      _firestore.collection(FireStoreCollections.chats).doc(widget.chat.id);

  DocumentReference _msgRef(String id) => _firestore
      .collection(FireStoreCollections.chats)
      .doc(widget.chat.id)
      .collection(FireStoreCollections.messages)
      .doc(id);

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1048576).toStringAsFixed(1)} MB';
  }

  // ── Build ──────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 1,
        shadowColor: AppColors.shadow,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textDark,
            size: 20,
          ),
          onPressed: widget.onBack ?? () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: UserInfoPanel(chat: widget.chat),
        toolbarHeight: 70,
        actions: [
          PopupMenuButton<ChatStatus>(
            icon: const Icon(Icons.more_vert, color: AppColors.textDark),
            onSelected: _updateStatus,
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: ChatStatus.pending,
                child: Row(
                  children: [
                    Icon(
                      Icons.hourglass_top_outlined,
                      color: AppColors.pending,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text('Mark as Pending'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: ChatStatus.resolved,
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: AppColors.resolved,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text('Mark as Resolved'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Upload progress
          if (_isUploading)
            LinearProgressIndicator(
              value: _uploadProgress == 0 ? null : _uploadProgress,
              backgroundColor: AppColors.primaryLight,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              minHeight: 3,
            ),

          // ── StreamBuilder للرسائل ────────────────────────
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection(FireStoreCollections.chats)
                  .doc(widget.chat.id)
                  .collection(FireStoreCollections.messages)
                  .orderBy(FireStoreCollections.messageTimestamp)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      '${snapshot.error}',
                      style: const TextStyle(color: AppColors.textGrey),
                    ),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          color: AppColors.textLight,
                          size: 56,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'ابدأ المحادثة!',
                          style: TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final messages = snapshot.data!.docs
                    .map((d) => MessageModel.fromFirestore(d))
                    .toList();

                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _scrollToBottom(),
                );

                return ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.symmetric(vertical: size.height * 0.015),
                  itemCount: messages.length,
                  itemBuilder: (_, i) => MessageBubble(message: messages[i]),
                );
              },
            ),
          ),

          // Typing indicator
          _buildTypingIndicator(size),

          // Quick replies
          _buildQuickReplies(size),

          // Input
          MessageInput(
            onSend: _sendMessage,
            onImageTap: _pickImage,
            onFileTap: _pickFile,
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator(Size size) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size.width * 0.04, vertical: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomRight: Radius.circular(18),
              bottomLeft: Radius.circular(4),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dot(),
              const SizedBox(width: 3),
              _dot(),
              const SizedBox(width: 3),
              _dot(),
              const SizedBox(width: 8),
              const Text(
                '.. يوسف',
                style: TextStyle(color: AppColors.textGrey, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot() => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.3, end: 1.0),
    duration: const Duration(milliseconds: 700),
    curve: Curves.easeInOut,
    builder: (_, v, __) => Opacity(
      opacity: v,
      child: Container(
        width: 7,
        height: 7,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
      ),
    ),
  );

  Widget _buildQuickReplies(Size size) {
    return Container(
      height: 40,
      margin: const EdgeInsets.only(bottom: 6),
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
        scrollDirection: Axis.horizontal,
        itemCount: _quickReplies.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => _sendMessage(_quickReplies[i]),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.divider),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Text(
              _quickReplies[i],
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
