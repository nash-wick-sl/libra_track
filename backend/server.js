
const express = require('express');
const cors = require('cors');

const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore, Timestamp, FieldValue } =
  require('firebase-admin/firestore');

const serviceAccount = require('./serviceAccountKey.json');

initializeApp({
  credential: cert(serviceAccount),
});

const db = getFirestore();
const app = express();

app.use(cors());
app.use(express.json());

// ================= TEST CONNECTION =================

app.get('/', async (req, res) => {
  try {
    await db.collection('books').limit(1).get();

    res.json({
      message: 'LibraTrack REST API is running!',
      firebase: 'Connected successfully',
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ================= BOOKS =================

// GET all books
app.get('/api/books', async (req, res) => {
  try {
    const snapshot = await db.collection('books').get();
    res.json(snapshot.docs.map(doc => doc.data()));
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// GET one book
app.get('/api/books/:id', async (req, res) => {
  try {
    const doc = await db.collection('books').doc(req.params.id).get();

    if (!doc.exists) {
      return res.status(404).json({ message: 'Book not found' });
    }

    res.json(doc.data());
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ADD book
app.post('/api/books', async (req, res) => {
  try {
    const { id, title, author, category, total, available } = req.body;

    if (!id || !title || !author || !category ||
        !Number.isInteger(total) || total < 1 ||
        !Number.isInteger(available) || available < 0 ||
        available > total) {
      return res.status(400).json({ message: 'Invalid book details' });
    }

    const bookRef = db.collection('books').doc(id);
    const existing = await bookRef.get();

    if (existing.exists) {
      return res.status(409).json({ message: 'Book ID already exists' });
    }

    const book = { id, title, author, category, total, available };
    await bookRef.set(book);

    res.status(201).json({
      message: 'Book added successfully',
      book,
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// UPDATE book
app.put('/api/books/:id', async (req, res) => {
  try {
    const bookRef = db.collection('books').doc(req.params.id);
    const existing = await bookRef.get();

    if (!existing.exists) {
      return res.status(404).json({ message: 'Book not found' });
    }

    const { title, author, category, total, available } = req.body;

    if (!title || !author || !category ||
        !Number.isInteger(total) || total < 1 ||
        !Number.isInteger(available) || available < 0 ||
        available > total) {
      return res.status(400).json({ message: 'Invalid book details' });
    }

    await bookRef.update({ title, author, category, total, available });

    res.json({ message: 'Book updated successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// DELETE book
app.delete('/api/books/:id', async (req, res) => {
  try {
    const bookRef = db.collection('books').doc(req.params.id);
    const existing = await bookRef.get();

    if (!existing.exists) {
      return res.status(404).json({ message: 'Book not found' });
    }

    const records = await db.collection('borrowings')
        .where('bookId', '==', req.params.id)
        .limit(1)
        .get();

    if (!records.empty) {
      return res.status(409).json({
        message: 'Cannot delete a book with borrowing history',
      });
    }

    await bookRef.delete();

    res.json({ message: 'Book deleted successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ================= MEMBERS =================

// GET all members
app.get('/api/members', async (req, res) => {
  try {
    const snapshot = await db.collection('members').get();
    res.json(snapshot.docs.map(doc => doc.data()));
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// GET one member
app.get('/api/members/:id', async (req, res) => {
  try {
    const doc = await db.collection('members').doc(req.params.id).get();

    if (!doc.exists) {
      return res.status(404).json({ message: 'Member not found' });
    }

    res.json(doc.data());
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ADD member
app.post('/api/members', async (req, res) => {
  try {
    const { id, name, email, phone, status } = req.body;

    if (!id || !name || !email || !phone ||
        !['Active', 'Inactive'].includes(status)) {
      return res.status(400).json({ message: 'Invalid member details' });
    }

    const memberRef = db.collection('members').doc(id);
    const existing = await memberRef.get();

    if (existing.exists) {
      return res.status(409).json({ message: 'Member ID already exists' });
    }

    const member = { id, name, email, phone, status };
    await memberRef.set(member);

    res.status(201).json({
      message: 'Member added successfully',
      member,
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// UPDATE member
app.put('/api/members/:id', async (req, res) => {
  try {
    const memberRef = db.collection('members').doc(req.params.id);
    const existing = await memberRef.get();

    if (!existing.exists) {
      return res.status(404).json({ message: 'Member not found' });
    }

    const { name, email, phone, status } = req.body;

    if (!name || !email || !phone ||
        !['Active', 'Inactive'].includes(status)) {
      return res.status(400).json({ message: 'Invalid member details' });
    }

    await memberRef.update({ name, email, phone, status });

    res.json({ message: 'Member updated successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// DELETE member
app.delete('/api/members/:id', async (req, res) => {
  try {
    const memberRef = db.collection('members').doc(req.params.id);
    const existing = await memberRef.get();

    if (!existing.exists) {
      return res.status(404).json({ message: 'Member not found' });
    }

    const records = await db.collection('borrowings')
        .where('memberId', '==', req.params.id)
        .limit(1)
        .get();

    if (!records.empty) {
      return res.status(409).json({
        message: 'Cannot delete a member with borrowing history',
      });
    }

    await memberRef.delete();

    res.json({ message: 'Member deleted successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ================= BORROWINGS =================

// GET all borrowing records
app.get('/api/borrowings', async (req, res) => {
  try {
    const snapshot = await db.collection('borrowings').get();
    res.json(snapshot.docs.map(doc => doc.data()));
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// GET one borrowing record
app.get('/api/borrowings/:id', async (req, res) => {
  try {
    const doc = await db.collection('borrowings').doc(req.params.id).get();

    if (!doc.exists) {
      return res.status(404).json({ message: 'Borrowing record not found' });
    }

    res.json(doc.data());
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ISSUE a book
app.post('/api/borrowings', async (req, res) => {
  try {
    const { bookId, memberId, dueDate } = req.body;

    if (!bookId || !memberId || !dueDate ||
        isNaN(Date.parse(dueDate))) {
      return res.status(400).json({ message: 'Invalid borrowing details' });
    }

    const bookRef = db.collection('books').doc(bookId);
    const memberRef = db.collection('members').doc(memberId);
    const borrowingRef = db.collection('borrowings').doc();

    let borrowing;

    await db.runTransaction(async (transaction) => {
      const bookDoc = await transaction.get(bookRef);
      const memberDoc = await transaction.get(memberRef);

      if (!bookDoc.exists) {
        throw new Error('Book not found');
      }

      if (!memberDoc.exists) {
        throw new Error('Member not found');
      }

      if (memberDoc.data().status !== 'Active') {
        throw new Error('Member is inactive');
      }

      const book = bookDoc.data();

      if (book.available <= 0) {
        throw new Error('No available copies');
      }

      borrowing = {
        id: borrowingRef.id,
        bookId,
        memberId,
        borrowDate: Timestamp.now(),
        dueDate: Timestamp.fromDate(new Date(dueDate)),
        returnDate: null,
        status: 'Borrowed',
      };

      transaction.set(borrowingRef, borrowing);

      transaction.update(bookRef, {
        available: book.available - 1,
      });
    });

    res.status(201).json({
      message: 'Book issued successfully',
      borrowing,
    });
  } catch (error) {
    const clientErrors = [
      'Book not found',
      'Member not found',
      'Member is inactive',
      'No available copies',
    ];

    res.status(clientErrors.includes(error.message) ? 400 : 500).json({
      message: error.message,
    });
  }
});

// RETURN a book
app.put('/api/borrowings/:id/return', async (req, res) => {
  try {
    const borrowingRef = db.collection('borrowings').doc(req.params.id);

    await db.runTransaction(async (transaction) => {
      const borrowingDoc = await transaction.get(borrowingRef);

      if (!borrowingDoc.exists) {
        throw new Error('Borrowing record not found');
      }

      const borrowing = borrowingDoc.data();

      if (borrowing.status === 'Returned') {
        throw new Error('Book has already been returned');
      }

      const bookRef = db.collection('books').doc(borrowing.bookId);
      const bookDoc = await transaction.get(bookRef);

      if (!bookDoc.exists) {
        throw new Error('Book not found');
      }

      const book = bookDoc.data();

      transaction.update(bookRef, {
        available: book.available + 1,
      });

      transaction.update(borrowingRef, {
        returnDate: FieldValue.serverTimestamp(),
        status: 'Returned',
      });
    });

    res.json({ message: 'Book returned successfully' });
  } catch (error) {
    const clientErrors = [
      'Borrowing record not found',
      'Book has already been returned',
      'Book not found',
    ];

    res.status(clientErrors.includes(error.message) ? 400 : 500).json({
      message: error.message,
    });
  }
});

// ================= START SERVER =================

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
