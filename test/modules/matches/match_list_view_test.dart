import 'package:flutter_test/flutter_test.dart';
import 'package:sport_platform/shared/enums/match_status.dart';
import 'package:sport_platform/modules/matches/domain/match_list_view.dart';

import '../../support/builders.dart';

void main() {
  final now = DateTime(2026, 11, 25, 12);

  final live = matchOf(id: 'vivo', date: DateTime(2026, 11, 25, 11), status: MatchStatus.inProgress);
  final soon = matchOf(id: 'pronto', date: DateTime(2026, 11, 26, 16));
  final later = matchOf(id: 'despues', date: DateTime(2026, 11, 28, 10));
  final sameDayAsSoon = matchOf(id: 'mismo-dia', date: DateTime(2026, 11, 26, 18));
  final playedRecently = matchOf(id: 'reciente', date: DateTime(2026, 11, 20), status: MatchStatus.finished, homeScore: 2, awayScore: 1);
  final playedLongAgo = matchOf(id: 'antiguo', date: DateTime(2026, 11, 10), status: MatchStatus.finished, homeScore: 0, awayScore: 0);
  final cancelled = matchOf(id: 'cancelado', date: DateTime(2026, 11, 27), status: MatchStatus.cancelled);

  final all = [later, playedLongAgo, live, soon, cancelled, sameDayAsSoon, playedRecently];

  group('countMatchesByFilter', () {
    test('cuenta lo que daría cada ficha', () {
      final counts = countMatchesByFilter(all, now);

      // Próximos: el que está en vivo y los tres por jugar (el cancelado no cuenta).
      expect(counts[MatchListFilter.upcoming], 4);
      expect(counts[MatchListFilter.results], 2);
      expect(counts[MatchListFilter.all], all.length);
    });

    test('sin partidos todas las fichas dan cero', () {
      expect(countMatchesByFilter(const [], now).values, everyElement(0));
    });
  });

  group('buildMatchListView', () {
    test('«Próximos» sube el partido en vivo arriba y agrupa los demás por día, del más cercano al más lejano', () {
      final view = buildMatchListView(all, MatchListFilter.upcoming, now);

      expect(view.live.map((match) => match.id), ['vivo']);
      expect(view.groups.map((group) => group.matches.map((match) => match.id).toList()), [
        ['pronto', 'mismo-dia'],
        ['despues'],
      ]);
    });

    test('«Resultados» va del más reciente al más antiguo y no repite uno en vivo', () {
      final view = buildMatchListView(all, MatchListFilter.results, now);

      expect(view.live, isEmpty);
      expect(view.groups.expand((group) => group.matches).map((match) => match.id), ['reciente', 'antiguo']);
    });

    test('«Todos» sigue el calendario, del más antiguo al más nuevo', () {
      final view = buildMatchListView(all, MatchListFilter.all, now);

      final ids = [...view.live, ...view.groups.expand((group) => group.matches)].map((match) => match.id).toSet();
      expect(ids, all.map((match) => match.id).toSet());
      expect(view.groups.first.matches.first.id, 'antiguo');
    });

    test('sin partidos la vista está vacía', () {
      expect(buildMatchListView(const [], MatchListFilter.all, now).isEmpty, isTrue);
    });
  });
}
