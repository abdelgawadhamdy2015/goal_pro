String? _s(Object? v) {
  final s = v?.toString();
  return (s == null || s.isEmpty) ? null : s;
}

/// Tolerant parsing - confirm against /docs/api.json.
class StaffInvite {
  const StaffInvite({
    required this.academyName,
    this.invitedBy,
    this.role,
    this.groups = const [],
  });

  final String academyName;
  final String? invitedBy;
  final String? role;
  final List<String> groups;

  factory StaffInvite.fromJson(Map<String, dynamic> json) {
    final j = json['invite'] is Map
        ? Map<String, dynamic>.from(json['invite'] as Map)
        : json;
    final academy = j['academy'] is Map ? j['academy'] as Map : const {};
    final inviter =
        (j['invited_by'] is Map ? j['invited_by'] : j['inviter']) is Map
        ? (j['invited_by'] is Map ? j['invited_by'] : j['inviter']) as Map
        : const {};
    final rawGroups = j['groups'];
    return StaffInvite(
      academyName: _s(j['academy_name'] ?? academy['name']) ?? '',
      invitedBy: _s(
        inviter['name'] ??
            (j['invited_by'] is String ? j['invited_by'] : null) ??
            j['inviter_name'],
      ),
      role: _s(j['role']),
      groups: rawGroups is List
          ? rawGroups
                .map((e) => e is Map ? e['name'] : e)
                .map((e) => e?.toString() ?? '')
                .where((e) => e.isNotEmpty)
                .toList()
          : const [],
    );
  }
}
