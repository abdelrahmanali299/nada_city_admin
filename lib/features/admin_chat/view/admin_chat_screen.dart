import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/chat_model.dart';
import '../widgets/chat_window.dart';
import '../widgets/conversations_list.dart';

class AdminChatScreen extends StatefulWidget {
  const AdminChatScreen({Key? key}) : super(key: key);

  @override
  State<AdminChatScreen> createState() => _AdminChatScreenState();
}

class _AdminChatScreenState extends State<AdminChatScreen> {
  ChatModel? _selectedChat;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Seed dummy chats into Firestore ────────────────────────
  Future<void> _seedDummyData() async {
    final chats = [
      {
        'userId': 'user_001',
        'userName': 'Ahmed Hassan',
        'userAvatar': null,
        'lastMessage': 'Hello, I need help please.',
        'lastMessageTime': Timestamp.now(),
        'unreadCount': 1,
        'status': 'new',
        'isOnline': true,
        'createdAt': Timestamp.now(),
      },
      {
        'userId': 'user_002',
        'userName': 'Sara Ali',
        'userAvatar': null,
        'lastMessage': 'Thanks for the update!',
        'lastMessageTime': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(minutes: 2)),
        ),
        'unreadCount': 2,
        'status': 'none',
        'isOnline': false,
        'createdAt': Timestamp.now(),
      },
      {
        'userId': 'user_003',
        'userName': 'Mohamed Adel',
        'userAvatar': null,
        'lastMessage': 'I have an issue with my order.',
        'lastMessageTime': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(hours: 1)),
        ),
        'unreadCount': 5,
        'status': 'pending',
        'isOnline': false,
        'createdAt': Timestamp.now(),
      },
      {
        'userId': 'user_004',
        'userName': 'Hassan Kamal',
        'userAvatar': null,
        'lastMessage': 'Can I get more details?',
        'lastMessageTime': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(hours: 1)),
        ),
        'unreadCount': 2,
        'status': 'none',
        'isOnline': false,
        'createdAt': Timestamp.now(),
      },
      {
        'userId': 'user_005',
        'userName': 'Amina Youssef',
        'userAvatar': null,
        'lastMessage': 'Thank you so much!',
        'lastMessageTime': Timestamp.fromDate(
          DateTime.now().subtract(const Duration(hours: 2)),
        ),
        'unreadCount': 0,
        'status': 'resolved',
        'isOnline': false,
        'createdAt': Timestamp.now(),
      },
    ];

    // الرسائل لكل شات
    final messages = {
      'user_001': [
        {
          'senderId': 'user_001',
          'content': 'Hello, I need help please.',
          'timestamp': Timestamp.fromDate(
            DateTime.now().subtract(const Duration(minutes: 2)),
          ),
          'isAdmin': false,
          'type': 'text',
          'status': 'read',
          'fileName': null,
          'fileSize': null,
          'fileUrl': null,
        },
        {
          'senderId': 'admin',
          'content': 'Sure, how can I assist you?',
          'timestamp': Timestamp.now(),
          'isAdmin': true,
          'type': 'text',
          'status': 'delivered',
          'fileName': null,
          'fileSize': null,
          'fileUrl': null,
        },
        {
          'senderId': 'user_001',
          'content': 'I have a problem with my account.',
          'timestamp': Timestamp.fromDate(
            DateTime.now().subtract(const Duration(minutes: 30)),
          ),
          'isAdmin': false,
          'type': 'text',
          'status': 'read',
          'fileName': null,
          'fileSize': null,
          'fileUrl': null,
        },
      ],
      'user_002': [
        {
          'senderId': 'admin',
          'content': 'We have updated your order status.',
          'timestamp': Timestamp.fromDate(
            DateTime.now().subtract(const Duration(minutes: 5)),
          ),
          'isAdmin': true,
          'type': 'text',
          'status': 'read',
          'fileName': null,
          'fileSize': null,
          'fileUrl': null,
        },
        {
          'senderId': 'user_002',
          'content': 'Thanks for the update!',
          'timestamp': Timestamp.fromDate(
            DateTime.now().subtract(const Duration(minutes: 2)),
          ),
          'isAdmin': false,
          'type': 'text',
          'status': 'read',
          'fileName': null,
          'fileSize': null,
          'fileUrl': null,
        },
      ],
      'user_003': [
        {
          'senderId': 'user_003',
          'content': 'I have an issue with my order.',
          'timestamp': Timestamp.fromDate(
            DateTime.now().subtract(const Duration(hours: 1)),
          ),
          'isAdmin': false,
          'type': 'text',
          'status': 'sent',
          'fileName': null,
          'fileSize': null,
          'fileUrl': null,
        },
      ],
      'user_004': [
        {
          'senderId': 'user_004',
          'content': 'Can I get more details?',
          'timestamp': Timestamp.fromDate(
            DateTime.now().subtract(const Duration(hours: 1)),
          ),
          'isAdmin': false,
          'type': 'text',
          'status': 'sent',
          'fileName': null,
          'fileSize': null,
          'fileUrl': null,
        },
      ],
      'user_005': [
        {
          'senderId': 'admin',
          'content': 'Your issue has been resolved.',
          'timestamp': Timestamp.fromDate(
            DateTime.now().subtract(const Duration(hours: 2)),
          ),
          'isAdmin': true,
          'type': 'text',
          'status': 'read',
          'fileName': null,
          'fileSize': null,
          'fileUrl': null,
        },
        {
          'senderId': 'user_005',
          'content': 'Thank you so much!',
          'timestamp': Timestamp.fromDate(
            DateTime.now().subtract(const Duration(hours: 2)),
          ),
          'isAdmin': false,
          'type': 'text',
          'status': 'read',
          'fileName': null,
          'fileSize': null,
          'fileUrl': null,
        },
      ],
    };

    try {
      final batch = _firestore.batch();

      for (final chat in chats) {
        final chatRef = _firestore.collection('chats').doc();
        batch.set(chatRef, chat);

        // ضيف الرسائل لكل شات
        final userId = chat['userId'] as String;
        final chatMessages = messages[userId] ?? [];
        for (final msg in chatMessages) {
          final msgRef = chatRef.collection('messages').doc();
          batch.set(msgRef, msg);
        }
      }

      await batch.commit();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم إضافة البيانات التجريبية بنجاح!'),
            backgroundColor: Color(0xFF2ED47A),
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ خطأ: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width >= 600;

    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: 340,
              child: ConversationsList(
                selectedChatId: _selectedChat?.id,
                onChatSelected: (chat) => setState(() => _selectedChat = chat),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: _selectedChat != null
                  ? ChatWindow(chat: _selectedChat!)
                  : _EmptyState(onSeed: _seedDummyData),
            ),
          ],
        ),
      );
    }

    // Phone
    return ConversationsList(
      selectedChatId: _selectedChat?.id,
      onChatSelected: (chat) {
        setState(() => _selectedChat = chat);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ChatWindow(chat: chat, onBack: () => Navigator.pop(context)),
          ),
        );
      },
      onSeed: _seedDummyData,
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onSeed;
  const _EmptyState({required this.onSeed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.chat_bubble_outline,
            size: 64,
            color: Color(0xFFB0BAD0),
          ),
          const SizedBox(height: 16),
          const Text(
            'Select a conversation to start',
            style: TextStyle(color: Color(0xFF8E9BB5), fontSize: 16),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onSeed,
            icon: const Icon(Icons.add),
            label: const Text('إضافة بيانات تجريبية'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2C6BE0),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
