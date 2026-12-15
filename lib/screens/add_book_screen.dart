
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

    if (widget.book != null) {
      bookId.text = widget.book!['id'];
      title.text = widget.book!['title'];
      author.text = widget.book!['author'];
      category.text = widget.book!['category'];
      totalCopies.text = widget.book!['total'].toString();
    }
  }

  void saveBook() {
    if (bookId.text.trim().isEmpty ||
        title.text.trim().isEmpty ||
        author.text.trim().isEmpty ||
        category.text.trim().isEmpty ||
        totalCopies.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    int? copies = int.tryParse(totalCopies.text.trim());

    if (copies == null || copies <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid number of copies')),
      );
      return;
    }

    String id = bookId.text.trim();

    if (widget.existingBookIds.contains(id) &&
        id != widget.book?['id']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Book ID already exists')),
      );
      return;
    }

    int borrowedCopies = widget.book == null
        ? 0
        : widget.book!['total'] - widget.book!['available'];

    if (copies < borrowedCopies) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Total copies cannot be less than borrowed copies'),
        ),
      );
      return;
    }

    Navigator.pop(context, {
      'id': id,
      'title': title.text.trim(),
      'author': author.text.trim(),
      'category': category.text.trim(),
      'total': copies,
      'available': copies - borrowedCopies,
    });
  }

  void deleteBook() async {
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
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              const Text('Book ID'),
              const SizedBox(height: 8),
              TextField(
                controller: bookId,
                decoration: InputDecoration(
                  hintText: 'Enter book ID',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              const Text('Book Title'),
              const SizedBox(height: 8),
              TextField(
                controller: title,
                decoration: InputDecoration(
                  hintText: 'Enter book title',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              const Text('Author'),
              const SizedBox(height: 8),
              TextField(
                controller: author,
                decoration: InputDecoration(
                  hintText: 'Enter author name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              const Text('Category'),
              const SizedBox(height: 8),
              TextField(
                controller: category,
                decoration: InputDecoration(
                  hintText: 'Enter book category',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              const Text('Total Copies'),
              const SizedBox(height: 8),
              TextField(
                controller: totalCopies,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Enter number of copies',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: saveBook,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    isEditing ? 'Save Changes' : 'Add Book',
                    style: const TextStyle(fontSize: 16),
                  ),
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
