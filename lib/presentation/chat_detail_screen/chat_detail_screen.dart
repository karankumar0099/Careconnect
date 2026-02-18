import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';

class ChatDetailScreen extends StatefulWidget {
  final Map<String, dynamic> conversation;
  const ChatDetailScreen({super.key, required this.conversation});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Mock chat messages
  final List<Map<String, dynamic>> _messages = [
    {
      "sender": "me",
      "text": "Hi ${"{{userName}}"}, how can I help you today?",
      "timestamp": DateTime.now().subtract(Duration(minutes: 10)),
    },
    {
      "sender": "other",
      "text": "Hello! I need some help with my groceries.",
      "timestamp": DateTime.now().subtract(Duration(minutes: 9)),
    },
    {
      "sender": "me",
      "text": "Sure, I can help you with that!",
      "timestamp": DateTime.now().subtract(Duration(minutes: 8)),
    },
  ];

  @override
  void initState() {
    super.initState();
    // Replace mock name in messages
    for (var msg in _messages) {
      if (msg["text"].contains("{{userName}}")) {
        msg["text"] = msg["text"].replaceAll("{{userName}}", widget.conversation["userName"] ?? "");
      }
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add({
        "sender": "me",
        "text": text,
        "timestamp": DateTime.now(),
      });
    });
    _messageController.clear();
    Future.delayed(Duration(milliseconds: 100), () {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
    // Demo: auto-reply from the other user after a short delay
    Future.delayed(Duration(seconds: 1), () {
      setState(() {
        _messages.add({
          "sender": "other",
          "text": _getDemoReply(text, widget.conversation["userName"] ?? "User"),
          "timestamp": DateTime.now(),
        });
      });
      Future.delayed(Duration(milliseconds: 100), () {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      });
    });
  }

  String _getDemoReply(String userMessage, String userName) {
    // Unique demo replies per user
    final lower = userMessage.toLowerCase();
    if (lower.contains('hello') || lower.contains('hi')) {
      return "$userName: Hi there! How can I assist you today?";
    } else if (lower.contains('thank')) {
      return "$userName: You're welcome! Let me know if you need anything else.";
    } else if (lower.contains('help')) {
      return "$userName: Sure, I'm here to help. What do you need assistance with?";
    } else if (lower.contains('bye')) {
      return "$userName: Goodbye! Have a great day!";
    } else {
      return "$userName: Got it! I'll get back to you soon.";
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.conversation;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.lightTheme.colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(user["userAvatar"] ?? ""),
              radius: 18,
            ),
            SizedBox(width: 2.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user["userName"] ?? "",
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  user["isOnline"] == true ? "Online" : "Offline",
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: user["isOnline"] == true
                        ? AppTheme.successLight
                        : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg["sender"] == "me";
                final senderName = isMe ? "You" : (user["userName"] ?? "User");
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 0.5.h),
                    padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 3.w),
                    decoration: BoxDecoration(
                      color: isMe
                          ? AppTheme.lightTheme.colorScheme.primary.withOpacity(0.15)
                          : AppTheme.lightTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(
                          senderName,
                          style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isMe
                                ? AppTheme.lightTheme.colorScheme.primary
                                : AppTheme.lightTheme.colorScheme.secondary,
                          ),
                        ),
                        SizedBox(height: 0.2.h),
                        Text(
                          msg["text"],
                          style: AppTheme.lightTheme.textTheme.bodyLarge,
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          _formatTimestamp(msg["timestamp"]),
                          style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Divider(height: 1),
          Container(
            color: AppTheme.lightTheme.colorScheme.surface,
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: AppTheme.lightTheme.colorScheme.surface,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    ),
                  ),
                ),
                SizedBox(width: 2.w),
                IconButton(
                  icon: Icon(Icons.send, color: AppTheme.lightTheme.colorScheme.primary),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    if (now.difference(timestamp).inDays == 0) {
      // Today
      return "${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}";
    } else {
      return "${timestamp.day}/${timestamp.month}/${timestamp.year}";
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
