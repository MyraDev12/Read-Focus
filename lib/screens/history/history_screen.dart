import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

// Model for Reading Session
class ReadingSession {
  final String id;
  final String bookTitle;
  final DateTime dateTime;
  final int durationMinutes;
  final String? notes;

  ReadingSession({
    required this.id,
    required this.bookTitle,
    required this.dateTime,
    required this.durationMinutes,
    this.notes,
  });
}

// Provider managing list of reading sessions
class SessionsNotifier extends StateNotifier<List<ReadingSession>> {
  SessionsNotifier() : super([]);

  void addSession(ReadingSession session) {
    state = [...state, session];
  }

  void deleteSession(String id) {
    state = state.where((session) => session.id != id).toList();
  }
}

final sessionsProvider =
    StateNotifierProvider<SessionsNotifier, List<ReadingSession>>((ref) {
  return SessionsNotifier();
});

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  DateTime? _filterDate;

  final _searchController = TextEditingController();

  List<ReadingSession> _applyFilters(List<ReadingSession> sessions) {
    var filtered = sessions;

    if (_filterDate != null) {
      filtered = filtered.where((session) {
        return session.dateTime.year == _filterDate!.year &&
            session.dateTime.month == _filterDate!.month &&
            session.dateTime.day == _filterDate!.day;
      }).toList();
    }

    final searchText = _searchController.text.toLowerCase().trim();
    if (searchText.isNotEmpty) {
      filtered = filtered.where((session) {
        return session.bookTitle.toLowerCase().contains(searchText) ||
            (session.notes?.toLowerCase().contains(searchText) ?? false);
      }).toList();
    }

    // Sort descending by dateTime
    filtered.sort((a, b) => b.dateTime.compareTo(a.dateTime));

    return filtered;
  }

  Future<void> _selectFilterDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _filterDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _filterDate = picked;
      });
    }
  }

  void _clearFilter() {
    setState(() {
      _filterDate = null;
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(sessionsProvider);
    final filteredSessions = _applyFilters(sessions);
    final dateFormat = DateFormat.yMMMd().add_jm();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reading History'),
        actions: [
          if (_filterDate != null || _searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              tooltip: 'Clear Filters',
              onPressed: _clearFilter,
            ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            tooltip: 'Filter by Date',
            onPressed: _selectFilterDate,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by book or notes',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) {
                setState(() {});
              },
            ),
          ),
          Expanded(
            child: filteredSessions.isEmpty
                ? Center(
                    child: Text(
                      'No reading sessions found.',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filteredSessions.length,
                    itemBuilder: (context, index) {
                      final session = filteredSessions[index];
                      return Dismissible(
                        key: ValueKey(session.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) {
                          ref
                              .read(sessionsProvider.notifier)
                              .deleteSession(session.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Deleted session for "${session.bookTitle}"'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        child: Card(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            title: Text(session.bookTitle,
                                style:
                                    const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(dateFormat.format(session.dateTime)),
                                Text('Duration: ${session.durationMinutes} min'),
                                if (session.notes != null &&
                                    session.notes!.isNotEmpty)
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(top: 4.0),
                                    child: Text(
                                      session.notes!,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontStyle: FontStyle.italic,
                                          color: Colors.grey[700]),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}