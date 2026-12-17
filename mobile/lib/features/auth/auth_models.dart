class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final AccountUser user;

  AuthSession copyWith({
    String? accessToken,
    String? refreshToken,
  }) {
    return AuthSession(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      user: user,
    );
  }

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'user': user.toJson(),
      };

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      user: AccountUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class AccountUser {
  const AccountUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.role,
    required this.status,
    this.email,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String phone;
  final String? email;
  final String role;
  final String status;

  bool get pending => status == 'PENDING_VALIDATION';

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'email': email,
        'role': role,
        'status': status,
      };

  factory AccountUser.fromJson(Map<String, dynamic> json) {
    return AccountUser(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      role: json['role'] as String,
      status: json['status'] as String,
    );
  }
}

String roleLabel(String role) {
  switch (role) {
    case 'ARTISAN':
      return 'Artisan';
    case 'MASTER_ARTISAN':
      return 'Maître artisan';
    case 'APPRENTICE':
      return 'Apprenti';
    case 'CLIENT':
      return 'Client';
    case 'ORGANIZATION':
      return 'Entreprise / organisation';
    case 'ADMIN':
      return 'Administrateur';
    default:
      return role;
  }
}

const registerableRoles = [
  'ARTISAN',
  'MASTER_ARTISAN',
  'APPRENTICE',
  'CLIENT',
  'ORGANIZATION',
];
