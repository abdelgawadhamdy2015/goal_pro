/// Tolerant parsing: the exact shape of GET /api/v1/me must be confirmed
/// against /docs/api.json. Unknown / missing keys fall back to empty values.
String? _s(Object? v) => v?.toString();

List<Map<String, dynamic>> _maps(Object? v) => v is List
    ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : const [];

class MeUser {
  const MeUser({required this.id, this.name, this.phone, this.role, this.locale});

  final String id;
  final String? name;
  final String? phone;
  final String? role;
  final String? locale;

  factory MeUser.fromJson(Map<String, dynamic> j) => MeUser(
        id: _s(j['id']) ?? '',
        name: _s(j['name']),
        phone: _s(j['phone']),
        role: _s(j['role']),
        locale: _s(j['locale']),
      );
}

class AcademyMembership {
  const AcademyMembership({required this.academyId, this.academyName, this.role});

  final String academyId;
  final String? academyName;
  final String? role;

  factory AcademyMembership.fromJson(Map<String, dynamic> j) {
    final academy = j['academy'] is Map ? j['academy'] as Map : const {};
    return AcademyMembership(
      academyId: _s(j['academy_id'] ?? academy['id']) ?? '',
      academyName: _s(j['academy_name'] ?? academy['name']),
      role: _s(j['role']),
    );
  }
}

class LinkedChild {
  const LinkedChild({required this.id, this.name, this.academyId});

  final String id;
  final String? name;
  final String? academyId;

  factory LinkedChild.fromJson(Map<String, dynamic> j) => LinkedChild(
        id: _s(j['id']) ?? '',
        name: _s(j['name']),
        academyId: _s(j['academy_id']),
      );
}

class MeResponse {
  const MeResponse({
    required this.user,
    this.memberships = const [],
    this.permissions = const [],
    this.children = const [],
  });

  final MeUser user;
  final List<AcademyMembership> memberships;
  final List<String> permissions;
  final List<LinkedChild> children;

  factory MeResponse.fromJson(Map<String, dynamic> json) {
    final userJson =
        json['user'] is Map ? Map<String, dynamic>.from(json['user'] as Map) : json;
    final perms = json['permissions'];
    return MeResponse(
      user: MeUser.fromJson(userJson),
      memberships: _maps(json['academy_memberships'] ?? json['memberships'])
          .map(AcademyMembership.fromJson)
          .toList(),
      permissions: perms is List
          ? perms
              .map((e) => e is Map ? (e['name'] ?? e['key']).toString() : e.toString())
              .toList()
          : const [],
      children: _maps(json['children']).map(LinkedChild.fromJson).toList(),
    );
  }
}
