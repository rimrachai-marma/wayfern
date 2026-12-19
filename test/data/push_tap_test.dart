import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/services/push_service.dart';

void main() {
  test('a message alert opens that conversation', () {
    final tap = PushService.tapFromData({
      'type': 'message',
      'partner_id': 'user-1',
      'partner_name': 'Dana',
    });

    expect(tap, isA<OpenThread>());
    tap as OpenThread;
    expect((tap.partnerId, tap.partnerName), ('user-1', 'Dana'));
  });

  test('an older message alert without a type still opens the chat', () {
    final tap = PushService.tapFromData({'partner_id': 'user-1'});

    expect(tap, isA<OpenThread>());
    expect((tap as OpenThread).partnerName, 'Traveler');
  });

  test('a comment alert opens the community feed', () {
    final tap = PushService.tapFromData({'type': 'comment', 'post_id': 'p1'});

    expect(tap, isA<OpenCommunity>());
  });

  test('an offer alert opens the notifications list', () {
    final tap = PushService.tapFromData({'type': 'offer'});

    expect(tap, isA<OpenNotifications>());
  });

  test('an alert that asks for nothing known opens nothing', () {
    expect(PushService.tapFromData({}), isNull);
  });
}
