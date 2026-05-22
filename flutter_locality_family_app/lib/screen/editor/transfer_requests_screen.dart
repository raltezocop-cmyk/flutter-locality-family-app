import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';

class TransferRequestsScreen extends StatefulWidget {
  const TransferRequestsScreen({Key? key}) : super(key: key);

  @override
  State<TransferRequestsScreen> createState() => _TransferRequestsScreenState();
}

class _TransferRequestsScreenState extends State<TransferRequestsScreen> {
  final _database = FirebaseDatabase.instance.ref();

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final editorId = authProvider.currentUser?.uid;
    final localityId = authProvider.currentUser?.assignedLocality;

    return Scaffold(
      appBar: AppBar(title: const Text('Transfer Requests')),
      body: StreamBuilder<DatabaseEvent>(
        stream: _database.child('transferRequests').onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          List<TransferRequest> requests = [];
          if (snapshot.data!.snapshot.value != null) {
            final data = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
            data.forEach((key, value) {
              final request = TransferRequest.fromMap(
                key,
                Map<String, dynamic>.from(value),
              );
              if ((request.toLocalityId == localityId || request.fromLocalityId == localityId) &&
                  request.status == 'pending') {
                requests.add(request);
              }
            });
          }

          if (requests.isEmpty) {
            return const Center(child: Text('No transfer requests'));
          }

          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              final isReceiver = request.toLocalityId == localityId;

              return Card(
                margin: const EdgeInsets.all(8),
                child: ExpansionTile(
                  title: Text('Transfer Request #${request.id.substring(0, 8)}'),
                  subtitle: Text(isReceiver ? 'Incoming Transfer' : 'Outgoing Transfer'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Family Member ID: ${request.familyMemberId}'),
                          Text('Status: ${request.status}'),
                          Text('Approved by: ${request.approvingEditors.length}'),
                          const SizedBox(height: 16),
                          if (isReceiver)
                            ElevatedButton(
                              onPressed: () => _approveTransfer(request, editorId ?? ''),
                              child: const Text('Approve'),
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
    );
  }

  void _approveTransfer(TransferRequest request, String editorId) async {
    final updatedEditors = List<String>.from(request.approvingEditors);
    if (!updatedEditors.contains(editorId)) {
      updatedEditors.add(editorId);
    }

    final updatedRequest = TransferRequest(
      id: request.id,
      familyMemberId: request.familyMemberId,
      fromLocalityId: request.fromLocalityId,
      toLocalityId: request.toLocalityId,
      initiatorEditorId: request.initiatorEditorId,
      approvingEditors: updatedEditors,
      status: updatedEditors.length >= 3 ? 'approved' : 'pending',
      createdAt: request.createdAt,
      completedAt: updatedEditors.length >= 3 ? DateTime.now() : null,
    );

    await _database
        .child('transferRequests')
        .child(request.id)
        .set(updatedRequest.toMap());

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transfer approved')),
    );
  }
}