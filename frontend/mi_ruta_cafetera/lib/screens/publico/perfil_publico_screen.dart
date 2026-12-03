
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/textos.dart';
import '../../models/usuario/usuario_sesion_model.dart';
import '../../services/usuario/usuario_sesion_service.dart';
import '../../services/usuario/perfil_usuario_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../widgets/sitio/sitio_avatar_perfil.dart';
import '../usuario/ayuda_soporte_screen.dart';
import '../usuario/crear_avatar_screen.dart';
import '../usuario/editar_perfil_screen.dart';
import '../usuario/eliminar_cuenta_screen.dart';
import '../usuario/mis_reservas_screen.dart';
import '../usuario/preferencias_screen.dart';

class PerfilPublicoScreen extends StatelessWidget {
  const PerfilPublicoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(context.t('perfil.titulo')),
      ),
      body: SafeArea(
        child: ValueListenableBuilder<UsuarioSesionModel?>(
          valueListenable:
              UsuarioSesionService.instance.sesionActual,
          builder: (context, sesion, _) {
            if (sesion == null) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(
                  AppDimensions.pageHorizontal,
                ),
                child: _construirPublico(context),
              );
            }

            return _PerfilCuenta(sesion: sesion);
          },
        ),
      ),
    );
  }

  // ============================================================
  // PERFIL SIN SESIÓN
  // ============================================================

  Widget _construirPublico(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(
            AppDimensions.spacingXxl,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceGreen,
            borderRadius: BorderRadius.circular(
              AppDimensions.heroRadius,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: AppDimensions.profileAvatarSize,
                height: AppDimensions.profileAvatarSize,
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.secondary,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(
                height: AppDimensions.spacingLg,
              ),
              Text(
                context.t('perfil.pub.cabecera'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textOnDark,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(
                height: AppDimensions.spacingSm,
              ),
              Text(
                context.t('perfil.pub.cabecera.desc'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textOnDarkSecondary,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(
          height: AppDimensions.sectionGap,
        ),
        Text(
          context.t('perfil.pub.acceso'),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(
          height: AppDimensions.spacingSm,
        ),
        Text(
          context.t('perfil.pub.acceso.desc'),
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
            height: 1.45,
          ),
        ),
        const SizedBox(
          height: AppDimensions.spacingXl,
        ),
        SizedBox(
          height: AppDimensions.buttonHeightLarge,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/login-usuario',
              );
            },
            icon: const Icon(Icons.login_rounded),
            label: Text(context.t('perfil.pub.entrar')),
          ),
        ),
        const SizedBox(
          height: AppDimensions.spacingMd,
        ),
        SizedBox(
          height: AppDimensions.buttonHeightLarge,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/registro-usuario',
              );
            },
            icon: const Icon(
              Icons.person_add_alt_1_rounded,
            ),
            label: Text(context.t('perfil.pub.crear')),
          ),
        ),
        const SizedBox(
          height: AppDimensions.sectionGap,
        ),
        Container(
          padding: const EdgeInsets.all(
            AppDimensions.spacingXl,
          ),
          decoration: BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.circular(
              AppDimensions.cardRadius,
            ),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.explore_rounded,
                color: AppColors.secondary,
                size: AppDimensions.iconLg,
              ),
              const SizedBox(
                width: AppDimensions.spacingMd,
              ),
              Expanded(
                child: Text(
                  context.t('perfil.pub.explora'),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// =====================================================================
// PERFIL CON SESIÓN
// =====================================================================

class _PerfilCuenta extends StatefulWidget {
  final UsuarioSesionModel sesion;

  const _PerfilCuenta({
    required this.sesion,
  });

  @override
  State<_PerfilCuenta> createState() => _PerfilCuentaState();
}

class _PerfilCuentaState extends State<_PerfilCuenta> {
  bool _subiendoFoto = false;

  // ============================================================
  // NAVEGACIÓN
  // ============================================================

  Future<void> _abrir(Widget pantalla) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => pantalla),
    );
  }

  // ============================================================
  // SELECCIONAR FOTOGRAFÍA DE LA GALERÍA
  // ============================================================

  Future<void> _seleccionarFotoGaleria() async {
    if (_subiendoFoto) return;

    try {
      final picker = ImagePicker();

      final XFile? imagen = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );

      if (imagen == null || !mounted) return;

      setState(() {
        _subiendoFoto = true;
      });

      final resultado =
          await PerfilUsuarioService.subirFotoPerfil(imagen);

      if (!mounted) return;

      setState(() {
        _subiendoFoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            resultado['mensaje']?.toString() ??
                'No se pudo actualizar la fotografía.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _subiendoFoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ocurrió un error al seleccionar la fotografía.',
          ),
        ),
      );
    }
  }

  // ============================================================
  // CERRAR SESIÓN
  // ============================================================

  Future<void> _cerrarSesion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            dialogContext.t('perfil.cerrarSesion'),
          ),
          content: Text(
            dialogContext.t('perfil.cerrarSesion.pregunta'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(
                dialogContext.t('comun.cancelar'),
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(
                dialogContext.t('perfil.cerrarSesion'),
              ),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    await UsuarioSesionService.instance
        .cerrarSesionCompleta();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final sesion = widget.sesion;

    final nombre = sesion.nombreCompleto.isEmpty
        ? context.t('perfil.viajero')
        : sesion.nombreCompleto;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(
        AppDimensions.pageHorizontal,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _construirCabecera(sesion, nombre),

          const SizedBox(
            height: AppDimensions.sectionGap,
          ),

          _TituloSeccion(context.t('perfil.miCuenta')),

          const SizedBox(
            height: AppDimensions.spacingMd,
          ),

          _OpcionCuenta(
            icono: Icons.event_available_rounded,
            titulo: context.t('perfil.misReservas'),
            descripcion: context.t('perfil.misReservas.desc'),
            onTap: () => _abrir(
              const MisReservasScreen(),
            ),
          ),

          const SizedBox(
            height: AppDimensions.spacingMd,
          ),

          _OpcionCuenta(
            icono: Icons.edit_rounded,
            titulo: context.t('perfil.editar'),
            descripcion: context.t('perfil.editar.desc'),
            onTap: () => _abrir(
              const EditarPerfilScreen(),
            ),
          ),

          const SizedBox(
            height: AppDimensions.spacingMd,
          ),

          // AVATAR CAFETERO
          _OpcionCuenta(
            icono: Icons.face_retouching_natural_rounded,
            titulo: 'Mi avatar cafetero',
            descripcion:
                'Personaliza tu avatar de perfil',
            onTap: () => _abrir(
              const CrearAvatarScreen(),
            ),
          ),

          const SizedBox(
            height: AppDimensions.spacingMd,
          ),

          // FOTOGRAFÍA DE LA GALERÍA
          _OpcionCuenta(
            icono: Icons.photo_library_rounded,
            titulo: 'Mi fotografía de perfil',
            descripcion: _subiendoFoto
                ? 'Subiendo fotografía...'
                : 'Selecciona una fotografía desde tu galería',
            onTap: _seleccionarFotoGaleria,
            cargando: _subiendoFoto,
          ),

          const SizedBox(
            height: AppDimensions.sectionGap,
          ),

          _TituloSeccion(context.t('perfil.aplicacion')),

          const SizedBox(
            height: AppDimensions.spacingMd,
          ),

          _OpcionCuenta(
            icono: Icons.text_fields_rounded,
            titulo: context.t('pref.titulo'),
            descripcion:
                context.t('perfil.preferencias.desc'),
            onTap: () => _abrir(
              const PreferenciasScreen(),
            ),
          ),

          const SizedBox(
            height: AppDimensions.spacingMd,
          ),

          _OpcionCuenta(
            icono: Icons.support_agent_rounded,
            titulo: AyudaTextos.titulo,
            descripcion: AyudaTextos.descripcion,
            onTap: () => _abrir(
              const AyudaSoporteScreen(),
            ),
          ),

          const SizedBox(
            height: AppDimensions.sectionGap,
          ),

          SizedBox(
            height: AppDimensions.buttonHeightLarge,
            child: OutlinedButton.icon(
              onPressed: _cerrarSesion,
              icon: const Icon(Icons.logout_rounded),
              label: Text(
                context.t('perfil.cerrarSesion'),
              ),
            ),
          ),

          const SizedBox(
            height: AppDimensions.spacingMd,
          ),

          TextButton.icon(
            onPressed: () => _abrir(
              const EliminarCuentaScreen(),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            icon: const Icon(
              Icons.delete_outline_rounded,
            ),
            label: Text(
              context.t('perfil.eliminarCuenta'),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CABECERA SIN LÁPIZ
  // ============================================================

  Widget _construirCabecera(
    UsuarioSesionModel sesion,
    String nombre,
  ) {
    const radio = AppDimensions.profileAvatarSize / 2;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(
        AppDimensions.spacingXxl,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceGreen,
        borderRadius: BorderRadius.circular(
          AppDimensions.heroRadius,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: AppColors.secondary,
              shape: BoxShape.circle,
            ),
            child: SitioAvatarPerfil(
              fotoPerfil: sesion.fotoPerfil,
              fotoPerfilPersonalizada:
                  sesion.fotoPerfilPersonalizada,
              avatar: sesion.avatar,
              nombre: sesion.nombreCompleto,
              radio: radio,
              colorFondo: AppColors.cream,
              colorIcono: AppColors.primary,
            ),
          ),

          const SizedBox(
            height: AppDimensions.spacingLg,
          ),

          Text(
            nombre,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textOnDark,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(
            height: AppDimensions.spacingXs,
          ),

          Text(
            sesion.correo,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textOnDarkSecondary,
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// TÍTULO DE SECCIÓN
// =====================================================================

class _TituloSeccion extends StatelessWidget {
  final String texto;

  const _TituloSeccion(this.texto);

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

// =====================================================================
// OPCIÓN DE CUENTA
// =====================================================================

class _OpcionCuenta extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String descripcion;
  final VoidCallback onTap;
  final bool cargando;

  const _OpcionCuenta({
    required this.icono,
    required this.titulo,
    required this.descripcion,
    required this.onTap,
    this.cargando = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cream,
      borderRadius: BorderRadius.circular(
        AppDimensions.cardRadius,
      ),
      child: InkWell(
        onTap: cargando ? null : onTap,
        borderRadius: BorderRadius.circular(
          AppDimensions.cardRadius,
        ),
        child: Container(
          padding: const EdgeInsets.all(
            AppDimensions.spacingLg,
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
              if (cargando)
                const SizedBox(
                  width: AppDimensions.iconLg,
                  height: AppDimensions.iconLg,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.secondary,
                  ),
                )
              else
                Icon(
                  icono,
                  color: AppColors.secondary,
                  size: AppDimensions.iconLg,
                ),

              const SizedBox(
                width: AppDimensions.spacingMd,
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(
                      height: AppDimensions.spacingXs,
                    ),
                    Text(
                      descripcion,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
