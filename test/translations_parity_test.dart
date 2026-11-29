import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Los cuatro diccionarios tienen exactamente las mismas claves: una que falte en un idioma se vería como la clave cruda.
Set<String> _keysOf(Object? node, [String prefix = '']) {
  if (node is Map<String, dynamic>) {
    return {
      for (final entry in node.entries) ..._keysOf(entry.value, prefix.isEmpty ? entry.key : '$prefix.${entry.key}'),
    };
  }
  return {prefix};
}

void main() {
  const languages = ['es', 'en', 'fr', 'de'];

  final keysByLanguage = {
    for (final language in languages)
      language: _keysOf(jsonDecode(File('assets/translations/$language.json').readAsStringSync())),
  };

  for (final language in languages.skip(1)) {
    test('$language tiene las mismas claves que es', () {
      final spanish = keysByLanguage['es']!;
      final other = keysByLanguage[language]!;

      expect(spanish.difference(other), isEmpty, reason: 'faltan en $language');
      expect(other.difference(spanish), isEmpty, reason: 'sobran en $language');
    });
  }

  test('las claves de las pantallas nuevas existen', () {
    const needed = [
      'account.change_password.title',
      'account.delete.warning',
      'account.errors.INCORRECT_PASSWORD',
      'verify_email.title',
      'join_team.errors.JOIN_CODE_NOT_FOUND',
      'join_team.errors.EMAIL_NOT_VERIFIED',
      'invitations.errors.EMAIL_NOT_VERIFIED',
      'mobile.events.search_hint',
      'mobile.matches.pick_event',
      'match_detail.share_result',
      'rankings.my_stats.title',
      'rankings.scope_team',
      'event_rules.title',
      'event_rules.tiebreaker.GOAL_DIFFERENCE',
      'mobile.teams.leave_title',
      'mobile.profile.section_team',
      'mobile.profile.stats_caption',
      'common.cancel',
      'leagues.match_status_scheduled',
      'match_row.final',
      'attendance_block.question',
      'attendance_block.no',
      'attendance_block.confirmed_title',
      'attendance_block.declined_title',
      'attendance_block.team_going',
      'attendance_block.change',
      'match_ticket.title',
      'match_ticket.countdown',
      'match_ticket.days_hours',
      'match_ticket.hours_minutes',
      'match_ticket.minutes',
      'match_timeline.sub_in',
      'match_timeline.sub_out',
      'form_chip.win',
      'form_chip.draw',
      'form_chip.loss',
      'form_chip.last_five',
      // El rediseño «Cancha»: Torneos, detalle de torneo, Equipo, complejos, Perfil y acceso.
      'mobile.events.search_label',
      'mobile.events.starts_on',
      'mobile.events.ended_on',
      'leagues.hero_title',
      'leagues.detail_tab_summary',
      'leagues.detail_tab_leaders',
      'leagues.summary_next_matches',
      'leagues.summary_see_matches',
      'leagues.summary_teams_count',
      'leagues.standings_zone_legend',
      'rankings.your_rank',
      'mobile.teams.squad_tab',
      'mobile.teams.performance_tab',
      'mobile.teams.captain_line',
      'mobile.teams.you_captain',
      'mobile.teams.you_tag',
      'reports.balance_title',
      'reports.streak_and_discipline',
      'mobile.courts.busy_count',
      'mobile.courts.day_bar_label',
      'mobile.courts.day_bar_legend',
      'mobile.profile.section_numbers',
      'mobile.profile.section_data',
      'mobile.profile.missing',
      'mobile.profile.theme',
      'mobile.profile.theme_light',
      'mobile.profile.theme_dark',
      'mobile.profile.theme_system',
      'mobile.profile.birth_notice_title',
      'mobile.profile.birth_notice_text',
      'mobile.profile.birth_notice_action',
    ];

    for (final key in needed) {
      expect(keysByLanguage['es'], contains(key), reason: key);
    }
  });
}
