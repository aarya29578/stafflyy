import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/messaging_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatScreen extends StatefulWidget {
  final Function(String, {Map<String, dynamic>? data}) onNavigate;
  final Function? goBack;
  final String workerName;
  final String workerAvatar;
  final String? conversationId;

  const ChatScreen({
    Key? key,
    required this.onNavigate,
    this.goBack,
    this.workerName = 'Worker',
    this.workerAvatar = 'W',
    this.conversationId,
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late TextEditingController _messageController;
  final MessagingService _messagingService = MessagingService();
  late String _restaurantName;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _loadRestaurantName();
  }

  Future<void> _loadRestaurantName() async {
    final restaurantId = FirebaseAuth.instance.currentUser?.uid;
    if (restaurantId != null) {
      final doc = await FirebaseFirestore.instance
          .collection('restaurants')
          .doc(restaurantId)
          .get();
      setState(() {
        _restaurantName = doc.data()?['name'] ?? 'Restaurant';
      });
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    if (_messageController.text.isEmpty || widget.conversationId == null)
      return;

    final text = _messageController.text.trim();
    _messageController.clear();

    try {
      await _messagingService.sendMessage(
        widget.conversationId!,
        text,
        recipientId: '',
        recipientName: widget.workerName,
        senderName: _restaurantName,
      );
      print('✅ Message sent');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sending message: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.conversationId == null) {
      return Scaffold(
        backgroundColor: AppTheme.gray50,
        body: Center(
          child: Text('Error: No conversation selected'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.gray50,
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacing_xl,
              vertical: AppTheme.spacing_2xl,
            ).copyWith(bottom: AppTheme.spacing_md),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: AppTheme.gray200),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    if (widget.goBack != null) {
                      widget.goBack!();
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                    ),
                    child: Icon(Icons.arrow_back,
                        size: 24, color: AppTheme.darkText),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing_md),
                // Avatar
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.primary,
                        const Color(0xFFD67635),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      widget.workerAvatar,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing_md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.workerName,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme.darkText,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        'Online',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Messages
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream:
                  _messagingService.getMessagesStream(widget.conversationId!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: AppTheme.primary),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                final messages = snapshot.data ?? [];

                // Mark messages as read when screen loads
                _messagingService.markMessagesAsRead(widget.conversationId!);

                if (messages.isEmpty) {
                  return Center(
                    child: Text(
                      'No messages yet. Start the conversation!',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppTheme.gray500),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacing_xl,
                    vertical: AppTheme.spacing_md,
                  ),
                  children: List.generate(
                    messages.length,
                    (index) => _buildMessage(messages[index]),
                  ),
                );
              },
            ),
          ),
          // Input area
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacing_xl,
              vertical: AppTheme.spacing_md,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: AppTheme.gray200),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacing_md,
                      vertical: AppTheme.spacing_sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.gray50,
                      border: Border.all(color: AppTheme.gray200),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Type a message...',
                        hintStyle:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.gray600,
                                ),
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing_md),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.send, size: 20, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(Map<String, dynamic> message) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    final isMe = message['senderId'] == userId;
    final timestamp = message['createdAt'] as Timestamp;
    final dateTime = timestamp.toDate();
    final timeStr =
        '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacing_md),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacing_md,
            vertical: AppTheme.spacing_sm,
          ),
          decoration: BoxDecoration(
            color: isMe ? AppTheme.primary : Colors.white,
            borderRadius: isMe
                ? BorderRadius.only(
                    topLeft: Radius.circular(AppTheme.radiusXl),
                    topRight: Radius.circular(AppTheme.radiusXl),
                    bottomLeft: Radius.circular(AppTheme.radiusXl),
                    bottomRight: Radius.zero,
                  )
                : BorderRadius.only(
                    topLeft: Radius.zero,
                    topRight: Radius.circular(AppTheme.radiusXl),
                    bottomLeft: Radius.circular(AppTheme.radiusXl),
                    bottomRight: Radius.circular(AppTheme.radiusXl),
                  ),
            border: isMe ? null : Border.all(color: AppTheme.gray200),
          ),
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                message['text'] as String,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isMe ? Colors.white : AppTheme.darkText,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                timeStr,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: isMe
                          ? Colors.white.withOpacity(0.7)
                          : AppTheme.gray400,
                      fontSize: 11,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
