import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/db_service.dart';

class NotesScreen extends StatefulWidget {
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Map<String, dynamic>> notes = [];
  final TextEditingController noteController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  Future<void> loadNotes() async {
    setState(() {
      isLoading = true;
    });

    // Cargar notas locales
    final localNotes = await DbService.getNotes();

    // Intentar cargar del servidor
    final remoteNotes = await ApiService.getNotes();

    setState(() {
      notes = [...localNotes, ...remoteNotes];
      isLoading = false;
    });
  }

  Future<void> addNote() async {
    final text = noteController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      isLoading = true;
    });

    await DbService.addNote(text);
    await ApiService.addNote({'text': text});

    noteController.clear();
    await loadNotes();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nota agregada')),
    );
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Notas')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: noteController,
              decoration: InputDecoration(
                labelText: 'Nueva nota',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: addNote,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : notes.isEmpty
                      ? const Center(child: Text('No hay notas'))
                      : ListView.builder(
                          itemCount: notes.length,
                          itemBuilder: (context, index) {
                            final note = notes[index];
                            return Card(
                              child: ListTile(title: Text(note['text'] ?? '')),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
