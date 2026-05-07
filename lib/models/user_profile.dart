class UserProfile {
  UserProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.email,
    this.bio = '',
    this.avatarUrl,
    this.avatarBase64,
  });

  final String id;
  final String name;
  final int age;
  final String gender;
  final String email;
  final String bio;
  final String? avatarUrl;
  final String? avatarBase64;

  UserProfile copyWith({
    String? name,
    int? age,
    String? gender,
    String? email,
    String? bio,
    String? avatarUrl,
    String? avatarBase64,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      avatarBase64: avatarBase64 ?? this.avatarBase64,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'gender': gender,
      'email': email,
      'bio': bio,
      'avatarUrl': avatarUrl,
      'avatarBase64': avatarBase64,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      age: (map['age'] as num?)?.toInt() ?? 18,
      gender: map['gender'] as String? ?? 'Prefer not to say',
      email: map['email'] as String? ?? '',
      bio: map['bio'] as String? ?? '',
      avatarUrl: map['avatarUrl'] as String?,
      avatarBase64: map['avatarBase64'] as String?,
    );
  }
}