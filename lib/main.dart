import 'package:flutter/material.dart';
import 'pages/adjustment_work_page.dart';
import 'pages/stock_management_page.dart';
import 'utils/reed_id_utils.dart';

void main() {
  runApp(const ReedNoteApp());
}

class ReedNoteApp extends StatelessWidget {
  const ReedNoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReedNote',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber.shade800,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const MainRootPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ==========================================
// 2ページ構成を管理するルート画面
// ==========================================
class MainRootPage extends StatefulWidget {
  const MainRootPage({super.key});

  static _MainRootPageState? _activeState;

  static void switchPage(BuildContext context, int index) {
    final state = context.findAncestorStateOfType<_MainRootPageState>() ?? _activeState;
    state?.setPage(index);
  }

  /// リード管理・調整ページのデータを再読み込みする
  static void reloadWorkPage(BuildContext context) {
    final state = context.findAncestorStateOfType<_MainRootPageState>() ?? _activeState;
    state?.reloadWorkPage();
  }

  /// 素材ストック管理の指定タブへジャンプし、対象IDをハイライトする
  static void jumpToStockTab(BuildContext context, int tabIndex, String targetId) {
    final state = context.findAncestorStateOfType<_MainRootPageState>() ?? _activeState;
    state?.jumpToStockTab(tabIndex, targetId);
  }

  @override
  State<MainRootPage> createState() => _MainRootPageState();
}

class _MainRootPageState extends State<MainRootPage> {
  int _currentIndex = 0; // 0: 削り・調整 (メイン), 1: 素材ストック管理
  final GlobalKey<AdjustmentWorkPageState> _adjustmentWorkKey =
      GlobalKey<AdjustmentWorkPageState>();
  final GlobalKey<MainStockNavigationPageState> _stockNavigationKey =
      GlobalKey<MainStockNavigationPageState>();

  @override
  void initState() {
    super.initState();
    MainRootPage._activeState = this;
    ReedIdUtils.onNavigateToStock = MainRootPage.jumpToStockTab;
  }

  @override
  void dispose() {
    if (MainRootPage._activeState == this) {
      MainRootPage._activeState = null;
    }
    super.dispose();
  }

  void setPage(int index) {
    setState(() {
      _currentIndex = index;
    });
    _reloadPageData(index);
  }

  void reloadWorkPage() {
    _adjustmentWorkKey.currentState?.reload();
  }

  void _reloadPageData(int index) {
    if (index == 0) {
      _adjustmentWorkKey.currentState?.reload();
    } else if (index == 1) {
      _stockNavigationKey.currentState?.reload();
    }
  }

  void jumpToStockTab(int tabIndex, String targetId) {
    setState(() {
      _currentIndex = 1; // 2. 素材ストック管理タブに切り替え
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _stockNavigationKey.currentState?.reload();
      _stockNavigationKey.currentState?.jumpAndHighlight(tabIndex, targetId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          AdjustmentWorkPage(key: _adjustmentWorkKey),
          MainStockNavigationPage(key: _stockNavigationKey),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setPage(index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.edit_note),
            selectedIcon: Icon(Icons.edit_note, color: Colors.amber),
            label: '1. リード管理・調整',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2, color: Colors.amber),
            label: '2. 素材ストック管理',
          ),
        ],
      ),
    );
  }
}