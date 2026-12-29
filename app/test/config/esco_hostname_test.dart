import 'package:flutter_test/flutter_test.dart';
import 'package:my_energy/backend/schema/enums/enums.dart';
import 'package:my_energy/config/esco_hostname.dart';

void main() {
  group('escoCodeFromHostname', () {
    final cases = <String?, EscoCodeEnum>{
      // local standard
      'waterlilies.localhost': EscoCodeEnum.wlce,
      'hazelmead.localhost': EscoCodeEnum.hmce,
      // deployed sites and the older local names
      'myenergy.waterlilies.energy': EscoCodeEnum.wlce,
      'myenergy.hazelmead.energy': EscoCodeEnum.hmce,
      'local.waterlilies.energy': EscoCodeEnum.wlce,
      'local.hazelmead.energy': EscoCodeEnum.hmce,
      '0.0.0.0': EscoCodeEnum.wlce,
      // everything else
      null: EscoCodeEnum.unknown,
      '': EscoCodeEnum.unknown,
      'localhost': EscoCodeEnum.unknown,
      'other.localhost': EscoCodeEnum.unknown,
      'notwaterlilies.localhost': EscoCodeEnum.unknown,
      'waterlilies.localhost.example.com': EscoCodeEnum.unknown,
    };

    cases.forEach((hostname, expected) {
      test('$hostname is ${expected.name}', () {
        expect(escoCodeFromHostname(hostname), expected);
      });
    });
  });
}
