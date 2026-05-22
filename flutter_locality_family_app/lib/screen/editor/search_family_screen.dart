import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';

class SearchFamilyScreen extends StatefulWidget {
  const SearchFamilyScreen({Key? key}) : super(key: key);

  @override
  State<SearchFamilyScreen> createState() => _SearchFamilyScreenState();
}

class _SearchFamilyScreenState extends State<SearchFamilyScreen> {
  final _database = FirebaseDatabase.instance.ref();
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  final _categories = ['All', 'Permanent', 'Temporary', 'Refugees', 'Non-Mizo'];
  List<FamilyMember> _searchResults = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _searchFamilies() async {
    if (_searchController.text.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final localityId = authProvider.currentUser?.assignedLocality;

    final snapshot = await _database.child('familyMembers').get();
    final results = <FamilyMember>[];

    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      data.forEach((key, value) {
        final member = FamilyMember.fromMap(key, Map<String, dynamic>.from(value));
        if (member.localityId == localityId &&
            (_selectedCategory == 'All' || member.category == _selectedCategory)) {
          if (member.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
              member.fathersName.toLowerCase().contains(_searchController.text.toLowerCase()) ||
              member.address.toLowerCase().contains(_searchController.text.toLowerCase())) {
            results.add(member);
          }
        }
      });
    }

    setState(() => _searchResults = results);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Family')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Search by name, father\'s name or address',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.search),
                  ),
                  onChanged: (_) => _searchFamilies(),
                ),
                const SizedBox(height: 12),
                DropdownButton<String>(
                  value: _selectedCategory,
                  items: _categories
                      .map((category) => DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() => _selectedCategory = value ?? 'All');
                    _searchFamilies();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _searchResults.isEmpty
                ? const Center(child: Text('No results found'))
                : ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final member = _searchResults[index];
                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          title: Text(member.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Father: ${member.fathersName}"),
                              Text("Category: ${member.category}"),
                              Text("Address: ${member.address}"),
                            ],
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}