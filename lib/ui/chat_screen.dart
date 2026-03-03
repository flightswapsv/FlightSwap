import 'package:flutter/material.dart';
import '../widgets/chat_bubble.dart';
import 'user_profile_screen.dart';

class ChatScreen extends StatefulWidget {
  final String userName;
  final VoidCallback onGoFlights;

  const ChatScreen({
    super.key,
    required this.userName,
    required this.onGoFlights,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl = TextEditingController();

  final List<_Msg> _messages = [
    _Msg(text: "test " * 40, isMe: false, time: "9:55 PM"),
    _Msg(text: "Hello", isMe: true, time: "9:55 PM"),
  ];

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  void _send() {
    final t = _msgCtrl.text.trim();
    if (t.isEmpty) return;
    setState(() {
      _messages.add(_Msg(text: t, isMe: true, time: "Now"));
      _msgCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF3C5A86);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0.6,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: blue),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            const CircleAvatar(radius: 18, backgroundColor: blue),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.userName,
                style: const TextStyle(
                  color: Color(0xFF1B2A41),
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: blue),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UserProfileScreen(
                    userName: widget.userName,
                    onGoFlights: widget.onGoFlights,
                  ),
                ),
              );
            },
          )
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          _dateChip("Wed, Jul 26"),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: _messages.length,
              itemBuilder: (context, i) {
                final m = _messages[i];
                return ChatBubble(
                  text: m.text,
                  isMe: m.isMe,
                  time: m.time,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6E6E6),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: TextField(
                      controller: _msgCtrl,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: "How are you today?",
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: _send,
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: blue,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(Icons.send, color: Colors.white),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _dateChip(String text) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFE6E6E6),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          text,
          style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _Msg {
  final String text;
  final bool isMe;
  final String time;
  _Msg({required this.text, required this.isMe, required this.time});
}