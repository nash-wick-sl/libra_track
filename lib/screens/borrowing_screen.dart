
import 'package:flutter/material.dart';

class BorrowingScreen extends StatelessWidget {
  const BorrowingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text('Book Borrowing'),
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
                hintText: 'Search books or members...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Borrowing list
            Expanded(
              child: ListView(
                children: [

                  borrowingItem(
                    'The Alchemist',
                    'Nimal Perera',
                    '2026-12-08',
                    '2026-12-15',
                    'Borrowed',
                  ),

                  borrowingItem(
                    'Atomic Habits',
                    'Kasun Silva',
                    '2026-12-05',
                    '2026-12-12',
                    'Overdue',
                  ),

                  borrowingItem(
                    'Rich Dad Poor Dad',
                    'Amal Fernando',
                    '2026-12-09',
                    '2026-12-16',
                    'Borrowed',
                  ),

                ],
              ),
            ),
          ],
        ),
      ),

      // Issue book button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Issue Book button clicked'),
            ),
          );
        },
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Borrowing item
  Widget borrowingItem(
      String book,
      String member,
      String borrowDate,
      String dueDate,
      String status,
      ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),

      child: ListTile(
        leading: const Icon(
          Icons.menu_book,
          color: Colors.blue,
          size: 35,
        ),

        title: Text(
          book,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          'Member: $member\n'
              'Borrowed: $borrowDate\n'
              'Due: $dueDate',
        ),

        isThreeLine: true,

        trailing: Text(
          status,
          style: TextStyle(
            color: status == 'Overdue'
                ? Colors.red
                : Colors.green,
          ),
        ),
      ),
    );
  }
}
