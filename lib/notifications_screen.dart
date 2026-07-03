import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/notification_model.dart';
import '../../services/api_service.dart';
import "package:college_alert_application/auth/auth_provider.dart";
import "package:college_alert_application/custom_ widgets/app_theme.dart";

import "package:college_alert_application/login_screen.dart";

import "package:college_alert_application/custom_ widgets/loading_indicator.dart";
import "package:college_alert_application/custom_ widgets/empty_state.dart";

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  Future<List<NotificationModel>>? _future;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    setState(() => _future = ApiService.getNotificationsForUser(user.userId));
  }

  Future<void> _markRead(NotificationModel n) async {
    if (n.isRead) return;
    try {
      await ApiService.markNotificationAsRead(n.notificationId);
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: _future == null
          ? const LoadingIndicator()
          : RefreshIndicator(
              color: AppColors.red,
              backgroundColor: AppColors.surface,
              onRefresh: () async => _load(),
              child: FutureBuilder<List<NotificationModel>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LoadingIndicator();
                  }
                  if (snapshot.hasError) {
                    return EmptyState(
                      icon: Icons.wifi_off,
                      title: 'Could not load notifications',
                      subtitle: snapshot.error.toString(),
                      onRetry: _load,
                    );
                  }
                  final items = snapshot.data ?? [];
                  if (items.isEmpty) {
                    return const EmptyState(
                      icon: Icons.notifications_off_outlined,
                      title: 'No notifications yet',
                      subtitle: "We'll let you know when there's something new.",
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final n = items[index];
                      return Card(
                        color: n.isRead ? AppColors.surface : AppColors.surfaceLight,
                        child: ListTile(
                          onTap: () => _markRead(n),
                          leading: CircleAvatar(
                            backgroundColor: n.isRead ? AppColors.surfaceLight : AppColors.red,
                            child: Icon(
                              n.isRead ? Icons.notifications_none : Icons.notifications_active,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          title: Text(
                            n.event?.title ?? 'Campus Alert',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(n.message, style: const TextStyle(color: AppColors.textSecondary)),
                              if (n.sentAt != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('MMM d, h:mm a').format(n.sentAt!),
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                                ),
                              ],
                            ],
                          ),
                          trailing: n.isRead
                              ? null
                              : Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(color: AppColors.red, shape: BoxShape.circle),
                                ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
    );
  }
}