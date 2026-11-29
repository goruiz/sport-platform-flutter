import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/modules/matches/data/models/match_model.dart';
import 'package:sport_platform/modules/matches/domain/match_dispute_rules.dart';
import 'package:sport_platform/shared/widgets/sheet_handle.dart';
import 'package:sport_platform/core/theme/app_palette.dart';

/// Envía el aviso. Devuelve la clave de traducción de lo que salió mal, o null si se envió.
typedef SendDispute = Future<String?> Function({
  required String reason,
  int? proposedHomeScore,
  int? proposedAwayScore,
});

/// El formulario del aviso: qué está mal y, si se sabe, cuál es el marcador correcto. Se cierra con `true` cuando el
/// aviso se envió.
class MatchResultDisputeSheet extends StatefulWidget {
  final MatchModel match;
  final String homeName;
  final String awayName;
  final SendDispute onSend;

  const MatchResultDisputeSheet({
    super.key,
    required this.match,
    required this.homeName,
    required this.awayName,
    required this.onSend,
  });

  static Future<bool?> show({
    required BuildContext context,
    required MatchModel match,
    required String homeName,
    required String awayName,
    required SendDispute onSend,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MatchResultDisputeSheet(match: match, homeName: homeName, awayName: awayName, onSend: onSend),
    );
  }

  @override
  State<MatchResultDisputeSheet> createState() => _MatchResultDisputeSheetState();
}

class _MatchResultDisputeSheetState extends State<MatchResultDisputeSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  final _homeScoreController = TextEditingController();
  final _awayScoreController = TextEditingController();

  bool _isSending = false;

  /// Lo que el marcador propuesto tiene mal, o lo que el backend rechazó; null si nada.
  String? _problemKey;

  @override
  void dispose() {
    _reasonController.dispose();
    _homeScoreController.dispose();
    _awayScoreController.dispose();
    super.dispose();
  }

  String? _validateReason(String? value) =>
      (value == null || value.trim().isEmpty) ? LocaleKeys.match_detail_dispute_errors_REASON_REQUIRED.tr() : null;

  String? _scoreProblemKey(ProposedScoreInput score) => switch (score.problem) {
        ProposedScoreProblem.incomplete => LocaleKeys.match_detail_dispute_errors_SCORE_INCOMPLETE,
        ProposedScoreProblem.invalid => LocaleKeys.match_detail_dispute_errors_INVALID_SCORE,
        null => null,
      };

  Future<void> _send() async {
    final score = readProposedScore(_homeScoreController.text, _awayScoreController.text);
    final scoreProblem = _scoreProblemKey(score);
    final isFormValid = _formKey.currentState!.validate();
    setState(() => _problemKey = scoreProblem);
    if (!isFormValid || scoreProblem != null) return;

    setState(() => _isSending = true);
    final backendProblem = await widget.onSend(
      reason: _reasonController.text.trim(),
      proposedHomeScore: score.homeScore,
      proposedAwayScore: score.awayScore,
    );
    if (!mounted) return;
    if (backendProblem == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _isSending = false;
      _problemKey = backendProblem;
    });
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final match = widget.match;
    return Container(
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      padding: EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl, AppSpacing.xxl + bottom),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SheetHandle(),
              const SizedBox(height: AppSpacing.xl),
              Text(LocaleKeys.match_detail_dispute_sheet_title.tr(), style: AppTextStyles.sectionTitle),
              const SizedBox(height: AppSpacing.tight),
              Text(
                LocaleKeys.match_detail_dispute_current_result.tr(
                  namedArgs: {
                    'home': widget.homeName,
                    'homeScore': '${match.homeScore}',
                    'awayScore': '${match.awayScore}',
                    'away': widget.awayName,
                  },
                ),
                style: AppTextStyles.bodyMuted.copyWith(color: context.palette.ink2),
              ),
              const SizedBox(height: AppSpacing.xl),
              TextFormField(
                controller: _reasonController,
                autofocus: true,
                enabled: !_isSending,
                minLines: 3,
                maxLines: 5,
                maxLength: disputeReasonMaxLength,
                textCapitalization: TextCapitalization.sentences,
                style: TextStyle(color: context.palette.ink),
                decoration: AppInputDecoration.standard(LocaleKeys.match_detail_dispute_reason_label.tr()).copyWith(
                  hintText: LocaleKeys.match_detail_dispute_reason_hint.tr(),
                  hintStyle: TextStyle(color: context.palette.ink2),
                  alignLabelWithHint: true,
                ),
                validator: _validateReason,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(LocaleKeys.match_detail_dispute_score_title.tr(), style: AppTextStyles.caption.copyWith(color: context.palette.ink3)),
              const SizedBox(height: AppSpacing.snug),
              Row(
                children: [
                  Expanded(child: _scoreField(_homeScoreController, widget.homeName)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: _scoreField(_awayScoreController, widget.awayName)),
                ],
              ),
              if (_problemKey != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(_problemKey!.tr(), style: TextStyle(color: context.palette.liveInk, fontSize: 13)),
              ],
              const SizedBox(height: AppSpacing.xxl),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSending ? null : () => Navigator.of(context).pop(false),
                      child: Text(LocaleKeys.common_cancel.tr()),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton(
                      onPressed: _isSending ? null : _send,
                      child: _isSending
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: context.palette.onAction),
                            )
                          : Text(LocaleKeys.match_detail_dispute_send.tr()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scoreField(TextEditingController controller, String teamName) {
    return TextFormField(
      controller: controller,
      enabled: !_isSending,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
      style: TextStyle(color: context.palette.ink),
      decoration: AppInputDecoration.standard(teamName),
    );
  }
}
