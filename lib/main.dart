import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_ghi_chu/firebase_options.dart';
import 'package:material_ui/material_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quản lý Ghi chú',
      debugShowCheckedModeBanner: true,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const NotesScreen(),
    );
  }
}

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final DatabaseReference _notesRef = FirebaseDatabase.instance.ref('notes');

  Future<void> _addNote(String title, String content) async {
    await _notesRef.push().set({
      'title': title,
      'content': content,
    });
  }

  Future<void> _deleteNote(String id) async {
    await _notesRef.child(id).remove();
  }

  Future<void> _showAddNoteDialog() async {
    final result = await showDialog<({String title, String content})>(
      context: context,
      builder: (_) => const _AddNoteDialog(),
    );
    if (result != null) {
      await _addNote(result.title, result.content);
    }
  }

  List<MapEntry<String, Map<String, String>>> _parseNotes(Object? value) {
    if (value is! Map) {
      return const [];
    }
    final items = <MapEntry<String, Map<String, String>>>[];
    value.forEach((key, data) {
      if (data is Map) {
        items.add(
          MapEntry(
            key.toString(),
            {
              'title': (data['title'] ?? '').toString(),
              'content': (data['content'] ?? '').toString(),
            },
          ),
        );
      }
    });
    items.sort((a, b) => a.key.compareTo(b.key));
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Quản lý Ghi chú'),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: _notesRef.onValue,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Lỗi kết nối Firebase:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final notes = _parseNotes(snapshot.data?.snapshot.value);
          if (notes.isEmpty) {
            return const Center(
              child: Text('Chưa có ghi chú nào'),
            );
          }

          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final entry = notes[index];
              final noteId = entry.key;
              final title = entry.value['title'] ?? '';
              final content = entry.value['content'] ?? '';

              return ListTile(
                title: Text(title),
                subtitle: Text(content),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteNote(noteId),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddNoteDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _AddNoteDialog extends StatefulWidget {
  const _AddNoteDialog();

  @override
  State<_AddNoteDialog> createState() => _AddNoteDialogState();
}

class _AddNoteDialogState extends State<_AddNoteDialog> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Thêm ghi chú mới'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Tiêu đề',
            ),
            autofocus: true,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _contentController,
            decoration: const InputDecoration(
              labelText: 'Nội dung',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        TextButton(
          onPressed: () {
            final title = _titleController.text.trim();
            final content = _contentController.text.trim();
            if (title.isEmpty && content.isEmpty) {
              return;
            }
            Navigator.of(context).pop((title: title, content: content));
          },
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}
