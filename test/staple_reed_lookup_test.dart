import 'package:flutter_test/flutter_test.dart';
import 'package:reednote/models.dart';
import 'package:reednote/utils/staple_reed_lookup.dart';

void main() {
  group('StapleReedLookup Tests', () {
    test('stapleId完全一致でWorkReedが見つかる', () {
      final staple = StapleStock(
        id: 'Staple_1',
        model: 'Chiarugi 2',
        length: '46',
        mark: 'a',
        status: StapleStatus.tied,
      );
      final workReed = WorkReed(
        id: 'Chiarugi2a-S01',
        stapleId: 'Staple_1',
        shapedCode: 'S01',
        shapedTitle: 'Rig2506S',
        tiedDate: '2026-11-01',
        totalLength: 73.0,
        cuttingLength: '71.0',
        qualityLevel: 2,
        logs: [],
      );

      final result = StapleReedLookup.findLinkedReed(
        staple: staple,
        workReeds: [workReed],
        tiedStocks: const [],
      );

      expect(result.hasMatch, isTrue);
      expect(result.workReed, equals(workReed));
      expect(result.tiedStock, isNull);
    });

    test('TiedStockのid経由でWorkReedが見つかる', () {
      final staple = StapleStock(
        id: 'Staple_2',
        model: 'Guercio',
        length: '46',
        mark: 'b',
        status: StapleStatus.tied,
      );
      final tied = TiedStock(
        id: 'Guerciob-S02',
        stapleId: 'Staple_2',
        shapedCode: 'S02',
        shapedTitle: 'Gon2506S',
        tiedDate: '2026-11-02',
        totalLength: 73.0,
      );
      final workReed = WorkReed(
        id: 'Guerciob-S02',
        stapleId: 'legacy_mismatch',
        shapedCode: 'S02',
        shapedTitle: 'Gon2506S',
        tiedDate: '2026-11-02',
        totalLength: 73.0,
        cuttingLength: '71.0',
        qualityLevel: 1,
        logs: [],
      );

      final result = StapleReedLookup.findLinkedReed(
        staple: staple,
        workReeds: [workReed],
        tiedStocks: [tied],
      );

      expect(result.workReed, equals(workReed));
      expect(result.tiedStock, equals(tied));
    });

    test('生成ID形式(モデル+長さ+マーク)でWorkReedが見つかる', () {
      final staple = StapleStock(
        id: 'Staple_3',
        model: 'Chiarugi 2',
        length: '46',
        mark: 'c',
        status: StapleStatus.tied,
      );
      final workReed = WorkReed(
        id: 'work_3',
        stapleId: 'Chiarugi246c',
        shapedCode: 'S03',
        shapedTitle: 'Rig2506S',
        tiedDate: '2026-11-03',
        totalLength: 73.0,
        cuttingLength: '71.0',
        qualityLevel: 3,
        logs: [],
      );

      final result = StapleReedLookup.findLinkedReed(
        staple: staple,
        workReeds: [workReed],
        tiedStocks: const [],
      );

      expect(result.workReed, equals(workReed));
    });

    test('WorkReed未登録の場合はTiedStockのみ返却される', () {
      final staple = StapleStock(
        id: 'Staple_4',
        model: 'Loree',
        length: '47',
        mark: 'd',
        status: StapleStatus.tied,
      );
      final tied = TiedStock(
        id: 'Loreed-S04',
        stapleId: 'Staple_4',
        shapedCode: 'S04',
        shapedTitle: 'Rig2506S',
        tiedDate: '2026-11-04',
        totalLength: 73.0,
      );

      final result = StapleReedLookup.findLinkedReed(
        staple: staple,
        workReeds: const [],
        tiedStocks: [tied],
      );

      expect(result.hasMatch, isTrue);
      expect(result.workReed, isNull);
      expect(result.tiedStock, equals(tied));
    });

    test('紐づくリードが無い場合はhasMatchがfalseになる', () {
      final staple = StapleStock(
        id: 'Staple_5',
        model: 'Rigotti',
        length: '46',
        mark: '',
        status: StapleStatus.tied,
      );
      final otherReed = WorkReed(
        id: 'other',
        stapleId: 'Rigotti46',
        shapedCode: 'S05',
        shapedTitle: 'Rig2506S',
        tiedDate: '2026-11-05',
        totalLength: 73.0,
        cuttingLength: '71.0',
        qualityLevel: 1,
        logs: [],
      );

      final result = StapleReedLookup.findLinkedReed(
        staple: staple,
        workReeds: [otherReed],
        tiedStocks: const [],
      );

      expect(result.hasMatch, isFalse);
      expect(result.workReed, isNull);
      expect(result.tiedStock, isNull);
    });
  });
}
