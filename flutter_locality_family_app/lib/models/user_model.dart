class User {
  final String uid;
  final String email;
  final String? name;
  final String? phone;
  final bool isAdmin;
  final String? assignedLocality;
  final DateTime createdAt;

  User({
    required this.uid,
    required this.email,
    this.name,
    this.phone,
    required this.isAdmin,
    this.assignedLocality,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'phone': phone,
      'isAdmin': isAdmin,
      'assignedLocality': assignedLocality,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'],
      phone: map['phone'],
      isAdmin: map['isAdmin'] ?? false,
      assignedLocality: map['assignedLocality'],
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class Locality {
  final String id;
  final String name;
  final String adminId;
  final List<String> editorIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  Locality({
    required this.id,
    required this.name,
    required this.adminId,
    required this.editorIds,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'adminId': adminId,
      'editorIds': editorIds,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Locality.fromMap(String id, Map<String, dynamic> map) {
    return Locality(
      id: id,
      name: map['name'] ?? '',
      adminId: map['adminId'] ?? '',
      editorIds: List<String>.from(map['editorIds'] ?? []),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(map['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class FamilyMember {
  final String id;
  final String name;
  final String fathersName;
  final String mothersName;
  final String address;
  final String category;
  final String notes;
  final String localityId;
  final String editorId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> approvingEditors;
  final String status;
  String? sponsorName;
  String? sponsorAddress;
  String? sponsorPhone;
  DateTime? sponsorshipValidTill;

  FamilyMember({
    required this.id,
    required this.name,
    required this.fathersName,
    required this.mothersName,
    required this.address,
    required this.category,
    required this.notes,
    required this.localityId,
    required this.editorId,
    required this.createdAt,
    required this.updatedAt,
    this.approvingEditors = const [],
    this.status = 'pending',
    this.sponsorName,
    this.sponsorAddress,
    this.sponsorPhone,
    this.sponsorshipValidTill,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'fathersName': fathersName,
      'mothersName': mothersName,
      'address': address,
      'category': category,
      'notes': notes,
      'localityId': localityId,
      'editorId': editorId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'approvingEditors': approvingEditors,
      'status': status,
      'sponsorName': sponsorName,
      'sponsorAddress': sponsorAddress,
      'sponsorPhone': sponsorPhone,
      'sponsorshipValidTill': sponsorshipValidTill?.toIso8601String(),
    };
  }

  factory FamilyMember.fromMap(String id, Map<String, dynamic> map) {
    return FamilyMember(
      id: id,
      name: map['name'] ?? '',
      fathersName: map['fathersName'] ?? '',
      mothersName: map['mothersName'] ?? '',
      address: map['address'] ?? '',
      category: map['category'] ?? 'Permanent',
      notes: map['notes'] ?? '',
      localityId: map['localityId'] ?? '',
      editorId: map['editorId'] ?? '',
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(map['updatedAt'] ?? DateTime.now().toIso8601String()),
      approvingEditors: List<String>.from(map['approvingEditors'] ?? []),
      status: map['status'] ?? 'pending',
      sponsorName: map['sponsorName'],
      sponsorAddress: map['sponsorAddress'],
      sponsorPhone: map['sponsorPhone'],
      sponsorshipValidTill: map['sponsorshipValidTill'] != null
          ? DateTime.parse(map['sponsorshipValidTill'])
          : null,
    );
  }
}

class TransferRequest {
  final String id;
  final String familyMemberId;
  final String fromLocalityId;
  final String toLocalityId;
  final String initiatorEditorId;
  final List<String> approvingEditors;
  final String status;
  final DateTime createdAt;
  final DateTime? completedAt;

  TransferRequest({
    required this.id,
    required this.familyMemberId,
    required this.fromLocalityId,
    required this.toLocalityId,
    required this.initiatorEditorId,
    required this.approvingEditors,
    required this.status,
    required this.createdAt,
    this.completedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'familyMemberId': familyMemberId,
      'fromLocalityId': fromLocalityId,
      'toLocalityId': toLocalityId,
      'initiatorEditorId': initiatorEditorId,
      'approvingEditors': approvingEditors,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory TransferRequest.fromMap(String id, Map<String, dynamic> map) {
    return TransferRequest(
      id: id,
      familyMemberId: map['familyMemberId'] ?? '',
      fromLocalityId: map['fromLocalityId'] ?? '',
      toLocalityId: map['toLocalityId'] ?? '',
      initiatorEditorId: map['initiatorEditorId'] ?? '',
      approvingEditors: List<String>.from(map['approvingEditors'] ?? []),
      status: map['status'] ?? 'pending',
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      completedAt: map['completedAt'] != null ? DateTime.parse(map['completedAt']) : null,
    );
  }
}