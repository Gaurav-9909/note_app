import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:note_app/utils/database_helper.dart';
import 'package:note_app/models/note.dart';

class NoteDetail extends StatefulWidget {
  final String title;
  final Note note;

  const NoteDetail({super.key, required this.title, required this.note});

  @override
  State<NoteDetail> createState() => _NoteDetailState();
}

class _NoteDetailState extends State<NoteDetail> {
  static var _priorities = ['High', 'Low'];

  final DatabaseHelper helper = DatabaseHelper();

  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();

  late Note note;

  @override
  void initState() {
    super.initState();
    note = widget.note;
    titleController.text = note.title ?? '';
    descriptionController.text = note.description ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 15, right: 10, left: 10),
        child: ListView(
          children: <Widget>[
            // Priority dropdown
            ListTile(
              title: DropdownButton<String>(
                items: _priorities.map((String dropDownStringItem) {
                  return DropdownMenuItem<String>(
                    value: dropDownStringItem,
                    child: Text(dropDownStringItem),
                  );
                }).toList(),
                value: getPriorityAsString(note.priority),
                onChanged: (value) {
                  setState(() {
                    updatePriorityAsInt(value!);
                    debugPrint('User selected $value');
                  });
                },
              ),
            ),

            // Title TextField
            Padding(
              padding: const EdgeInsets.only(top: 15, bottom: 15),
              child: TextField(
                controller: titleController,
                style: Theme.of(context).textTheme.titleMedium,
                onChanged: (value) {
                  updateTitle();
                },
                decoration: InputDecoration(
                  labelText: 'Title',
                  labelStyle: Theme.of(context).textTheme.titleMedium,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),

            // Description TextField
            Padding(
              padding: const EdgeInsets.only(top: 15, bottom: 15),
              child: TextField(
                controller: descriptionController,
                style: Theme.of(context).textTheme.titleMedium,
                onChanged: (value) {
                  updateDescription();
                },
                decoration: InputDecoration(
                  labelText: 'Description',
                  labelStyle: Theme.of(context).textTheme.titleMedium,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),

            // Save & Delete buttons
            Padding(
              padding: const EdgeInsets.only(top: 15, bottom: 15),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        debugPrint("Save button clicked");
                        _save();
                      },
                      child: Text(
                        'Save',
                        textScaleFactor: 1.5,
                        style: TextStyle(
                          color: Theme.of(context).primaryColorDark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        debugPrint("Delete button clicked");
                        _delete();
                      },
                      child: Text(
                        'Delete',
                        textScaleFactor: 1.5,
                        style: TextStyle(
                          color: Theme.of(context).primaryColorDark,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Convert priority String to int
  void updatePriorityAsInt(String value) {
    switch (value) {
      case 'High':
        note.priority = 1;
        break;
      case 'Low':
        note.priority = 2;
        break;
    }
  }

  // ✅ Convert int to priority String
  String getPriorityAsString(int? value) {
    switch (value) {
      case 1:
        return _priorities[0]; // High
      case 2:
        return _priorities[1]; // Low
      default:
        return _priorities[1];
    }
  }

  // ✅ Update title & description
  void updateTitle() {
    note.title = titleController.text;
  }

  void updateDescription() {
    note.description = descriptionController.text;
  }

  // ✅ Save Note
  void _save() async {
    // Step 1: update date
    note.date = DateFormat.yMMMd().format(DateTime.now());

    // Step 2: save to database
    int result;
    if (note.id != null) {
      result = await helper.updateNote(note);
    } else {
      result = await helper.insertNote(note);
    }

    // Step 3: show alert dialog safely
    if (!mounted) return; // widget may have been disposed

    _showAlertDialog(
      'Status',
      result != 0 ? 'Note Saved Successfully' : 'Error Saving Note',
      popAfter: result != 0,
    );
  }

  // ✅ Delete Note
  void _delete() async {
    if (note.id == null) {
      if (!mounted) return;
      _showAlertDialog('Status', 'No Note was deleted', popAfter: false);
      return;
    }

    int result = await helper.deleteNote(note.id!);

    if (!mounted) return;
    _showAlertDialog(
      'Status',
      result != 0 ? 'Note Deleted Successfully' : 'Error Occurred while Deleting Note',
      popAfter: result != 0,
    );
  }

  // ✅ Alert Dialog
  void _showAlertDialog(String title, String message, {bool popAfter = false}) {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false, // optional: prevent dismiss by tapping outside
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text("OK"),
            onPressed: () {
              Navigator.pop(context); // close the dialog
              if (popAfter && mounted) {
                Navigator.pop(context, true); // go back to NoteList
              }
            },
          ),
        ],
      ),
    );
  }

}
