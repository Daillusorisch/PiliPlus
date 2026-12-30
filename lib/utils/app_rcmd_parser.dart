import 'package:PiliPlus/models/home/rcmd/result.dart';
import 'package:PiliPlus/utils/utils.dart';

/// App 推荐流单卡解析。结构不符合预期的卡片会被跳过，而不是让整页加载失败。
abstract final class AppRcmdParser {
  static RcmdVideoItemAppModel? tryParse(dynamic item) {
    if (item is! Map) return null;
    try {
      return RcmdVideoItemAppModel.fromJson(Map<String, dynamic>.from(item));
    } catch (e, s) {
      Utils.reportError(e, s);
      return null;
    }
  }
}
