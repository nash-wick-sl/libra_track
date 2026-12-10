
import 'package:flutter/material.dart';
import 'books_screen.dart';
import 'members_screen.dart';
import 'borrowing_screen.dart';
import 'history_screen.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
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

              // First row of dashboard cards
              Row(
                children: [

                  Expanded(
                    child: dashboardCard(
                      'Total Books',
                      '250',
                      Icons.library_books,
                      Colors.blue,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: dashboardCard(
                      'Available',
                      '180',
                      Icons.menu_book,
                      Colors.green,
                    ),
                  ),

                ],
              ),

              const SizedBox(height: 12),

              // Second row of dashboard cards
              Row(
                children: [

                  Expanded(
                    child: dashboardCard(
                      'Borrowed',
                      '70',
                      Icons.book,
                      Colors.orange,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: dashboardCard(
                      'Overdue',
                      '12',
                      Icons.warning,
                      Colors.red,
                    ),
                  ),

                ],
              ),

              const SizedBox(height: 5),

              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              menuItem(
                context,
                'Manage Books',
                'Add, edit and view books',
                Icons.library_books,
              ),

              menuItem(
                context,
                'Manage Members',
                'Register and manage members',
                Icons.people,
              ),

              menuItem(
                context,
                'Borrowing',
                'Issue and return books',
                Icons.bookmark,
              ),

              menuItem(
                context,
                'Borrowing History',
                'View previous borrowing records',
                Icons.history,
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
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Icon(icon, color: color, size: 30),

            const SizedBox(height: 12),

            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),

          ],
        ),
      ),
    );
  }

  // Menu item
  Widget menuItem(
      BuildContext context,
      String title,
      String subtitle,
      IconData icon,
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

        onTap: () {

          if (title == 'Manage Books') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const BooksScreen(),
              ),
            );
          }

          else if (title == 'Manage Members') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MembersScreen(),
              ),
            );
          }

          else if (title == 'Borrowing') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const BorrowingScreen(),
              ),
            );
          }

          else if (title == 'Borrowing History') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const HistoryScreen(),
              ),
            );
          }

        },
      ),
    );
  }
}
