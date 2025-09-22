class Contact {
  final String id;
  String name;
  String phone;
  DateTime? lastCall;
  int? lastCallDuration; // in seconds
  String? lastCallType; // outgoing / incoming / missed
  bool isFavourite;
  final bool isBlocked;
  String? email;

  Contact({
    required this.id,
    required this.name,
    required this.phone,
    this.lastCall,
    this.lastCallDuration,
    this.lastCallType,
    this.isFavourite = false,
    this.isBlocked = false,
    this.email,
  });

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      lastCall: json['lastCall'] != null
          ? DateTime.parse(json['lastCall'])
          : null,
      lastCallDuration: json['lastCallDuration'],
      lastCallType: json['lastCallType'],
      isFavourite: json['isFavourite'] ?? false,
      isBlocked: json['isBlocked'] ?? false,
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "phone": phone,
      "lastCall": lastCall?.toIso8601String(),
      "lastCallDuration": lastCallDuration,
      "lastCallType": lastCallType,
      "isFavourite": isFavourite,
      "isBlocked": isBlocked,
      "email": email,
    };
  }
}
