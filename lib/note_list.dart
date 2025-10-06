import 'package:flutter/material.dart';
import 'package:note_app/note_detail.dart';
import 'package:note_app/utils/database_helper.dart';
import 'package:note_app/models/note.dart';
import 'package:sqflite/sqflite.dart';

class NoteList extends StatefulWidget {
  const NoteList({super.key});

  @override
  State<NoteList> createState() => _NoteListState();
}

class _NoteListState extends State<NoteList> {
  DatabaseHelper databaseHelper = DatabaseHelper();
  List<Note> noteList = [];
  int count = 0;

  @override
  void initState() {
    super.initState();
    updateListView();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Note App'),
      ),
      body: getNoteListView(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // ✅ Corrected: 4 arguments
          navigateToDetail(
            Note('', '', 2, ''), // title, description, priority, date
            'Add Note',
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  /// ✅ Builds the list of notes
  ListView getNoteListView() {
    return ListView.builder(
      itemCount: count,
      itemBuilder: (BuildContext context, int position) {
        final note = noteList[position];
        return Card(
          color: Colors.white,
          elevation: 2.0,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: getPriorityColor(note.priority),
              child: getPriorityIcon(note.priority),
            ),
            title: Text(note.title),
            subtitle: Text(note.date),
            trailing: GestureDetector(
              child: const Icon(Icons.delete, color: Colors.grey),
              onTap: () {
                _delete(context, note);
              },
            ),
            onTap: () {
              navigateToDetail(note, 'Edit Note');
            },
          ),
        );
      },
    );
  }

  /// ✅ Priority color logic
  Color getPriorityColor(int priority) {
    switch (priority) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.yellow;
      default:
        return Colors.yellow;
    }
  }

  /// ✅ Priority icon logic
  Icon getPriorityIcon(int priority) {
    switch (priority) {
      case 1:
        return const Icon(Icons.play_arrow);
      case 2:
        return const Icon(Icons.keyboard_arrow_right);
      default:
        return const Icon(Icons.keyboard_arrow_right);
    }
  }

  /// ✅ Delete a note safely
  void _delete(BuildContext context, Note note) async {
    if (note.id == null) return; // no id → not saved yet
    int result = await databaseHelper.deleteNote(note.id!);
    if (result != 0) {
      _showSnackBar(context, 'Note deleted successfully');
      updateListView();
    }
  }

  /// ✅ Show snackbar
  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  /// ✅ Navigate to detail screen
  void navigateToDetail(Note note, String title) async {
    bool? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteDetail(note: note, title: title),
      ),
    );

    if (result == true) {
      updateListView();
    }
  }

  /// ✅ Fetch notes from database
  void updateListView() {
    final Future<Database> dbFuture = databaseHelper.initializeDatabase();
    dbFuture.then((database) {
      Future<List<Note>> noteListFuture = databaseHelper.getNoteList();
      noteListFuture.then((noteList) {
        setState(() {
          this.noteList = noteList;
          count = noteList.length;
        });
      });
    });
  }
}
