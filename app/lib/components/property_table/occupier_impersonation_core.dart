/// Pure decision logic for the occupier impersonation link.
///
/// Kept free of any app/widget types on purpose: anything that transitively
/// imports `flutter_flow_util.dart` (including all structs) also pulls in
/// `lib/main.dart` and therefore `package:web`, which does not compile under
/// the native `flutter test` runner. Keeping this function limited to plain
/// data lets it be unit-tested directly.
///
/// Returns the email used to impersonate the occupier, or `null` when there is
/// no impersonable occupier. A property can have an occupier without an owner
/// (and vice-versa), so the occupier is located by [CustomerRole.role]
/// **role** rather than by position. It is only impersonable when its email is
/// non-empty and differs from the owner's (a distinct person from the owner).
///
/// This replaces the earlier assumption that the occupier always lived at
/// index 1 of the role list, which hid the occupier link for properties that
/// had an occupier but no owner.
typedef CustomerRoleRecord = ({String email, String role});

String? occupierImpersonationEmailForRoles(
  String ownerEmail,
  Iterable<CustomerRoleRecord> customerRoles,
) {
  String? occupierEmail;
  for (final role in customerRoles) {
    if (role.role == 'occupier') {
      occupierEmail = role.email;
      break;
    }
  }
  if (occupierEmail == null ||
      occupierEmail.isEmpty ||
      occupierEmail == ownerEmail) {
    return null;
  }
  return occupierEmail;
}
