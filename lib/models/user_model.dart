class AppUser {
  final String uid;
  final String email;
  final String name;
  final String phoneNumber;

  AppUser({
    required this.uid,
    required this.email,
    this.name = '',
    this.phoneNumber = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'phoneNumber': phoneNumber,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
    );
  }

  AppUser copyWith({
    String? name,
    String? phoneNumber,
  }) {
    return AppUser(
      uid: uid,
      email: email,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }
}
