
import 'package:flutter/material.dart';
import 'add_book_screen.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {

  List<Map<String, dynamic>> books = [
    {'id': 'BK001', 'title': 'The Alchemist', 'author': 'Paulo Coelho', 'category': 'Fiction', 'total': 5, 'available': 5},
    {'id': 'BK002', 'title': 'Atomic Habits', 'author': 'James Clear', 'category': 'Self-help', 'total': 5, 'available': 0},
    {'id': 'BK003', 'title': 'Rich Dad Poor Dad', 'author': 'Robert Kiyosaki', 'category': 'Finance', 'total': 4, 'available': 4},
    {'id': 'BK004', 'title': 'Think and Grow Rich', 'author': 'Napoleon Hill', 'category': 'Self-help', 'total': 3, 'available': 3},
  ];

  String searchText = '';

  // Open Add or Edit Book screen
  void openBookScreen({Map<String, dynamic>? book}) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => AddBookScreen(
          existingBookIds: books.map((b) => b['id'] as String).toList(),
          book: book,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        if (result['action'] == 'delete') {
          books.removeWhere((b) => b['id'] == result['id']);
        } else if (book == null) {
          books.add(result);
        } else {
          int index = books.indexWhere((b) => b['id'] == book['id']);
          books[index] = result;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    // Filter books based on search
    final filteredBooks = books.where((book) {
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
                  return bookItem(book);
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

  // Book item
  Widget bookItem(Map<String, dynamic> book) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),

      child: ListTile(
        onTap: () => openBookScreen(book: book),

        leading: const Icon(
          Icons.menu_book,
          color: Colors.blue,
          size: 35,
        ),

        title: Text(
          book['title'],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          '${book['id']}\n'
              'Author: ${book['author']}\n'
              'Copies: ${book['available']} / ${book['total']}',
        ),

        isThreeLine: true,

        trailing: Text(
          book['available'] > 0 ? 'Available' : 'Borrowed',
          style: TextStyle(
            color: book['available'] > 0
                ? Colors.green
                : Colors.orange,
          ),
        ),
      ),
    );
  }
}
