
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/api_config.dart';
import '../../models/sitio/sitio_multimedia_model.dart';

class SitioMultimediaService {
  // ============================================================
  // OBTENER MULTIMEDIA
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

    // ----------------------------------------------------------
    // VALIDAR FORMATO DE IMAGEN
    // ----------------------------------------------------------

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

    // ----------------------------------------------------------
    // LEER ARCHIVO
    // ----------------------------------------------------------

    final bytes = await archivo.readAsBytes();

    if (bytes.isEmpty) {
      throw Exception(
        'La imagen seleccionada está vacía o no se pudo leer.',
      );
    }

    // ----------------------------------------------------------
    // PREPARAR SOLICITUD
    // ----------------------------------------------------------

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/sitiosturisticos/multimedia',
    );

    final request = http.MultipartRequest(
      'POST',
      uri,
    );

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    // Debe coincidir con upload.single('imagen') del backend.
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

    // ----------------------------------------------------------
    // ENVIAR IMAGEN
    // ----------------------------------------------------------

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

      final response = await http.Response.fromStream(
        streamedResponse,
      );

      // --------------------------------------------------------
      // RESPUESTA EXITOSA
      // --------------------------------------------------------

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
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

      // --------------------------------------------------------
      // RESPUESTA CON ERROR
      // --------------------------------------------------------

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

        if (detalle != null &&
            detalle.toString().trim().isNotEmpty) {
          return '${mensaje ?? mensajePredeterminado}\n'
              'Detalle: ${detalle.toString()}';
        }

        if (mensaje != null &&
            mensaje.toString().trim().isNotEmpty) {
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
