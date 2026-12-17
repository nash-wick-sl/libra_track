
import 'package:flutter/material.dart';
import '../library_data.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {

  String searchText = '';

  // Format date
  String formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {

    // Get all borrowing records
    final filteredRecords = borrowingRecords.where((record) {
      final book = libraryBooks.firstWhere(
            (b) => b['id'] == record['bookId'],
      );

      final member = libraryMembers.firstWhere(
            (m) => m['id'] == record['memberId'],
      );

      return book['title']
          .toString()
          .toLowerCase()
          .contains(searchText.toLowerCase()) ||
          member['name']
              .toString()
              .toLowerCase()
              .contains(searchText.toLowerCase());
    }).toList();

    // Show latest borrowing records first
    filteredRecords.sort(
          (a, b) => b['borrowDate'].compareTo(a['borrowDate']),
    );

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
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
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
              child: filteredRecords.isEmpty
                  ? const Center(
                child: Text('No borrowing history found'),
              )
                  : ListView.builder(
                itemCount: filteredRecords.length,
                itemBuilder: (context, index) {
                  final record = filteredRecords[index];

                  final book = libraryBooks.firstWhere(
                        (b) => b['id'] == record['bookId'],
                  );

                  final member = libraryMembers.firstWhere(
                        (m) => m['id'] == record['memberId'],
                  );

                  final returnDate = record['returnDate'];

                  String status;

                  if (returnDate != null) {
                    status = 'Returned';
                  } else if (DateTime.now().isAfter(record['dueDate'])) {
                    status = 'Overdue';
                  } else {
                    status = 'Borrowed';
                  }

                  Color statusColor;

                  if (status == 'Returned') {
                    statusColor = Colors.green;
                  } else if (status == 'Overdue') {
                    statusColor = Colors.red;
                  } else {
                    statusColor = Colors.orange;
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),

                    child: Padding(
                      padding: const EdgeInsets.all(14),

                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          const Icon(
                            Icons.history,
                            color: Colors.blue,
                            size: 35,
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                Text(
                                  book['title'].toString(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  'Member: ${member['name']}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  'Borrowed: ${formatDate(record['borrowDate'])}',
                                ),

                                Text(
                                  'Due: ${formatDate(record['dueDate'])}',
                                ),

                                Text(
                                  'Returned: ${returnDate != null ? formatDate(returnDate) : 'Not returned'}',
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  status,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
