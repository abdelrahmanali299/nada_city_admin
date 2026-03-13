import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../fire_store_collections.dart';

enum MessageType { text, image, file }

enum MessageStatus { sending, sent, delivered, read }

extension MessageTypeX on MessageType {
  String get value {
    switch (this) {
      case MessageType.text:
        return 'text';
      case MessageType.image:
        return 'image';
      case MessageType.file:
        return 'file';
    }
  }

  static MessageType fromString(String? v) {
    switch (v) {
      case 'image':
        return MessageType.image;
      case 'file':
        return MessageType.file;
      default:
        return MessageType.text;
    }
  }
}

extension MessageStatusX on MessageStatus {
  String get value {
    switch (this) {
      case MessageStatus.sending:
        return 'sending';
      case MessageStatus.sent:
        return 'sent';
      case MessageStatus.delivered:
        return 'delivered';
      case MessageStatus.read:
        return 'read';
    }
  }

  static MessageStatus fromString(String? v) {
    switch (v) {
      case 'sending':
        return MessageStatus.sending;
      case 'sent':
        return MessageStatus.sent;
      case 'delivered':
        return MessageStatus.delivered;
      default:
        return MessageStatus.read;
    }
  }
}

class MessageModel {
  final String id;
  final String senderId;
  final String content;
  final DateTime timestamp;
  final bool isAdmin;
  final MessageType type;
  final MessageStatus status;
  final String? fileName;
  final String? fileSize;
  final String? fileUrl;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.content,
    required this.timestamp,
    required this.isAdmin,
    this.type = MessageType.text,
    this.status = MessageStatus.read,
    this.fileName,
    this.fileSize,
    this.fileUrl,
  });

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return MessageModel(
      id: doc.id,
      senderId: d[FireStoreCollections.messageSenderId] ?? '',
      content: d[FireStoreCollections.messageContent] ?? '',
      timestamp:
          (d[FireStoreCollections.messageTimestamp] as Timestamp?)?.toDate() ??
          DateTime.now(),
      isAdmin: d[FireStoreCollections.messageIsAdmin] ?? false,
      type: MessageTypeX.fromString(d[FireStoreCollections.messageType]),
      status: MessageStatusX.fromString(d[FireStoreCollections.messageStatus]),
      fileName: d[FireStoreCollections.messageFileName],
      fileSize: d[FireStoreCollections.messageFileSize],
      fileUrl: d[FireStoreCollections.messageFileUrl],
    );
  }

  Map<String, dynamic> toFirestore() => {
    FireStoreCollections.messageSenderId: senderId,
    FireStoreCollections.messageContent: content,
    FireStoreCollections.messageTimestamp: Timestamp.fromDate(timestamp),
    FireStoreCollections.messageIsAdmin: isAdmin,
    FireStoreCollections.messageType: type.value,
    FireStoreCollections.messageStatus: status.value,
    FireStoreCollections.messageFileName: fileName,
    FireStoreCollections.messageFileSize: fileSize,
    FireStoreCollections.messageFileUrl: fileUrl,
  };

  MessageModel copyWith({MessageStatus? status}) => MessageModel(
    id: id,
    senderId: senderId,
    content: content,
    timestamp: timestamp,
    isAdmin: isAdmin,
    type: type,
    status: status ?? this.status,
    fileName: fileName,
    fileSize: fileSize,
    fileUrl: fileUrl,
  );
}
