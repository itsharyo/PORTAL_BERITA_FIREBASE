class UserProfileModel {
  final String uid;
  final String email;
  final String displayName;
  final String? profilePicUrl;

  UserProfileModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.profilePicUrl,
  });

  factory UserProfileModel.fromFirestore(
    Map<String, dynamic> data,
    String uid,
  ) {
    return UserProfileModel(
      uid: uid,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? 'Pengguna',
      profilePicUrl: data['profilePicUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'profilePicUrl': profilePicUrl,
    };
  }
}
