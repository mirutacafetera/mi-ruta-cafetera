
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/admin/controlador_pantalla_administrador.dart';
import '../../controllers/admin/cuenta/cuenta_admin_controlador.dart';
import '../../controllers/admin/cuenta/foto_perfil_admin_controlador.dart';
import '../../services/admin/admin_servicio_autenticacion.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';
import '../../widgets/admin/admin_menu_lateral.dart';
import '../../widgets/admin/fondo_admin.dart';
import '../mapa_screen_2.dart';

import 'admin_inicio.dart';
import 'actividades/pantalla_actividades.dart';
import 'categoria/pantalla_categoria.dart';
import 'contenido/pantalla_contenido.dart';
import 'cuenta/admin_cuenta.dart';
import 'cuenta_sitio/pantalla_cuenta_sitio.dart';
import 'estadistica/pantalla_estadistica.dart';
import 'producto/pantalla_producto.dart';
import 'reporte/pantalla_reporte_admin.dart';
import 'reportes_sitios/pantalla_reportes_sitios_admin.dart';
import 'reserva/pantalla_reserva_admin.dart';
import 'resena/pantalla_resenas_admin.dart';
import 'sitio_turistico/pantalla_lista_sitios.dart';
import 'usuario/pantalla_usuarios_admin.dart';

class PantallaAdministrador extends StatefulWidget {
  final String nombre;
  final String email;

  const PantallaAdministrador({
    super.key,
    required this.nombre,
    required this.email,
  });

  @override
  State<PantallaAdministrador> createState() =>
      _PantallaAdministradorState();
}

class _PantallaAdministradorState extends State<PantallaAdministrador> {
  late final ControladorPantallaAdministrador controlador;
  late final CuentaAdminController cuentaAdminController;
  late final FotoPerfilAdminControlador fotoPerfilControlador;

  final GlobalKey<ScaffoldState> _claveScaffold =
      GlobalKey<ScaffoldState>();

  final List<String> _historialModulos = ['inicio'];

  @override
  void initState() {
    super.initState();

    controlador = ControladorPantallaAdministrador()
      ..addListener(_actualizar);

    cuentaAdminController = CuentaAdminController();
    fotoPerfilControlador = FotoPerfilAdminControlador();

    _cargarCuenta();
  }

  void _actualizar() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _cargarCuenta() async {
    await AdminServicioAutenticacion.cargarToken();

    if (!mounted) return;

    final idAdministrador =
        AdminServicioAutenticacion.idAdministrador;

    if (idAdministrador == null || idAdministrador.isEmpty) {
      return;
    }

    await cuentaAdminController.cargarCuenta(idAdministrador);

    if (!mounted) return;

    await fotoPerfilControlador.cargarFoto(
      idAdministrador: idAdministrador,
    );
  }

  // Cambiar de módulo y guardar el historial.
  void _cambiarModulo(String opcion) {
    final opcionNormalizada = opcion.trim().toLowerCase();

    if (opcionNormalizada.isEmpty ||
        opcionNormalizada == controlador.opcion) {
      return;
    }

    _historialModulos.add(opcionNormalizada);
    controlador.cambiarOpcion(opcionNormalizada);
  }

  // Regresar al módulo anterior.
  void _volverModuloAnterior() {
    if (_historialModulos.length <= 1) return;

    _historialModulos.removeLast();

    final moduloAnterior = _historialModulos.last;

    controlador.cambiarOpcion(moduloAnterior);
  }

  // Cerrar sesión y eliminar las credenciales.
  Future<void> _cerrarSesion() async {
    await AdminServicioAutenticacion.cerrarSesion();

    if (!mounted) return;

    Navigator.of(context).pushNamedAndRemoveUntil(
      '/bienvenida',
      (route) => false,
    );
  }

  // Confirmar cierre de sesión.
  Future<void> _confirmarCerrarSesion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Cerrar sesión'),
          content: const Text(
            '¿Deseas cerrar la sesión de administrador?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Cerrar sesión'),
            ),
          ],
        );
      },
    );

    if (confirmar == true && mounted) {
      await _cerrarSesion();
    }
  }

  // Salir de la aplicación sin eliminar la sesión.
  Future<void> _confirmarSalir() async {
    final salir = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Salir de la aplicación'),
          content: const Text(
            '¿Deseas salir de la aplicación? Tu sesión permanecerá '
            'guardada para que puedas volver a ingresar sin iniciar '
            'sesión nuevamente.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Salir'),
            ),
          ],
        );
      },
    );

    if (salir == true && mounted) {
      // Salir sin eliminar el token ni las credenciales.
      await SystemNavigator.pop();
    }
  }

  // Controlar las opciones del menú lateral.
  void _manejarOpcion(String opcion) {
    final opcionNormalizada = opcion.trim().toLowerCase();

    if (opcionNormalizada == 'logout' ||
        opcionNormalizada == 'cerrar_sesion') {
      _confirmarCerrarSesion();
      return;
    }

    if (opcionNormalizada == 'salir') {
      _confirmarSalir();
      return;
    }

    _cambiarModulo(opcionNormalizada);
  }

  // Controlar el botón físico o gesto de Atrás.
  Future<void> _manejarAtras() async {
    // Si el menú lateral está abierto, cerrarlo primero.
    if (_claveScaffold.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
      return;
    }

    // Si hay módulos anteriores, regresar al anterior.
    if (_historialModulos.length > 1) {
      _volverModuloAnterior();
      return;
    }

    // Si estamos en Inicio, preguntar si desea salir.
    await _confirmarSalir();
  }

  void _abrirMapa() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const MapaScreen2(),
      ),
    );
  }

  void _abrirUsuarios() {
    _cambiarModulo('usuarios');
  }

  @override
  Widget build(BuildContext context) {
    final titulo = switch (controlador.opcion) {
      'contenido' => 'Contenidos',
      'productos' => 'Productos',
      'usuarios' => 'Usuarios',
      'reportes_sitios' => 'Reportes de sitios',
      _ => controlador.titulo,
    };

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _manejarAtras();
      },
      child: Scaffold(
        key: _claveScaffold,
        appBar: AppBar(
          title: Text(titulo),
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          elevation: AppDimensions.elevationNone,
        ),
        drawer: AdminMenuLateral(
          nombre: widget.nombre,
          email: widget.email,
          fotoPerfilControlador: fotoPerfilControlador,
          onOpcionSeleccionada: _manejarOpcion,
          opcionSeleccionada: controlador.opcion,
        ),
        body: FondoAdmin(
          child: _contenido(),
        ),
      ),
    );
  }

  Widget _contenido() {
    switch (controlador.opcion) {
      case 'inicio':
        return _inicio();

      case 'sitios':
        return const PantallaListaSitios();

      case 'actividades':
        return const PantallaActividades();

      case 'productos':
        return const PantallaProducto();

      case 'contenido':
        return const PantallaContenido();

      case 'reportes_sitios':
        return const PantallaReportesSitiosAdmin();

      case 'perfil':
        return AdminCuenta(
          controller: cuentaAdminController,
          fotoPerfilControlador: fotoPerfilControlador,
          onCerrarSesion: _confirmarCerrarSesion,
        );

      case 'categorias':
        return const PantallaCategoria();

      case 'cuentasitio':
        return PantallaCuentasSitio(
          token: AdminServicioAutenticacion.tokenAdmin ?? '',
        );

      case 'estadisticas':
        return const PantallaEstadistica();

      case 'resenas':
        return const PantallaResenasAdmin();

      case 'reservas':
        return const PantallaReservaAdmin();

      case 'reportes':
        return const PantallaReporteAdmin();

      case 'usuarios':
        return const PantallaUsuariosAdmin();

      default:
        return _inicio();
    }
  }

  Widget _inicio() {
    return AdminInicio(
      nombre: widget.nombre,
      email: widget.email,
      fotoPerfilControlador: fotoPerfilControlador,
      onAbrirMapa: _abrirMapa,
      onGestionarSitios: () {
        _cambiarModulo('sitios');
      },
      onGestionarUsuarios: _abrirUsuarios,
      onAbrirCuenta: () {
        _cambiarModulo('perfil');
      },
    );
  }

  @override
  void dispose() {
    controlador.removeListener(_actualizar);
    controlador.dispose();
    cuentaAdminController.dispose();
    fotoPerfilControlador.dispose();
    super.dispose();
  }
}
