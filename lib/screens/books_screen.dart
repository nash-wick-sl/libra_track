
import 'package:flutter/material.dart';
import 'add_book_screen.dart';

class BooksScreen extends StatelessWidget {
  const BooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
              child: ListView(
                children: [

                  bookItem(
                    'The Alchemist',
                    'Paulo Coelho',
                    'Available',
                  ),

                  bookItem(
                    'Atomic Habits',
                    'James Clear',
                    'Borrowed',
                  ),

                  bookItem(
                    'Rich Dad Poor Dad',
                    'Robert Kiyosaki',
                    'Available',
                  ),

                  bookItem(
                    'Think and Grow Rich',
                    'Napoleon Hill',
                    'Available',
                  ),

                ],
              ),
            ),

          ],
        ),
      ),

      // Add book button
      floatingActionButton: FloatingActionButton(
        onPressed: () {

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddBookScreen(),
            ),
          );

        },
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Book item
  Widget bookItem(String title, String author, String status) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),

      child: ListTile(
        leading: const Icon(
          Icons.menu_book,
          color: Colors.blue,
          size: 35,
        ),

        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text('Author: $author'),

        trailing: Text(
          status,
          style: TextStyle(
            color: status == 'Available'
                ? Colors.green
                : Colors.orange,
          ),
        ),
      ),
    );
  }
}
