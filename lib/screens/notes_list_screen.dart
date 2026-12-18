import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/note.dart';
import '../providers/auth_provider.dart';
import '../providers/notes_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/note_card.dart';
import 'note_detail_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'All',
    'General',
    'Personal',
    'Work',
    'Ideas',
    'Study',
  ];

  final List<int?> _colorFilters = [
    null,
    0xFFEFE5FD,
    0xFFFFF9C4,
    0xFFE8F5E9,
    0xFFE1F5FE,
    0xFFFCE4EC,
    0xFFFFF3E0,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final notesProvider = Provider.of<NotesProvider>(context, listen: false);
      final userId = authProvider.user?.uid ?? '';
      notesProvider.listenToNotes(userId);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleDelete(Note note, String userId) async {
    final notesProvider = Provider.of<NotesProvider>(context, listen: false);

    if (note.isDeleted) {
      // Permanent delete prompt
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete Permanently'),
          content: Text('Are you sure you want to permanently delete "${note.title.isEmpty ? 'Untitled' : note.title}"? This cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        ),
      );

      if (confirm == true) {
        await notesProvider.permanentDelete(note.id, userId);
      }
    } else {
      // Move to trash
      await notesProvider.moveToTrash(note.id, userId);
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Note moved to Trash'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                notesProvider.restoreFromTrash(note.id, userId);
              },
            ),
          ),
        );
      }
    }
  }

  void _confirmEmptyTrash(String userId) async {
    final notesProvider = Provider.of<NotesProvider>(context, listen: false);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Empty Trash'),
        content: const Text('Are you sure you want to permanently delete all notes in Trash?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Empty Trash'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await notesProvider.emptyTrash(userId);
    }
  }

  String _getAppBarTitle(NotesViewMode viewMode) {
    switch (viewMode) {
      case NotesViewMode.all:
        return 'My Notes';
      case NotesViewMode.favorites:
        return 'Favorites';
      case NotesViewMode.archived:
        return 'Archived Notes';
      case NotesViewMode.trash:
        return 'Trash';
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final notesProvider = Provider.of<NotesProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    final user = authProvider.user;
    final displayName = user?.displayName ?? (user?.email.isNotEmpty == true ? user!.email.split('@').first : 'User');
    final userId = user?.uid ?? '';

    final pinned = notesProvider.pinnedNotes;
    final unpinned = notesProvider.unpinnedNotes;
    final isGrid = notesProvider.isGridView;
    final viewMode = notesProvider.viewMode;

    return Scaffold(
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: Colors.deepPurple,
              ),
              accountName: Text(
                displayName,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              accountEmail: Text(user?.email ?? ''),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.note_outlined),
              title: const Text('All Notes'),
              selected: viewMode == NotesViewMode.all,
              onTap: () {
                notesProvider.setViewMode(NotesViewMode.all);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.star_outline, color: Colors.amber),
              title: const Text('Favorites'),
              selected: viewMode == NotesViewMode.favorites,
              onTap: () {
                notesProvider.setViewMode(NotesViewMode.favorites);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.archive_outlined, color: Colors.deepPurple),
              title: const Text('Archived Notes'),
              selected: viewMode == NotesViewMode.archived,
              onTap: () {
                notesProvider.setViewMode(NotesViewMode.archived);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
              title: const Text('Trash'),
              selected: viewMode == NotesViewMode.trash,
              onTap: () {
                notesProvider.setViewMode(NotesViewMode.trash);
                Navigator.pop(context);
              },
            ),
            const Divider(),
            SwitchListTile(
              secondary: Icon(
                themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                color: Colors.deepPurple,
              ),
              title: const Text('Dark Mode'),
              value: themeProvider.isDarkMode,
              onChanged: (val) {
                themeProvider.toggleTheme(val);
              },
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
              onTap: () {
                Navigator.pop(context);
                authProvider.signOut();
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getAppBarTitle(viewMode),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
            ),
            Text(
              'Hello, $displayName 👋',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey.shade300
                    : Colors.deepPurple.shade100,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          if (viewMode == NotesViewMode.trash && (pinned.isNotEmpty || unpinned.isNotEmpty))
            IconButton(
              icon: const Icon(Icons.delete_forever),
              onPressed: () => _confirmEmptyTrash(userId),
              tooltip: 'Empty Trash',
            ),
          // Sort Menu
          PopupMenuButton<SortOption>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort Notes',
            onSelected: notesProvider.setSortOption,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: SortOption.dateNewest,
                child: Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      color: notesProvider.sortOption == SortOption.dateNewest ? Colors.deepPurple : Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text('Date Updated (Newest)'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: SortOption.dateOldest,
                child: Row(
                  children: [
                    Icon(
                      Icons.history,
                      color: notesProvider.sortOption == SortOption.dateOldest ? Colors.deepPurple : Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text('Date Updated (Oldest)'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: SortOption.titleAsc,
                child: Row(
                  children: [
                    Icon(
                      Icons.sort_by_alpha,
                      color: notesProvider.sortOption == SortOption.titleAsc ? Colors.deepPurple : Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text('Title (A-Z)'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: SortOption.titleDesc,
                child: Row(
                  children: [
                    Icon(
                      Icons.sort_by_alpha_outlined,
                      color: notesProvider.sortOption == SortOption.titleDesc ? Colors.deepPurple : Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text('Title (Z-A)'),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            icon: Icon(isGrid ? Icons.view_list : Icons.grid_view),
            onPressed: notesProvider.toggleViewMode,
            tooltip: isGrid ? 'List View' : 'Grid View',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Bar
          Container(
            padding: const EdgeInsets.all(12.0),
            color: Theme.of(context).cardColor,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: notesProvider.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Search notes...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              notesProvider.setSearchQuery('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey.shade800
                        : Colors.grey.shade100,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Category Filter Row
                SizedBox(
                  height: 34,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = (notesProvider.selectedCategoryFilter == null && category == 'All') ||
                          (notesProvider.selectedCategoryFilter == category);

                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: FilterChip(
                          selected: isSelected,
                          label: Text(category),
                          onSelected: (_) {
                            notesProvider.setCategoryFilter(category == 'All' ? null : category);
                          },
                          selectedColor: Colors.deepPurple.shade100,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.deepPurple.shade900 : null,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                // Color Filter Row
                SizedBox(
                  height: 30,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _colorFilters.length,
                    itemBuilder: (context, index) {
                      final colorVal = _colorFilters[index];
                      final isSelected = notesProvider.selectedColorFilter == colorVal;

                      return Padding(
                        padding: const EdgeInsets.only(right: 6.0),
                        child: GestureDetector(
                          onTap: () {
                            notesProvider.setColorFilter(isSelected ? null : colorVal);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: isSelected ? 28 : 22,
                            height: isSelected ? 28 : 22,
                            decoration: BoxDecoration(
                              color: colorVal == null ? Colors.grey.shade300 : Color(colorVal),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? Colors.deepPurple : Colors.black26,
                                width: isSelected ? 2.5 : 1,
                              ),
                            ),
                            child: colorVal == null
                                ? Icon(
                                    Icons.color_lens_outlined,
                                    size: 14,
                                    color: isSelected ? Colors.deepPurple : Colors.black54,
                                  )
                                : isSelected
                                    ? const Icon(
                                        Icons.check,
                                        size: 14,
                                        color: Colors.deepPurple,
                                      )
                                    : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: notesProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : (pinned.isEmpty && unpinned.isEmpty)
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              viewMode == NotesViewMode.trash
                                  ? Icons.delete_outline
                                  : viewMode == NotesViewMode.archived
                                      ? Icons.archive_outlined
                                      : viewMode == NotesViewMode.favorites
                                          ? Icons.star_border
                                          : Icons.note_add_outlined,
                              size: 72,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              notesProvider.searchQuery.isNotEmpty
                                  ? 'No matching notes found'
                                  : viewMode == NotesViewMode.trash
                                      ? 'Trash is empty'
                                      : viewMode == NotesViewMode.archived
                                          ? 'No archived notes'
                                          : viewMode == NotesViewMode.favorites
                                              ? 'No favorite notes'
                                              : 'No notes yet. Tap + to create one!',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          notesProvider.listenToNotes(userId);
                        },
                        child: ListView(
                          padding: const EdgeInsets.all(12),
                          children: [
                            if (pinned.isNotEmpty) ...[
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: Text(
                                  'PINNED',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade700,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ),
                              _buildNotesSection(pinned, isGrid, userId),
                              const SizedBox(height: 16),
                            ],
                            if (unpinned.isNotEmpty) ...[
                              if (pinned.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  child: Text(
                                    'OTHERS',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade700,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                ),
                              _buildNotesSection(unpinned, isGrid, userId),
                            ],
                          ],
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: viewMode == NotesViewMode.trash
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NoteDetailScreen(),
                  ),
                );
              },
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Add Note'),
            ),
    );
  }

  Widget _buildNotesSection(List<Note> notes, bool isGrid, String userId) {
    final notesProvider = Provider.of<NotesProvider>(context, listen: false);

    if (isGrid) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.8,
        ),
        itemCount: notes.length,
        itemBuilder: (context, index) {
          final note = notes[index];
          return NoteCard(
            note: note,
            onTap: () {
              if (!note.isDeleted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NoteDetailScreen(note: note),
                  ),
                );
              }
            },
            onTogglePin: () {
              notesProvider.togglePin(note.id, note.isPinned, userId);
            },
            onToggleFavorite: () {
              notesProvider.toggleFavorite(note.id, note.isFavorite, userId);
            },
            onRestore: note.isDeleted
                ? () {
                    notesProvider.restoreFromTrash(note.id, userId);
                  }
                : null,
            onDelete: () => _handleDelete(note, userId),
          );
        },
      );
    } else {
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: notes.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final note = notes[index];
          return NoteCard(
            note: note,
            onTap: () {
              if (!note.isDeleted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NoteDetailScreen(note: note),
                  ),
                );
              }
            },
            onTogglePin: () {
              notesProvider.togglePin(note.id, note.isPinned, userId);
            },
            onToggleFavorite: () {
              notesProvider.toggleFavorite(note.id, note.isFavorite, userId);
            },
            onRestore: note.isDeleted
                ? () {
                    notesProvider.restoreFromTrash(note.id, userId);
                  }
                : null,
            onDelete: () => _handleDelete(note, userId),
          );
        },
      );
    }
  }
}
