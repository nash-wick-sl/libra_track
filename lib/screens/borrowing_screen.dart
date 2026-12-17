
import 'package:flutter/material.dart';
import '../library_data.dart';

class BorrowingScreen extends StatefulWidget {
  const BorrowingScreen({super.key});

  @override
  State<BorrowingScreen> createState() => _BorrowingScreenState();
}

class _BorrowingScreenState extends State<BorrowingScreen> {
  String searchText = '';

  // Format date
  String formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Issue a book
  void issueBook() async {
    final availableBooks =
    libraryBooks.where((b) => b['available'] > 0).toList();

    final activeMembers =
    libraryMembers.where((m) => m['status'] == 'Active').toList();

    if (availableBooks.isEmpty || activeMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No available books or active members found'),
        ),
      );
      return;
    }

    String? selectedBookId = availableBooks.first['id'];
    String? selectedMemberId = activeMembers.first['id'];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              scrollable: true,
              title: const Text('Issue Book'),

              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  DropdownButtonFormField<String>(
                    initialValue: selectedBookId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Book',
                    ),
                    items: availableBooks.map((book) {
                      return DropdownMenuItem<String>(
                        value: book['id'],
                        child: Text(
                          book['title'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedBookId = value;
                      });
                    },
                  ),

                  const SizedBox(height: 15),

                  DropdownButtonFormField<String>(
                    initialValue: selectedMemberId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Member',
                    ),
                    items: activeMembers.map((member) {
                      return DropdownMenuItem<String>(
                        value: member['id'],
                        child: Text(
                          member['name'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedMemberId = value;
                      });
                    },
                  ),

                  const SizedBox(height: 15),

                  const Text('Borrowing period: 7 days'),
                ],
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: selectedBookId == null ||
                      selectedMemberId == null
                      ? null
                      : () => Navigator.pop(context, true),
                  child: const Text('Issue Book'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true && mounted) {
      final book = libraryBooks.firstWhere(
            (b) => b['id'] == selectedBookId,
      );

      final today = DateTime.now();
      final dueDate = today.add(const Duration(days: 7));

      setState(() {
        book['available']--;

        borrowingRecords.add({
          'bookId': selectedBookId,
          'memberId': selectedMemberId,
          'borrowDate': today,
          'dueDate': dueDate,
          'returnDate': null,
        });
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Book issued successfully'),
        ),
      );
    }
  }

  // Return a borrowed book
  void returnBook(Map<String, dynamic> record) {
    final book = libraryBooks.firstWhere(
          (b) => b['id'] == record['bookId'],
    );

    setState(() {
      book['available']++;
      record['returnDate'] = DateTime.now();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Book returned successfully'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    // Get active borrowing records
    final activeRecords = borrowingRecords.where((record) {
      if (record['returnDate'] != null) return false;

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
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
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
              child: activeRecords.isEmpty
                  ? const Center(
                child: Text('No active borrowing records'),
              )
                  : ListView.builder(
                itemCount: activeRecords.length,
                itemBuilder: (context, index) {
                  final record = activeRecords[index];

                  final book = libraryBooks.firstWhere(
                        (b) => b['id'] == record['bookId'],
                  );

                  final member = libraryMembers.firstWhere(
                        (m) => m['id'] == record['memberId'],
                  );

                  final isOverdue =
                  DateTime.now().isAfter(record['dueDate']);

                  return borrowingCard(
                    record,
                    book,
                    member,
                    isOverdue,
                  );
                },
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: issueBook,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Borrowing record card
  Widget borrowingCard(
      Map<String, dynamic> record,
      Map<String, dynamic> book,
      Map<String, dynamic> member,
      bool isOverdue,
      ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),

      child: Padding(
        padding: const EdgeInsets.all(14),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Icon(
              Icons.menu_book,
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

                  const SizedBox(height: 8),

                  Text(
                    isOverdue ? 'Overdue' : 'Borrowed',
                    style: TextStyle(
                      color: isOverdue ? Colors.red : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => returnBook(record),
                      child: const Text('Return Book'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
