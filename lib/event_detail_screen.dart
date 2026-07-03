import 'package:college_alert_application/add_edit_event_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/event_model.dart';
import '../../services/api_service.dart';
import "package:college_alert_application/auth/auth_provider.dart";
import "package:college_alert_application/custom_ widgets/app_theme.dart";
import "package:college_alert_application/custom_ widgets/loading_indicator.dart";



class EventDetailScreen extends StatefulWidget {
  final int eventId;
  const EventDetailScreen({super.key, required this.eventId});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late Future<EventModel> _eventFuture;
  bool _registering = false;
  bool _settingReminder = false;
  bool _registered = false;

  @override
  void initState() {
    super.initState();
    _eventFuture = ApiService.getEventById(widget.eventId);
  }

  Future<void> _register(EventModel event) async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    setState(() => _registering = true);
    try {
      await ApiService.registerForEvent(event.eventId, user.userId);
      if (!mounted) return;
      setState(() => _registered = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registered successfully! 🎉')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _registering = false);
    }
  }

  Future<void> _setReminder(EventModel event) async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final minutes = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        final options = [15, 30, 60, 120, 1440];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Remind me before',
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ...options.map(
                  (m) => ListTile(
                    leading: const Icon(Icons.alarm, color: AppColors.red),
                    title: Text(_minutesLabel(m), style: const TextStyle(color: AppColors.textPrimary)),
                    onTap: () => Navigator.of(context).pop(m),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (minutes == null) return;
    setState(() => _settingReminder = true);
    try {
      await ApiService.createReminder(eventId: event.eventId, userId: user.userId, remindBeforeMinutes: minutes);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reminder set — ${_minutesLabel(minutes)}')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _settingReminder = false);
    }
  }

  String _minutesLabel(int m) {
    if (m >= 1440) return '1 day before';
    if (m >= 60) return '${m ~/ 60} hour${m >= 120 ? 's' : ''} before';
    return '$m minutes before';
  }

  Future<void> _deleteEvent(EventModel event) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete Event?', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('This action cannot be undone.', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ApiService.deleteEvent(event.eventId);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        actions: [
          FutureBuilder<EventModel>(
            future: _eventFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox.shrink();
              final event = snapshot.data!;
              return PopupMenuButton<String>(
                color: AppColors.surface,
                onSelected: (value) async {
                  if (value == 'edit') {
                    final updated = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(builder: (_) => AddEditEventScreen(existingEvent: event)),
                    );
                    if (updated == true) {
                      setState(() => _eventFuture = ApiService.getEventById(widget.eventId));
                    }
                  } else if (value == 'delete') {
                    _deleteEvent(event);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit', style: TextStyle(color: AppColors.textPrimary))),
                  PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppColors.red))),
                ],
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<EventModel>(
        future: _eventFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator();
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Text('Failed to load event\n${snapshot.error ?? ''}',
                  textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
            );
          }
          final event = snapshot.data!;
          final dateLabel = DateFormat('EEEE, MMMM d, yyyy').format(event.eventDate);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (event.category != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.red.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.red.withValues(alpha: 0.4)),
                    ),
                    child: Text(event.category!.categoryName,
                        style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w600, fontSize: 12)),
                  ),
                const SizedBox(height: 14),
                Text(event.title,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                _infoRow(Icons.calendar_today, dateLabel),
                const SizedBox(height: 12),
                _infoRow(Icons.access_time, event.formattedTime),
                if (event.location != null && event.location!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _infoRow(Icons.location_on, event.location!),
                ],
                if (event.organizer != null && event.organizer!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _infoRow(Icons.groups, event.organizer!),
                ],
                if (event.description != null && event.description!.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text('About this event',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(event.description!,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5)),
                ],
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: (_registering || _registered) ? null : () => _register(event),
                  icon: Icon(_registered ? Icons.check_circle : Icons.how_to_reg),
                  label: Text(_registering
                      ? 'Registering...'
                      : _registered
                          ? 'Registered'
                          : 'Register for Event'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _settingReminder ? null : () => _setReminder(event),
                  icon: const Icon(Icons.alarm_add),
                  label: Text(_settingReminder ? 'Setting reminder...' : 'Set a Reminder'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.red, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14))),
      ],
    );
  }
}