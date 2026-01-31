import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../models/persona.dart';
import '../services/database_service.dart';
import '../services/gemini_service.dart';
import '../widgets/input_bar.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  final Persona persona;

  const ChatScreen({super.key, required this.persona});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<ChatMessage> messages = [];
  bool isLoading = false;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    DatabaseService.loadHistory(widget.persona.id).then((history) {
      setState(() {
        messages = history;
      });
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> send(String text) async {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessage(
      text: text,
      role: 'user',
      timestamp: DateTime.now(),
    );

    setState(() {
      messages.add(userMsg);
      DatabaseService.saveMessage(widget.persona.id, userMsg);
      isLoading = true;
    });

    _scrollToBottom();

    final reply = await GeminiService.sendMessage(
      messages,
      widget.persona.systemPrompt,
    );

    if (!mounted) return;

    final aiMsg = ChatMessage(
      text: reply,
      role: 'model',
      timestamp: DateTime.now(),
    );

    setState(() {
      messages.add(aiMsg);
      DatabaseService.saveMessage(widget.persona.id, aiMsg);
      isLoading = false;
    });

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _clearChat() async {
    await DatabaseService.clearHistory(widget.persona.id);
    setState(() {
      messages.clear();
      isLoading = false; // 🔥 stop pending AI responses
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.persona.icon} ${widget.persona.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear chat history',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Clear chat?"),
                  content: const Text(
                      "This will permanently delete this conversation."),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text("Cancel"),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text("Clear"),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await _clearChat();
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: messages.length,
              itemBuilder: (_, i) =>
                  MessageBubble(message: messages[i]),
            ),
          ),
          if (isLoading) const LinearProgressIndicator(),
          InputBar(onSendMessage: send),
        ],
      ),
    );
  }
}