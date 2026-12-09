import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/utils/app_logger.dart';
import 'package:sport_platform/modules/admin/shared/presentation/widgets/admin_form_sheet.dart';
import 'package:sport_platform/modules/admin/users/data/datasource/user_statistics_service.dart';
import 'package:sport_platform/modules/admin/users/data/models/admin_user_model.dart';
import 'package:sport_platform/modules/admin/users/data/models/user_statistics_model.dart';
import 'package:sport_platform/modules/admin/users/domain/user_rules.dart';
import 'package:sport_platform/modules/admin/users/domain/user_statistics_rules.dart';
import 'package:sport_platform/shared/widgets/sheet_handle.dart';

/// Las estadísticas del jugador de una cuenta: partidos, goles, asistencias, tarjetas y faltas de todos sus eventos. Una
/// cuenta que todavía no es jugador (o lo es de un equipo que quien mira no ve) no es un error: la hoja lo explica.
class UserStatisticsSheet extends StatefulWidget {
  static const int _columns = 3;
  static const double _tileAspectRatio = 1.05;

  final AdminUserModel user;
  final UserStatisticsService? service;

  const UserStatisticsSheet({super.key, required this.user, this.service});

  static Future<void> show(BuildContext context, AdminUserModel user) =>
      showAdminFormSheet<void>(context, builder: (_) => UserStatisticsSheet(user: user));

  @override
  State<UserStatisticsSheet> createState() => _UserStatisticsSheetState();
}

class _UserStatisticsSheetState extends State<UserStatisticsSheet> {
  late final UserStatisticsService _service = widget.service ?? UserStatisticsService();

  bool _isLoading = true;
  bool _hasFailed = false;
  UserStatisticsModel? _statistics;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _hasFailed = false;
    });
    try {
      final statistics = await _service.getByEmail(widget.user.email);
      if (mounted) setState(() => _statistics = statistics);
    } catch (error, stackTrace) {
      AppLogger.error('UserStatisticsSheet._load', error, stackTrace);
      if (mounted) setState(() => _hasFailed = true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final userName = buildUserFullName(widget.user);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.snug, AppSpacing.xl, AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(
              LocaleKeys.admin_users_statistics_title.tr(namedArgs: {'name': userName.isEmpty ? widget.user.email : userName}),
              style: AppTextStyles.sectionTitle.copyWith(color: palette.ink),
            ),
          ),
          _buildContent(),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: Text(LocaleKeys.admin_common_close.tr())),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Padding(padding: EdgeInsets.all(AppSpacing.xxxl), child: Center(child: CircularProgressIndicator()));
    }
    if (_hasFailed) return _message(LocaleKeys.admin_users_statistics_load_error.tr(), isError: true, onRetry: _load);
    final statistics = _statistics;
    if (statistics == null) return _message(LocaleKeys.admin_users_statistics_not_a_player.tr());
    return _buildStatistics(statistics);
  }

  Widget _buildStatistics(UserStatisticsModel statistics) {
    final palette = context.palette;
    final teamName = statistics.teamName;
    final hint = hasNoActivity(statistics.totals) ? LocaleKeys.admin_users_statistics_no_activity : LocaleKeys.admin_users_statistics_hint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (teamName != null && teamName.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(LocaleKeys.admin_users_statistics_team.tr(namedArgs: {'team': teamName}), style: AppTextStyles.body.copyWith(color: palette.ink2)),
          ),
        GridView.count(
          crossAxisCount: UserStatisticsSheet._columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: UserStatisticsSheet._tileAspectRatio,
          children: [for (final tile in buildStatisticTiles(statistics.totals)) _StatisticTile(tile: tile)],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(hint.tr(), style: AppTextStyles.caption.copyWith(color: palette.ink3)),
      ],
    );
  }

  Widget _message(String text, {bool isError = false, VoidCallback? onRetry}) {
    final palette = context.palette;
    return Column(
      children: [
        Text(text, textAlign: TextAlign.center, style: AppTextStyles.body.copyWith(color: isError ? palette.liveInk : palette.ink2)),
        if (onRetry != null)
          TextButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: Text(LocaleKeys.admin_common_retry.tr())),
      ],
    );
  }
}

/// Una cifra del jugador: el número grande, teñido de su tono, y debajo qué cuenta.
class _StatisticTile extends StatelessWidget {
  final UserStatisticTile tile;

  const _StatisticTile({required this.tile});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(color: palette.softOf(tile.key.tone), borderRadius: BorderRadius.circular(AppRadius.compact)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('${tile.value}', style: AppTextStyles.pageTitle.copyWith(color: palette.inkOf(tile.key.tone))),
          const SizedBox(height: AppSpacing.xs),
          Text(
            tile.key.labelKey.tr(),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.footnote.copyWith(color: palette.ink2),
          ),
        ],
      ),
    );
  }
}
