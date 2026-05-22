import 'package:firebase_database/firebase_database.dart';
import '../models/user_model.dart';

class DatabaseService {
  final _database = FirebaseDatabase.instance.ref();

  // ============== USER OPERATIONS ==============

  Future<void> createUser(User user) async {
    try {
      await _database.child('users').child(user.uid).set(user.toMap());
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  Future<User?> getUserById(String uid) async {
    try {
      final snapshot = await _database.child('users').child(uid).get();
      if (snapshot.exists) {
        return User.fromMap(Map<String, dynamic>.from(snapshot.value as Map));
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  Stream<User?> getUserStream(String uid) {
    return _database
        .child('users')
        .child(uid)
        .onValue
        .map((event) {
          if (event.snapshot.exists) {
            return User.fromMap(Map<String, dynamic>.from(event.snapshot.value as Map));
          }
          return null;
        })
        .handleError((e) => throw Exception('Failed to stream user: $e'));
  }

  Future<void> updateUser(User user) async {
    try {
      await _database.child('users').child(user.uid).set(user.toMap());
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  Future<void> deleteUser(String uid) async {
    try {
      await _database.child('users').child(uid).remove();
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  // ============== LOCALITY OPERATIONS ==============

  Future<void> createLocality(Locality locality) async {
    try {
      await _database.child('localities').child(locality.id).set(locality.toMap());
    } catch (e) {
      throw Exception('Failed to create locality: $e');
    }
  }

  Future<Locality?> getLocalityById(String localityId) async {
    try {
      final snapshot = await _database.child('localities').child(localityId).get();
      if (snapshot.exists) {
        return Locality.fromMap(
          localityId,
          Map<String, dynamic>.from(snapshot.value as Map),
        );
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get locality: $e');
    }
  }

  Stream<List<Locality>> getLocalitiesStream(String adminId) {
    return _database
        .child('localities')
        .onValue
        .map((event) {
          if (event.snapshot.exists) {
            final data = Map<String, dynamic>.from(event.snapshot.value as Map);
            return data.entries
                .map((e) => Locality.fromMap(
                      e.key,
                      Map<String, dynamic>.from(e.value),
                    ))
                .where((locality) => locality.adminId == adminId)
                .toList();
          }
          return [];
        })
        .handleError((e) => throw Exception('Failed to stream localities: $e'));
  }

  Stream<List<Locality>> getAllLocalitiesStream() {
    return _database
        .child('localities')
        .onValue
        .map((event) {
          if (event.snapshot.exists) {
            final data = Map<String, dynamic>.from(event.snapshot.value as Map);
            return data.entries
                .map((e) => Locality.fromMap(
                      e.key,
                      Map<String, dynamic>.from(e.value),
                    ))
                .toList();
          }
          return [];
        })
        .handleError((e) => throw Exception('Failed to stream all localities: $e'));
  }

  Future<void> updateLocality(Locality locality) async {
    try {
      await _database.child('localities').child(locality.id).set(locality.toMap());
    } catch (e) {
      throw Exception('Failed to update locality: $e');
    }
  }

  Future<void> deleteLocality(String localityId) async {
    try {
      await _database.child('localities').child(localityId).remove();
    } catch (e) {
      throw Exception('Failed to delete locality: $e');
    }
  }

  // ============== FAMILY MEMBER OPERATIONS ==============

  Future<void> createFamilyMember(FamilyMember member) async {
    try {
      await _database.child('familyMembers').child(member.id).set(member.toMap());
    } catch (e) {
      throw Exception('Failed to create family member: $e');
    }
  }

  Future<FamilyMember?> getFamilyMemberById(String memberId) async {
    try {
      final snapshot = await _database.child('familyMembers').child(memberId).get();
      if (snapshot.exists) {
        return FamilyMember.fromMap(
          memberId,
          Map<String, dynamic>.from(snapshot.value as Map),
        );
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get family member: $e');
    }
  }

  Stream<List<FamilyMember>> getFamilyMembersStream(String localityId, String editorId) {
    return _database
        .child('familyMembers')
        .onValue
        .map((event) {
          if (event.snapshot.exists) {
            final data = Map<String, dynamic>.from(event.snapshot.value as Map);
            return data.entries
                .map((e) => FamilyMember.fromMap(
                      e.key,
                      Map<String, dynamic>.from(e.value),
                    ))
                .where((member) =>
                    member.localityId == localityId && member.editorId == editorId)
                .toList();
          }
          return [];
        })
        .handleError((e) => throw Exception('Failed to stream family members: $e'));
  }

  Stream<List<FamilyMember>> getFamilyMembersByLocalityStream(String localityId) {
    return _database
        .child('familyMembers')
        .onValue
        .map((event) {
          if (event.snapshot.exists) {
            final data = Map<String, dynamic>.from(event.snapshot.value as Map);
            return data.entries
                .map((e) => FamilyMember.fromMap(
                      e.key,
                      Map<String, dynamic>.from(e.value),
                    ))
                .where((member) => member.localityId == localityId)
                .toList();
          }
          return [];
        })
        .handleError((e) => throw Exception('Failed to stream family members by locality: $e'));
  }

  Stream<List<FamilyMember>> getFamilyMembersByCategoryStream(
    String localityId,
    String category,
  ) {
    return _database
        .child('familyMembers')
        .onValue
        .map((event) {
          if (event.snapshot.exists) {
            final data = Map<String, dynamic>.from(event.snapshot.value as Map);
            return data.entries
                .map((e) => FamilyMember.fromMap(
                      e.key,
                      Map<String, dynamic>.from(e.value),
                    ))
                .where((member) =>
                    member.localityId == localityId && member.category == category)
                .toList();
          }
          return [];
        })
        .handleError((e) => throw Exception('Failed to stream family members by category: $e'));
  }

  Future<List<FamilyMember>> searchFamilyMembers(
    String localityId,
    String query,
  ) async {
    try {
      final snapshot = await _database.child('familyMembers').get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        return data.entries
            .map((e) => FamilyMember.fromMap(
                  e.key,
                  Map<String, dynamic>.from(e.value),
                ))
            .where((member) =>
                member.localityId == localityId &&
                (member.name.toLowerCase().contains(query.toLowerCase()) ||
                    member.fathersName.toLowerCase().contains(query.toLowerCase()) ||
                    member.mothersName.toLowerCase().contains(query.toLowerCase()) ||
                    member.address.toLowerCase().contains(query.toLowerCase())))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to search family members: $e');
    }
  }

  Future<void> updateFamilyMember(FamilyMember member) async {
    try {
      await _database.child('familyMembers').child(member.id).set(member.toMap());
    } catch (e) {
      throw Exception('Failed to update family member: $e');
    }
  }

  Future<void> deleteFamilyMember(String memberId) async {
    try {
      await _database.child('familyMembers').child(memberId).remove();
    } catch (e) {
      throw Exception('Failed to delete family member: $e');
    }
  }

  // ============== TRANSFER REQUEST OPERATIONS ==============

  Future<void> createTransferRequest(TransferRequest request) async {
    try {
      await _database.child('transferRequests').child(request.id).set(request.toMap());
    } catch (e) {
      throw Exception('Failed to create transfer request: $e');
    }
  }

  Future<TransferRequest?> getTransferRequestById(String requestId) async {
    try {
      final snapshot = await _database.child('transferRequests').child(requestId).get();
      if (snapshot.exists) {
        return TransferRequest.fromMap(
          requestId,
          Map<String, dynamic>.from(snapshot.value as Map),
        );
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get transfer request: $e');
    }
  }

  Stream<List<TransferRequest>> getTransferRequestsStream(String localityId) {
    return _database
        .child('transferRequests')
        .onValue
        .map((event) {
          if (event.snapshot.exists) {
            final data = Map<String, dynamic>.from(event.snapshot.value as Map);
            return data.entries
                .map((e) => TransferRequest.fromMap(
                      e.key,
                      Map<String, dynamic>.from(e.value),
                    ))
                .where((request) =>
                    (request.toLocalityId == localityId ||
                        request.fromLocalityId == localityId) &&
                    request.status == 'pending')
                .toList();
          }
          return [];
        })
        .handleError((e) => throw Exception('Failed to stream transfer requests: $e'));
  }

  Future<void> updateTransferRequest(TransferRequest request) async {
    try {
      await _database.child('transferRequests').child(request.id).set(request.toMap());
    } catch (e) {
      throw Exception('Failed to update transfer request: $e');
    }
  }

  Future<void> approveTransferRequest(
    String requestId,
    String editorId,
  ) async {
    try {
      final request = await getTransferRequestById(requestId);
      if (request != null) {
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

        await updateTransferRequest(updatedRequest);

        // If approved, transfer the family member
        if (updatedEditors.length >= 3) {
          final member = await getFamilyMemberById(request.familyMemberId);
          if (member != null) {
            final updatedMember = FamilyMember(
              id: member.id,
              name: member.name,
              fathersName: member.fathersName,
              mothersName: member.mothersName,
              address: member.address,
              category: member.category,
              notes: member.notes,
              localityId: request.toLocalityId,
              editorId: member.editorId,
              createdAt: member.createdAt,
              updatedAt: DateTime.now(),
              approvingEditors: member.approvingEditors,
              status: member.status,
              sponsorName: member.sponsorName,
              sponsorAddress: member.sponsorAddress,
              sponsorPhone: member.sponsorPhone,
              sponsorshipValidTill: member.sponsorshipValidTill,
            );
            await updateFamilyMember(updatedMember);
          }
        }
      }
    } catch (e) {
      throw Exception('Failed to approve transfer request: $e');
    }
  }

  // ============== STATISTICS ==============

  Future<int> getLocalityCount(String adminId) async {
    try {
      final snapshot = await _database.child('localities').get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        return data.values
            .whereType<Map>()
            .where((locality) => locality['adminId'] == adminId)
            .length;
      }
      return 0;
    } catch (e) {
      throw Exception('Failed to get locality count: $e');
    }
  }

  Future<int> getEditorCount(String localityId) async {
    try {
      final snapshot = await _database.child('localities').child(localityId).get();
      if (snapshot.exists) {
        final locality = Map<String, dynamic>.from(snapshot.value as Map);
        final editorIds = List<String>.from(locality['editorIds'] ?? []);
        return editorIds.length;
      }
      return 0;
    } catch (e) {
      throw Exception('Failed to get editor count: $e');
    }
  }

  Future<int> getFamilyMemberCount(String localityId) async {
    try {
      final snapshot = await _database.child('familyMembers').get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        return data.values
            .whereType<Map>()
            .where((member) => member['localityId'] == localityId)
            .length;
      }
      return 0;
    } catch (e) {
      throw Exception('Failed to get family member count: $e');
    }
  }

  Future<Map<String, int>> getFamilyMemberStats(String localityId) async {
    try {
      final snapshot = await _database.child('familyMembers').get();
      final stats = {
        'Permanent': 0,
        'Temporary': 0,
        'Refugees': 0,
        'Non-Mizo': 0,
      };

      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        for (var entry in data.entries) {
          final member = Map<String, dynamic>.from(entry.value);
          if (member['localityId'] == localityId) {
            final category = member['category'] ?? 'Permanent';
            if (stats.containsKey(category)) {
              stats[category] = (stats[category] ?? 0) + 1;
            }
          }
        }
      }
      return stats;
    } catch (e) {
      throw Exception('Failed to get family member stats: $e');
    }
  }

  Future<int> getPendingTransfersCount(String localityId) async {
    try {
      final snapshot = await _database.child('transferRequests').get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        return data.values
            .whereType<Map>()
            .where((request) =>
                (request['toLocalityId'] == localityId ||
                    request['fromLocalityId'] == localityId) &&
                request['status'] == 'pending')
            .length;
      }
      return 0;
    } catch (e) {
      throw Exception('Failed to get pending transfers count: $e');
    }
  }
}
