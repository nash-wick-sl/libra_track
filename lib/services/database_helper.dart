
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? database;

  // Open or create the local database
  Future<Database> getDatabase() async {
    if (database != null) {
      return database!;
    }

    String path = join(
      await getDatabasesPath(),
      'libratrack.db',
    );

    database = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE books (
            id TEXT PRIMARY KEY,
            title TEXT,
            author TEXT,
            category TEXT,
            total INTEGER,
            available INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE members (
            id TEXT PRIMARY KEY,
            name TEXT,
            email TEXT,
            phone TEXT,
            status TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE borrowings (
            id TEXT PRIMARY KEY,
            bookId TEXT,
            memberId TEXT,
            borrowDate TEXT,
            dueDate TEXT,
            returnDate TEXT,
            status TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE pending_books (
            id TEXT PRIMARY KEY,
            title TEXT,
            author TEXT,
            category TEXT,
            total INTEGER,
            available INTEGER
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE pending_books (
              id TEXT PRIMARY KEY,
              title TEXT,
              author TEXT,
              category TEXT,
              total INTEGER,
              available INTEGER
            )
          ''');
        }
      },
    );

    return database!;
  }

  // Save books locally
  Future<void> saveBooks(List books) async {
    final db = await getDatabase();

    await db.delete('books');

    for (var book in books) {
      await db.insert(
        'books',
        Map<String, dynamic>.from(book),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // Get saved books
  Future<List<Map<String, dynamic>>> getBooks() async {
    final db = await getDatabase();
    return await db.query('books');
  }

  // Save members locally
  Future<void> saveMembers(List members) async {
    final db = await getDatabase();

    await db.delete('members');

    for (var member in members) {
      await db.insert(
        'members',
        Map<String, dynamic>.from(member),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // Get saved members
  Future<List<Map<String, dynamic>>> getMembers() async {
    final db = await getDatabase();
    return await db.query('members');
  }

  // Convert API dates into strings for SQLite
  String? convertDate(dynamic date) {
    if (date == null) {
      return null;
    }

    if (date is Map) {
      return DateTime.fromMillisecondsSinceEpoch(
        (date['_seconds'] as num).toInt() * 1000,
      ).toIso8601String();
    }

    return date.toString();
  }

  // Save borrowing records locally
  Future<void> saveBorrowings(List records) async {
    final db = await getDatabase();

    await db.delete('borrowings');

    for (var record in records) {
      await db.insert(
        'borrowings',
        {
          'id': record['id'],
          'bookId': record['bookId'],
          'memberId': record['memberId'],
          'borrowDate': convertDate(record['borrowDate']),
          'dueDate': convertDate(record['dueDate']),
          'returnDate': convertDate(record['returnDate']),
          'status': record['status'],
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // Get saved borrowing records
  Future<List<Map<String, dynamic>>> getBorrowings() async {
    final db = await getDatabase();
    return await db.query('borrowings');
  }

  // Save a new book waiting to be uploaded
  Future<void> savePendingBook(Map<String, dynamic> book) async {
    final db = await getDatabase();

    await db.insert(
      'pending_books',
      book,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get books waiting to be uploaded
  Future<List<Map<String, dynamic>>> getPendingBooks() async {
    final db = await getDatabase();
    return await db.query('pending_books');
  }

  // Remove a book after successful upload
  Future<void> deletePendingBook(String id) async {
    final db = await getDatabase();

    await db.delete(
      'pending_books',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
