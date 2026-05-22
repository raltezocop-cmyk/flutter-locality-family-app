import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../providers/auth_provider.dart';
import 'family_management_screen.dart';
import 'search_family_screen.dart';
import 'transfer_requests_screen.dart';

class EditorDashboard extends StatelessWidget {
  const EditorDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editor Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthProvider>().logout();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildDashboardCard(
            title: 'Add Family Member',
            icon: Icons.person_add,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FamilyManagementScreen()),
            ),
          ),
          const SizedBox(height: 16),
          _buildDashboardCard(
            title: 'View & Manage Families',
            icon: Icons.people,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FamilyManagementScreen()),
            ),
          ),
          const SizedBox(height: 16),
          _buildDashboardCard(
            title: 'Search Family',
            icon: Icons.search,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchFamilyScreen()),
            ),
          ),
          const SizedBox(height: 16),
          _buildDashboardCard(
            title: 'Transfer Requests',
            icon: Icons.transfer_within_a_station,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TransferRequestsScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardCard({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, size: 40, color: Colors.blue),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward),
            ],
          ),
        ),
      ),
    );
  }
}