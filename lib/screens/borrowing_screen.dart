
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';

class BorrowingScreen extends StatefulWidget {
  const BorrowingScreen({super.key});

  @override
  State<BorrowingScreen> createState() => _BorrowingScreenState();
}

class _BorrowingScreenState extends State<BorrowingScreen> {
  final ApiService api = ApiService();
  final DatabaseHelper database = DatabaseHelper();

  List books = [];
  List members = [];
  List borrowingRecords = [];

  String searchText = '';
  bool isLoading = true;
  bool isOffline = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Show a message
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Load data from the API or SQLite
  Future<void> loadData() async {
    try {
      final bookData = await api.getData('/api/books');
      final memberData = await api.getData('/api/members');
      final borrowingData = await api.getData('/api/borrowings');

      // Save the latest data locally so it can be viewed offline.
      await database.saveBooks(List.from(bookData));
      await database.saveMembers(List.from(memberData));
      await database.saveBorrowings(List.from(borrowingData));

      if (!mounted) return;

      setState(() {
        books = bookData;
        members = memberData;
        borrowingRecords = borrowingData;
        isLoading = false;
        isOffline = false;
      });
    } catch (e) {
      // If the API is unavailable, load the previously saved data.
      final savedBooks = await database.getBooks();
      final savedMembers = await database.getMembers();
      final savedBorrowings = await database.getBorrowings();

      if (!mounted) return;

      setState(() {
        books = savedBooks;
        members = savedMembers;
        borrowingRecords = savedBorrowings;
        isLoading = false;
        isOffline = true;
      });

      if (savedBorrowings.isEmpty) {
        showMessage('No saved borrowing records available offline');
      } else {
        showMessage('Showing saved borrowing records offline');
      }
    }
  }

  // Convert API or SQLite date into DateTime
  DateTime convertDate(dynamic date) {
    if (date is Map) {
      return DateTime.fromMillisecondsSinceEpoch(
        (date['_seconds'] as num).toInt() * 1000,
      );
    }

    return DateTime.parse(date.toString());
  }

  // Format dates
  String formatDate(dynamic date) {
    DateTime value = convertDate(date);

    String month = value.month.toString().padLeft(2, '0');
    String day = value.day.toString().padLeft(2, '0');

    return '${value.year}-$month-$day';
  }

  // Issue a book
  Future<void> issueBook() async {
    if (isOffline) {
      showMessage('You cannot issue books while offline');
      return;
    }

    List availableBooks = [];
    List activeMembers = [];

    // Only show books with available copies and active members.
    for (var book in books) {
      if (book['available'] > 0) {
        availableBooks.add(book);
      }
    }

    for (var member in members) {
      if (member['status'] == 'Active') {
        activeMembers.add(member);
      }
    }

    if (availableBooks.isEmpty || activeMembers.isEmpty) {
      showMessage('No available books or active members found');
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

    if (confirmed != true || !mounted) return;

    try {
      // Set the return date to seven days after the borrowing date.
      DateTime dueDate = DateTime.now().add(
        const Duration(days: 7),
      );

      // Send the borrowing details to the backend.
      await api.postData('/api/borrowings', {
        'bookId': selectedBookId,
        'memberId': selectedMemberId,
        'dueDate': dueDate.toIso8601String(),
      });

      await loadData();

      if (mounted) {
        showMessage('Book issued successfully');
      }
    } catch (e) {
      if (mounted) {
        showMessage('Failed to issue book: $e');
      }
    }
  }

  // Return a book
  Future<void> returnBook(Map record) async {
    if (isOffline) {
      showMessage('You cannot return books while offline');
      return;
    }

    try {
      // Update the borrowing record through the backend.
      await api.putData(
        '/api/borrowings/${record['id']}/return',
        {},
      );

      await loadData();

      if (mounted) {
        showMessage('Book returned successfully');
      }
    } catch (e) {
      if (mounted) {
        showMessage('Failed to return book: $e');
      }
    }
  }

  // Get borrowing records and filter them
  List getFilteredRecords() {
    List filteredRecords = [];

    for (var record in borrowingRecords) {
      if (record['status'] == 'Returned') {
        continue;
      }

      Map? book;
      Map? member;

      // Find the book and member linked to each borrowing record.
      for (var b in books) {
        if (b['id'] == record['bookId']) {
          book = b;
          break;
        }
      }

      for (var m in members) {
        if (m['id'] == record['memberId']) {
          member = m;
          break;
        }
      }

      if (book != null && member != null) {
        String bookTitle = book['title'].toString().toLowerCase();
        String memberName = member['name'].toString().toLowerCase();
        String search = searchText.toLowerCase();

        if (bookTitle.contains(search) ||
            memberName.contains(search)) {
          filteredRecords.add({
            'record': record,
            'book': book,
            'member': member,
          });
        }
      }
    }

    return filteredRecords;
  }

  @override
  Widget build(BuildContext context) {
    List filteredRecords = getFilteredRecords();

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
            if (isOffline)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 12),
                color: Colors.orange[100],
                child: const Text(
                  'Offline mode - Showing saved borrowing records',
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
                hintText: 'Search books or members...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? const Center(
                child: CircularProgressIndicator(),
              )
                  : filteredRecords.isEmpty
                  ? const Center(
                child: Text('No active borrowing records'),
              )
                  : ListView.builder(
                itemCount: filteredRecords.length,
                itemBuilder: (context, index) {
                  var item = filteredRecords[index];

                  var record = item['record'];
                  var book = item['book'];
                  var member = item['member'];

                  DateTime dueDate =
                  convertDate(record['dueDate']);

                  // Check whether the borrowing due date has passed.
                  bool isOverdue =
                  DateTime.now().isAfter(dueDate);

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
      floatingActionButton: isOffline
          ? null
          : FloatingActionButton(
        onPressed: issueBook,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Display a borrowing record
  Widget borrowingCard(
      Map record,
      Map book,
      Map member,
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
                  Text('Member: ${member['name']}'),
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
                  if (!isOffline)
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
