import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/reading_session.dart';
import '../services/storage_service.dart';

final sessionsProvider =
    StateNotifierProvider<SessionsNotifier, List<ReadingSession>>(
        (ref) => SessionsNotifier());

class SessionsNotifier extends StateNotifier<List<ReadingSession>> {
  static const _storageFileName = 'sessions.json';
  final _storage = StorageService.instance;

  SessionsNotifier() : super([]) {
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    try {
      final data = await _storage.readData(_storageFileName);
      if (data is List) {
        final loadedSessions =
            data.map((e) => ReadingSession.fromJson(e)).toList();
        state = loadedSessions;
      }
    } catch (_) {
      state = [];
    }
  }

  Future<void> _saveSessions() async {
    try {
      final jsonList = state.map((s) => s.toJson()).toList();
      await _storage.writeData(_storageFileName, jsonList);
    } catch (_) {
      // ignore save error
    }
  }

  Future<void> addSession(ReadingSession session) async {
    state = [...state, session];
    await _saveSessions();
  }

  Future<void> updateSession(ReadingSession updatedSession) async {
    final index = state.indexWhere((s) => s.id == updatedSession.id);
    if (index == -1) return;
    final updatedList = [...state];
    updatedList[index] = updatedSession;
    state = updatedList;
    await _saveSessions();
  }

  Future<void> deleteSession(String sessionId) async {
    state = state.where((s) => s.id != sessionId).toList();
    await _saveSessions();
  }

  ReadingSession createNewSession({
    required String bookId,
    required int durationMinutes,
    required DateTime dateTime,
    String notes = '',
  }) {
    return ReadingSession(
      id: const Uuid().v4(),
      bookId: bookId,
      durationMinutes: durationMinutes,
      dateTime: dateTime,
      notes: notes,
    );
  }
}
