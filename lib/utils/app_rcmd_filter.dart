/// App 推荐流（/x/v2/feed/index）的卡片过滤规则。
abstract final class AppRcmdFilter {
  /// 是否为真正的广告卡。
  ///
  /// 普通稿件也可能带 `ad_info` 占位对象（只有 is_ad_loc/resource/source 等，
  /// 没有 `is_ad`/`creative_id`），不能凭 `ad_info != null` 当广告过滤；
  /// 缺少 `can_play` 字段也不代表稿件不可播放（官方普通卡同样会缺该字段）。
  static bool isAdCard(dynamic item) {
    final cardGoto = item['card_goto'];
    final adInfo = item['ad_info'];
    return (cardGoto is String && cardGoto.startsWith('ad_')) ||
        (adInfo is Map &&
            (adInfo['is_ad'] == true ||
                adInfo['is_ad'] == 1 ||
                adInfo['creative_id'] != null));
  }
}
