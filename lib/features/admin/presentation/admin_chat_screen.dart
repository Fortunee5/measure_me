import 'package:flutter/material.dart';
import 'package:measure_me/core/theme/app_theme.dart';

// 1. Chat List Screen (List of users trying to contact admin)
class AdminChatListScreen extends StatelessWidget {
  const AdminChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock Data for UI demonstration
    final chats = ['John Doe', 'Alice Smith', 'Bob Builder'];

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: chats.length,
      separatorBuilder: (_, __) => const Divider(color: Colors.grey),
      itemBuilder: (context, index) {
        return ListTile(
          leading: CircleAvatar(backgroundColor: AppTheme.secondaryGreen, child: Text(chats[index][0])),
          title: Text(chats[index], style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text('I have an issue with my payment...', maxLines: 1),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => ChatDetailScreen(userName: chats[index]),
            ));
          },
        );
      },
    );
  }
}

// 2. Chat Detail Screen
class ChatDetailScreen extends StatefulWidget {
  final String userName;
  const ChatDetailScreen({super.key, required this.userName});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final List<Map<String, dynamic>> _messages = [
    {'text': 'Hello, how can I help you?', 'isMe': true},
    {'text': 'I have an issue with my payment.', 'isMe': false},
  ];
  final _ctrl = TextEditingController();

  void _sendMessage() {
    if (_ctrl.text.isEmpty) return;
    setState(() {
      _messages.add({'text': _ctrl.text, 'isMe': true});
      _ctrl.clear();
      // Simulate reply
      Future.delayed(const Duration(seconds: 1), () {
        if(mounted) {
          setState(() {
            _messages.add({'text': 'We are checking that for you.', 'isMe': false});
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.userName), backgroundColor: AppTheme.primaryTeal),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg['isMe'] as bool;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isMe ? AppTheme.secondaryGreen : AppTheme.surfaceDark,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(12),
                        topRight: const Radius.circular(12),
                        bottomLeft: isMe ? const Radius.circular(12) : Radius.zero,
                        bottomRight: isMe ? Radius.zero : const Radius.circular(12),
                      ),
                    ),
                    child: Text(
                      msg['text'],
                      style: TextStyle(color: isMe ? Colors.black : Colors.white),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.surfaceDark,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                CircleAvatar(
                  backgroundColor: AppTheme.secondaryGreen,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.black),
                    onPressed: _sendMessage,
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}