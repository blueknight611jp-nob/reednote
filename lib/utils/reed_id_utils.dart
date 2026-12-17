import 'package:flutter/material.dart';

typedef StockTabJumpCallback = void Function(BuildContext context, int tabIndex, String targetId);

class ReedIdUtils {
  /// 素材ストック管理の指定タブへ遷移するためのグローバルハンドラ
  static StockTabJumpCallback? onNavigateToStock;
  /// ダミー（初期購入・スキップ工程等）のIDパーツかどうかを判定する
  /// 例: P00, T00, G00, S00, 00 など、数値部分が0のもの
  static bool isDummyPart(String part) {
    final trimmed = part.trim();
    return RegExp(r'^[A-Za-z]*0+$').hasMatch(trimmed);
  }

  /// ID文字列をパーツごとに分解して、クリック可能なリンク風ウィジェットにする
  static Widget buildClickableIdParts(
    BuildContext context,
    String fullId,
    TabController? tabController, {
    Function(int tabIndex, String targetId)? onJumpAndHighlight,
  }) {
    // カッコや余分な文字を取り除き、ハイフンや空白で分割
    final cleanId = fullId.replaceAll(RegExp(r'[()]'), '');
    final parts = cleanId
        .split(RegExp(r'[-\s]+'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    return Wrap(
      spacing: 4,
      runSpacing: 2,
      children: parts.map((part) {
        final dummy = isDummyPart(part);
        return InkWell(
          onTap: () => handleIdPartTap(
            context,
            part,
            tabController,
            onJumpAndHighlight: onJumpAndHighlight,
          ),
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
            child: Text(
              part,
              style: TextStyle(
                color: dummy ? Colors.grey.shade600 : Colors.blue.shade700,
                decoration: dummy ? TextDecoration.none : TextDecoration.underline,
                fontWeight: dummy ? FontWeight.normal : FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// パーツの文字列からジャンプ先のタブインデックスとタブ名を判定
  /// 戻り値: (targetIndex, targetTabName)
  /// 対象外・ダミーの場合は targetIndex = -1
  static (int, String) getTargetTab(String part) {
    final trimmed = part.trim();
    if (isDummyPart(trimmed)) {
      return (-1, '');
    }

    // 1. 舟形(S) (例: S02, S1)
    if (RegExp(r'^[Ss]\d+$').hasMatch(trimmed)) {
      return (3, '舟形(S)');
    }
    // 2. カマボコ(G) (例: G05, G1)
    if (RegExp(r'^[Gg]\d+$').hasMatch(trimmed)) {
      return (2, 'カマボコ(G)');
    }
    // 3. 半カマボコ(P) (例: P01, P1)
    if (RegExp(r'^[Pp]\d+$').hasMatch(trimmed)) {
      return (1, '半カマボコ(P)');
    }
    // 4. 丸材(T) (例: T01, T1)
    if (RegExp(r'^[Tt]\d+$').hasMatch(trimmed)) {
      return (0, '丸材(T)');
    }
    // 5. チューブ(Hülse / Staple)
    // H01などの表記、またはChiarugi, Guercio, Rigotti, Loree, Stapleなどのチューブ情報
    final lower = trimmed.toLowerCase();
    if (RegExp(r'^[Hh]\d+$').hasMatch(trimmed) ||
        lower.contains('chiarugi') ||
        lower.contains('guercio') ||
        lower.contains('rigotti') ||
        lower.contains('loree') ||
        lower.contains('staple')) {
      return (4, 'チューブ(Staple)');
    }

    // 6. 糸巻き(W)
    if (RegExp(r'^[Ww]\d+$').hasMatch(trimmed)) {
      return (5, '糸巻き');
    }

    return (-1, '');
  }

  /// パーツがタップされたときのタブ切り替え処理
  static void handleIdPartTap(
    BuildContext context,
    String part,
    TabController? tabController, {
    Function(int tabIndex, String targetId)? onJumpAndHighlight,
  }) {
    final trimmed = part.trim();

    // ダミーパーツ（P00, T00など）の場合は移動しない
    if (isDummyPart(trimmed)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('「$trimmed」はスキップ工程のダミーデータのため移動しません'),
          duration: const Duration(seconds: 1),
        ),
      );
      return;
    }

    final (targetIndex, targetTabName) = getTargetTab(trimmed);

    if (targetIndex != -1) {
      if (onJumpAndHighlight != null) {
        // 同一ページ内でコールバックが渡されている場合
        onJumpAndHighlight(targetIndex, trimmed);
      } else if (tabController != null) {
        // TabControllerがある場合
        tabController.animateTo(targetIndex);
      } else {
        // リード管理ページや詳細ページから素材ストック管理へジャンプする場合
        if (Navigator.canPop(context)) {
          Navigator.popUntil(context, (r) => r.isFirst);
        }
        onNavigateToStock?.call(context, targetIndex, trimmed);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('「$trimmed」から $targetTabName タブへ移動しました'),
          duration: const Duration(seconds: 1),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('IDパーツ: $trimmed'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }
}
