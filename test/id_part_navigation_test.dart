import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reednote/utils/reed_id_utils.dart';

void main() {
  group('ReedIdUtils - IDパーツ判定とダミー検出テスト', () {
    test('isDummyPart: 00やスキップ工程の判定', () {
      expect(ReedIdUtils.isDummyPart('P00'), isTrue);
      expect(ReedIdUtils.isDummyPart('T00'), isTrue);
      expect(ReedIdUtils.isDummyPart('G00'), isTrue);
      expect(ReedIdUtils.isDummyPart('S00'), isTrue);
      expect(ReedIdUtils.isDummyPart('00'), isTrue);
      expect(ReedIdUtils.isDummyPart('P0'), isTrue);

      expect(ReedIdUtils.isDummyPart('S02'), isFalse);
      expect(ReedIdUtils.isDummyPart('G05'), isFalse);
      expect(ReedIdUtils.isDummyPart('P01'), isFalse);
      expect(ReedIdUtils.isDummyPart('T01'), isFalse);
      expect(ReedIdUtils.isDummyPart('Guerciod12g'), isFalse);
      expect(ReedIdUtils.isDummyPart('Riog2406'), isFalse);
    });

    test('getTargetTab: 舟形(S02)は tab 3 (舟形(S)) に正しくマッピングされる', () {
      final (index, name) = ReedIdUtils.getTargetTab('S02');
      expect(index, equals(3));
      expect(name, equals('舟形(S)'));
    });

    test('getTargetTab: カマボコ(G05)は tab 2 (カマボコ(G)) に正しくマッピングされる', () {
      final (index, name) = ReedIdUtils.getTargetTab('G05');
      expect(index, equals(2));
      expect(name, equals('カマボコ(G)'));
    });

    test('getTargetTab: 半カマボコ(P01)は tab 1, 丸材(T01)は tab 0', () {
      expect(ReedIdUtils.getTargetTab('P01').$1, equals(1));
      expect(ReedIdUtils.getTargetTab('T01').$1, equals(0));
    });

    test('getTargetTab: ダミーの P00, T00, G00 は -1 を返し移動しない', () {
      expect(ReedIdUtils.getTargetTab('P00').$1, equals(-1));
      expect(ReedIdUtils.getTargetTab('T00').$1, equals(-1));
      expect(ReedIdUtils.getTargetTab('G00').$1, equals(-1));
      expect(ReedIdUtils.getTargetTab('S00').$1, equals(-1));
    });

    test('getTargetTab: チューブ・Stapleのパーツ判定', () {
      expect(ReedIdUtils.getTargetTab('Guerciod12g').$1, equals(4));
      expect(ReedIdUtils.getTargetTab('Chiarugi246v').$1, equals(4));
      expect(ReedIdUtils.getTargetTab('H01').$1, equals(4));
    });
  });

  group('ReedIdUtils - UI・タップ動作テスト', () {
    testWidgets('空白区切り・ハイフン区切りのIDパーツが正しく描画され、タップ時に適切に処理される', (tester) async {
      int jumpedTab = -1;
      String jumpedTarget = '';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ReedIdUtils.buildClickableIdParts(
                  context,
                  'Guerciod12g S02 G05 P00 T00 Riog2406',
                  null,
                  onJumpAndHighlight: (tabIndex, targetId) {
                    jumpedTab = tabIndex;
                    jumpedTarget = targetId;
                  },
                );
              },
            ),
          ),
        ),
      );

      // S02, G05, P00, T00 などの各パーツが描画されていることを確認
      expect(find.text('S02'), findsOneWidget);
      expect(find.text('G05'), findsOneWidget);
      expect(find.text('P00'), findsOneWidget);
      expect(find.text('T00'), findsOneWidget);
      expect(find.text('Guerciod12g'), findsOneWidget);

      // S02 をタップ -> tab 3 (舟形) へジャンプすること
      await tester.tap(find.text('S02'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(jumpedTab, equals(3));
      expect(jumpedTarget, equals('S02'));
      expect(find.text('「S02」から 舟形(S) タブへ移動しました'), findsOneWidget);

      // スナックバーの消滅を待つ
      await tester.pump(const Duration(seconds: 2));

      // ダミー P00 をタップ -> ジャンプ処理は呼ばれず、ダミー用スナックバーが表示されること
      jumpedTab = -1;
      jumpedTarget = '';
      await tester.tap(find.text('P00'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(jumpedTab, equals(-1));
      expect(jumpedTarget, equals(''));
      expect(find.text('「P00」はスキップ工程のダミーデータのため移動しません'), findsOneWidget);
    });

    testWidgets('onNavigateToStock: リード管理画面から素材ストック管理画面への遷移コールバックが呼ばれる', (tester) async {
      int navigatedTab = -1;
      String navigatedTarget = '';

      ReedIdUtils.onNavigateToStock = (context, tabIndex, targetId) {
        navigatedTab = tabIndex;
        navigatedTarget = targetId;
      };

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                // tabController も onJumpAndHighlight も渡さない（AdjustmentWorkPageのCardの状況）
                return ReedIdUtils.buildClickableIdParts(
                  context,
                  'Guerciod12g-S02-G05-P00-T00-Riog2406',
                  null,
                );
              },
            ),
          ),
        ),
      );

      // S02 をタップ
      await tester.tap(find.text('S02'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(navigatedTab, equals(3));
      expect(navigatedTarget, equals('S02'));
      expect(find.text('「S02」から 舟形(S) タブへ移動しました'), findsOneWidget);

      // スナックバー消滅待ち
      await tester.pump(const Duration(seconds: 2));

      // G05 をタップ
      navigatedTab = -1;
      navigatedTarget = '';
      await tester.tap(find.text('G05'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(navigatedTab, equals(2));
      expect(navigatedTarget, equals('G05'));
      expect(find.text('「G05」から カマボコ(G) タブへ移動しました'), findsOneWidget);

      // 後片付け
      ReedIdUtils.onNavigateToStock = null;
    });
  });
}
