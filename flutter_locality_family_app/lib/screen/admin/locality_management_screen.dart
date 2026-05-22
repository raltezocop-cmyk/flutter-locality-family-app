import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:uuid/uuid.dart';
import '../../models/user_model.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class LocalityManagementScreen extends StatefulWidget {
  const LocalityManagementScreen({Key? key}) : super(key: key);

  @override
  State<LocalityManagementScreen> createState() => _LocalityManagementScreenState();
}

class _LocalityManagementScreenState extends State<LocalityManagementScreen> {
  final _database = FirebaseDatabase.instance.ref();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _addLocality() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Locality'),
        content: TextField(
          controller: _nameController,
          decoration: InputDecoration(labelText: 'Locality Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _saveLocality();
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _saveLocality() async {
    if (_nameController.text.isEmpty) return;

    final adminId = context.read<AuthProvider>().currentUser?.uid;
    final locality = Locality(
      id: const Uuid().v4(),
      name: _nameController.text,
      adminId: adminId ?? '',
      editorIds: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _database.child('localities').child(locality.id).set(locality.toMap());
    _nameController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Locality added successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Localities')),
      body: StreamBuilder<DatabaseEvent>(
        stream: _database.child('localities').onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          List<Locality> localities = [];
          if (snapshot.data!.snapshot.value != null) {
            final data = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
            data.forEach((key, value) {
              localities.add(Locality.fromMap(key, Map<String, dynamic>.from(value)));
            });
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: localities.length,
            itemBuilder: (context, index) {
              final locality = localities[index];
              return Card(
                child: ListTile(
                  title: Text(locality.name),
                  subtitle: Text('Editors: ${locality.editorIds.length}'),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: const Text('Edit'),
                        onTap: () => _editLocality(locality),
                      ),
                      PopupMenuItem(
                        child: const Text('Delete'),
                        onTap: () => _deleteLocality(locality.id),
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
        onPressed: _addLocality,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _editLocality(Locality locality) {
    _nameController.text = locality.name;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Locality'),
        content: TextField(
          controller: _nameController,
          decoration: InputDecoration(labelText: 'Locality Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _updateLocality(locality);
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _updateLocality(Locality locality) async {
    if (_nameController.text.isEmpty) return;

    final updatedLocality = Locality(
      id: locality.id,
      name: _nameController.text,
      adminId: locality.adminId,
      editorIds: locality.editorIds,
      createdAt: locality.createdAt,
      updatedAt: DateTime.now(),
    );

    await _database.child('localities').child(locality.id).set(updatedLocality.toMap());
    _nameController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Locality updated successfully')),
    );
  }

  void _deleteLocality(String localityId) async {
    await _database.child('localities').child(localityId).remove();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Locality deleted successfully')),
    );
  }
}