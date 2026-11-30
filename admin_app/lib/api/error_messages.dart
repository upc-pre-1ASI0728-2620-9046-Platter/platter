import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../l10n/app_strings.dart';
import 'api_exception.dart';

/// Translates any error into a user-friendly message in the active locale.
String friendlyErrorLocalized(BuildContext context, Object error) {
  final isEs = AppStrings.of(context).isEs;
  if (isEs) return friendlyError(error);
  if (error is ApiException) {
    switch (error.code) {
      case 'INVALID_CREDENTIALS':
        return 'Incorrect email or password.';
      case 'UNAUTHORIZED':
        return 'Your session expired. Please sign in again.';
      case 'EMAIL_TAKEN':
        return 'An account with that email already exists.';
      case 'PLAN_LIMIT_REACHED':
        return 'You reached your plan limit. You can upgrade in the Account tab.';
      case 'DUPLICATE_TABLE':
        return 'A table with that label already exists.';
      case 'IMAGE_TOO_LARGE':
        return 'The photo exceeds 10 MB. Try another image.';
      case 'UNSUPPORTED_IMAGE':
        return 'Unsupported format. Please use a JPEG or PNG photo.';
      case 'AI_UNAVAILABLE':
        return 'AI analysis is currently unavailable. You can fill in the card manually.';
      case 'NOT_FOUND':
      case 'TABLE_NOT_FOUND':
        return error.message.isNotEmpty ? error.message : 'Resource not found.';
    }
    return error.message;
  }
  if (error is TimeoutException) {
    return 'The server took too long to respond. Please try again.';
  }
  if (error is http.ClientException) {
    return 'Could not connect to the server. Check your connection.';
  }
  return 'An unexpected error occurred.';
}

/// Traduce cualquier error a un mensaje amigable en español.
String friendlyError(Object error) {
  if (error is ApiException) {
    switch (error.code) {
      case 'INVALID_CREDENTIALS':
        return 'Correo o contraseña incorrectos.';
      case 'UNAUTHORIZED':
        return 'Tu sesión expiró. Vuelve a iniciar sesión.';
      case 'EMAIL_TAKEN':
        return 'Ya existe una cuenta con ese correo.';
      case 'PLAN_LIMIT_REACHED':
        return 'Alcanzaste el límite de tu plan. Puedes mejorarlo en la pestaña Cuenta.';
      case 'DUPLICATE_TABLE':
        return 'Ya existe una mesa con esa etiqueta.';
      case 'IMAGE_TOO_LARGE':
        return 'La foto supera los 10 MB. Prueba con otra imagen.';
      case 'UNSUPPORTED_IMAGE':
        return 'Formato no soportado. Usa una foto JPEG o PNG.';
      case 'AI_UNAVAILABLE':
        return 'El análisis con IA no está disponible ahora. '
            'Puedes completar la ficha manualmente.';
      case 'NOT_FOUND':
      case 'TABLE_NOT_FOUND':
        return error.message.isNotEmpty ? error.message : 'No se encontró el recurso.';
    }
    return error.message;
  }
  if (error is TimeoutException) {
    return 'El servidor tardó demasiado en responder. Inténtalo de nuevo.';
  }
  if (error is http.ClientException) {
    return 'No se pudo conectar con el servidor. Verifica tu conexión.';
  }
  return 'Ocurrió un error inesperado.';
}
