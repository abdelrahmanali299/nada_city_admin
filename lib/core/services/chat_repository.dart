import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../fire_store_collections.dart';
import '../../features/models/chat_model.dart';
import '../../features/models/message_model.dart';

class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  // ─── Chats ───────────────────────────────────────────────

  /// Stream of all chats sorted by last message time
  Stream<List<ChatModel>> chatsStream() {
    return _firestore
        .collection(FireStoreCollections.chats)
        .orderBy(FireStoreCollections.chatLastMessageTime, descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => ChatModel.fromFirestore(doc)).toList(),
        );
  }

  /// Create a new chat document
  Future<ChatModel> createChat({
    required String userId,
    required String userName,
    String? userAvatar,
  }) async {
    final docRef = _firestore.collection(FireStoreCollections.chats).doc();
    final chat = ChatModel(
      id: docRef.id,
      userId: userId,
      userName: userName,
      userAvatar: userAvatar,
      lastMessage: '',
      lastMessageTime: DateTime.now(),
      status: ChatStatus.newChat,
      createdAt: DateTime.now(),
    );
    await docRef.set(chat.toFirestore());
    return chat;
  }

  /// Update chat status (new → pending → resolved)
  Future<void> updateChatStatus(String chatId, ChatStatus status) async {
    await _firestore.collection(FireStoreCollections.chats).doc(chatId).update({
      FireStoreCollections.chatStatus: status.value,
    });
  }

  /// Reset unread count when admin opens chat
  Future<void> resetUnreadCount(String chatId) async {
    await _firestore.collection(FireStoreCollections.chats).doc(chatId).update({
      FireStoreCollections.chatUnreadCount: 0,
    });
  }

  /// Update user online status
  Future<void> updateOnlineStatus(String chatId, bool isOnline) async {
    await _firestore.collection(FireStoreCollections.chats).doc(chatId).update({
      FireStoreCollections.chatIsOnline: isOnline,
    });
  }

  // ─── Messages ────────────────────────────────────────────

  /// Real-time stream of messages for a chat
  Stream<List<MessageModel>> messagesStream(String chatId) {
    return _firestore
        .collection(FireStoreCollections.chats)
        .doc(chatId)
        .collection(FireStoreCollections.messages)
        .orderBy(FireStoreCollections.messageTimestamp)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => MessageModel.fromFirestore(doc)).toList(),
        );
  }

  /// Send a text message
  Future<MessageModel> sendTextMessage({
    required String chatId,
    required String senderId,
    required String content,
    required bool isAdmin,
  }) async {
    final batch = _firestore.batch();

    // Add message
    final msgRef = _firestore
        .collection(FireStoreCollections.chats)
        .doc(chatId)
        .collection(FireStoreCollections.messages)
        .doc();

    final message = MessageModel(
      id: msgRef.id,
      senderId: senderId,
      content: content,
      timestamp: DateTime.now(),
      isAdmin: isAdmin,
      status: MessageStatus.sent,
    );
    batch.set(msgRef, message.toFirestore());

    // Update chat metadata
    final chatRef = _firestore
        .collection(FireStoreCollections.chats)
        .doc(chatId);
    batch.update(chatRef, {
      FireStoreCollections.chatLastMessage: content,
      FireStoreCollections.chatLastMessageTime: Timestamp.fromDate(
        message.timestamp,
      ),
      if (!isAdmin)
        FireStoreCollections.chatUnreadCount: FieldValue.increment(1),
      if (!isAdmin && true) // auto mark as new if user sends
        FireStoreCollections.chatStatus: ChatStatus.newChat.value,
    });

    await batch.commit();
    return message;
  }

  /// Send a file / image message
  Future<MessageModel> sendFileMessage({
    required String chatId,
    required String senderId,
    required bool isAdmin,
    required String fileUrl,
    required String fileName,
    required String fileSize,
    required MessageType type,
  }) async {
    final batch = _firestore.batch();

    final msgRef = _firestore
        .collection(FireStoreCollections.chats)
        .doc(chatId)
        .collection(FireStoreCollections.messages)
        .doc();

    final message = MessageModel(
      id: msgRef.id,
      senderId: senderId,
      content: fileName,
      timestamp: DateTime.now(),
      isAdmin: isAdmin,
      type: type,
      status: MessageStatus.sent,
      fileName: fileName,
      fileSize: fileSize,
      fileUrl: fileUrl,
    );
    batch.set(msgRef, message.toFirestore());

    final chatRef = _firestore
        .collection(FireStoreCollections.chats)
        .doc(chatId);
    batch.update(chatRef, {
      FireStoreCollections.chatLastMessage: type == MessageType.image
          ? '📷 Image'
          : '📎 $fileName',
      FireStoreCollections.chatLastMessageTime: Timestamp.fromDate(
        message.timestamp,
      ),
      if (!isAdmin)
        FireStoreCollections.chatUnreadCount: FieldValue.increment(1),
    });

    await batch.commit();
    return message;
  }

  /// Mark all messages in a chat as read
  Future<void> markMessagesAsRead(String chatId) async {
    final unread = await _firestore
        .collection(FireStoreCollections.chats)
        .doc(chatId)
        .collection(FireStoreCollections.messages)
        .where(FireStoreCollections.messageIsAdmin, isEqualTo: false)
        .where(FireStoreCollections.messageStatus, isNotEqualTo: 'read')
        .get();

    final batch = _firestore.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {
        FireStoreCollections.messageStatus: MessageStatus.read.value,
      });
    }
    await batch.commit();

    // Reset unread badge
    await resetUnreadCount(chatId);
  }

  /// Delete a message (soft delete by updating content)
  Future<void> deleteMessage(String chatId, String messageId) async {
    await _firestore
        .collection(FireStoreCollections.chats)
        .doc(chatId)
        .collection(FireStoreCollections.messages)
        .doc(messageId)
        .update({FireStoreCollections.messageContent: 'Message deleted'});
  }
}
