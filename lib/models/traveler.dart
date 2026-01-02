class Traveler {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String language;
  final bool isPrimary;

  Traveler({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.language,
    this.isPrimary = false,
  });

  factory Traveler.fromJson(Map<String, dynamic> json) {
    return Traveler(
      id: json['_id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      language: json['language'],
      isPrimary: json['isPrimary'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'language': language,
      'isPrimary': isPrimary,
    };
  }
}
