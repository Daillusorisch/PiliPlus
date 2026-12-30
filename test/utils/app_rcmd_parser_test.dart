import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/home/rcmd/result.dart';
import 'package:PiliPlus/pages/common/common_list_controller.dart';
import 'package:PiliPlus/utils/app_rcmd_parser.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:flutter_test/flutter_test.dart';

class _ThrowingController extends CommonListController<List<int>, int> {
  int calls = 0;

  @override
  Future<LoadingState<List<int>>> customGetData() async {
    calls++;
    if (calls == 1) throw StateError('boom');
    return const Success([1]);
  }
}

void main() {
  group('AppRcmdParser.tryParse', () {
    test('parses a normal video card', () {
      final item = AppRcmdParser.tryParse({
        'card_goto': 'av',
        'param': '117795383673621',
        'title': 'title',
        'cover': 'cover',
        'player_args': {'aid': 117795383673621, 'cid': 1, 'duration': 60},
        'args': {'up_id': 1, 'up_name': 'up'},
      });
      expect(item, isA<RcmdVideoItemAppModel>());
      expect(item!.title, 'title');
    });

    test('returns null instead of throwing for a malformed card', () {
      expect(AppRcmdParser.tryParse({'card_goto': 'av'}), isNull);
      expect(AppRcmdParser.tryParse('not a map'), isNull);
    });
  });

  test('genTraceId produces lowercase hex segments', () {
    final trace = IdUtils.genTraceId();
    expect(trace, matches(RegExp(r'^[0-9a-f]{32}:[0-9a-f]{16}:0:0$')));
  });

  test(
    'CommonListController resets isLoading when customGetData throws',
    () async {
      final controller = _ThrowingController();
      await expectLater(controller.queryData(), throwsStateError);
      expect(controller.isLoading, isFalse);
      await controller.queryData();
      expect(controller.calls, 2);
      expect(controller.isLoading, isFalse);
    },
  );
}
