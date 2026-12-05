
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================================
// PREFERENCIAS DE LA APLICACIÓN
// ============================================================

enum TamanoTexto {
  pequeno('pequeno', 'Pequeño', 0.9),
  normal('normal', 'Normal', 1.0),
  grande('grande', 'Grande', 1.15);

  const TamanoTexto(this.id, this.etiqueta, this.factor);

  final String id;
  final String etiqueta;
  final double factor;

  static TamanoTexto desdeId(String? id) {
    return TamanoTexto.values.firstWhere(
      (t) => t.id == id,
      orElse: () => TamanoTexto.normal,
    );
  }
}

enum FuenteApp {
  predeterminada('predeterminada', 'Predeterminada', 'Roboto'),
  lora('lora', 'Lora (con serifa)', 'Lora'),
  poppins('poppins', 'Poppins (moderna)', 'Poppins'),
  nunito('nunito', 'Nunito (redondeada)', 'Nunito');

  const FuenteApp(this.id, this.etiqueta, this.familia);

  final String id;
  final String etiqueta;
  final String familia;

  static FuenteApp desdeId(String? id) {
    return FuenteApp.values.firstWhere(
      (f) => f.id == id,
      orElse: () => FuenteApp.predeterminada,
    );
  }
}

enum IdiomaApp {
  es('es', 'Español', '🇨🇴'),
  en('en', 'English', '🇺🇸');

  const IdiomaApp(this.codigo, this.etiqueta, this.bandera);

  final String codigo;
  final String etiqueta;
  final String bandera;

  static IdiomaApp desdeCodigo(String? codigo) {
    return IdiomaApp.values.firstWhere(
      (i) => i.codigo == codigo,
      orElse: () => IdiomaApp.es,
    );
  }
}

class PreferenciasService {
  PreferenciasService._();

  static final PreferenciasService instance = PreferenciasService._();

  static const String _claveTamanoTexto = 'preferencia_tamano_texto';
  static const String _claveFuente = 'preferencia_fuente';
  static const String _claveIdioma = 'preferencia_idioma';

  static const String _claveDocumentosLegales =
      'aceptacion_documentos_legales_v1';

  // Indica si el usuario ya seleccionó el idioma inicial.
  static const String _claveIdiomaInicialSeleccionado =
      'idioma_inicial_seleccionado';

  final ValueNotifier<TamanoTexto> tamanoTexto =
      ValueNotifier<TamanoTexto>(TamanoTexto.normal);

  final ValueNotifier<FuenteApp> fuente =
      ValueNotifier<FuenteApp>(FuenteApp.predeterminada);

  final ValueNotifier<IdiomaApp> idioma =
      ValueNotifier<IdiomaApp>(IdiomaApp.es);

  bool documentosLegalesAceptados = false;

  bool idiomaInicialSeleccionado = false;

  // ============================================================
  // RESTAURAR PREFERENCIAS
  // ============================================================

  Future<void> restaurar() async {
    try {
      final preferencias = await SharedPreferences.getInstance();

      tamanoTexto.value = TamanoTexto.desdeId(
        preferencias.getString(_claveTamanoTexto),
      );

      fuente.value = FuenteApp.desdeId(
        preferencias.getString(_claveFuente),
      );

      idioma.value = IdiomaApp.desdeCodigo(
        preferencias.getString(_claveIdioma),
      );

      documentosLegalesAceptados =
          preferencias.getBool(_claveDocumentosLegales) ?? false;

      idiomaInicialSeleccionado =
          preferencias.getBool(_claveIdiomaInicialSeleccionado) ?? false;
    } catch (e) {
      debugPrint('No se pudieron restaurar las preferencias: $e');
    }
  }

  // ============================================================
  // GUARDAR SELECCIÓN INICIAL DEL IDIOMA
  // ============================================================

  Future<void> guardarSeleccionInicialIdioma() async {
    final preferencias = await SharedPreferences.getInstance();

    final guardado = await preferencias.setBool(
      _claveIdiomaInicialSeleccionado,
      true,
    );

    if (guardado) {
      idiomaInicialSeleccionado = true;
      debugPrint('Selección inicial del idioma guardada.');
    } else {
      throw Exception('No se pudo guardar la selección inicial del idioma.');
    }
  }

  // ============================================================
  // GUARDAR ACEPTACIÓN DE DOCUMENTOS LEGALES
  // ============================================================

  Future<void> guardarAceptacionDocumentosLegales() async {
    try {
      final preferencias = await SharedPreferences.getInstance();

      final guardado = await preferencias.setBool(
        _claveDocumentosLegales,
        true,
      );

      if (guardado) {
        documentosLegalesAceptados = true;
        debugPrint('Documentos legales aceptados correctamente.');
      } else {
        debugPrint('No se pudo guardar la aceptación de documentos legales.');
      }
    } catch (e) {
      debugPrint('Error al guardar la aceptación legal: $e');
      rethrow;
    }
  }

  // ============================================================
  // CAMBIAR TAMAÑO DE TEXTO
  // ============================================================

  Future<void> cambiarTamanoTexto(TamanoTexto nuevo) async {
    tamanoTexto.value = nuevo;

    try {
      final preferencias = await SharedPreferences.getInstance();
      await preferencias.setString(_claveTamanoTexto, nuevo.id);
    } catch (e) {
      debugPrint('No se pudo guardar la preferencia: $e');
    }
  }

  // ============================================================
  // CAMBIAR FUENTE
  // ============================================================

  Future<void> cambiarFuente(FuenteApp nueva) async {
    fuente.value = nueva;

    try {
      final preferencias = await SharedPreferences.getInstance();
      await preferencias.setString(_claveFuente, nueva.id);
    } catch (e) {
      debugPrint('No se pudo guardar la fuente: $e');
    }
  }

  // ============================================================
  // CAMBIAR IDIOMA
  // ============================================================

  Future<void> cambiarIdioma(IdiomaApp nuevo) async {
    idioma.value = nuevo;

    try {
      final preferencias = await SharedPreferences.getInstance();
      await preferencias.setString(_claveIdioma, nuevo.codigo);
    } catch (e) {
      debugPrint('No se pudo guardar el idioma: $e');
      rethrow;
    }
  }
}
