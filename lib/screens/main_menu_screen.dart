
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';
import 'books_screen.dart';
import 'members_screen.dart';
import 'borrowing_screen.dart';
import 'history_screen.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  final ApiService api = ApiService();
  final DatabaseHelper database = DatabaseHelper();

  List books = [];
  List borrowingRecords = [];

  bool isLoading = true;
  bool isOffline = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      // Get the latest book and borrowing information from the backend.
      final bookData = await api.getData('/api/books');
      final borrowingData = await api.getData('/api/borrowings');

      // Save a local copy of the data for offline use.
      await database.saveBooks(List.from(bookData));
      await database.saveBorrowings(List.from(borrowingData));

      if (!mounted) return;

      setState(() {
        books = bookData;
        borrowingRecords = borrowingData;
        isLoading = false;
        isOffline = false;
      });
    } catch (e) {
      // If the server is unavailable, use the saved SQLite data.
      final savedBooks = await database.getBooks();
      final savedBorrowings = await database.getBorrowings();

      if (!mounted) return;

      setState(() {
        books = savedBooks;
        borrowingRecords = savedBorrowings;
        isLoading = false;
        isOffline = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Showing saved dashboard data offline'),
        ),
      );
    }
  }

  // Convert API or SQLite dates into DateTime values.
  DateTime convertDate(dynamic date) {
    if (date is Map) {
      return DateTime.fromMillisecondsSinceEpoch(
        (date['_seconds'] as num).toInt() * 1000,
      );
    }
    return DateTime.parse(date.toString());
  }

  // Open another screen and refresh the dashboard when returning.
  Future<void> openScreen(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );

    if (mounted) {
      loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Calculate the library statistics for the dashboard.
    int totalBooks = 0;
    int availableBooks = 0;
    int borrowedBooks = 0;
    int overdueBooks = 0;

    for (var book in books) {
      totalBooks += (book['total'] as num).toInt();
      availableBooks += (book['available'] as num).toInt();
    }

    for (var record in borrowingRecords) {
      if (record['status'] != 'Returned') {
        borrowedBooks++;

        if (DateTime.now().isAfter(convertDate(record['dueDate']))) {
          overdueBooks++;
        }
      }
    }

    // Adjust the dashboard columns based on the screen width.
    int columns = MediaQuery.of(context).size.width < 350 ? 1 : 2;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('LibraTrack'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isOffline)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 15),
                  color: Colors.orange[100],
                  child: const Text(
                    'Offline mode - Showing saved dashboard data',
                    textAlign: TextAlign.center,
                  ),
                ),
              const Text(
                'Welcome, Librarian!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Here is your library overview.',
                style: TextStyle(fontSize: 15, color: Colors.grey),
              ),
              const SizedBox(height: 25),
              const Text(
                'Library Overview',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: columns == 1 ? 3.2 : 1.25,
                children: [
                  dashboardCard('Total Books', totalBooks, Icons.library_books, Colors.blue),
                  dashboardCard('Available', availableBooks, Icons.menu_book, Colors.green),
                  dashboardCard('Borrowed', borrowedBooks, Icons.book, Colors.orange),
                  dashboardCard('Overdue', overdueBooks, Icons.warning, Colors.red),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              menuItem(
                'Manage Books',
                'Add, edit and view books',
                Icons.library_books,
                const BooksScreen(),
              ),
              menuItem(
                'Manage Members',
                'Register and manage members',
                Icons.people,
                const MembersScreen(),
              ),
              menuItem(
                'Borrowing',
                'Issue and return books',
                Icons.bookmark,
                const BorrowingScreen(),
              ),
              menuItem(
                'Borrowing History',
                'View previous borrowing records',
                Icons.history,
                const HistoryScreen(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Reusable card for displaying each dashboard statistic.
  Widget dashboardCard(String title, int value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // Reusable menu item that opens the selected screen.
  Widget menuItem(String title, String subtitle, IconData icon, Widget screen) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue, size: 30),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => openScreen(screen),
      ),
    );
  }
}
