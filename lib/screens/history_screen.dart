
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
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

  Future<void> loadData() async {
    try {
      // Get the latest books, members and borrowing records from the backend.
      books = await api.getData('/api/books');
      members = await api.getData('/api/members');
      borrowingRecords = await api.getData('/api/borrowings');

      // Save the data locally so borrowing history can be viewed offline.
      await database.saveBooks(List.from(books));
      await database.saveMembers(List.from(members));
      await database.saveBorrowings(List.from(borrowingRecords));

      isOffline = false;
    } catch (e) {
      // If the backend is unavailable, load the saved data from SQLite.
      books = await database.getBooks();
      members = await database.getMembers();
      borrowingRecords = await database.getBorrowings();

      isOffline = true;
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Showing saved history offline')),
      );
    }
  }

  // Convert API or SQLite date into DateTime.
  DateTime convertDate(dynamic date) {
    if (date is Map) {
      return DateTime.fromMillisecondsSinceEpoch(
        (date['_seconds'] as num).toInt() * 1000,
      );
    }
    return DateTime.parse(date.toString());
  }

  // Format dates to display them in year-month-day format.
  String formatDate(dynamic date) {
    DateTime value = convertDate(date);
    return '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
  }

  // Match each borrowing record with its book and member.
  List getFilteredRecords() {
    List filteredRecords = [];

    for (var record in borrowingRecords) {
      Map? book;
      Map? member;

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
        String title = book['title'].toString().toLowerCase();
        String name = member['name'].toString().toLowerCase();

        // Search history using the book title or member name.
        if (title.contains(searchText.toLowerCase()) ||
            name.contains(searchText.toLowerCase())) {
          filteredRecords.add({
            'record': record,
            'book': book,
            'member': member,
          });
        }
      }
    }

    // Show the most recent borrowing records first.
    filteredRecords.sort((a, b) {
      return convertDate(b['record']['borrowDate'])
          .compareTo(convertDate(a['record']['borrowDate']));
    });

    return filteredRecords;
  }

  // Decide whether a book is returned, borrowed or overdue.
  String getStatus(Map record) {
    if (record['status'] == 'Returned') return 'Returned';

    if (DateTime.now().isAfter(convertDate(record['dueDate']))) {
      return 'Overdue';
    }

    return 'Borrowed';
  }

  Widget historyCard(Map record, Map book, Map member) {
    String status = getStatus(record);

    Color statusColor = Colors.orange;
    if (status == 'Returned') {
      statusColor = Colors.green;
    } else if (status == 'Overdue') {
      statusColor = Colors.red;
    }

    dynamic returnDate = record['returnDate'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.history, color: Colors.blue, size: 35),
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
                  Text('Borrowed: ${formatDate(record['borrowDate'])}'),
                  Text('Due: ${formatDate(record['dueDate'])}'),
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
  }

  @override
  Widget build(BuildContext context) {
    List records = getFilteredRecords();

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
            if (isOffline)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 12),
                color: Colors.orange[100],
                child: const Text(
                  'Offline mode - Showing saved borrowing history',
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
                hintText: 'Search borrowing history...',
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
                  : records.isEmpty
                  ? const Center(child: Text('No borrowing history found'))
                  : ListView.builder(
                itemCount: records.length,
                itemBuilder: (context, index) {
                  var item = records[index];

                  return historyCard(
                    item['record'],
                    item['book'],
                    item['member'],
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
