import 'package:flutter/material.dart';
import 'package:sport_platform/core/network/api_endpoints.dart';
import 'package:sport_platform/core/network/authorized_image.dart';
import 'package:sport_platform/core/services/auth_storage.dart';

/// La imagen de un logo o de una foto, que puede ser una dirección completa (el logo que pegó el organizador) o relativa
/// al API (la foto de un jugador, que se pide con la sesión: ver `resolveNetworkImage`). Mientras no hay dirección, o si
/// la imagen no carga, se ve [fallback] (las iniciales).
class LogoImage extends StatelessWidget {
  final String? url;
  final double size;
  final Widget fallback;

  const LogoImage({super.key, required this.url, required this.size, required this.fallback});

  @override
  Widget build(BuildContext context) {
    final address = url;
    if (address == null || address.isEmpty) return fallback;
    final image = resolveNetworkImage(address, apiBaseUrl: ApiEndpoints.baseUrl, token: AuthStorage.cachedToken);
    return Image.network(
      image.url,
      headers: image.headers,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
