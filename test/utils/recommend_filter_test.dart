import 'package:PiliPlus/utils/app_rcmd_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppRcmdFilter.isAdCard', () {
    test('keeps organic video with placeholder ad_info', () {
      expect(
        AppRcmdFilter.isAdCard({
          'card_goto': 'av',
          'can_play': 1,
          'ad_info': {
            'resource': 1897,
            'source': 5888,
            'request_id': 'x',
            'is_ad_loc': true,
            'card_index': 1,
            'client_ip': '0.0.0.0',
          },
        }),
        isFalse,
      );
    });

    test('keeps organic video without can_play field', () {
      expect(
        AppRcmdFilter.isAdCard({
          'card_goto': 'av',
          'card_type': 'small_cover_v2',
        }),
        isFalse,
      );
    });

    test('drops real ad cards', () {
      expect(
        AppRcmdFilter.isAdCard({
          'card_goto': 'ad_web_s',
          'ad_info': {'is_ad': true, 'creative_id': 123},
        }),
        isTrue,
      );
      expect(
        AppRcmdFilter.isAdCard({
          'card_goto': 'av',
          'ad_info': {'is_ad': true},
        }),
        isTrue,
      );
      expect(
        AppRcmdFilter.isAdCard({
          'card_goto': 'av',
          'ad_info': {'creative_id': 123},
        }),
        isTrue,
      );
      expect(
        AppRcmdFilter.isAdCard({'card_goto': 'ad_av'}),
        isTrue,
      );
    });
  });
}
