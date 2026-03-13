import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class MessageInput extends StatefulWidget {
  final Function(String) onSend;
  final VoidCallback? onImageTap;
  final VoidCallback? onFileTap;

  const MessageInput({
    Key? key,
    required this.onSend,
    this.onImageTap,
    this.onFileTap,
  }) : super(key: key);

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final TextEditingController _controller = TextEditingController();
  bool _hasText = false;
  bool _showAttachMenu = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _controller.clear();
    setState(() => _hasText = false);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_showAttachMenu)
          Container(
            color: AppColors.white,
            padding: EdgeInsets.symmetric(
              horizontal: size.width * 0.06,
              vertical: 10,
            ),
            child: Row(
              children: [
                _AttachChip(
                  icon: Icons.image_outlined,
                  label: 'Image',
                  onTap: () {
                    setState(() => _showAttachMenu = false);
                    widget.onImageTap?.call();
                  },
                ),
                const SizedBox(width: 12),
                _AttachChip(
                  icon: Icons.attach_file_outlined,
                  label: 'File',
                  onTap: () {
                    setState(() => _showAttachMenu = false);
                    widget.onFileTap?.call();
                  },
                ),
              ],
            ),
          ),
        Container(
          color: AppColors.white,
          padding: EdgeInsets.only(
            left: size.width * 0.03,
            right: size.width * 0.03,
            top: 10,
            bottom: bottomPad > 0 ? bottomPad : 12,
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                _iconBtn(Icons.sentiment_satisfied_alt_outlined, () {}),
                const SizedBox(width: 4),
                _iconBtn(
                  Icons.attach_file_outlined,
                  () => setState(() => _showAttachMenu = !_showAttachMenu),
                  active: _showAttachMenu,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: 44,
                      maxHeight: 120,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.inputBg,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: TextField(
                      controller: _controller,
                      maxLines: null,
                      textInputAction: TextInputAction.newline,
                      onChanged: (v) =>
                          setState(() => _hasText = v.trim().isNotEmpty),
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: TextStyle(
                          color: AppColors.textLight,
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _iconBtn(Icons.mood_outlined, () {}),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: _send,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _hasText
                          ? AppColors.primary
                          : AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.send_rounded,
                      color: _hasText ? AppColors.white : AppColors.primary,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap, {bool active = false}) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Icon(
          icon,
          color: active ? AppColors.primary : AppColors.textGrey,
          size: 22,
        ),
      ),
    );
  }
}

class _AttachChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _AttachChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
