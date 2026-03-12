import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mind_ease_ui/screens/chat_screen.dart';
import 'package:mind_ease_ui/services/curhat_service.dart';
import 'package:mind_ease_ui/theme/me_theme.dart';
import 'package:mind_ease_ui/widgets/glass.dart';
import 'package:mind_ease_ui/widgets/wallpaper.dart';

class ChatHistoryScreen extends StatefulWidget {
  const ChatHistoryScreen({super.key});

  @override
  State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends State<ChatHistoryScreen> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = CurhatService.getSessions();
  }

  void _refresh() => setState(() => _future = CurhatService.getSessions());

  Future<void> _newChat() async {
    final session = await CurhatService.createNewSession(title: null);
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatScreen(sessionId: session['id'].toString())),
    );
    _refresh();
  }

  Future<bool> _confirmDelete() async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Hapus chat?'),
            content: const Text('Session ini akan dihapus beserta semua pesannya.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus'),
              )
            ],
          ),
        ) ??
        false;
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
          child: const Row(
            children: [
              Icon(Icons.history, size: 18, color: Colors.white),
              SizedBox(width: 10),
              Text('Chat History', style: TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Glass(
              radius: 18,
              child: IconButton(
                tooltip: 'New Chat',
                icon: const Icon(Icons.add_rounded),
                onPressed: _newChat,
              ),
            ),
          ),
        ],
      ),
      body: Wallpaper(
        child: SafeArea(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }
              final items = snap.data ?? [];
              if (items.isEmpty) {
                return Center(
                  child: Glass(
                    radius: 20,
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Belum ada history chat.\nTap + untuk buat chat baru.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white.withOpacity(0.9)),
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(14, 68, 14, 14),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final s = items[i];
                  final id = s['id'].toString();
                  final title = (s['title'] ?? 'New chat').toString();
                  final createdAt = DateTime.parse(s['created_at']).toLocal();
                  final date = DateFormat('dd MMM yyyy • HH:mm').format(createdAt);

                  return Dismissible(
                    key: ValueKey(id),
                    direction: DismissDirection.horizontal,
                    confirmDismiss: (_) => _confirmDelete(),
                    onDismissed: (_) async {
                      await CurhatService.deleteSession(id);
                      _refresh();
                    },
                    background: _swipeBg(leftToRight: true),
                    secondaryBackground: _swipeBg(leftToRight: false),
                    child: Glass(
                      radius: 18,
                      child: ListTile(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ChatScreen(sessionId: id)),
                          );
                          _refresh();
                        },
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: i.isEven ? MeTheme.gradPrimary : MeTheme.gradSecondary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.chat_bubble_rounded, color: Colors.white),
                        ),
                        title: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          date,
                          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
                        ),
                        trailing: Icon(Icons.chevron_right_rounded, color: Colors.white.withOpacity(0.7)),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _swipeBg({required bool leftToRight}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: MeTheme.gradDanger,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      alignment: leftToRight ? Alignment.centerLeft : Alignment.centerRight,
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.delete_rounded, color: Colors.white),
          SizedBox(width: 8),
          Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}