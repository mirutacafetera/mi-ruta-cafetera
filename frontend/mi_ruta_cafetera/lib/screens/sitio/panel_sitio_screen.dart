
import 'package:flutter/material.dart';

import '../../services/sitio/sitio_auth_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../widgets/sitio/encabezado_sitio.dart';
import '../../widgets/sitio/navegacion_sitio.dart';

import 'sitio_actividades_screen.dart';
import 'sitio_contenido_screen.dart';
import 'sitio_cuenta_screen.dart';
import 'sitio_dashboard_screen.dart';
import 'sitio_multimedia_screen.dart';
import 'sitio_perfil_screen.dart';
import 'sitio_productos_screen.dart';
import 'sitio_resenas_screen.dart';
import 'sitio_reservas_screen.dart';

class PanelSitioScreen extends StatefulWidget {
  const PanelSitioScreen({super.key});

  @override
  State<PanelSitioScreen> createState() => _PanelSitioScreenState();
}

class _PanelSitioScreenState extends State<PanelSitioScreen> {
  int _indiceActual = 0;

  final List<int> _historialModulos = [0];

  static const List<String> _titulos = [
    'Inicio',
    'Mi sitio',
    'Cuenta',
    'Contenido',
    'Multimedia',
    'Actividades',
    'Productos',
    'Reservas',
    'Reseñas',
  ];

  static const List<IconData> _iconos = [
    Icons.dashboard_rounded,
    Icons.storefront_rounded,
    Icons.manage_accounts_rounded,
    Icons.article_rounded,
    Icons.photo_library_rounded,
    Icons.local_activity_rounded,
    Icons.inventory_2_rounded,
    Icons.calendar_month_rounded,
    Icons.star_rounded,
  ];

  List<Widget> get _pantallas => const [
        SitioDashboardScreen(),
        SitioPerfilScreen(),
        SitioCuentaScreen(),
        SitioContenidoScreen(),
        SitioMultimediaScreen(),
        SitioActividadesScreen(),
        SitioProductosScreen(),
        SitioReservasScreen(),
        SitioResenasScreen(),
      ];

  void _cambiarModulo(int indice) {
    if (indice < 0 || indice >= _titulos.length) {
      return;
    }

    if (!mounted || indice == _indiceActual) {
      return;
    }

    setState(() {
      _historialModulos.add(indice);
      _indiceActual = indice;
    });
  }

  void _volverModuloAnterior() {
    if (_historialModulos.length <= 1) {
      return;
    }

    setState(() {
      _historialModulos.removeLast();
      _indiceActual = _historialModulos.last;
    });
  }

  void _seleccionarModuloMovil(int indice) {
    _cambiarModulo(indice);
    Navigator.of(context).pop();
  }

  void _abrirMenuMovil() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.sitioSurface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.sitioPanelCardRadius),
        ),
      ),
      builder: (menuContext) {
        return NavegacionSitio(
          indiceActual: _indiceActual,
          titulos: _titulos,
          iconos: _iconos,
          modoEscritorio: false,
          menuMovil: true,
          onSeleccionar: (indice) {
            _cambiarModulo(indice);
            Navigator.of(menuContext).pop();
          },
          onCerrarSesion: _cerrarSesion,
        );
      },
    );
  }

  Future<void> _cerrarSesion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.sitioSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              AppDimensions.sitioPanelCardRadius,
            ),
          ),
          title: const Text(
            'Cerrar sesión',
            style: TextStyle(
              color: AppColors.sitioTextPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: const Text(
            '¿Deseas cerrar la sesión de tu cuenta de sitio?',
            style: TextStyle(
              color: AppColors.sitioTextSecondary,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color: AppColors.sitioTextSecondary,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.sitioPrimary,
                foregroundColor: AppColors.sitioTextOnPrimary,
                minimumSize: const Size(
                  0,
                  AppDimensions.sitioButtonHeight,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusMd,
                  ),
                ),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Cerrar sesión'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) {
      return;
    }

    // Eliminar la sesión del sitio.
    await SitioAuthService().cerrarSesion();

    if (!mounted) return;

    Navigator.of(context).pushNamedAndRemoveUntil(
      '/bienvenida',
      (route) => false,
    );
  }

  Future<void> _confirmarSalir() async {
    final salir = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.sitioSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              AppDimensions.sitioPanelCardRadius,
            ),
          ),
          title: const Text(
            'Salir del panel',
            style: TextStyle(
              color: AppColors.sitioTextPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: const Text(
            '¿Deseas salir del panel y volver a la pantalla de bienvenida?',
            style: TextStyle(
              color: AppColors.sitioTextSecondary,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color: AppColors.sitioTextSecondary,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.sitioPrimary,
                foregroundColor: AppColors.sitioTextOnPrimary,
                minimumSize: const Size(
                  0,
                  AppDimensions.sitioButtonHeight,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusMd,
                  ),
                ),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Salir'),
            ),
          ],
        );
      },
    );

    if (salir == true && mounted) {
      // No borrar la sesión: solo regresar a bienvenida.
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/bienvenida',
        (route) => false,
      );
    }
  }

  Future<void> _manejarAtras() async {
    // Si hay un menú lateral abierto, cerrarlo primero.
    if (Scaffold.of(context).isDrawerOpen) {
      Navigator.of(context).pop();
      return;
    }

    // Si hay un módulo anterior, regresar a él.
    if (_historialModulos.length > 1) {
      _volverModuloAnterior();
      return;
    }

    // Si estamos en Inicio, preguntar si desea salir.
    await _confirmarSalir();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _manejarAtras();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final ancho = constraints.maxWidth;
          final esEscritorio = ancho >= 900;

          return Scaffold(
            backgroundColor: AppColors.sitioBackground,
            drawer: esEscritorio
                ? null
                : Drawer(
                    backgroundColor: AppColors.sitioSurface,
                    width: ancho < 400 ? ancho * 0.86 : 330,
                    child: NavegacionSitio(
                      indiceActual: _indiceActual,
                      titulos: _titulos,
                      iconos: _iconos,
                      modoEscritorio: false,
                      menuMovil: true,
                      onSeleccionar: _seleccionarModuloMovil,
                      onCerrarSesion: _cerrarSesion,
                    ),
                  ),
            body: SafeArea(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (esEscritorio)
                    NavegacionSitio(
                      indiceActual: _indiceActual,
                      titulos: _titulos,
                      iconos: _iconos,
                      modoEscritorio: true,
                      menuMovil: false,
                      onSeleccionar: _cambiarModulo,
                      onCerrarSesion: _cerrarSesion,
                    ),
                  Expanded(
                    child: Column(
                      children: [
                        EncabezadoSitio(
                          titulo: _titulos[_indiceActual],
                          icono: _iconos[_indiceActual],
                          mostrarMenu: !esEscritorio,
                          onMenu: _abrirMenuMovil,
                          onCerrarSesion: _cerrarSesion,
                        ),
                        Expanded(
                          child: ColoredBox(
                            color: AppColors.sitioBackground,
                            child: IndexedStack(
                              index: _indiceActual,
                              children: _pantallas,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
