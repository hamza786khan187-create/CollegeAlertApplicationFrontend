import 'package:college_alert_application/custom_%20widgets/event_state.dart';
import 'package:flutter/material.dart';
import '../../models/event_model.dart';
import '../../models/category_model.dart';
import '../../services/api_service.dart';


import 'event_detail_screen.dart';
import 'add_edit_event_screen.dart';


import "package:college_alert_application/custom_ widgets/app_theme.dart";
import "package:college_alert_application/custom_ widgets/loading_indicator.dart";
import "package:college_alert_application/custom_ widgets/empty_state.dart";


class EventsListScreen extends StatefulWidget {
  const EventsListScreen({super.key});

  @override
  State<EventsListScreen> createState() => _EventsListScreenState();
}

class _EventsListScreenState extends State<EventsListScreen> {
  late Future<List<EventModel>> _eventsFuture;
  List<CategoryModel> _categories = [];
  int? _selectedCategoryId;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
    _loadCategories();
  }

  void _load() {
    setState(() {
      _eventsFuture = ApiService.getEvents();
    });
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await ApiService.getCategories();
      if (mounted) setState(() => _categories = cats);
    } catch (_) {
      // silently ignore - filter chips just won't show
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Campus Events')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const AddEditEventScreen()),
          );
          if (created == true) _load();
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Search events...',
                prefixIcon: Icon(Icons.search, color: AppColors.red),
              ),
            ),
          ),
          if (_categories.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All'),
                      selected: _selectedCategoryId == null,
                      onSelected: (_) => setState(() => _selectedCategoryId = null),
                    ),
                  ),
                  ..._categories.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c.categoryName),
                        selected: _selectedCategoryId == c.categoryId,
                        onSelected: (_) => setState(() => _selectedCategoryId = c.categoryId),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.red,
              backgroundColor: AppColors.surface,
              onRefresh: () async => _load(),
              child: FutureBuilder<List<EventModel>>(
                future: _eventsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LoadingIndicator();
                  }
                  if (snapshot.hasError) {
                    return EmptyState(
                      icon: Icons.wifi_off,
                      title: 'Could not load events',
                      subtitle: snapshot.error.toString(),
                      onRetry: _load,
                    );
                  }
                  var events = snapshot.data ?? [];
                  if (_selectedCategoryId != null) {
                    events = events.where((e) => e.categoryId == _selectedCategoryId).toList();
                  }
                  if (_search.trim().isNotEmpty) {
                    events = events
                        .where((e) => e.title.toLowerCase().contains(_search.toLowerCase()))
                        .toList();
                  }
                  events.sort((a, b) => a.eventDate.compareTo(b.eventDate));

                  if (events.isEmpty) {
                    return const EmptyState(
                      icon: Icons.event_busy,
                      title: 'No events found',
                      subtitle: 'Try adjusting your search or filter, or add a new event.',
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 90, top: 4),
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final event = events[index];
                      return EventCard(
                        event: event,
                        onTap: () async {
                          final changed = await Navigator.of(context).push<bool>(
                            MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: event.eventId)),
                          );
                          if (changed == true) _load();
                        },
                      );
                    },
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