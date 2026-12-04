
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/usuario/usuario_sesion_model.dart';
import '../../services/usuario/usuario_sesion_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../widgets/usuario/boton_ia_flotante.dart';
import '../mapa_screen_2.dart';
import '../usuario/favoritos_usuario_screen.dart';
import '../usuario/rutas_usuario_screen.dart';
import 'home_publico_screen.dart';
import 'perfil_publico_screen.dart';
import '../../l10n/textos.dart';

class PublicShellScreen extends StatefulWidget {
  final int initialIndex;
  final bool mostrarNavegacion;

  const PublicShellScreen({
    super.key,
    this.initialIndex = 0,
    this.mostrarNavegacion = false,
  });

  @override
  State<PublicShellScreen> createState() =>
      _PublicShellScreenState();
}

class _PublicShellScreenState extends State<PublicShellScreen> {
  static const int _totalSecciones = 5;
  static const int _indiceMapa = 1;
  static const int _indicePerfil = 4;

  late int _indiceActual;

  bool _mapaCreado = false;
  bool _permitirSalida = false;

  final List<int> _versiones =
      List<int>.filled(_totalSecciones, 0);

  UsuarioSesionModel? get _sesion =>
      UsuarioSesionService.instance.sesionActual.value;

  @override
  void initState() {
    super.initState();

    _indiceActual = widget.initialIndex
        .clamp(0, _totalSecciones - 1)
        .toInt();

    _mapaCreado = _indiceActual == _indiceMapa;

    UsuarioSesionService.instance.sesionActual
        .addListener(_alCambiarSesion);
  }

  @override
  void dispose() {
    UsuarioSesionService.instance.sesionActual
        .removeListener(_alCambiarSesion);
    super.dispose();
  }

  void _alCambiarSesion() {
    if (!mounted) return;

    final sinSesion = _sesion == null;

    setState(() {
      _indiceActual = 0;
      _mapaCreado = false;

      for (var i = 0; i < _versiones.length; i++) {
        _versiones[i]++;
      }
    });

    if (sinSesion) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        final navegador = Navigator.of(context);

        if (navegador.canPop()) {
          navegador.popUntil((ruta) => ruta.isFirst);
        }
      });
    }
  }

  Future<void> _manejarAtras() async {
    if (_sesion != null && _indiceActual != 0) {
      _cambiarSeccion(0);
      return;
    }

    if (_sesion == null && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }

    final salir = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Tr('Salir'),
          content: const Tr(
            '¿Deseas salir de Mi Ruta Cafetera?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Tr('Cancelar'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Tr('Salir'),
            ),
          ],
        );
      },
    );

    if (salir != true || !mounted) return;

    setState(() {
      _permitirSalida = true;
    });

    await SystemNavigator.pop();
  }

  void _cambiarSeccion(int indice) {
    if (!mounted) return;

    setState(() {
      _indiceActual = indice;

      if (indice == _indiceMapa) {
        _mapaCreado = true;
      } else {
        _versiones[indice]++;
      }
    });
  }

  Widget _construirSeccion(
    int indice,
    UsuarioSesionModel sesion,
  ) {
    final llave = ValueKey<String>(
      'seccion-$indice-${_versiones[indice]}',
    );

    switch (indice) {
      case 0:
        return HomePublicoScreen(
          key: llave,
          onAbrirMapa: () =>
              _cambiarSeccion(_indiceMapa),
        );

      case 1:
        return _mapaCreado
            ? const MapaScreen2()
            : const SizedBox.shrink();

      case 2:
        return FavoritosUsuarioScreen(
          key: llave,
          usuarioId: sesion.id,
          token: sesion.token,
        );

      case 3:
        return RutasUsuarioScreen(
          key: llave,
          usuarioId: sesion.id,
          token: sesion.token,
          mostrarRegresar: false,
        );

      default:
        return PerfilPublicoScreen(key: llave);
    }
  }

  // ============================================================
  // NAVEGACIÓN INFERIOR
  // ============================================================

  Widget _construirNavegacion() {
    const items = <_DatosItem>[
      _DatosItem(Icons.home_rounded, 'Inicio'),
      _DatosItem(Icons.map_rounded, 'Mapa'),
      _DatosItem(Icons.favorite_rounded, 'Favoritos'),
      _DatosItem(Icons.route_rounded, 'Rutas'),
      _DatosItem(Icons.person_rounded, 'Perfil'),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.pageHorizontalSmall,
          0,
          AppDimensions.pageHorizontalSmall,
          AppDimensions.navigationBarBottomMargin,
        ),
        child: SizedBox(
          height: AppDimensions.navigationBarHeight,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingXs,
                    ),
                    child: _ItemNavegacion(
                      icono: items[i].icono,
                      etiqueta: items[i].etiqueta,
                      seleccionado: _indiceActual == i,
                      onTap: () => _cambiarSeccion(i),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BOTÓN FLOTANTE DE IA
  // ============================================================

  double _alturaMenu(BuildContext context) {
    return MediaQuery.viewPaddingOf(context).bottom +
        AppDimensions.navigationBarHeight +
        AppDimensions.navigationBarBottomMargin;
  }

  Widget _construirBotonIa() {
    final tecladoVisible =
        MediaQuery.of(context).viewInsets.bottom > 0;

    if (_indiceActual == _indicePerfil || tecladoVisible) {
      return const SizedBox.shrink();
    }

    return Positioned.fill(
      child: MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: _alturaMenu(context),
          ),
          child: BotonIaFlotante(
            inicioIzquierda: _indiceActual == _indiceMapa,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _permitirSalida,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _manejarAtras();
        }
      },
      child: _construirPantalla(),
    );
  }

  Widget _construirPantalla() {
    final sesion = _sesion;

    if (sesion == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: HomePublicoScreen(),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: false,
      extendBody: true,

      body: Stack(
        fit: StackFit.expand,
        children: [
          for (var i = 0; i < _totalSecciones; i++)
            if (i == _indiceActual || i == _indiceMapa)
              Positioned.fill(
                key: ValueKey<String>('pestana-$i'),
                child: Offstage(
                  offstage: i != _indiceActual,
                  child: TickerMode(
                    enabled: i == _indiceActual,
                    child: _construirSeccion(i, sesion),
                  ),
                ),
              ),

          _construirBotonIa(),
        ],
      ),

      // Transparente: el contenido se extiende detrás del menú.
      bottomNavigationBar: Material(
        color: Colors.transparent,
        elevation: 0,
        child: _construirNavegacion(),
      ),
    );
  }
}

// ============================================================
// DATOS DE NAVEGACIÓN
// ============================================================

class _DatosItem {
  final IconData icono;
  final String etiqueta;

  const _DatosItem(this.icono, this.etiqueta);
}

// ============================================================
// BOTÓN DE NAVEGACIÓN
// ============================================================

class _ItemNavegacion extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final bool seleccionado;
  final VoidCallback onTap;

  const _ItemNavegacion({
    required this.icono,
    required this.etiqueta,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorContenido = seleccionado
        ? AppColors.white
        : AppColors.textSecondary;

    return Semantics(
      button: true,
      selected: seleccionado,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(
              milliseconds: AppDimensions.animationFast,
            ),
            curve: Curves.easeOut,
            height: AppDimensions.navigationBarHeight - 12,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingXs,
            ),
            decoration: BoxDecoration(
              color: seleccionado
                  ? AppColors.primary
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(
                AppDimensions.radiusXl,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icono,
                  size: AppDimensions.navigationIcon,
                  color: colorContenido,
                ),
                const SizedBox(
                  height: AppDimensions.spacingXs,
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Tr(
                    etiqueta,
                    style: TextStyle(
                      color: colorContenido,
                      fontSize: 11,
                      fontWeight: seleccionado
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
