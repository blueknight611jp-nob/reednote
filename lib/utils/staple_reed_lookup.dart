import '../models.dart';

class StapleReedMatch {
  final WorkReed? workReed;
  final TiedStock? tiedStock;

  const StapleReedMatch({this.workReed, this.tiedStock});

  bool get hasMatch => workReed != null || tiedStock != null;
}

class StapleReedLookup {
  /// チューブ (StapleStock) に紐づくリード (WorkReed または TiedStock) を検索する
  static StapleReedMatch findLinkedReed({
    required StapleStock staple,
    required List<WorkReed> workReeds,
    required List<TiedStock> tiedStocks,
  }) {
    final tied = _firstWhereOrNull(
      tiedStocks,
      (t) => t.stapleId == staple.id,
    );

    // 1. stapleId の完全一致で WorkReed を検索
    WorkReed? workReed = _firstWhereOrNull(
      workReeds,
      (r) => r.stapleId == staple.id,
    );

    // 2. 紐づく TiedStock の id と一致する WorkReed を検索
    if (workReed == null && tied != null) {
      workReed = _firstWhereOrNull(
        workReeds,
        (r) => r.id == tied.id,
      );
    }

    // 3. 生成ID形式 (モデル+長さ+マーク) で WorkReed を検索
    if (workReed == null) {
      final legacyId = _legacyStapleId(staple);
      if (legacyId.isNotEmpty) {
        workReed = _firstWhereOrNull(
          workReeds,
          (r) => r.stapleId == legacyId,
        );
      }
    }

    if (workReed != null) {
      return StapleReedMatch(workReed: workReed, tiedStock: tied);
    }

    if (tied != null) {
      return StapleReedMatch(tiedStock: tied);
    }

    return const StapleReedMatch();
  }

  static String _legacyStapleId(StapleStock staple) {
    final cleanModel = staple.model.replaceAll(RegExp(r'\s+'), '');
    final cleanLength = staple.length.replaceAll(RegExp(r'[^0-9]'), '');
    final cleanMark = staple.mark.trim();
    if (cleanMark.isEmpty) return '';
    return '$cleanModel$cleanLength$cleanMark';
  }

  static T? _firstWhereOrNull<T>(Iterable<T> items, bool Function(T) test) {
    for (final item in items) {
      if (test(item)) return item;
    }
    return null;
  }
}
