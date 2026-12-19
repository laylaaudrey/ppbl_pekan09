class UserModel {
  final int id;
  final String name;
  final String email;
  final String? fullName;
  final String? phone;
  final String? phoneSecondary;
  final String? address;
  final String? location;
  final bool profileCompleted;
  final String role;
  final String accountStatus;
  final String? profilePhotoUrl;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.fullName,
    this.phone,
    this.phoneSecondary,
    this.address,
    this.location,
    required this.profileCompleted,
    this.role = 'masyarakat',
    this.accountStatus = 'active',
    this.profilePhotoUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    int parseId(dynamic value) => value is int ? value : int.tryParse('$value') ?? 0;
    bool parseBool(dynamic value) =>
        value == true || value == 1 || value == '1' || value == 'true';

    return UserModel(
      id: parseId(json['id']),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      fullName: json['full_name']?.toString(),
      phone: json['phone']?.toString(),
      phoneSecondary: json['phone_secondary']?.toString(),
      address: json['address']?.toString(),
      location: json['location']?.toString(),
      profileCompleted: parseBool(json['profile_completed']),
      role: (json['role'] ?? 'masyarakat').toString(),
      accountStatus: (json['account_status'] ?? 'active').toString(),
      profilePhotoUrl: json['profile_photo_url']?.toString(),
    );
  }

  bool get isAdmin => role == 'admin';
  String get roleLabel => isAdmin ? 'Admin BPBD' : 'Masyarakat';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'full_name': fullName,
        'phone': phone,
        'phone_secondary': phoneSecondary,
        'address': address,
        'location': location,
        'profile_completed': profileCompleted,
        'role': role,
        'account_status': accountStatus,
        'profile_photo_url': profilePhotoUrl,
      };
}
