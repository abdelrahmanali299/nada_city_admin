import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../fire_store_collections.dart';
import '../../models/chat_model.dart';
import 'conversation_tile.dart';

class ConversationsList extends StatefulWidget {
  final Function(ChatModel) onChatSelected;
  final String? selectedChatId;
  final VoidCallback? onSeed;

  const ConversationsList({
    Key? key,
    required this.onChatSelected,
    this.selectedChatId,
    this.onSeed,
  }) : super(key: key);

  @override
  State<ConversationsList> createState() => _ConversationsListState();
}

class _ConversationsListState extends State<ConversationsList> {
  final TextEditingController _searchController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _searchQuery = '';
  bool _showFabMenu = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text('Conversations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.access_time_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Search bar ──────────────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(
              size.width * 0.04,
              size.height * 0.015,
              size.width * 0.04,
              size.height * 0.01,
            ),
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (q) => setState(() => _searchQuery = q),
                decoration: const InputDecoration(
                  hintText: 'Search conversations...',
                  hintStyle: TextStyle(
                    color: AppColors.textLight,
                    fontSize: 14,
                  ),
                  prefixIcon: Icon(Icons.search, color: AppColors.textLight),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
          ),

          // ── Real-time Firestore list ────────────────────────
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection(FireStoreCollections.chats)
                  .orderBy(
                    FireStoreCollections.chatLastMessageTime,
                    descending: true,
                  )
                  .snapshots(),
              builder: (context, snapshot) {
                // Loading
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                // Error
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: AppColors.textGrey),
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                // Empty
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.chat_bubble_outline,
                          color: AppColors.textLight,
                          size: 56,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No conversations yet',
                          style: TextStyle(color: AppColors.textGrey),
                        ),
                        if (widget.onSeed != null) ...[
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: widget.onSeed,
                            icon: const Icon(Icons.add),
                            label: const Text('إضافة بيانات تجريبية'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                // Map docs → ChatModel
                var chats = snapshot.data!.docs
                    .map((doc) => ChatModel.fromFirestore(doc))
                    .toList();

                // Filter
                if (_searchQuery.isNotEmpty) {
                  chats = chats
                      .where(
                        (c) =>
                            c.userName.toLowerCase().contains(
                              _searchQuery.toLowerCase(),
                            ) ||
                            c.lastMessage.toLowerCase().contains(
                              _searchQuery.toLowerCase(),
                            ),
                      )
                      .toList();
                }

                if (chats.isEmpty) {
                  return const Center(
                    child: Text(
                      'No results found',
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.only(bottom: size.height * 0.1),
                  itemCount: chats.length,
                  itemBuilder: (context, index) {
                    final chat = chats[index];
                    return ConversationTile(
                      chat: chat,
                      isSelected: widget.selectedChatId == chat.id,
                      onTap: () => widget.onChatSelected(chat),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFab(),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textLight,
        elevation: 8,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Chats',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              label: const Text('2'),
              child: const Icon(Icons.notifications_outlined),
            ),
            activeIcon: const Icon(Icons.notifications),
            label: 'Requests',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildFab() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_showFabMenu) ...[
          _FabMenuItem(
            icon: Icons.chat_bubble_outline,
            label: 'New Chat',
            onTap: () => setState(() => _showFabMenu = false),
          ),
          const SizedBox(height: 8),
          _FabMenuItem(
            icon: Icons.campaign_outlined,
            label: 'Broadcast',
            onTap: () => setState(() => _showFabMenu = false),
          ),
          const SizedBox(height: 8),
          _FabMenuItem(
            icon: Icons.headset_mic_outlined,
            label: 'Support',
            onTap: () => setState(() => _showFabMenu = false),
          ),
          const SizedBox(height: 12),
        ],
        FloatingActionButton(
          onPressed: () => setState(() => _showFabMenu = !_showFabMenu),
          backgroundColor: AppColors.primary,
          child: AnimatedRotation(
            turns: _showFabMenu ? 0.125 : 0,
            duration: const Duration(milliseconds: 250),
            child: const Icon(Icons.add, color: AppColors.white),
          ),
        ),
      ],
    );
  }
}

class _FabMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _FabMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
