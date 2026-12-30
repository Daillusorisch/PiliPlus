import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/common/rcmd_source.dart';
import 'package:PiliPlus/pages/common/common_controller.dart'
    show RefreshImplMixin;
import 'package:PiliPlus/pages/common/common_list_controller.dart';
import 'package:PiliPlus/utils/extension/scroll_controller_ext.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';

class RcmdController extends CommonListController with RefreshImplMixin {
  late bool enableSaveLastData = Pref.enableSaveLastData;

  /// 可在设置页切换后立即生效，无需重启
  RcmdSource rcmdSource = Pref.rcmdSource;

  int? lastRefreshAt;
  late bool savedRcmdTip = Pref.savedRcmdTip;

  // App 源专用状态：idx 是请求游标（官方取当前列表首卡的 idx），
  // flush 为官方 PegasusFlush 值（0 首次进入 / 6 下拉刷新 / 8 加载更多）。
  int _appIdx = 0;
  int _appFlush = 0;
  bool _appReset = false;

  @override
  bool get isEnd => false;

  @override
  void onInit() {
    super.onInit();
    page = 0;
    _appIdx = 0;
    _appFlush = 0;
    _appReset = false;
    queryData();
  }

  @override
  Future<LoadingState> customGetData() {
    return switch (rcmdSource) {
      RcmdSource.app => _queryAppRcmd(),
      // 桌面端：与官方 Windows 客户端一致，每次请求 30 条
      RcmdSource.desktop => VideoHttp.rcmdVideoList(
        freshIdx: page,
        ps: 30,
        desktop: true,
      ),
      RcmdSource.web => VideoHttp.rcmdVideoList(freshIdx: page, ps: 20),
    };
  }

  Future<LoadingState> _queryAppRcmd() async {
    final res = await VideoHttp.rcmdVideoListApp(
      idx: _appIdx,
      flush: _appFlush,
    );
    if (_appFlush != 8) {
      if (res case Success(:final response) when response.isNotEmpty) {
        _appIdx = response.first.topIdx ?? response.first.idx ?? _appIdx;
      }
    }
    return res;
  }

  @override
  Future<void> queryData([bool isRefresh = true]) async {
    if (!isRefresh && rcmdSource == RcmdSource.app) {
      _appFlush = 8;
    }
    try {
      await super.queryData(isRefresh);
    } catch (e, s) {
      if (isRefresh) {
        loadingState.value = Error(e.toString());
      }
      Utils.reportError(e, s);
    }
  }

  @override
  bool handleError(String? errMsg) {
    if (enableSaveLastData) {
      SmartDialog.showToast(errMsg ?? '推荐加载失败，请稍后重试');
    }
    return enableSaveLastData;
  }

  @override
  void handleListResponse(List dataList) {
    if (enableSaveLastData && page == 0) {
      if (loadingState.value case Success(:final response)) {
        if (response != null && response.isNotEmpty) {
          if (savedRcmdTip) {
            lastRefreshAt = dataList.length;
          }
          if (response.length > 200) {
            dataList.addAll(response.take(50));
          } else {
            dataList.addAll(response);
          }
        }
      }
    }
  }

  @override
  Future<void> onRefresh() {
    if (rcmdSource == RcmdSource.app) {
      _appFlush = _appReset ? 0 : 6;
    }
    _appReset = false;
    page = 0;
    isEnd = false;
    return queryData();
  }

  @override
  Future<void> onReload() {
    _appReset = true;
    _appIdx = 0;
    _appFlush = 0;
    return super.onReload();
  }

  void toTopAndRefresh() {
    scrollController.jumpToTop();
    showRefresh();
  }
}
