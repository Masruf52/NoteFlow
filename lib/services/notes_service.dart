import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/note.dart';

class NotesService {
  late final FirebaseFirestore _firestore;

  final List<Note> _mockNotes = [
    Note(
      id: 'demo_1',
      userId: 'user_demo',
      title: 'Welcome to Note App 🚀',
      content: 'This is your first note! You can edit, pin, color code, favorite, or organize your notes into categories.',
      colorValue: 0xFFEFE5FD,
      isPinned: true,
      isFavorite: true,
      category: 'General',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Note(
      id: 'demo_2',
      userId: 'user_demo',
      title: 'Shopping List 🛒',
      content: '- Apples 🍎\n- Milk 🥛\n- Bread 🍞\n- Coffee beans ☕',
      colorValue: 0xFFFFF9C4,
      isPinned: false,
      category: 'Personal',
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    Note(
      id: 'demo_3',
      userId: 'user_demo',
      title: 'Project Ideas 💡',
      content: '1. Flutter Notes App with Dark Mode & Trash\n2. Smart AI Summarizer\n3. Responsive Grid UI',
      colorValue: 0xFFE8F5E9,
      isPinned: false,
      isFavorite: true,
      category: 'Work',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  final StreamController<List<Note>> _mockNotesStreamController =
      StreamController<List<Note>>.broadcast();

  NotesService() {
    try {
      _firestore = FirebaseFirestore.instance;
    } catch (_) {}
  }

  bool _isFirebaseAvailable() {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Stream<List<Note>> getNotesStream(String userId) {
    if (_isFirebaseAvailable()) {
      return _firestore
          .collection('notes')
          .where('userId', isEqualTo: userId)
          .snapshots()
          .map((snapshot) {
        final notes = snapshot.docs.map((doc) {
          return Note.fromMap(doc.data(), doc.id);
        }).toList();

        notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        return notes;
      });
    } else {
      scheduleMicrotask(() => _emitMockNotes(userId));
      return _mockNotesStreamController.stream;
    }
  }

  void _emitMockNotes(String userId) {
    final userNotes = _mockNotes.where((n) => n.userId == userId || userId.isEmpty || userId.startsWith('user_') || userId.startsWith('google_')).toList();
    userNotes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    _mockNotesStreamController.add(List.from(userNotes));
  }

  Future<String> addNote(Note note) async {
    if (_isFirebaseAvailable()) {
      final docRef = await _firestore.collection('notes').add(note.toMap());
      return docRef.id;
    } else {
      await Future.delayed(const Duration(milliseconds: 100));
      final String generatedId = 'note_${DateTime.now().millisecondsSinceEpoch}';
      final newNote = note.copyWith(id: generatedId);
      _mockNotes.add(newNote);
      _emitMockNotes(note.userId);
      return generatedId;
    }
  }

  Future<void> updateNote(Note note) async {
    if (_isFirebaseAvailable()) {
      await _firestore.collection('notes').doc(note.id).update(note.toMap());
    } else {
      await Future.delayed(const Duration(milliseconds: 100));
      final index = _mockNotes.indexWhere((n) => n.id == note.id);
      if (index != -1) {
        _mockNotes[index] = note;
        _emitMockNotes(note.userId);
      }
    }
  }

  Future<void> moveToTrash(String noteId, String userId) async {
    if (_isFirebaseAvailable()) {
      await _firestore.collection('notes').doc(noteId).update({
        'isDeleted': true,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } else {
      final index = _mockNotes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        _mockNotes[index] = _mockNotes[index].copyWith(
          isDeleted: true,
          updatedAt: DateTime.now(),
        );
        _emitMockNotes(userId);
      }
    }
  }

  Future<void> restoreFromTrash(String noteId, String userId) async {
    if (_isFirebaseAvailable()) {
      await _firestore.collection('notes').doc(noteId).update({
        'isDeleted': false,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } else {
      final index = _mockNotes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        _mockNotes[index] = _mockNotes[index].copyWith(
          isDeleted: false,
          updatedAt: DateTime.now(),
        );
        _emitMockNotes(userId);
      }
    }
  }

  Future<void> permanentDelete(String noteId, String userId) async {
    if (_isFirebaseAvailable()) {
      await _firestore.collection('notes').doc(noteId).delete();
    } else {
      await Future.delayed(const Duration(milliseconds: 100));
      _mockNotes.removeWhere((n) => n.id == noteId);
      _emitMockNotes(userId);
    }
  }

  Future<void> emptyTrash(String userId) async {
    if (_isFirebaseAvailable()) {
      final snapshot = await _firestore
          .collection('notes')
          .where('userId', isEqualTo: userId)
          .where('isDeleted', isEqualTo: true)
          .get();
      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
    } else {
      _mockNotes.removeWhere((n) => n.isDeleted);
      _emitMockNotes(userId);
    }
  }

  Future<void> togglePinStatus(String noteId, bool currentPinned, String userId) async {
    if (_isFirebaseAvailable()) {
      await _firestore.collection('notes').doc(noteId).update({
        'isPinned': !currentPinned,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } else {
      final index = _mockNotes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        _mockNotes[index] = _mockNotes[index].copyWith(
          isPinned: !currentPinned,
          updatedAt: DateTime.now(),
        );
        _emitMockNotes(userId);
      }
    }
  }

  Future<void> toggleFavoriteStatus(String noteId, bool currentFav, String userId) async {
    if (_isFirebaseAvailable()) {
      await _firestore.collection('notes').doc(noteId).update({
        'isFavorite': !currentFav,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } else {
      final index = _mockNotes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        _mockNotes[index] = _mockNotes[index].copyWith(
          isFavorite: !currentFav,
          updatedAt: DateTime.now(),
        );
        _emitMockNotes(userId);
      }
    }
  }

  Future<void> toggleArchiveStatus(String noteId, bool currentArchived, String userId) async {
    if (_isFirebaseAvailable()) {
      await _firestore.collection('notes').doc(noteId).update({
        'isArchived': !currentArchived,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } else {
      final index = _mockNotes.indexWhere((n) => n.id == noteId);
      if (index != -1) {
        _mockNotes[index] = _mockNotes[index].copyWith(
          isArchived: !currentArchived,
          updatedAt: DateTime.now(),
        );
        _emitMockNotes(userId);
      }
    }
  }
}
