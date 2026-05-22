import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import 'add_family_member_screen.dart';

class FamilyManagementScreen extends StatefulWidget {
  const FamilyManagementScreen({Key? key}) : super(key: key);

  @override
  State<FamilyManagementScreen> createState() => _FamilyManagementScreenState();
}

class _FamilyManagementScreenState extends State<FamilyManagementScreen> {
  final _database = FirebaseDatabase.instance.ref();
  String? _selectedCategory = 'All';
  final _categories = ['All', 'Permanent', 'Temporary', 'Refugees', 'Non-Mizo'];

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final editorId = authProvider.currentUser?.uid;
    final localityId = authProvider.currentUser?.assignedLocality;

    return Scaffold(
      appBar: AppBar(title: const Text('Family Members')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButton<String>(
              value: _selectedCategory,
              items: _categories
                  .map((category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _selectedCategory = value),
            ),
          ),
          Expanded(
            child: StreamBuilder<DatabaseEvent>(
              stream: _database.child('familyMembers').onValue,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                List<FamilyMember> members = [];
                if (snapshot.data!.snapshot.value != null) {
                  final data = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
                  data.forEach((key, value) {
                    final member = FamilyMember.fromMap(
                      key,
                      Map<String, dynamic>.from(value),
                    );
                    if (member.localityId == localityId &&
                        member.editorId == editorId &&
                        (_selectedCategory == 'All' || member.category == _selectedCategory)) {
                      members.add(member);
                    }
                  });
                }

                if (members.isEmpty) {
                  return const Center(child: Text('No family members found'));
                }

                return ListView.builder(
                  itemCount: members.length,
                  itemBuilder: (context, index) {
                    final member = members[index];
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ExpansionTile(
                        title: Text(member.name),
                        subtitle: Text('${member.category} - Status: ${member.status}'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Father's Name: ${member.fathersName}"),
                                Text("Mother's Name: ${member.mothersName}"),
                                Text("Address: ${member.address}"),
                                Text("Notes: ${member.notes}"),
                                if (member.sponsorName != null) ...[
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Sponsorship Details:',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  Text("Sponsor: ${member.sponsorName}"),
                                  Text("Address: ${member.sponsorAddress}"),
                                  Text("Phone: ${member.sponsorPhone}"),
                                  Text("Valid Till: ${member.sponsorshipValidTill}"),
                                ],
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    ElevatedButton(
                                      onPressed: () => _editMember(member),
                                      child: const Text('Edit'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => _deleteMember(member.id),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                      ),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddFamilyMemberScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _editMember(FamilyMember member) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddFamilyMemberScreen(familyMember: member),
      ),
    );
  }

  void _deleteMember(String memberId) async {
    await _database.child('familyMembers').child(memberId).remove();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Family member deleted')),
    );
  }
}