import '../../domain/entitiies/user.dart';

class UserModel {

   final String id;
   final String uuid;
   final String email;
   final String? phone;
   final String firstName;
   final String lastName;
   final String? profileImage;
   final String userType;
   final String? emailVerifiedAt;
   final String? phoneVerifiedAt;
   final bool isActive;
   final String createdAt;

  const UserModel({
    required this.id,
    required this.uuid,
    required this.email,
     this.phone,
    required this.firstName,
    required this.lastName,
    required this.userType,
    this.profileImage,
    this.emailVerifiedAt,
    this.phoneVerifiedAt,
    required this.isActive,
    required this.createdAt
});


  factory UserModel.fromJson(Map<String, dynamic> json){
    return UserModel(
      id: json['id'].toString(),
      uuid: json['uuid'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      profileImage: json['profile_image'] as String?,
      userType: json['user_type'] as String,
      emailVerifiedAt: json['email_verified_at'] as String?,
      phoneVerifiedAt: json['phone_verified_at'] as String,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] as String
    );
  }

  Map<String, dynamic> toJson() => {
    'id':                id,
    'uuid':              uuid,
    'email':             email,
    'phone':             phone,
    'first_name':        firstName,
    'last_name':         lastName,
    'profile_image':     profileImage,
    'user_type':         userType,
    'email_verified_at': emailVerifiedAt,
    'phone_verified_at': phoneVerifiedAt,
    'is_active':         isActive,
    'created_at':        createdAt,
  };


   User toEntity() => User(
     id:              id,
     uuid:            uuid,
     email:           email,
     phone:           phone,
     firstName:       firstName,
     lastName:        lastName,
     profileImage:    profileImage,
     userType:        userType == 'provider' ? UserType.provider : UserType.customer,
     isEmailVerified: emailVerifiedAt != null,
     isPhoneVerified: phoneVerifiedAt != null,
     isActive:        isActive,
     createdAt:       DateTime.tryParse(createdAt) ?? DateTime.now(),
   );

   Map<String, dynamic> toHive() => toJson();

   factory UserModel.fromHive(Map<dynamic, dynamic> map) =>
       UserModel.fromJson(Map<String, dynamic>.from(map));



}