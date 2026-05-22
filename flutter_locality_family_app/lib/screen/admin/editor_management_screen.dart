import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';

class EditorManagementScreen extends StatefulWidget {
  const EditorManagementScreen({Key? key}) : super(key: key);

  @override
  State<EditorManagementScreenState> createState() => _EditorManagementScreenState();
}

class _EditorManagementScreenState extends State<EditorManagementScreen> {
  final _database = FirebaseDatabase.instance.ref();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _authProvider = AuthProvider();

  String? _selectedLocality;
  List<Locality> _localities = [];

  @override
  void initState() {
    super.initState();
    _loadLocalities();
  }

  void _loadLocalities() async {
    final snapshot = await _database.child('localities').get();
    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      setState(() {
        _localities = data.entries
            .map((e) => Locality.fromMap(e.key, Map<String, dynamic>.from(e.value)))
            .toList();
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _addEditor() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Editor'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _emailController,
                decoration: InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(labelText: 'Password'),
              ),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: _phoneController,
                decoration: InputDecoration(labelText: 'Phone'),
              ),
              const SizedBox(height: 16),
              DropdownButton<String>(
                value: _selectedLocality,
                hint: const Text('Select Locality'),
                items: _localities
                    .map((locality) => DropdownMenuItem(
                          value: locality.id,
                          child: Text(locality.name),
                        ))
                    .toList(),
                onChanged: (value) => setState(() => _selectedLocality = value),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _saveEditor();
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _saveEditor() async {
    if (_emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _nameController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _selectedLocality == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    final error = await _authProvider.registerEditor(
      _emailController.text.trim(),
      _passwordController.text,
      _nameController.text,
      _phoneController.text,
      _selectedLocality ?? '',
    );

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    } else {
      _clearFields();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Editor added successfully')),
      );
    }
  }

  void _clearFields() {
    _emailController.clear();
    _passwordController.clear();
    _nameController.clear();
    _phoneController.clear();
    setState(() => _selectedLocality = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Editors')),
      body: StreamBuilder<DatabaseEvent>(
        stream: _database.child('users').onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          List<User> editors = [];
          if (snapshot.data!.snapshot.value != null) {
            final data = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
            data.forEach((key, value) {
              final user = User.fromMap(Map<String, dynamic>.from(value));
              if (!user.isAdmin) {
                editors.add(user);
              }
            });
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: editors.length,
            itemBuilder: (context, index) {
              final editor = editors[index];
              return Card(
                child: ListTile(
                  title: Text(editor.name ?? 'No Name'),
                  subtitle: Text(editor.email),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: const Text('Delete'),
                        onTap: () => _deleteEditor(editor.uid),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addEditor,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _deleteEditor(String editorId) async {
    await _database.child('users').child(editorId).remove();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Editor deleted successfully')),
    );
  }
}