import 'package:sport_platform/modules/admin/teams/domain/team_status.dart';

/// Los límites de lo que se escribe, repetidos del backend (`@Size`): si uno cambia, cambia el otro.
class TeamLimits {
  TeamLimits._();

  static const int nameMaxLength = 150;
  static const int logoUrlMaxLength = 500;
}

/// Verdadero si [text] está vacío o es una dirección `http` o `https`: el logo acaba en una imagen de red y cualquier otro
/// esquema nunca es lo que se quiso escribir.
bool isHttpUrlOrEmpty(String text) {
  final value = text.trim();
  if (value.isEmpty) return true;
  final uri = Uri.tryParse(value);
  return uri != null && uri.hasAuthority && (uri.scheme == 'http' || uri.scheme == 'https');
}

/// Lo que se envía al crear: el backend inicia todo equipo como activo (no admite estado) y un logo o categoría vacíos van
/// como `null`.
Map<String, dynamic> buildTeamCreateRequest({required String name, required String logoUrl, required String? categoryId}) => {
      'name': name.trim(),
      'logoUrl': logoUrl.trim().isEmpty ? null : logoUrl.trim(),
      'categoryId': categoryId,
    };

/// Lo que se envía al editar. El update del backend ignora los `null`: el logo se quita enviando `''` y una categoría ya
/// puesta no se puede quitar (por eso el formulario la vuelve obligatoria si el equipo ya tiene una).
Map<String, dynamic> buildTeamUpdateRequest({
  required String name,
  required String logoUrl,
  required String? categoryId,
  required TeamStatus status,
}) =>
    {
      'name': name.trim(),
      'logoUrl': logoUrl.trim(),
      'categoryId': categoryId,
      'status': status.apiValue,
    };
