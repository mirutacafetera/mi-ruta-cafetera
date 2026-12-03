
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../config/api_config.dart';
import '../../models/usuario/avatar_cafetero_model.dart';
import '../../models/usuario/usuario_sesion_model.dart';
import 'usuario_sesion_service.dart';

// ============================================================
// PERFIL DEL USUARIO
// ============================================================

class PerfilUsuarioService {
  PerfilUsuarioService._();

  static Map<String, String> _cabeceras(String token) {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ============================================================
  // CONSULTAR MI PERFIL
  // ============================================================

  static Future<Map<String, dynamic>> obtenerPerfil() async {
    final sesion =
        UsuarioSesionService.instance.sesionActual.value;

    if (sesion == null) {
      return _sinSesion();
    }

    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/usuarios/perfil'),
            headers: _cabeceras(sesion.token),
          )
          .timeout(const Duration(seconds: 10));

      final data = _decodificar(response.body);

      if (response.statusCode == 200 &&
          data['usuario'] is Map) {
        await _guardarUsuario(sesion, data['usuario']);

        return {
          'exito': true,
          'mensaje': '',
          'codigo': response.statusCode,
          'cuentaGoogle':
              (data['usuario'] as Map)['cuentaGoogle'] == true,
        };
      }

      return _fallo(
        response.statusCode,
        data,
        'No fue posible cargar tu perfil',
      );
    } catch (e) {
      debugPrint('Error consultando perfil: $e');
      return _errorConexion(e);
    }
  }

  // ============================================================
  // ACTUALIZAR DATOS PERSONALES
  // ============================================================

  static Future<Map<String, dynamic>> actualizarDatos({
    required String nombre,
    required String apellido,
    required String telefono,
    required String ciudad,
  }) {
    return _actualizar({
      'nombre': nombre.trim(),
      'apellido': apellido.trim(),
      'telefono': telefono.trim(),
      'ciudad': ciudad.trim(),
    });
  }

  // ============================================================
  // ACTUALIZAR AVATAR CAFETERO
  // ============================================================

  static Future<Map<String, dynamic>> actualizarAvatar(
    AvatarCafeteroModel avatar,
  ) {
    return _actualizar({
      'avatar': avatar.toJson(),
    });
  }

  // ============================================================
  // SUBIR FOTOGRAFÍA PERSONALIZADA DESDE LA GALERÍA
  // ============================================================

  static Future<Map<String, dynamic>> subirFotoPerfil(
    XFile fotografia,
  ) async {
    final sesion =
        UsuarioSesionService.instance.sesionActual.value;

    if (sesion == null) {
      return _sinSesion();
    }

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(
          '${ApiConfig.baseUrl}/usuarios/foto-perfil',
        ),
      );

      request.headers['Authorization'] =
          'Bearer ${sesion.token}';

      request.files.add(
        await http.MultipartFile.fromPath(
          'foto',
          fotografia.path,
          filename: fotografia.name,
        ),
      );

      final streamed = await request
          .send()
          .timeout(const Duration(seconds: 30));

      final response =
          await http.Response.fromStream(streamed);

      final data = _decodificar(response.body);

      if (response.statusCode == 200 &&
          data['usuario'] is Map) {
        await _guardarUsuario(sesion, data['usuario']);

        return {
          'exito': true,
          'mensaje': data['mensaje'] ??
              'Fotografía de perfil actualizada correctamente',
          'codigo': response.statusCode,
          'fotoPerfilPersonalizada':
              (data['usuario'] as Map)
                  ['fotoPerfilPersonalizada'] ??
              '',
        };
      }

      return _fallo(
        response.statusCode,
        data,
        'No fue posible subir la fotografía',
      );
    } catch (e) {
      debugPrint('Error subiendo fotografía de perfil: $e');
      return _errorConexion(e);
    }
  }

  // ============================================================
  // ELIMINAR FOTOGRAFÍA PERSONALIZADA
  // ============================================================

  static Future<Map<String, dynamic>> eliminarFotoPerfil() async {
    final sesion =
        UsuarioSesionService.instance.sesionActual.value;

    if (sesion == null) {
      return _sinSesion();
    }

    try {
      final request = http.Request(
        'DELETE',
        Uri.parse(
          '${ApiConfig.baseUrl}/usuarios/foto-perfil',
        ),
      );

      request.headers.addAll(
        _cabeceras(sesion.token),
      );

      final streamed = await request
          .send()
          .timeout(const Duration(seconds: 20));

      final response =
          await http.Response.fromStream(streamed);

      final data = _decodificar(response.body);

      if (response.statusCode == 200 &&
          data['usuario'] is Map) {
        await _guardarUsuario(sesion, data['usuario']);

        return {
          'exito': true,
          'mensaje': data['mensaje'] ??
              'Fotografía eliminada correctamente',
          'codigo': response.statusCode,
          'fotoPerfilPersonalizada':
              (data['usuario'] as Map)
                  ['fotoPerfilPersonalizada'] ??
              '',
        };
      }

      return _fallo(
        response.statusCode,
        data,
        'No fue posible eliminar la fotografía',
      );
    } catch (e) {
      debugPrint('Error eliminando fotografía de perfil: $e');
      return _errorConexion(e);
    }
  }

  // ============================================================
  // ACTUALIZAR PERFIL EN EL BACKEND
  // ============================================================

  static Future<Map<String, dynamic>> _actualizar(
    Map<String, dynamic> cambios,
  ) async {
    final sesion =
        UsuarioSesionService.instance.sesionActual.value;

    if (sesion == null) {
      return _sinSesion();
    }

    try {
      final response = await http
          .put(
            Uri.parse(
              '${ApiConfig.baseUrl}/usuarios/${sesion.id}',
            ),
            headers: _cabeceras(sesion.token),
            body: jsonEncode(cambios),
          )
          .timeout(const Duration(seconds: 10));

      final data = _decodificar(response.body);

      if (response.statusCode == 200 &&
          data['usuario'] is Map) {
        await _guardarUsuario(sesion, data['usuario']);

        return {
          'exito': true,
          'mensaje':
              data['mensaje'] ?? 'Perfil actualizado correctamente',
          'codigo': response.statusCode,
        };
      }

      return _fallo(
        response.statusCode,
        data,
        'No fue posible guardar los cambios',
      );
    } catch (e) {
      debugPrint('Error actualizando perfil: $e');
      return _errorConexion(e);
    }
  }

  // ============================================================
  // ELIMINAR (ANONIMIZAR) MI CUENTA
  // ============================================================

  static Future<Map<String, dynamic>> eliminarCuenta({
    String? password,
    String? idToken,
  }) async {
    final sesion =
        UsuarioSesionService.instance.sesionActual.value;

    if (sesion == null) {
      return _sinSesion();
    }

    try {
      final request = http.Request(
        'DELETE',
        Uri.parse(
          '${ApiConfig.baseUrl}/usuarios/${sesion.id}',
        ),
      );

      request.headers.addAll(_cabeceras(sesion.token));

      request.body = jsonEncode({
        'confirmar': true,
        'password': ?password,
        'idToken': ?idToken,
      });

      final streamed = await request
          .send()
          .timeout(const Duration(seconds: 15));

      final response =
          await http.Response.fromStream(streamed);

      final data = _decodificar(response.body);

      if (response.statusCode == 200) {
        return {
          'exito': true,
          'mensaje': data['mensaje'] ??
              'Tu cuenta fue eliminada correctamente',
          'codigo': response.statusCode,
        };
      }

      return _fallo(
        response.statusCode,
        data,
        'No fue posible eliminar la cuenta',
      );
    } catch (e) {
      debugPrint('Error eliminando cuenta: $e');
      return _errorConexion(e);
    }
  }

  // ============================================================
  // AUXILIARES
  // ============================================================

  static Future<void> _guardarUsuario(
    UsuarioSesionModel sesion,
    dynamic usuario,
  ) async {
    final nueva = UsuarioSesionModel.fromRespuesta(
      token: sesion.token,
      usuario: Map<String, dynamic>.from(usuario as Map),
    );

    await UsuarioSesionService.instance.guardarSesion(nueva);
  }

  static Map<String, dynamic> _decodificar(String cuerpo) {
    try {
      final data = jsonDecode(cuerpo);

      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
    } catch (_) {}

    return <String, dynamic>{};
  }

  static Map<String, dynamic> _fallo(
    int codigo,
    Map<String, dynamic> data,
    String porDefecto,
  ) {
    return {
      'exito': false,
      'mensaje': (data['mensaje'] ?? porDefecto).toString(),
      'codigo': codigo,
    };
  }

  static Map<String, dynamic> _sinSesion() {
    return {
      'exito': false,
      'mensaje': 'Debes iniciar sesión para continuar.',
      'codigo': 401,
    };
  }

  static Map<String, dynamic> _errorConexion(Object error) {
    String mensaje = 'No se pudo completar la operación.';

    if (error is http.ClientException) {
      mensaje = 'No se pudo conectar con el servidor. '
          'Verifica que el backend esté funcionando.';
    } else if (error is FormatException) {
      mensaje = 'El servidor devolvió una respuesta no válida.';
    } else if (error is Exception) {
      mensaje = 'Ocurrió un problema durante la solicitud. '
          'Inténtalo nuevamente.';
    }

    return {
      'exito': false,
      'mensaje': mensaje,
      'codigo': 0,
    };
  }
}
