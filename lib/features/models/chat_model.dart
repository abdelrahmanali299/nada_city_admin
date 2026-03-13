import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../fire_store_collections.dart';

enum ChatStatus { newChat, pending, resolved, none }

extension ChatStatusX on ChatStatus {
  String get value {
    switch (this) {
      case ChatStatus.newChat:
        return 'new';
      case ChatStatus.pending:
        return 'pending';
      case ChatStatus.resolved:
        return 'resolved';
      case ChatStatus.none:
        return 'none';
    }
  }

  static ChatStatus fromString(String? v) {
    switch (v) {
      case 'new':
        return ChatStatus.newChat;
      case 'pending':
        return ChatStatus.pending;
      case 'resolved':
        return ChatStatus.resolved;
      default:
        return ChatStatus.none;
    }
  }
}

class ChatModel {
  final String id;
  final String userId;
  final String userName;
  final String? userAvatar;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final ChatStatus status;
  final bool isOnline;
  final DateTime createdAt;

  ChatModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
    this.status = ChatStatus.none,
    this.isOnline = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ChatModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ChatModel(
      id: doc.id,
      userId: d[FireStoreCollections.chatUserId] ?? '',
      userName: d[FireStoreCollections.chatUserName] ?? 'Unknown',
      userAvatar: d[FireStoreCollections.chatUserAvatar],
      lastMessage: d[FireStoreCollections.chatLastMessage] ?? '',
      lastMessageTime:
          (d[FireStoreCollections.chatLastMessageTime] as Timestamp?)
              ?.toDate() ??
          DateTime.now(),
      unreadCount: d[FireStoreCollections.chatUnreadCount] ?? 0,
      status: ChatStatusX.fromString(d[FireStoreCollections.chatStatus]),
      isOnline: d[FireStoreCollections.chatIsOnline] ?? false,
      createdAt:
          (d[FireStoreCollections.chatCreatedAt] as Timestamp?)?.toDate() ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    FireStoreCollections.chatUserId: userId,
    FireStoreCollections.chatUserName: userName,
    FireStoreCollections.chatUserAvatar: userAvatar,
    FireStoreCollections.chatLastMessage: lastMessage,
    FireStoreCollections.chatLastMessageTime: Timestamp.fromDate(
      lastMessageTime,
    ),
    FireStoreCollections.chatUnreadCount: unreadCount,
    FireStoreCollections.chatStatus: status.value,
    FireStoreCollections.chatIsOnline: isOnline,
    FireStoreCollections.chatCreatedAt: Timestamp.fromDate(createdAt),
  };

  ChatModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userAvatar,
    String? lastMessage,
    DateTime? lastMessageTime,
    int? unreadCount,
    ChatStatus? status,
    bool? isOnline,
  }) => ChatModel(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    userName: userName ?? this.userName,
    userAvatar: userAvatar ?? this.userAvatar,
    lastMessage: lastMessage ?? this.lastMessage,
    lastMessageTime: lastMessageTime ?? this.lastMessageTime,
    unreadCount: unreadCount ?? this.unreadCount,
    status: status ?? this.status,
    isOnline: isOnline ?? this.isOnline,
    createdAt: createdAt,
  );
}
