import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/note.dart';
import '../services/notes_service.dart';

enum SortOption {
  dateNewest,
  dateOldest,
  titleAsc,
  titleDesc,
}

enum NotesViewMode {
  all,
  favorites,
  archived,
  trash,
}

class NotesProvider extends ChangeNotifier {
  final NotesService _notesService = NotesService();

  List<Note> _notes = [];
  String _searchQuery = '';
  int? _selectedColorFilter;
  String? _selectedCategoryFilter;
  SortOption _sortOption = SortOption.dateNewest;
  NotesViewMode _viewMode = NotesViewMode.all;

  bool _isGridView = true;
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription<List<Note>>? _notesSubscription;

  List<Note> get allNotes => _notes;
  bool get isGridView => _isGridView;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  int? get selectedColorFilter => _selectedColorFilter;
  String? get selectedCategoryFilter => _selectedCategoryFilter;
  SortOption get sortOption => _sortOption;
  NotesViewMode get viewMode => _viewMode;

  void toggleViewMode() {
    _isGridView = !_isGridView;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setColorFilter(int? colorValue) {
    _selectedColorFilter = colorValue;
    notifyListeners();
  }

  void setCategoryFilter(String? category) {
    _selectedCategoryFilter = category;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void setViewMode(NotesViewMode mode) {
    _viewMode = mode;
    notifyListeners();
  }

  List<Note> get filteredNotes {
    final list = _notes.where((note) {
      // 1. Check view mode scope (all, favorites, archived, trash)
      switch (_viewMode) {
        case NotesViewMode.all:
          if (note.isDeleted || note.isArchived) return false;
          break;
        case NotesViewMode.favorites:
          if (note.isDeleted || note.isArchived || !note.isFavorite) return false;
          break;
        case NotesViewMode.archived:
          if (note.isDeleted || !note.isArchived) return false;
          break;
        case NotesViewMode.trash:
          if (!note.isDeleted) return false;
          break;
      }

      // 2. Check search query
      final matchesSearch = _searchQuery.isEmpty ||
          note.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          note.content.toLowerCase().contains(_searchQuery.toLowerCase());

      // 3. Check color filter
      final matchesColor = _selectedColorFilter == null ||
          note.colorValue == _selectedColorFilter;

      // 4. Check category filter
      final matchesCategory = _selectedCategoryFilter == null ||
          _selectedCategoryFilter == 'All' ||
          note.category.toLowerCase() == _selectedCategoryFilter!.toLowerCase();

      return matchesSearch && matchesColor && matchesCategory;
    }).toList();

    // Sort list according to sortOption
    list.sort((a, b) {
      switch (_sortOption) {
        case SortOption.dateNewest:
          return b.updatedAt.compareTo(a.updatedAt);
        case SortOption.dateOldest:
          return a.updatedAt.compareTo(b.updatedAt);
        case SortOption.titleAsc:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case SortOption.titleDesc:
          return b.title.toLowerCase().compareTo(a.title.toLowerCase());
      }
    });

    return list;
  }

  List<Note> get pinnedNotes {
    if (_viewMode == NotesViewMode.trash) return [];
    return filteredNotes.where((n) => n.isPinned).toList();
  }

  List<Note> get unpinnedNotes {
    if (_viewMode == NotesViewMode.trash) return filteredNotes;
    return filteredNotes.where((n) => !n.isPinned).toList();
  }

  void listenToNotes(String userId) {
    _isLoading = true;
    notifyListeners();

    _notesSubscription?.cancel();
    _notesSubscription = _notesService.getNotesStream(userId).listen(
      (notes) {
        _notes = notes;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<bool> addNote({
    required String userId,
    required String title,
    required String content,
    int colorValue = 0xFFFFFFFF,
    bool isPinned = false,
    bool isFavorite = false,
    String category = 'General',
  }) async {
    final note = Note(
      id: '',
      userId: userId,
      title: title,
      content: content,
      colorValue: colorValue,
      isPinned: isPinned,
      isFavorite: isFavorite,
      category: category,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      await _notesService.addNote(note);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateNote(Note note) async {
    try {
      final updatedNote = note.copyWith(updatedAt: DateTime.now());
      await _notesService.updateNote(updatedNote);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> moveToTrash(String noteId, String userId) async {
    try {
      await _notesService.moveToTrash(noteId, userId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> restoreFromTrash(String noteId, String userId) async {
    try {
      await _notesService.restoreFromTrash(noteId, userId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> permanentDelete(String noteId, String userId) async {
    try {
      await _notesService.permanentDelete(noteId, userId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> emptyTrash(String userId) async {
    try {
      await _notesService.emptyTrash(userId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> togglePin(String noteId, bool currentPinned, String userId) async {
    try {
      await _notesService.togglePinStatus(noteId, currentPinned, userId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String noteId, bool currentFav, String userId) async {
    try {
      await _notesService.toggleFavoriteStatus(noteId, currentFav, userId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleArchive(String noteId, bool currentArchived, String userId) async {
    try {
      await _notesService.toggleArchiveStatus(noteId, currentArchived, userId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _notesSubscription?.cancel();
    super.dispose();
  }
}
