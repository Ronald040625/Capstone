import 'package:corestream_mobile/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('El aviso de SLA se reconoce como escalamiento, no como "Nuevo ticket"', () {
    expect(NotificationKindWire.parse('SLA_ESCALATION'),
        NotificationKind.slaEscalation);
    expect(NotificationKindWire.parse('ALGO_RARO'), NotificationKind.system);
  });
}
