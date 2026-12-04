import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/api_config.dart';
import '../../models/sitio/sitio_multimedia_model.dart';

class SitioMultimediaService {
  // ============================================================
  // OBTENER MULTIMEDIA PRIVADA (PANEL DEL SITIO)
  // ============================================================

  Future<List<SitioMultimediaModel>> obtenerMultimedia({
    required String token,
    required String sitioId,
  }) async {
    if (token.trim().isEmpty) {
      throw Exception('No hay una sesión disponible.');
    }

    if (sitioId.trim().isEmpty) {
      throw Exception('No se encontró el identificador del sitio.');
    }

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/sitiosturisticos/multimedia/$sitioId',
    );

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = _decodificarRespuesta(response.body);

      if (data is! List) {
        throw Exception(
          'El servidor devolvió un formato de galería no válido.',
        );
      }

      return data.map((item) {
        if (item is! Map) {
          throw Exception(
            'El servidor devolvió una fotografía con formato inválido.',
          );
        }

        return SitioMultimediaModel.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();
    }

    throw Exception(
      _obtenerMensajeError(
        response.body,
        mensajePredeterminado:
            'No fue posible obtener la galería. '
            'Código HTTP: ${response.statusCode}.',
      ),
    );
  }

  // ============================================================
  // OBTENER MULTIMEDIA PÚBLICA (DETALLE DEL SITIO DEL USUARIO)
  // ============================================================

  Future<List<SitioMultimediaModel>> obtenerMultimediaPublica({
    required String sitioId,
  }) async {
    if (sitioId.trim().isEmpty) {
      throw Exception('No se encontró el identificador del sitio.');
    }

    // Esta ruta corresponde al router público usuario/sitio.routes.js.
    // No se envía token porque el visitante no administra el sitio.
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/sitios/multimedia/$sitioId',
    );

    final response = await http.get(
      uri,
      headers: const {
        'Accept': 'application/json',
      },
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final data = _decodificarRespuesta(response.body);

      if (data is! List) {
        throw Exception(
          'El servidor devolvió un formato de galería pública no válido.',
        );
      }

      return data.map((item) {
        if (item is! Map) {
          throw Exception(
            'El servidor devolvió una fotografía con formato inválido.',
          );
        }

        return SitioMultimediaModel.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).where((imagen) => imagen.activo && imagen.url.trim().isNotEmpty)
          .toList();
    }

    throw Exception(
      _obtenerMensajeError(
        response.body,
        mensajePredeterminado:
            'No fue posible cargar las fotografías adicionales. '
            'Código HTTP: ${response.statusCode}.',
      ),
    );
  }

  // ============================================================
  // SUBIR IMAGEN A CLOUDINARY
  // ============================================================

  Future<SitioMultimediaModel> subirImagen({
    required String token,
    required XFile archivo,
    String titulo = '',
    String descripcion = '',
  }) async {
    if (token.trim().isEmpty) {
      throw Exception('No hay una sesión disponible.');
    }

    if (archivo.name.trim().isEmpty) {
      throw Exception(
        'El archivo seleccionado no tiene un nombre válido.',
      );
    }

    final nombre = archivo.name.toLowerCase();
    final MediaType tipo;

    if (nombre.endsWith('.jpg') || nombre.endsWith('.jpeg')) {
      tipo = MediaType('image', 'jpeg');
    } else if (nombre.endsWith('.png')) {
      tipo = MediaType('image', 'png');
    } else if (nombre.endsWith('.webp')) {
      tipo = MediaType('image', 'webp');
    } else if (nombre.endsWith('.avif')) {
      tipo = MediaType('image', 'avif');
    } else {
      throw Exception(
        'Formato de imagen no permitido. '
        'Usa JPG, JPEG, PNG, WEBP o AVIF.',
      );
    }

    final bytes = await archivo.readAsBytes();

    if (bytes.isEmpty) {
      throw Exception(
        'La imagen seleccionada está vacía o no se pudo leer.',
      );
    }

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/sitiosturisticos/multimedia',
    );

    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    request.files.add(
      http.MultipartFile.fromBytes(
        'imagen',
        bytes,
        filename: archivo.name,
        contentType: tipo,
      ),
    );

    request.fields.addAll({
      'titulo': titulo.trim(),
      'descripcion': descripcion.trim(),
      'idioma': 'es',
    });

    try {
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 90),
        onTimeout: () {
          throw Exception(
            'Se agotó el tiempo de espera al subir la imagen. '
            'Verifica tu conexión y el servidor.',
          );
        },
      );

      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = _decodificarRespuesta(response.body);

        if (data is! Map) {
          throw Exception(
            'El servidor no devolvió los datos de la fotografía.',
          );
        }

        final multimedia = data['multimedia'];

        if (multimedia is! Map) {
          throw Exception(
            'La respuesta del servidor no contiene '
            'la información de la imagen.',
          );
        }

        return SitioMultimediaModel.fromJson(
          Map<String, dynamic>.from(multimedia),
        );
      }

      throw Exception(
        _obtenerMensajeError(
          response.body,
          mensajePredeterminado:
              'No fue posible subir la imagen. '
              'Código HTTP: ${response.statusCode}.',
        ),
      );
    } on Exception {
      rethrow;
    } catch (error) {
      throw Exception(
        'Ocurrió un problema al enviar la imagen: $error',
      );
    }
  }

    // ============================================================
  // ELIMINAR FOTOGRAFÍA SUBIDA POR EL SITIO
  // ============================================================

  Future<void> eliminarMultimedia({
    required String token,
    required String multimediaId,
  }) async {
    if (token.trim().isEmpty) {
      throw Exception('No hay una sesión disponible.');
    }

    if (multimediaId.trim().isEmpty) {
      throw Exception('No se encontró el identificador de la fotografía.');
    }

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/sitiosturisticos/multimedia/$multimediaId',
    );

    final response = await http.delete(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 200 ||
        response.statusCode == 204) {
      return;
    }

    throw Exception(
      _obtenerMensajeError(
        response.body,
        mensajePredeterminado:
            'No fue posible eliminar la fotografía. '
            'Código HTTP: ${response.statusCode}.',
      ),
    );
  }

  // ============================================================
  // DECODIFICAR RESPUESTA DEL SERVIDOR
  // ============================================================

  dynamic _decodificarRespuesta(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      throw Exception(
        'El servidor devolvió una respuesta que no es válida.',
      );
    }
  }

  // ============================================================
  // OBTENER MENSAJE DETALLADO DE ERROR
  // ============================================================

  String _obtenerMensajeError(
    String body, {
    required String mensajePredeterminado,
  }) {
    try {
      final data = jsonDecode(body);

      if (data is Map) {
        final mensaje = data['mensaje'];
        final detalle = data['error'] ?? data['message'];

        if (detalle != null && detalle.toString().trim().isNotEmpty) {
          return '${mensaje ?? mensajePredeterminado}\n'
              'Detalle: ${detalle.toString()}';
        }

        if (mensaje != null && mensaje.toString().trim().isNotEmpty) {
          return mensaje.toString();
        }
      }
    } on FormatException {
      if (body.trim().isNotEmpty) {
        return '$mensajePredeterminado\nRespuesta: $body';
      }
    }

    return mensajePredeterminado;
  }
}
