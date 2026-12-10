
import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text('Borrowing History'),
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
                hintText: 'Search borrowing history...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // History list
            Expanded(
              child: ListView(
                children: [

                  historyItem(
                    'The Alchemist',
                    'Nimal Perera',
                    '2026-11-20',
                    '2026-11-27',
                    'Returned',
                  ),

                  historyItem(
                    'Atomic Habits',
                    'Kasun Silva',
                    '2026-11-25',
                    '2026-12-02',
                    'Returned',
                  ),

                  historyItem(
                    'Rich Dad Poor Dad',
                    'Amal Fernando',
                    '2026-12-01',
                    '2026-12-08',
                    'Borrowed',
                  ),

                  historyItem(
                    'Think and Grow Rich',
                    'Saman Kumara',
                    '2026-12-03',
                    '2026-12-10',
                    'Overdue',
                  ),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // History item
  Widget historyItem(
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
          Icons.history,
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
            color: status == 'Returned'
                ? Colors.green
                : status == 'Overdue'
                ? Colors.red
                : Colors.orange,
          ),
        ),
      ),
    );
  }
}
