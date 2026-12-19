
import 'package:flutter/material.dart';

class AddBookScreen extends StatefulWidget {
  final List<String> existingBookIds;
  final Map<String, dynamic>? book;

  const AddBookScreen({
    super.key,
    required this.existingBookIds,
    this.book,
  });

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final bookId = TextEditingController();
  final title = TextEditingController();
  final author = TextEditingController();
  final category = TextEditingController();
  final totalCopies = TextEditingController();

  @override
  void initState() {
    super.initState();

    // If a book is being edited, load its existing details into the fields.
    if (widget.book != null) {
      bookId.text = widget.book!['id'];
      title.text = widget.book!['title'];
      author.text = widget.book!['author'];
      category.text = widget.book!['category'];
      totalCopies.text = widget.book!['total'].toString();
    }
  }

  // Displays a message at the bottom of the screen.
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void saveBook() {
    // Check that all fields have been filled in.
    if (bookId.text.trim().isEmpty ||
        title.text.trim().isEmpty ||
        author.text.trim().isEmpty ||
        category.text.trim().isEmpty ||
        totalCopies.text.trim().isEmpty) {
      showMessage('Please fill all fields');
      return;
    }

    int? copies = int.tryParse(totalCopies.text.trim());

    if (copies == null || copies <= 0) {
      showMessage('Enter a valid number of copies');
      return;
    }

    String id = bookId.text.trim();

    // Prevent duplicate book IDs, but allow the current book to keep its ID when editing.
    if (widget.existingBookIds.contains(id) && id != widget.book?['id']) {
      showMessage('Book ID already exists');
      return;
    }

    // Calculate how many copies are currently borrowed.
    int borrowedCopies = widget.book == null
        ? 0
        : widget.book!['total'] - widget.book!['available'];

    if (copies < borrowedCopies) {
      showMessage('Total copies cannot be less than borrowed copies');
      return;
    }

    // Send the book details back to the previous screen.
    Navigator.pop(context, {
      'id': id,
      'title': title.text.trim(),
      'author': author.text.trim(),
      'category': category.text.trim(),
      'total': copies,
      'available': copies - borrowedCopies,
    });
  }

  Future<void> deleteBook() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Book'),
        content: const Text('Are you sure you want to delete this book?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      Navigator.pop(context, {
        'action': 'delete',
        'id': widget.book!['id'],
      });
    }
  }

  // Reusable text field used for the different book details.
  Widget bookField(
      String label,
      TextEditingController controller,
      String hint, {
        TextInputType keyboardType = TextInputType.text,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  @override
  void dispose() {
    bookId.dispose();
    title.dispose();
    author.dispose();
    category.dispose();
    totalCopies.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.book != null;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Book' : 'Add New Book'),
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
                'Book Information',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              bookField('Book ID', bookId, 'Enter book ID'),
              bookField('Book Title', title, 'Enter book title'),
              bookField('Author', author, 'Enter author name'),
              bookField('Category', category, 'Enter book category'),
              bookField(
                'Total Copies',
                totalCopies,
                'Enter number of copies',
                keyboardType: TextInputType.number,
              ),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: saveBook,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(isEditing ? 'Save Changes' : 'Add Book'),
                ),
              ),

              if (isEditing) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: deleteBook,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Delete Book'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
