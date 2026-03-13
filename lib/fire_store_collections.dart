class FireStoreCollections {
  // Collections
  static const String chats = 'chats';
  static const String messages = 'messages';
  static const String users = 'users';
  static const String admins = 'admins';

  // Chat document fields
  static const String chatId = 'id';
  static const String chatUserName = 'userName';
  static const String chatUserAvatar = 'userAvatar';
  static const String chatUserId = 'userId';
  static const String chatLastMessage = 'lastMessage';
  static const String chatLastMessageTime = 'lastMessageTime';
  static const String chatUnreadCount = 'unreadCount';
  static const String chatStatus = 'status';
  static const String chatIsOnline = 'isOnline';
  static const String chatCreatedAt = 'createdAt';

  // Message document fields
  static const String messageId = 'id';
  static const String messageSenderId = 'senderId';
  static const String messageContent = 'content';
  static const String messageTimestamp = 'timestamp';
  static const String messageIsAdmin = 'isAdmin';
  static const String messageType = 'type';
  static const String messageStatus = 'status';
  static const String messageFileName = 'fileName';
  static const String messageFileSize = 'fileSize';
  static const String messageFileUrl = 'fileUrl';

  // User document fields
  static const String userId = 'id';
  static const String userEmail = 'email';
  static const String userDisplayName = 'displayName';
  static const String userPhotoUrl = 'photoUrl';
  static const String userIsOnline = 'isOnline';
  static const String userLastSeen = 'lastSeen';
  static const String userFcmToken = 'fcmToken';
  static const String userCreatedAt = 'createdAt';
}
