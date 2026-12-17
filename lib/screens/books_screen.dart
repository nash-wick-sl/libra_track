
import 'package:flutter/material.dart';
import '../library_data.dart';
import '../widgets/book_card.dart';
import 'add_book_screen.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {

  String searchText = '';

  // Open Add or Edit Book screen
  void openBookScreen({Map<String, dynamic>? book}) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => AddBookScreen(
          existingBookIds: libraryBooks.map((b) => b['id'] as String).toList(),
          book: book,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        if (result['action'] == 'delete') {
          libraryBooks.removeWhere((b) => b['id'] == result['id']);
        } else if (book == null) {
          libraryBooks.add(result);
        } else {
          int index = libraryBooks.indexWhere((b) => b['id'] == book['id']);
          libraryBooks[index] = result;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    // Filter books based on search
    final filteredBooks = libraryBooks.where((book) {
      return book['id'].toLowerCase().contains(searchText.toLowerCase()) ||
          book['title'].toLowerCase().contains(searchText.toLowerCase()) ||
          book['author'].toLowerCase().contains(searchText.toLowerCase());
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

            // Search bar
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

            // Book list
            Expanded(
              child: filteredBooks.isEmpty
                  ? const Center(
                child: Text('No books found'),
              )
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
