enum ClientStatus {
  active,
  inactive,
  prospect,
  lead
}

class Client {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String company;
  final ClientStatus status;
  final String? address;
  final String? website;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;
  final bool isOnline;
  final DateTime? lastContactDate;
  final String? avatarUrl;

  Client({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.company,
    this.status = ClientStatus.active,
    this.address,
    this.website,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    this.isOnline = false,
    this.lastContactDate,
    this.avatarUrl,
  });

  String get statusText {
    switch (status) {
      case ClientStatus.active:
        return 'Active';
      case ClientStatus.inactive:
        return 'Inactive';
      case ClientStatus.prospect:
        return 'Prospect';
      case ClientStatus.lead:
        return 'Lead';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'status': status.index,
      'address': address,
      'website': website,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'createdBy': createdBy,
      'isOnline': isOnline,
      'lastContactDate': lastContactDate?.toIso8601String(),
      'avatarUrl': avatarUrl,
    };
  }

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      company: json['company'],
      status: ClientStatus.values[json['status'] ?? 0],
      address: json['address'],
      website: json['website'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      createdBy: json['createdBy'],
      isOnline: json['isOnline'] ?? false,
      lastContactDate: json['lastContactDate'] != null
          ? DateTime.parse(json['lastContactDate'])
          : null,
      avatarUrl: json['avatarUrl'],
    );
  }

  Client copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? company,
    ClientStatus? status,
    String? address,
    String? website,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    bool? isOnline,
    DateTime? lastContactDate,
    String? avatarUrl,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      company: company ?? this.company,
      status: status ?? this.status,
      address: address ?? this.address,
      website: website ?? this.website,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      isOnline: isOnline ?? this.isOnline,
      lastContactDate: lastContactDate ?? this.lastContactDate,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}