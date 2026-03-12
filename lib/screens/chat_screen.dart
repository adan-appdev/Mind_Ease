import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:mind_ease_ui/screens/chat_history_screen.dart';
import 'package:mind_ease_ui/services/curhat_service.dart';
import 'package:mind_ease_ui/services/gemini_service.dart';
import 'package:mind_ease_ui/theme/me_theme.dart';
import 'package:mind_ease_ui/widgets/glass.dart';
import 'package:mind_ease_ui/widgets/wallpaper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatScreen extends StatefulWidget {
  final String? sessionId;
  const ChatScreen({super.key, this.sessionId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> _messages = [];
  bool _loading = true;
  bool _aiTyping = false;

  String? _sessionId;
  String _sessionTitle = 'MindEase Companion';

  @override
  void initState() {
    super.initState();
    _initSessionAndLoad();
  }

  Future<void> _initSessionAndLoad() async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      setState(() {
        _messages = [];
        _loading = false;
      });
      return;
    }

    try {
      if (widget.sessionId != null) {
        _sessionId = widget.sessionId;
        final s = await supabase
            .from('chat_sessions')
            .select('title')
            .eq('id', _sessionId!)
            .maybeSingle();
        final t = (s?['title'] ?? '').toString().trim();
        _sessionTitle = t.isNotEmpty ? t : 'MindEase Companion';
      } else {
        final session = await CurhatService.getOrCreateActiveSession();
        _sessionId = session['id'].toString();
        final t = (session['title'] ?? '').toString().trim();
        _sessionTitle = t.isNotEmpty ? t : 'MindEase Companion';
      }

      final data = await CurhatService.getMessages(_sessionId!);

      if (!mounted) return;
      setState(() {
        _messages = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Load chat error: $e')),
      );
    }
  }

  Future<void> _newChat() async {
    try {
      setState(() => _loading = true);
      final session = await CurhatService.createNewSession(title: null);
      _sessionId = session['id'].toString();
      _sessionTitle = 'New chat';
      _messages = [];
      if (!mounted) return;
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal buat chat baru: $e')),
      );
    }
  }

  String _smartTitleFromFirstUserMsg(String msg) {
    final t = msg.trim();
    if (t.isEmpty) return 'New chat';
    return t.length > 26 ? '${t.substring(0, 26)}…' : t;
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final user = supabase.auth.currentUser;
    if (user == null) return;

    if (_sessionId == null) {
      final session = await CurhatService.getOrCreateActiveSession();
      _sessionId = session['id'].toString();
    }

    setState(() {
      _messages.insert(0, {'message': text, 'is_ai': false});
      _aiTyping = true;
      if (_sessionTitle == 'MindEase Companion' || _sessionTitle == 'New chat') {
        _sessionTitle = _smartTitleFromFirstUserMsg(text);
      }
    });
    _controller.clear();

    try {
      await CurhatService.addMessage(_sessionId!, text, isAi: false);

      final aiMessage = await GeminiService.reply(text);

      if (!mounted) return;
      setState(() {
        _messages.insert(0, {'message': aiMessage, 'is_ai': true});
      });

      await CurhatService.addMessage(_sessionId!, aiMessage, isAi: true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('AI error: $e')));
    } finally {
      if (!mounted) return;
      setState(() => _aiTyping = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        titleSpacing: 12,
        title: Glass(
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome, size: 18, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _sessionTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Glass(
              radius: 18,
              child: IconButton(
                tooltip: 'New Chat',
                icon: const Icon(Icons.add_rounded),
                onPressed: _aiTyping ? null : _newChat,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Glass(
              radius: 18,
              child: IconButton(
                tooltip: 'History',
                icon: const Icon(Icons.history),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ChatHistoryScreen()),
                  );
                  if (!mounted) return;
                  setState(() => _loading = true);
                  await _initSessionAndLoad();
                },
              ),
            ),
          ),
        ],
      ),
      body: Wallpaper(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        itemCount: _messages.length + (_aiTyping ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (_aiTyping && index == 0) {
                            return const _TypingBubble();
                          }
                          final msgIndex = _aiTyping ? index - 1 : index;
                          final msg = _messages[msgIndex];
                          final isAI = msg['is_ai'] == true;
                          final text = (msg['message'] ?? '').toString();

                          return _ChatBubble(
                            text: text,
                            isAi: isAI,
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Glass(
                  radius: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Ceritakan perasaanmu...',
                            hintStyle: TextStyle(color: Colors.white.withOpacity(0.60)),
                            border: InputBorder.none,
                          ),
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _aiTyping ? null : _sendMessage,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: _aiTyping ? null : MeTheme.gradPrimary,
                            color: _aiTyping ? Colors.white.withOpacity(0.08) : null,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.send_rounded,
                            color: _aiTyping ? Colors.white.withOpacity(0.45) : Colors.white,
                            size: 20,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final String text;
  final bool isAi;

  const _ChatBubble({required this.text, required this.isAi});

  @override
  Widget build(BuildContext context) {
    final grad = isAi ? MeTheme.gradSecondary : MeTheme.gradPrimary;

    return Align(
      alignment: isAi ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: grad,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isAi ? 6 : 18),
            bottomRight: Radius.circular(isAi ? 18 : 6),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.16),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, height: 1.25, fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.10),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(6),
            bottomRight: Radius.circular(18),
          ),
        ),
        child: Text('Mengetik...', style: TextStyle(color: Colors.white.withOpacity(0.85))),
      ),
    );
  }
}