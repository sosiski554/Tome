import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/note.dart';
import '../models/book.dart';
import 'add_note_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final DatabaseService _database = DatabaseService();
  final TextEditingController _searchController = TextEditingController();
  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  List<Book> _books = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _database.initialize();
    setState(() {
      _notes = _database.notes;
      _filteredNotes = _notes;
      _books = _database.books;
    });
  }

  void _searchNotes(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredNotes = _notes;
      } else {
        _filteredNotes = _notes.where((note) =>
          note.title.toLowerCase().contains(query.toLowerCase()) ||
          note.content.toLowerCase().contains(query.toLowerCase()) ||
          note.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase()))
        ).toList();
      }
    });
  }

  Book? _getBookById(String bookId) {
    try {
      return _books.firstWhere((book) => book.id == bookId);
    } catch (e) {
      return null;
    }
  }

  void _showAddNoteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить заметку'),
        content: const Text('Чтобы добавить заметку, откройте книгу в читалке и используйте функцию добавления заметок.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }

  void _editNote(Note note) {
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddNoteScreen(
          note: note,
          onSave: (updatedNote) async {
            await _database.updateNote(
              updatedNote.id,
              updatedNote.title,
              updatedNote.content,
            );
            _loadData();
          },
        ),
      ),
    );
  }

  void _deleteNote(String noteId) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить заметку?'),
        content: const Text('Эта заметка будет удалена безвозвратно.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              _database.deleteNote(noteId);
              _loadData();
              Navigator.pop(context);
            },
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
        title: const Text('Мои заметки'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddNoteDialog,
            tooltip: 'Добавить заметку',
          ),
        ],
      ),
      body: Column(
        children: [
          // Поиск
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _searchNotes,
              decoration: const InputDecoration(
                hintText: 'Поиск заметок...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          // Статистика
          _buildNotesStats(),
          const SizedBox(height: 8),
          // Список заметок
          Expanded(
            child: _filteredNotes.isEmpty
                ? _buildEmptyState()
                : _buildNotesList(),
          ),
        ],
      ),
    );

  Widget _buildNotesStats() => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Всего', '${_notes.length}', Icons.note),
          _buildStatItem('Книг', '${_getUniqueBooksCount()}', Icons.book),
          _buildStatItem('Тегов', '${_getAllTags().length}', Icons.tag),
        ],
      ),
    );

  Widget _buildStatItem(String label, String value, IconData icon) => Column(
      children: [
        Icon(icon, size: 20, color: Colors.blue),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );

  Widget _buildEmptyState() => Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.note_add, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'Заметок пока нет',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Добавляйте заметки во время чтения книг',
            style: TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _showAddNoteDialog,
            icon: const Icon(Icons.add),
            label: const Text('Добавить заметку'),
          ),
        ],
      ),
    );

  Widget _buildNotesList() => ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _filteredNotes.length,
      itemBuilder: (context, index) {
        final note = _filteredNotes[index];
        final book = _getBookById(note.bookId);
        
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: const Icon(Icons.note, color: Colors.amber, size: 32),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                if (book != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Книга: ${book.title}',
                    style: const TextStyle(fontSize: 14, color: Colors.blue),
                  ),
                ],
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  note.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      label: Text('Стр. ${note.pageNumber}'),
                      backgroundColor: Colors.blue[50],
                      labelStyle: const TextStyle(fontSize: 12),
                    ),
                    if (note.chapter != null)
                      Chip(
                        label: Text(note.chapter!),
                        backgroundColor: Colors.green[50],
                        labelStyle: const TextStyle(fontSize: 12),
                      ),
                    ...note.tags.take(2).map((tag) => Chip(
                      label: Text('#$tag'),
                      backgroundColor: Colors.orange[50],
                      labelStyle: const TextStyle(fontSize: 12),
                    )),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Обновлено: ${_formatDate(note.updatedAt)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _editNote(note);
                } else if (value == 'delete') {
                  _deleteNote(note.id);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('Редактировать')),
                const PopupMenuItem(value: 'delete', child: Text('Удалить')),
              ],
            ),
          ),
        );
      },
    );

  int _getUniqueBooksCount() {
    final bookIds = _notes.map((note) => note.bookId).toSet();
    return bookIds.length;
  }

  List<String> _getAllTags() {
    final allTags = <String>[];
    for (final note in _notes) {
      allTags.addAll(note.tags);
    }
    return allTags.toSet().toList();
  }

  String _formatDate(DateTime date) => '${date.day}.${date.month}.${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
}