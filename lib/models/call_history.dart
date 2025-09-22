class CallHistory {
  final String name;
  final String phone;
  final DateTime dateTime;
  final String duration; // e.g., "2m 15s"

  CallHistory({
    required this.name,
    required this.phone,
    required this.dateTime,
    required this.duration,
  });

  Map<String, dynamic> toJson() => {
        "name": name,
        "phone": phone,
        "dateTime": dateTime.toIso8601String(),
        "duration": duration,
      };

  factory CallHistory.fromJson(Map<String, dynamic> json) => CallHistory(
        name: json["name"],
        phone: json["phone"],
        dateTime: DateTime.parse(json["dateTime"]),
        duration: json["duration"],
      );
}
