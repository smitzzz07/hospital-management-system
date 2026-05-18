class UserModel {

  final String fullName;
  final String email;
  final String phone;
  final String role;

  UserModel({

    required this.fullName,

    required this.email,

    required this.phone,

    required this.role,
  });

  Map<String, dynamic> toMap() {

    return {

      "full_name": fullName,

      "email": email,

      "phone": phone,

      "role": role,
    };
  }

  factory UserModel.fromMap(
      Map<String, dynamic> map) {

    return UserModel(

      fullName:
          map['full_name'] ?? "",

      email:
          map['email'] ?? "",

      phone:
          map['phone'] ?? "",

      role:
          map['role'] ?? "",
    );
  }
}