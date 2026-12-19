
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';
import '../widgets/book_card.dart';
import 'add_book_screen.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final ApiService apiService = ApiService();
  final DatabaseHelper database = DatabaseHelper();

  List<Map<String, dynamic>> books = [];
  String searchText = '';
  bool isLoading = true;
  bool isOffline = false;

  @override
  void initState() {
    super.initState();
    loadBooks();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> loadBooks() async {
    try {
      // Check for books saved offline and try to upload them when online.
      final pendingBooks = await database.getPendingBooks();

      for (var book in pendingBooks) {
        await apiService.postData('/api/books', book);
        await database.deletePendingBook(book['id']);
      }

      // Get the latest books from the backend and save a local copy.
      final result = await apiService.getData('/api/books');

      await database.saveBooks(
        List<Map<String, dynamic>>.from(result),
      );

      books = List<Map<String, dynamic>>.from(result);
      books.addAll(await database.getPendingBooks());
      isOffline = false;
    } catch (error) {
      // If the API is unavailable, load the saved books from SQLite.
      books = await database.getBooks();
      books.addAll(await database.getPendingBooks());
      isOffline = true;
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (isOffline) {
      showMessage(
        books.isNotEmpty
            ? 'Showing saved books. Some books may be waiting to sync.'
            : 'Showing saved books offline',
      );
    }
  }

  // Open the add or edit screen and receive the book details when it closes.
  Future<void> openBookScreen({Map<String, dynamic>? book}) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => AddBookScreen(
          existingBookIds: books.map((b) => b['id'] as String).toList(),
          book: book,
        ),
      ),
    );

    if (!mounted || result == null) return;

    if (book == null) {
      try {
        await apiService.postData('/api/books', result);
        await loadBooks();

        if (mounted) showMessage('Book added successfully');
      } catch (error) {
        try {
          // If adding fails online, save the new book locally for later syncing.
          await database.savePendingBook(result);
          books = await database.getBooks();
          books.addAll(await database.getPendingBooks());

          if (!mounted) return;

          setState(() {
            isOffline = true;
          });

          showMessage('Book saved offline. It will sync when online.');
        } catch (localError) {
          if (mounted) showMessage('Could not save book: $localError');
        }
      }
      return;
    }

    if (isOffline) {
      showMessage('Editing and deleting require internet access');
      return;
    }

    try {
      // Send the update or delete request to the backend.
      if (result['action'] == 'delete') {
        await apiService.deleteData('/api/books/${result['id']}');
      } else {
        await apiService.putData('/api/books/${book['id']}', {
          'title': result['title'],
          'author': result['author'],
          'category': result['category'],
          'total': result['total'],
          'available': result['available'],
        });
      }

      await loadBooks();

      if (mounted) {
        showMessage(
          result['action'] == 'delete'
              ? 'Book deleted successfully'
              : 'Book updated successfully',
        );
      }
    } catch (error) {
      if (mounted) showMessage('Operation failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter books using their ID, title or author.
    final query = searchText.toLowerCase();

    final filteredBooks = books.where((book) {
      return book['id'].toString().toLowerCase().contains(query) ||
          book['title'].toString().toLowerCase().contains(query) ||
          book['author'].toString().toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Manage Books'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (isOffline)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 12),
                color: Colors.orange[100],
                child: const Text(
                  'Offline mode - Showing saved books',
                  textAlign: TextAlign.center,
                ),
              ),
            TextField(
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search books...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredBooks.isEmpty
                  ? const Center(child: Text('No books found'))
                  : ListView.builder(
                itemCount: filteredBooks.length,
                itemBuilder: (context, index) {
                  final book = filteredBooks[index];

                  return BookCard(
                    book: book,
                    onTap: () => openBookScreen(book: book),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openBookScreen(),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
