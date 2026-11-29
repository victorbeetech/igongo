// A role the super admin can give, as a pick-list entry.

/// One role in the give-a-role list.
class RoleOption {
  /// Creates a role option.
  const RoleOption({required this.id, required this.name, required this.isStaff});

  /// Reads one role from `GET /api/access/roles`.
  factory RoleOption.fromJson(Map<String, dynamic> json) => RoleOption(
        id: '${json['id'] ?? ''}',
        name: '${json['name'] ?? ''}',
        isStaff: json['isStaff'] == true,
      );

  /// The role's ID, sent when giving it.
  final String id;

  /// The role's name, such as Waiter.
  final String name;

  /// True for staff roles, which make the account a staff account.
  final bool isStaff;
}
