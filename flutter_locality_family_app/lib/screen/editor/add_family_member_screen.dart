import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';

class AddFamilyMemberScreen extends StatefulWidget {
  final FamilyMember? familyMember;

  const AddFamilyMemberScreen({
    Key? key,
    this.familyMember,
  }) : super(key: key);

  @override
  State<AddFamilyMemberScreen> createState() => _AddFamilyMemberScreenState();
}

class _AddFamilyMemberScreenState extends State<AddFamilyMemberScreen> {
  final _database = FirebaseDatabase.instance.ref();
  final _nameController = TextEditingController();
  final _fathersNameController = TextEditingController();
  final _mothersNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  final _sponsorNameController = TextEditingController();
  final _sponsorAddressController = TextEditingController();
  final _sponsorPhoneController = TextEditingController();

  String _selectedCategory = 'Permanent';
  DateTime? _sponsorshipValidTill;
  final _categories = ['Permanent', 'Temporary', 'Refugees', 'Non-Mizo'];

  @override
  void initState() {
    super.initState();
    if (widget.familyMember != null) {
      _nameController.text = widget.familyMember!.name;
      _fathersNameController.text = widget.familyMember!.fathersName;
      _mothersNameController.text = widget.familyMember!.mothersName;
      _addressController.text = widget.familyMember!.address;
      _notesController.text = widget.familyMember!.notes;
      _selectedCategory = widget.familyMember!.category;
      if (widget.familyMember!.sponsorName != null) {
        _sponsorNameController.text = widget.familyMember!.sponsorName ?? '';
        _sponsorAddressController.text = widget.familyMember!.sponsorAddress ?? '';
        _sponsorPhoneController.text = widget.familyMember!.sponsorPhone ?? '';
        _sponsorshipValidTill = widget.familyMember!.sponsorshipValidTill;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fathersNameController.dispose();
    _mothersNameController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    _sponsorNameController.dispose();
    _sponsorAddressController.dispose();
    _sponsorPhoneController.dispose();
    super.dispose();
  }

  void _saveFamilyMember() async {
    if (_nameController.text.isEmpty ||
        _fathersNameController.text.isEmpty ||
        _mothersNameController.text.isEmpty ||
        _addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    if (_selectedCategory == 'Non-Mizo' && _sponsorNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add sponsor details for Non-Mizo category')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final editorId = authProvider.currentUser?.uid;
    final localityId = authProvider.currentUser?.assignedLocality;

    final member = FamilyMember(
      id: widget.familyMember?.id ?? const Uuid().v4(),
      name: _nameController.text,
      fathersName: _fathersNameController.text,
      mothersName: _mothersNameController.text,
      address: _addressController.text,
      category: _selectedCategory,
      notes: _notesController.text,
      localityId: localityId ?? '',
      editorId: editorId ?? '',
      createdAt: widget.familyMember?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      status: widget.familyMember?.status ?? 'pending',
      sponsorName: _selectedCategory == 'Non-Mizo' ? _sponsorNameController.text : null,
      sponsorAddress: _selectedCategory == 'Non-Mizo' ? _sponsorAddressController.text : null,
      sponsorPhone: _selectedCategory == 'Non-Mizo' ? _sponsorPhoneController.text : null,
      sponsorshipValidTill: _sponsorshipValidTill,
    );

    await _database.child('familyMembers').child(member.id).set(member.toMap());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.familyMember == null ? 'Family member added' : 'Family member updated')),
    );
    Navigator.pop(context);
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _sponsorshipValidTill ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _sponsorshipValidTill = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.familyMember == null ? 'Add Family Member' : 'Edit Family Member'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Name *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _fathersNameController,
              decoration: InputDecoration(
                labelText: "Father's Name *",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _mothersNameController,
              decoration: InputDecoration(
                labelText: "Mother's Name *",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: 'Address *',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: _categories
                  .map((category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _selectedCategory = value ?? 'Permanent'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: 'Notes',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            if (_selectedCategory == 'Non-Mizo') ...[
              const SizedBox(height: 24),
              const Text(
                'Sponsorship Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _sponsorNameController,
                decoration: InputDecoration(
                  labelText: 'Sponsor Name *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _sponsorAddressController,
                decoration: InputDecoration(
                  labelText: 'Sponsor Address *',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _sponsorPhoneController,
                decoration: InputDecoration(
                  labelText: 'Sponsor Phone *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _selectDate,
                child: Text(
                  _sponsorshipValidTill == null
                      ? 'Select Sponsorship Valid Till Date'
                      : 'Valid Till: ${_sponsorshipValidTill!.toLocal().toString().split(' ')[0]}',
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveFamilyMember,
                child: Text(widget.familyMember == null ? 'Add Member' : 'Update Member'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}