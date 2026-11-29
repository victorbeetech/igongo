// A person the super admin found by their ID: the details the lookup returns.
// Built from the API's account summary (`GET /api/users/by-number/:id`).

/// One account, as the ID lookup shows it.
class FoundPerson {
  /// Creates a found person.
  const FoundPerson({
    required this.id,
    required this.displayId,
    required this.name,
    required this.email,
    required this.status,
    required this.kind,
  });

  /// Reads the API's account summary.
  factory FoundPerson.fromJson(Map<String, dynamic> json) => FoundPerson(
        id: '${json['id'] ?? ''}',
        displayId: '${json['displayId'] ?? ''}',
        name: '${json['name'] ?? ''}',
        email: '${json['email'] ?? ''}',
        status: '${json['status'] ?? ''}',
        kind: '${json['kind'] ?? ''}',
      );

  /// The internal account ID, used to give roles.
  final String id;

  /// The person's ID: 6 to 10 digits.
  final String displayId;

  /// The person's name.
  final String name;

  /// The person's sign-in email.
  final String email;

  /// `active`, `pending`, `locked` or `suspended`.
  final String status;

  /// `staff` or `client`.
  final String kind;
}
