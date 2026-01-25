class AppUser {
  final String id;
  final String? email;
  final String? photoUrl;
  final String? displayName;
  final DateTime? creationTime;

  const AppUser({
    required this.id,
    this.email,
    this.photoUrl,
    this.displayName,
    this.creationTime,
  });
}
