import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/book.dart';
import '../services/storage_service.dart';

final booksProvider =
    StateNotifierProvider<BooksNotifier, List<Book>>((ref) => BooksNotifier());

class BooksNotifier extends StateNotifier<List<Book>> {
  static const _storageFileName = 'books.json';
  final _storage = StorageService.instance;

  BooksNotifier() : super([]) {
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    try {
      final data = await _storage.readData(_storageFileName);
      if (data is List) {
        final loadedBooks = data.map((e) => Book.fromJson(e)).toList();
        state = loadedBooks;
      }
    } catch (_) {
      state = [];
    }
  }

  Future<void> _saveBooks() async {
    try {
      final jsonList = state.map((b) => b.toJson()).toList();
      await _storage.writeData(_storageFileName, jsonList);
    } catch (_) {
      // ignore save error
    }
  }

  Future<void> addBook(Book book) async {
    state = [...state, book];
    await _saveBooks();
  }

  Future<void> updateBook(Book updatedBook) async {
    final index = state.indexWhere((b) => b.id == updatedBook.id);
    if (index == -1) return;
    final updatedList = [...state];
    updatedList[index] = updatedBook;
    state = updatedList;
    await _saveBooks();
  }

  Future<void> deleteBook(String bookId) async {
    state = state.where((b) => b.id != bookId).toList();
    await _saveBooks();
  }

  Book createNewBook({
    required String title,
    required String author,
    required int totalPages,
  }) {
    return Book(
      id: const Uuid().v4(),
      title: title,
      author: author,
      totalPages: totalPages,
      createdAt: DateTime.now(),
    );
  }
}
