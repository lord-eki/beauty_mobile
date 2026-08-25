enum UserType { customer , provider }

class User {
  final String id;
  final String uuid;
  final String email;
  final String? phone;
  final String firstName;
  final String lastName;
  final String? profileImage;
  final UserType userType;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool isActive;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.uuid,
    required this.email,
    this.phone,
    required this.firstName,
    required this.lastName,
    this.profileImage,
    required this.userType,
    required this.isEmailVerified,
    required this.isPhoneVerified,
    required this.isActive,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName';

  bool get isProvider => userType == UserType.provider;
  bool get isCustomer => userType == UserType.customer;

  User copyWith({
    String? firstName,
    String? lastName,
    String? phone,
    String? profileImage,
    bool? isEmailVerified,
    bool? isPhoneVerified,
  }) {
    return User(
      id: id,
      uuid: uuid,
      email: email,
      phone: phone ?? this.phone,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      profileImage: profileImage ?? this.profileImage,
      userType: userType,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isActive: isActive,
      createdAt: createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is User && other.uuid == uuid);

  @override
  int get hashCode => uuid.hashCode;

}