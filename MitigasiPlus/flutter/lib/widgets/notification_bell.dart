import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../screens/features/notifications_page.dart';

/// Badge notifikasi aktif ketika pengguna membuka aplikasi.
/// Pembaruan berlangsung selama widget ini terpasang, bukan push background.
class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  int _unread = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 45), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final response = await ApiService.get('/notifications');
      if (!mounted) return;
      final value = response['unread'];
      setState(() => _unread = value is num ? value.toInt() : int.tryParse('$value') ?? 0);
    } catch (_) {
      // Jangan memblokir daftar berita jika server notifikasi tidak terjangkau.
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: _unread > 0 ? '$_unread notifikasi belum dibaca' : 'Notifikasi',
      onPressed: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const NotificationsPage()),
        );
        if (mounted) _refresh();
      },
      icon: Badge(
        isLabelVisible: _unread > 0,
        label: Text(_unread > 99 ? '99+' : '$_unread'),
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}
