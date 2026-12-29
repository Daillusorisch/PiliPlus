/// 从官方 App「网络诊断」复制的文本中提取 BUVID。
abstract final class BuvidImport {
  static final RegExp _pattern = RegExp(
    r'^[ \t]*buvid[ \t]*[:：][ \t]*([A-Za-z0-9+/=_-]+)',
    caseSensitive: false,
    multiLine: true,
  );

  /// 官方 App 的诊断输出带 `Buvid：...`（中文冒号）或 `Buvid:...`。
  /// 匹配失败返回 null，不修改任何账号设置。
  static String? parse(String text) => _pattern.firstMatch(text)?.group(1);
}
