import 'package:PiliPlus/common/widgets/icon/custom_icons.dart';
import 'package:PiliPlus/common/widgets/stateful_builder.dart';
import 'package:PiliPlus/models/common/account_type.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/accounts/api_type.dart';
import 'package:PiliPlus/utils/buvid_import.dart';
import 'package:PiliPlus/utils/login_utils.dart';
import 'package:flutter/services.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide StatefulBuilder;

List<SettingsModel> get privacySettings => [
  NormalModel(
    onTap: (context, setState) => Get.toNamed('/blackListPage'),
    title: '黑名单管理',
    subtitle: '已拉黑用户',
    leading: const Icon(Icons.block),
  ),
  const NormalModel(
    title: 'buvid设置',
    leading: Icon(CustomIcons.identifier_circle),
    onTap: _showBuvidDialog,
  ),
  NormalModel(
    onTap: (context, setState) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('账号模式详情'),
          content: SelectionArea(
            child: SingleChildScrollView(
              child: _getAccountDetail(context),
            ),
          ),
          actions: [
            TextButton(
              onPressed: Get.back,
              child: const Text('确认'),
            ),
          ],
        ),
      );
    },
    leading: const Icon(Icons.flag_outlined),
    title: '了解账号模式',
    subtitle: '查看各个账号模式作用的API列表',
  ),
];

Widget _getAccountDetail(BuildContext context) {
  final children = <Widget>[];
  final theme = TextTheme.of(context);
  for (final i in AccountType.values) {
    final url = ApiType.apiTypeSet[i];
    if (url == null) continue;

    children
      ..add(Center(child: Text(i.title, style: theme.titleMedium)))
      ..add(Text(url.join('\n')));
  }
  return Column(
    spacing: 8,
    mainAxisSize: .min,
    crossAxisAlignment: .start,
    children: children,
  );
}

void _showBuvidDialog(BuildContext context, VoidCallback setState) {
  final filter = [
    FilteringTextInputFormatter.allow(
      RegExp(r"[a-zA-Z\d+/=_\-]+"),
    ),
  ];
  final controllers = [
    (
      AnonymousAccount(),
      TextEditingController(text: AnonymousAccount().buvid),
    ),
    ...Accounts.account.values.map(
      (i) => (i, TextEditingController(text: i.buvid)),
    ),
  ];
  showDialog<bool>(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      return StatefulBuilder(
        onDispose: () {
          for (var (_, ctr) in controllers) {
            ctr.dispose();
          }
          controllers.clear();
        },
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('buvid'),
          content: SingleChildScrollView(
            child: Column(
              spacing: 8,
              mainAxisSize: .min,
              children: [
                Text(
                  '官方 App 设置 → 关于哔哩哔哩 → 网络诊断 → 开始诊断 → 复制诊断结果，'
                  '再点下方「从剪贴板填入」。只读取诊断文本里的 Buvid 行。',
                  style: theme.textTheme.bodySmall,
                ),
                ...controllers.map(
                  (i) => TextField(
                    controller: i.$2,
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: 'mid: ${i.$1.mid}',
                      labelStyle: theme.textTheme.titleMedium,
                      suffixIcon: IconButton(
                        onPressed: () => i.$2.text = LoginUtils.generateBuvid(),
                        iconSize: 24,
                        tooltip: '随机',
                        icon: const Icon(Icons.casino_outlined),
                      ),
                    ),
                    inputFormatters: filter,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final data = await Clipboard.getData(Clipboard.kTextPlain);
                final buvid = BuvidImport.parse(data?.text ?? '');
                if (buvid == null) {
                  SmartDialog.showToast('未在剪贴板中找到诊断文本里的 Buvid');
                  return;
                }
                final recommend = Accounts.get(AccountType.recommend);
                (Account, TextEditingController)? entry;
                for (final item in controllers) {
                  if (item.$1.mid == recommend.mid &&
                      item.$1.isLogin == recommend.isLogin) {
                    entry = item;
                    break;
                  }
                }
                if (entry == null) {
                  SmartDialog.showToast('未找到当前推荐账号对应的输入框');
                  return;
                }
                entry.$2.text = buvid;
                setDialogState(() {});
                SmartDialog.showToast('已填入推荐账号，点击确定保存');
              },
              child: const Text('从剪贴板填入'),
            ),
            TextButton(
              onPressed: Get.back,
              child: Text(
                '取消',
                style: TextStyle(color: theme.colorScheme.outline),
              ),
            ),
            TextButton(
              onPressed: () {
                Get.back();
                for (var (account, ctr) in controllers) {
                  if (ctr.text case final text when text.isNotEmpty) {
                    account.buvid = text;
                  }
                }
              },
              child: const Text('确定'),
            ),
          ],
        ),
      );
    },
  );
}
