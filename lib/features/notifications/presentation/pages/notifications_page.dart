import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../app/theme.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/widgets/login_gate_card.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../data/notifications_repository.dart';
import '../../domain/notification_entity.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<NotificationEntity> _items = const [];
  bool _loading = true;
  bool _unreadOnly = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    if (!context.read<AuthBloc>().state.isAuthenticated) {
      setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await sl<NotificationsRepository>().fetchNotifications(unreadOnly: _unreadOnly);
      if (mounted) setState(() => _items = list);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markAllRead() async {
    await sl<NotificationsRepository>().markAllRead();
    await _load();
  }

  Future<void> _markOneRead(NotificationEntity item) async {
    if (!item.isRead) {
      await sl<NotificationsRepository>().markRead(item.id);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppSettingsCubit>().state.locale.languageCode;
    final isBn = lang == 'bn';
    final s = AppStrings(lang);
    final isAuth = context.watch<AuthBloc>().state.isAuthenticated;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!isAuth) {
      return Scaffold(
        appBar: AppBar(title: Text(isBn ? 'নোটিফিকেশন' : 'Notifications')),
        body: LoginGateCard(
          title: isBn ? 'নোটিফিকেশন' : 'Notifications',
          subtitle: s.loginRequired,
          icon: Icons.notifications_outlined,
          badgeIcon: Icons.bolt_rounded,
          loginLabel: s.login,
          registerLabel: s.register,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isBn ? 'নোটিফিকেশন' : 'Notifications'),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: Text(isBn ? 'সব পড়া' : 'Read all'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(isBn ? 'সব' : 'All'),
                  selected: !_unreadOnly,
                  onSelected: (_) {
                    setState(() => _unreadOnly = false);
                    _load();
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(isBn ? 'অপঠিত' : 'Unread'),
                  selected: _unreadOnly,
                  onSelected: (_) {
                    setState(() => _unreadOnly = true);
                    _load();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppTheme.emerald,
              onRefresh: _load,
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppTheme.emerald))
                  : _error != null
                      ? ListView(
                          padding: const EdgeInsets.all(24),
                          children: [
                            Text(_error!, textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            FilledButton(onPressed: _load, child: Text(s.retry)),
                          ],
                        )
                      : _items.isEmpty
                          ? ListView(
                              padding: const EdgeInsets.all(32),
                              children: [
                                Center(
                                  child: Text(
                                    isBn ? 'কোনো নোটিফিকেশন নেই।' : 'No notifications yet.',
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: _items.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (_, idx) {
                                final n = _items[idx];
                                return Card(
                                  color: n.isRead
                                      ? null
                                      : (isDark
                                          ? AppTheme.emerald.withValues(alpha: 0.14)
                                          : AppTheme.emeraldSoft),
                                  child: ListTile(
                                    onTap: () => _markOneRead(n),
                                    leading: CircleAvatar(
                                      backgroundColor: n.isRead
                                          ? const Color(0xFFE2E8F0)
                                          : AppTheme.emerald,
                                      child: Icon(
                                        Icons.notifications_rounded,
                                        color: n.isRead ? const Color(0xFF64748B) : Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                    title: Text(
                                      n.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    subtitle: Text(
                                      n.body,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12.5),
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete_outline, size: 18),
                                      onPressed: () async {
                                        await sl<NotificationsRepository>()
                                            .deleteNotification(n.id);
                                        await _load();
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ),
        ],
      ),
    );
  }
}
