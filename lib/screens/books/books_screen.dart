import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

// Book model
class Book {
  final String id;
  final String title;
  final String author;
  final int totalPages;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.totalPages,
  });

  Book copyWith({
    String? id,
    String? title,
    String? author,
    int? totalPages,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      totalPages: totalPages ?? this.totalPages,
    );
  }
}

// Books provider with CRUD
class BooksNotifier extends StateNotifier<List<Book>> {
  BooksNotifier() : super([]);

  void addBook(Book book) {
    state = [...state, book];
  }

  void updateBook(Book updatedBook) {
    state = [
      for (final book in state)
        if (book.id == updatedBook.id) updatedBook else book,
    ];
  }

  void deleteBook(String bookId) {
    state = state.where((book) => book.id != bookId).toList();
  }
}

final booksProvider = StateNotifierProvider<BooksNotifier, List<Book>>((ref) {
  return BooksNotifier();
});

class BooksScreen extends ConsumerWidget {
  const BooksScreen({Key? key}) : super(key: key);

  void _showAddEditDialog(BuildContext context, WidgetRef ref, [Book? book]) {
    final titleController = TextEditingController(text: book?.title ?? '');
    final authorController = TextEditingController(text: book?.author ?? '');
    final pagesController = TextEditingController(
        text: book != null ? book.totalPages.toString() : '');

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(book == null ? 'Add Book' : 'Edit Book'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: authorController,
                  decoration: const InputDecoration(labelText: 'Author'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: pagesController,
                  decoration: const InputDecoration(labelText: 'Total Pages'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Required';
                    }
                    final pages = int.tryParse(value);
                    if (pages == null || pages <= 0) {
                      return 'Enter a valid positive number';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                final id = book?.id ?? const Uuid().v4();
                final newBook = Book(
                  id: id,
                  title: titleController.text.trim(),
                  author: authorController.text.trim(),
                  totalPages: int.parse(pagesController.text.trim()),
                );
                if (book == null) {
                  ref.read(booksProvider.notifier).addBook(newBook);
                } else {
                  ref.read(booksProvider.notifier).updateBook(newBook);
                }
                Navigator.of(context).pop();
              }
            },
            child: Text(book == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(booksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Books'),
      ),
      body: books.isEmpty
          ? const Center(
              child: Text(
                'No books added yet.\nTap + to add your first book.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: books.length,
              itemBuilder: (context, index) {
                final book = books[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                  child: ListTile(
                    title: Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Author: ${book.author}\nPages: ${book.totalPages}'),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _showAddEditDialog(context, ref, book);
                        } else if (value == 'delete') {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Book'),
                              content: Text('Are you sure you want to delete "${book.title}"?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    ref.read(booksProvider.notifier).deleteBook(book.id);
                                    Navigator.of(context).pop();
                                  },
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(context, ref),
        tooltip: 'Add Book',
        child: const Icon(Icons.add),
      ),
    );
  }
}