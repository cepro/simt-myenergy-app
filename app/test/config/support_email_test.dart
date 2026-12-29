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
}
