import 'package:flutter_test/flutter_test.dart';

import 'package:my_energy/components/property_table/occupier_impersonation_core.dart';

/// Unit tests for [occupierImpersonationEmailForRoles], the decision logic
/// behind the occupier impersonation link in `PropertyTableWidget`.
///
/// These cover the regression where properties with an occupier but no owner
/// showed no occupier link: the old widget code assumed the occupier lived at
/// `customerRoles[1]` and required `length > 1`. The occupier is now found by
/// role and shown unless it is the same person as the owner.
///
/// The logic is tested against plain data rather than `PropertyStruct` because
/// the struct layer transitively imports `lib/main.dart` (via
/// `flutter_flow_util.dart`), which pulls `package:web` and does not compile
/// under the native `flutter test` runner.
void main() {
  group('occupierImpersonationEmailForRoles', () {
    CustomerRoleRecord role(String email, String type) =>
        (email: email, role: type);

    test('occupier-only property returns the occupier email (the regression)',
        () {
      final result = occupierImpersonationEmailForRoles(
        '', // no owner
        [role('occ@example.com', 'occupier')],
      );
      expect(result, 'occ@example.com');
    });

    test('owner + occupier with distinct emails returns the occupier email',
        () {
      final result = occupierImpersonationEmailForRoles(
        'owner@example.com',
        [
          role('owner@example.com', 'owner'),
          role('occ@example.com', 'occupier'),
        ],
      );
      expect(result, 'occ@example.com');
    });

    test('owner == occupier (same email) returns null', () {
      final result = occupierImpersonationEmailForRoles(
        'same@example.com',
        [
          role('same@example.com', 'owner'),
          role('same@example.com', 'occupier'),
        ],
      );
      expect(result, isNull);
    });

    test('owner-only property returns null', () {
      final result = occupierImpersonationEmailForRoles(
        'owner@example.com',
        [role('owner@example.com', 'owner')],
      );
      expect(result, isNull);
    });

    test('property with no roles returns null', () {
      expect(occupierImpersonationEmailForRoles('owner@example.com', const []),
          isNull);
    });

    test('occupier with an empty email returns null', () {
      final result = occupierImpersonationEmailForRoles(
        '',
        [role('', 'occupier')],
      );
      expect(result, isNull);
    });

    test('finds the occupier regardless of its position in the role list', () {
      // Regression guard: previously only index 1 was inspected. Here the
      // occupier is the only entry (index 0) and is still resolved.
      expect(
        occupierImpersonationEmailForRoles(
            '', [role('occ@example.com', 'occupier')]),
        'occ@example.com',
      );

      // And it is still found when other roles precede it.
      expect(
        occupierImpersonationEmailForRoles(
          'owner@example.com',
          [
            role('owner@example.com', 'owner'),
            role('occ@example.com', 'occupier'),
          ],
        ),
        'occ@example.com',
      );
    });

    test('returns the first occupier when several are present', () {
      final result = occupierImpersonationEmailForRoles('', [
        role('occ-a@example.com', 'occupier'),
        role('occ-b@example.com', 'occupier'),
      ]);
      expect(result, 'occ-a@example.com');
    });
  });
}
