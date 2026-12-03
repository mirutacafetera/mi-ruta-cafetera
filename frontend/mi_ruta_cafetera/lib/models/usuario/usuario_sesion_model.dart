
import 'dart:convert';

import 'avatar_cafetero_model.dart';

class UsuarioSesionModel {
  final String token;

  final String id;
  final String nombre;
  final String apellido;
  final String correo;
  final String telefono;
  final String ciudad;

  // Fotografía de Google.
  final String fotoPerfil;

  // Fotografía seleccionada desde la galería.
  final String fotoPerfilPersonalizada;

  // Avatar cafetero (opcional).
  final AvatarCafeteroModel? avatar;

  const UsuarioSesionModel({
    required this.token,
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.correo,
    required this.telefono,
    required this.ciudad,
    required this.fotoPerfil,
    this.fotoPerfilPersonalizada = '',
    this.avatar,
  });

  // ============================================================
  // RESPUESTA DEL BACKEND → MODELO
  // ============================================================

  factory UsuarioSesionModel.fromRespuesta({
    required String token,
    required Map<String, dynamic> usuario,
  }) {
    return UsuarioSesionModel(
      token: token,
      id: (usuario['id'] ?? usuario['_id'] ?? '').toString(),
      nombre: (usuario['nombre'] ?? '').toString(),
      apellido: (usuario['apellido'] ?? '').toString(),
      correo: (usuario['correo'] ?? '').toString(),
      telefono: (usuario['telefono'] ?? '').toString(),
      ciudad: (usuario['ciudad'] ?? '').toString(),
      fotoPerfil: (usuario['fotoPerfil'] ?? '').toString(),
      fotoPerfilPersonalizada:
          (usuario['fotoPerfilPersonalizada'] ?? '').toString(),
      avatar: AvatarCafeteroModel.desdeDinamico(usuario['avatar']),
    );
  }

  // ============================================================
  // JSON LOCAL
  // ============================================================

  factory UsuarioSesionModel.fromJson(Map<String, dynamic> json) {
    return UsuarioSesionModel(
      token: (json['token'] ?? '').toString(),
      id: (json['id'] ?? '').toString(),
      nombre: (json['nombre'] ?? '').toString(),
      apellido: (json['apellido'] ?? '').toString(),
      correo: (json['correo'] ?? '').toString(),
      telefono: (json['telefono'] ?? '').toString(),
      ciudad: (json['ciudad'] ?? '').toString(),
      fotoPerfil: (json['fotoPerfil'] ?? '').toString(),
      fotoPerfilPersonalizada:
          (json['fotoPerfilPersonalizada'] ?? '').toString(),
      avatar: AvatarCafeteroModel.desdeDinamico(json['avatar']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'correo': correo,
      'telefono': telefono,
      'ciudad': ciudad,
      'fotoPerfil': fotoPerfil,
      'fotoPerfilPersonalizada': fotoPerfilPersonalizada,
      if (avatar != null) 'avatar': avatar!.toJson(),
    };
  }

  // ============================================================
  // MAPA COMPATIBLE CON HomeUsuarioScreen
  // ============================================================

  Map<String, dynamic> toUsuarioMap() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'correo': correo,
      'telefono': telefono,
      'ciudad': ciudad,
      'fotoPerfil': fotoPerfil,
      'fotoPerfilPersonalizada': fotoPerfilPersonalizada,
      if (avatar != null) 'avatar': avatar!.toJson(),
    };
  }

  // ============================================================
  // COPIAR MODELO
  // ============================================================

  UsuarioSesionModel copyWith({
    String? nombre,
    String? apellido,
    String? telefono,
    String? ciudad,
    String? fotoPerfil,
    String? fotoPerfilPersonalizada,
    AvatarCafeteroModel? avatar,
  }) {
    return UsuarioSesionModel(
      token: token,
      id: id,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      correo: correo,
      telefono: telefono ?? this.telefono,
      ciudad: ciudad ?? this.ciudad,
      fotoPerfil: fotoPerfil ?? this.fotoPerfil,
      fotoPerfilPersonalizada:
          fotoPerfilPersonalizada ?? this.fotoPerfilPersonalizada,
      avatar: avatar ?? this.avatar,
    );
  }

  String get nombreCompleto {
    return '$nombre $apellido'.trim();
  }

  // ============================================================
  // EXPIRACIÓN DEL JWT
  // ============================================================

  bool get expirada {
    try {
      final partes = token.split('.');

      if (partes.length != 3) {
        return true;
      }

      final payload = utf8.decode(
        base64Url.decode(
          base64Url.normalize(partes[1]),
        ),
      );

      final datos = jsonDecode(payload);

      if (datos is! Map || datos['exp'] == null) {
        return false;
      }

      final exp = int.tryParse(datos['exp'].toString());

      if (exp == null) {
        return false;
      }

      final vence = DateTime.fromMillisecondsSinceEpoch(
        exp * 1000,
      );

      return DateTime.now().isAfter(vence);
    } catch (_) {
      return true;
    }
  }
}
