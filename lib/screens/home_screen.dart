import 'package:flutter/material.dart';
import 'package:secure_note/models/note.dart';
import 'package:secure_note/services/auth_service.dart';
import 'package:secure_note/screens/login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final List<Note> notes = [];
  final AuthService authService = AuthService();

  void logout() {
    authService.logout();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Notas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _addNote(context),
        child: const Icon(Icons.add),
      ),

      body: notes.isEmpty
          ? const Center(
              child: Text(
                'No tienes notas aún. ¡Agrega una!',
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];

                return ListTile(
                  title: Text(note.title),
                  subtitle: note.reminder != null
                      ? Text(
                          'Recordatorio: ${note.reminder}',
                          style: const TextStyle(color: Colors.red),
                        )
                      : null,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      setState(() => notes.removeAt(index));
                    },
                  ),
                );
              },
            ),
    );
  }

  void _addNote(BuildContext context) async {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    DateTime? reminder;

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Nueva Nota'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Título'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: contentController,
                  decoration: const InputDecoration(labelText: 'Contenido'),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),

                ElevatedButton(
                  onPressed: () async {

                    final date = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                      initialDate: DateTime.now(),
                    );

                    if (date == null || !mounted) return;

                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );

                    if (!mounted || time == null) return;

                    reminder = DateTime(
                      date.year,
                      date.month,
                      date.day,
                      time.hour,
                      time.minute,
                    );
                  },
                  child: const Text('Agregar recordatorio'),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),

            ElevatedButton(
              onPressed: () {

                if (titleController.text.isEmpty) return;

                setState(() {
                  notes.add(
                    Note(
                      id: DateTime.now().toString(),
                      title: titleController.text,
                      content: contentController.text,
                      reminder: reminder,
                    ),
                  );
                });

                Navigator.pop(context);
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }
}