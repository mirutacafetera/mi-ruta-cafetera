import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/textos.dart';
import '../../models/usuario/usuario_sesion_model.dart';
import '../../services/usuario/usuario_sesion_service.dart';
import '../../services/usuario/perfil_usuario_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../widgets/sitio/sitio_avatar_perfil.dart';

class FotografiaPerfilScreen extends StatefulWidget {
  const FotografiaPerfilScreen({super.key});

  @override
  State<FotografiaPerfilScreen> createState() =>
      _FotografiaPerfilScreenState();
}

class _FotografiaPerfilScreenState extends State<FotografiaPerfilScreen> {
  XFile? _imagenSeleccionada;
  bool _guardando = false;

  // ============================================================
  // SELECCIONAR FOTOGRAFÍA
  // ============================================================

  Future<void> _seleccionarFotografia() async {
    if (_guardando) return;

    try {
      final picker = ImagePicker();

      final imagen = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );

      if (imagen == null || !mounted) return;

      setState(() {
        _imagenSeleccionada = imagen;
      });
    } catch (e) {
      if (!mounted) return;

      _mostrarMensaje(
        Textos.t('No se pudo seleccionar la fotografía.'),
      );
    }
  }

  // ============================================================
  // CONFIRMAR DESACTIVACIÓN DEL AVATAR
  // ============================================================

  Future<bool> _confirmarDesactivarAvatar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.face_retouching_natural_rounded,
                color: AppColors.secondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  Textos.t('Tu avatar cafetero está activado'),
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
          content: Text(
            Textos.t(
              'Para mostrar la fotografía que acabas de seleccionar, necesitamos desactivar tu avatar cafetero.\n\nNo perderás tu avatar. Podrás volver a utilizarlo cuando quieras.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(Textos.t('Cancelar')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(
                Textos.t('Desactivar avatar y guardar fotografía'),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        );
      },
    );

    return confirmar == true;
  }

  // ============================================================
  // CONFIRMAR ELIMINACIÓN DE FOTOGRAFÍA
  // ============================================================

  Future<bool> _confirmarEliminarFotografia() async {
    final confirmar = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.delete_outline_rounded,
                color: Colors.red,
                size: 27,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  Textos.t('Eliminar fotografía'),
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
          content: Text(
            Textos.t(
              '¿Estás segura de que deseas eliminar tu fotografía personalizada?\n\nLa fotografía se eliminará permanentemente. Tu foto de Google y tu avatar cafetero no serán afectados.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(Textos.t('Cancelar')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(Textos.t('Eliminar fotografía')),
            ),
          ],
        );
      },
    );

    return confirmar == true;
  }

  // ============================================================
  // ELIMINAR FOTOGRAFÍA PERSONALIZADA
  // ============================================================

  Future<void> _eliminarFotografia() async {
    if (_guardando) return;

    final confirmar = await _confirmarEliminarFotografia();

    if (!confirmar || !mounted) return;

    setState(() {
      _guardando = true;
    });

    try {
      final resultado =
          await PerfilUsuarioService.eliminarFotoPerfil();

      if (!mounted) return;

      setState(() {
        _guardando = false;
      });

      if (resultado['exito'] == true) {
        setState(() {
          _imagenSeleccionada = null;
        });

        _mostrarMensaje(
          Textos.t(
            '¡Tu fotografía personalizada fue eliminada correctamente!',
          ),
        );
      } else {
        _mostrarMensaje(
          Textos.t('No se pudo eliminar la fotografía.'),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _guardando = false;
      });

      _mostrarMensaje(
        Textos.t('Ocurrió un error al eliminar la fotografía.'),
      );
    }
  }

  // ============================================================
  // GUARDAR FOTOGRAFÍA
  // ============================================================

  Future<void> _guardarFotografia() async {
    final imagen = _imagenSeleccionada;

    if (imagen == null || _guardando) return;

    final sesion =
        UsuarioSesionService.instance.sesionActual.value;

    if (sesion == null) {
      _mostrarMensaje(
        Textos.t(
          'Debes iniciar sesión para guardar tu fotografía.',
        ),
      );
      return;
    }

    // Si el avatar está activado, solicitar confirmación.
    if (sesion.avatar?.usar == true) {
      final confirmar = await _confirmarDesactivarAvatar();

      if (!confirmar || !mounted) return;
    }

    setState(() {
      _guardando = true;
    });

    try {
      // Primero desactivar el avatar, solamente si estaba activo.
      if (sesion.avatar?.usar == true) {
        final avatarDesactivado =
            sesion.avatar!.copyWith(usar: false);

        final resultadoAvatar =
            await PerfilUsuarioService.actualizarAvatar(
          avatarDesactivado,
        );

        if (!mounted) return;

        if (resultadoAvatar['exito'] != true) {
          setState(() {
            _guardando = false;
          });

          _mostrarMensaje(
            Textos.t('No se pudo desactivar el avatar.'),
          );

          return;
        }
      }

      // Guardar la fotografía seleccionada.
      final resultado =
          await PerfilUsuarioService.subirFotoPerfil(imagen);

      if (!mounted) return;

      setState(() {
        _guardando = false;
      });

      if (resultado['exito'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              Textos.t(
                '¡Fotografía actualizada correctamente!',
              ),
            ),
            backgroundColor: AppColors.primary,
          ),
        );

        Navigator.pop(context, true);
      } else {
        _mostrarMensaje(
          Textos.t('No se pudo guardar la fotografía.'),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _guardando = false;
      });

      _mostrarMensaje(
        Textos.t('Ocurrió un error al guardar la fotografía.'),
      );
    }
  }

  // ============================================================
  // MOSTRAR MENSAJES
  // ============================================================

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  // ============================================================
  // FOTOGRAFÍA ACTUAL
  // ============================================================

  Widget _construirFotografiaActual() {
    return ValueListenableBuilder<UsuarioSesionModel?>(
      valueListenable:
          UsuarioSesionService.instance.sesionActual,
      builder: (context, sesion, _) {
        if (sesion == null) {
          return const Icon(
            Icons.person_rounded,
            size: 90,
            color: AppColors.primary,
          );
        }

        return SitioAvatarPerfil(
          fotoPerfil: sesion.fotoPerfil,
          fotoPerfilPersonalizada:
              sesion.fotoPerfilPersonalizada,
          avatar: sesion.avatar,
          nombre: sesion.nombreCompleto,
          radio: 108,
          colorFondo: AppColors.cream,
          colorIcono: AppColors.primary,
        );
      },
    );
  }

  // ============================================================
  // VISTA PREVIA
  // ============================================================

  Widget _construirVistaPrevia() {
    return Container(
      width: 226,
      height: 226,
      padding: const EdgeInsets.all(5),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.secondary,
      ),
      child: ClipOval(
        child: _imagenSeleccionada != null
            ? Image.file(
                File(_imagenSeleccionada!.path),
                width: 216,
                height: 216,
                fit: BoxFit.cover,
              )
            : SizedBox(
                width: 216,
                height: 216,
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: _construirFotografiaActual(),
                ),
              ),
      ),
    );
  }

  // ============================================================
  // INTERFAZ
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnDark,
        elevation: 0,
        title: Text(
          Textos.t('Mi fotografía de perfil'),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(
            AppDimensions.pageHorizontal,
          ),
          child: Column(
            children: [
              const SizedBox(
                height: AppDimensions.spacingMd,
              ),

              // FOTO PRINCIPAL
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 32,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceGreen,
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: 0,
                      right: 5,
                      child: Icon(
                        Icons.eco_outlined,
                        size: 55,
                        color: AppColors.textOnDark
                            .withValues(alpha: 0.13),
                      ),
                    ),

                    Positioned(
                      bottom: 0,
                      left: 5,
                      child: Icon(
                        Icons.local_florist_outlined,
                        size: 55,
                        color: AppColors.textOnDark
                            .withValues(alpha: 0.13),
                      ),
                    ),

                    _construirVistaPrevia(),

                    // BOTÓN CÁMARA O PAPELERA
                    ValueListenableBuilder<UsuarioSesionModel?>(
                      valueListenable:
                          UsuarioSesionService.instance.sesionActual,
                      builder: (context, sesion, _) {
                        final tieneFotoPersonalizada =
                            (sesion?.fotoPerfilPersonalizada ?? '')
                                .trim()
                                .isNotEmpty;

                        return Positioned(
                          bottom: 0,
                          right: 35,
                          child: Material(
                            color: AppColors.cream,
                            shape: const CircleBorder(),
                            elevation: 4,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: _guardando
                                  ? null
                                  : tieneFotoPersonalizada
                                      ? _eliminarFotografia
                                      : _seleccionarFotografia,
                              child: Padding(
                                padding: const EdgeInsets.all(15),
                                child: Icon(
                                  tieneFotoPersonalizada
                                      ? Icons.delete_rounded
                                      : Icons.camera_alt_rounded,
                                  color: tieneFotoPersonalizada
                                      ? Colors.red
                                      : AppColors.primary,
                                  size: 29,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: AppDimensions.sectionGap,
              ),

              // SELECCIONAR FOTOGRAFÍA
              Material(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(
                  AppDimensions.cardRadius,
                ),
                child: InkWell(
                  onTap: _guardando
                      ? null
                      : _seleccionarFotografia,
                  borderRadius: BorderRadius.circular(
                    AppDimensions.cardRadius,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 25,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.cardRadius,
                      ),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.image_rounded,
                          color: AppColors.primary,
                          size: 43,
                        ),

                        const SizedBox(width: 18),

                        Expanded(
                          child: Text(
                            Textos.t('Seleccionar fotografía'),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),

                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.primary,
                          size: 30,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: AppDimensions.sectionGap,
              ),

              // GUARDAR FOTOGRAFÍA
              SizedBox(
                width: double.infinity,
                height: 64,
                child: ElevatedButton.icon(
                  onPressed:
                      _imagenSeleccionada == null || _guardando
                          ? null
                          : _guardarFotografia,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    disabledBackgroundColor: AppColors.border,
                    foregroundColor: Colors.white,
                    disabledForegroundColor:
                        AppColors.textSecondary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(35),
                    ),
                  ),
                  icon: _guardando
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.check_rounded,
                          size: 29,
                        ),
                  label: Text(
                    _guardando
                        ? Textos.t('Procesando fotografía...')
                        : Textos.t('Guardar fotografía'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 35),

              // DECORACIÓN
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    Icons.eco_rounded,
                    color: AppColors.primary.withValues(alpha: 0.35),
                    size: 55,
                  ),
                  Icon(
                    Icons.local_cafe_rounded,
                    color: AppColors.secondary.withValues(alpha: 0.55),
                    size: 58,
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