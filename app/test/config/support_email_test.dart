import 'package:flutter_test/flutter_test.dart';
import 'package:my_energy/backend/schema/enums/enums.dart';
import 'package:my_energy/config/support_email.dart';

void main() {
  test('each community has its own support address', () {
    expect(supportEmailFor(EscoCodeEnum.wlce), 'hello@waterlilies.energy');
    expect(supportEmailFor(EscoCodeEnum.hmce), 'hello@hazelmead.energy');
  });

  test('an unknown community gets the Simtricity address', () {
    expect(supportEmailFor(EscoCodeEnum.unknown), 'hello@simtricity.ai');
  });

  test('the Register error names the right community', () {
    final hazelmead = registrationFailureMessageFor(EscoCodeEnum.hmce);
    expect(hazelmead, contains('support at hello@hazelmead.energy.'));
    expect(hazelmead, isNot(contains('waterlilies')));
    expect(registrationFailureMessageFor(EscoCodeEnum.wlce),
        contains('support at hello@waterlilies.energy.'));
  });
}
