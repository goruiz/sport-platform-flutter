import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sport_platform/core/constants/locale_keys.g.dart';
import 'package:sport_platform/core/theme/app_dimensions.dart';
import 'package:sport_platform/core/theme/app_input_decoration.dart';
import 'package:sport_platform/core/theme/app_palette.dart';
import 'package:sport_platform/core/theme/app_text_styles.dart';
import 'package:sport_platform/core/utils/email_rules.dart';
import 'package:sport_platform/modules/teams/domain/team_roster_rules.dart';
import 'package:sport_platform/shared/widgets/sheet_handle.dart';

/// Manda la invitación. Devuelve la clave de traducción de lo que salió mal, o null si se envió.
typedef SendTeamInvitation = Future<String?> Function(String email);

/// El formulario para invitar a un jugador al equipo: solo pide su correo. Se cierra con el correo al que se invitó cuando la
/// invitación salió, o con null si se cancela.
class TeamInviteSheet extends StatefulWidget {
  final String teamName;
  final SendTeamInvitation onSend;

  const TeamInviteSheet({super.key, required this.teamName, required this.onSend});

  static Future<String?> show({required BuildContext context, required String teamName, required SendTeamInvitation onSend}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TeamInviteSheet(teamName: teamName, onSend: onSend),
    );
  }

  @override
  State<TeamInviteSheet> createState() => _TeamInviteSheetState();
}

class _TeamInviteSheetState extends State<TeamInviteSheet> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _isSending = false;

  /// Lo que el backend rechazó; null si nada. Los errores del propio campo los muestra el campo.
  String? _problemKey;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) => emailIssueOf(normalizeInvitedEmail(value ?? ''))?.translationKey.tr();

  Future<void> _send() async {
    setState(() => _problemKey = null);
    if (!_formKey.currentState!.validate()) return;

    final email = normalizeInvitedEmail(_emailController.text);
    setState(() => _isSending = true);
    final problem = await widget.onSend(email);
    if (!mounted) return;
    if (problem == null) {
      Navigator.of(context).pop(email);
      return;
    }
    setState(() {
      _isSending = false;
      _problemKey = problem;
    });
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final palette = context.palette;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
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
              Text(LocaleKeys.mobile_teams_roster_invite_title.tr(namedArgs: {'team': widget.teamName}), style: AppTextStyles.sectionTitle),
              const SizedBox(height: AppSpacing.tight),
              Text(LocaleKeys.mobile_teams_roster_invite_hint.tr(), style: AppTextStyles.bodyMuted.copyWith(color: palette.ink2)),
              const SizedBox(height: AppSpacing.xl),
              TextFormField(
                controller: _emailController,
                autofocus: true,
                enabled: !_isSending,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.send,
                autofillHints: const [AutofillHints.email],
                style: TextStyle(color: palette.ink),
                decoration: AppInputDecoration.standard(LocaleKeys.mobile_teams_roster_email_label.tr()),
                validator: _validateEmail,
                onFieldSubmitted: (_) => _isSending ? null : _send(),
              ),
              if (_problemKey != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(_problemKey!.tr(), style: TextStyle(color: palette.liveInk, fontSize: 13)),
              ],
              const SizedBox(height: AppSpacing.xxl),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSending ? null : () => Navigator.of(context).pop(),
                      child: Text(LocaleKeys.common_cancel.tr()),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton(
                      onPressed: _isSending ? null : _send,
                      child: _isSending
                          ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: palette.onAction))
                          : Text(LocaleKeys.mobile_teams_roster_send.tr()),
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
}
