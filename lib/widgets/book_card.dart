
import 'package:flutter/material.dart';

// A reusable widget for displaying book information.
class BookCard extends StatelessWidget {
  final Map<String, dynamic> book;
  final VoidCallback onTap;

  const BookCard({
    super.key,
    required this.book,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    // Check whether at least one copy is available.
    bool isAvailable = book['available'] > 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),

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

                    // Display the book title.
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
                      'Book ID: ${book['id']}',
                      style: const TextStyle(color: Colors.grey),
                    ),

                    Text(
                      'Author: ${book['author']}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 5),

                    // Show how many copies are available and total.
                    Text(
                      'Copies: ${book['available']} / ${book['total']}',
                    ),

                    const SizedBox(height: 8),

                    // Show the availability status using different colours.
                    Text(
                      isAvailable ? 'Available' : 'Borrowed',
                      style: TextStyle(
                        color: isAvailable ? Colors.green : Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
