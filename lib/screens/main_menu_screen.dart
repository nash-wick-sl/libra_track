
import 'package:flutter/material.dart';
import '../library_data.dart';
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

  // Open another screen and refresh dashboard when returning
  void openScreen(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {

    // Calculate dashboard statistics
    int totalBooks = libraryBooks.fold(
      0,
          (sum, book) => sum + (book['total'] as int),
    );

    int availableBooks = libraryBooks.fold(
      0,
          (sum, book) => sum + (book['available'] as int),
    );

    final activeRecords = borrowingRecords.where(
          (record) => record['returnDate'] == null,
    ).toList();

    int borrowedBooks = activeRecords.length;

    int overdueBooks = activeRecords.where((record) {
      return DateTime.now().isAfter(record['dueDate']);
    }).length;

    // Check screen width
    double screenWidth = MediaQuery.of(context).size.width;

    int columns = screenWidth < 350 ? 1 : 2;

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text('LibraTrack'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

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
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                ),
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

              // Responsive dashboard cards
              GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: columns == 1 ? 3.2 : 1.25,
                children: [
                  dashboardCard(
                    'Total Books',
                    totalBooks.toString(),
                    Icons.library_books,
                    Colors.blue,
                  ),

                  dashboardCard(
                    'Available',
                    availableBooks.toString(),
                    Icons.menu_book,
                    Colors.green,
                  ),

                  dashboardCard(
                    'Borrowed',
                    borrowedBooks.toString(),
                    Icons.book,
                    Colors.orange,
                  ),

                  dashboardCard(
                    'Overdue',
                    overdueBooks.toString(),
                    Icons.warning,
                    Colors.red,
                  ),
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

  // Dashboard card
  Widget dashboardCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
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
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // Menu item
  Widget menuItem(
      String title,
      String subtitle,
      IconData icon,
      Widget screen,
      ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),

      child: ListTile(
        leading: Icon(
          icon,
          color: Colors.blue,
          size: 30,
        ),

        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(subtitle),

        trailing: const Icon(Icons.arrow_forward_ios),

        onTap: () => openScreen(screen),
      ),
    );
  }
}
