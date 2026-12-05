
import 'package:flutter/material.dart';

import 'l10n/textos.dart';
import 'screens/admin/pantalla_administrador.dart';
import 'screens/legales/flujo_legal_screen.dart';
import 'screens/mapa_screen_2.dart';
import 'screens/publico/bienvenida_screen.dart';
import 'screens/publico/public_shell_screen.dart';
import 'screens/publico/seleccion_idioma_screen.dart';
import 'screens/sitio/panel_sitio_screen.dart';
import 'screens/sitio/sitio_login_screen.dart';
import 'screens/usuario/login_usuario_screen.dart';
import 'screens/usuario/registro_usuario_screen.dart';
import 'services/admin/admin_servicio_autenticacion.dart';
import 'services/google_auth_service.dart';
import 'services/sitio/sitio_sesion_service.dart';
import 'services/usuario/preferencias_service.dart';
import 'services/usuario/usuario_sesion_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GoogleAuthService.instance.initialize();
  await AdminServicioAutenticacion.cargarToken();
  await UsuarioSesionService.instance.restaurar();
  await PreferenciasService.instance.restaurar();

  PreferenciasService.instance.idioma.addListener(
    Textos.reconstruirArbol,
  );

  runApp(const MiRutaCafeteraApp());
}

class MiRutaCafeteraApp extends StatelessWidget {
  const MiRutaCafeteraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<FuenteApp>(
      valueListenable: PreferenciasService.instance.fuente,
      builder: (context, fuente, _) {
        return _construirApp(fuente);
      },
    );
  }

  Widget _construirApp(FuenteApp fuente) {
    return MaterialApp(
      title: 'Mi Ruta Cafetera',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.construir(fontFamily: fuente.familia),

      builder: (context, child) {
        return ValueListenableBuilder<IdiomaApp>(
          valueListenable: PreferenciasService.instance.idioma,
          builder: (context, idioma, _) {
            return IdiomaScope(
              idioma: idioma,
              child: ValueListenableBuilder<TamanoTexto>(
                valueListenable:
                    PreferenciasService.instance.tamanoTexto,
                builder: (context, tamano, _) {
                  final media = MediaQuery.of(context);
                  final escalaSistema = media.textScaler.scale(1.0);

                  return MediaQuery(
                    data: media.copyWith(
                      textScaler: TextScaler.linear(
                        (escalaSistema * tamano.factor)
                            .clamp(0.8, 1.8)
                            .toDouble(),
                      ),
                    ),
                    child: child ?? const SizedBox.shrink(),
                  );
                },
              ),
            );
          },
        );
      },

      initialRoute: '/',

      routes: {
        // ENTRADA PRINCIPAL.
        // PRIMERO: SELECCIÓN DEL IDIOMA.
        '/': (context) {
          if (!PreferenciasService
              .instance.idiomaInicialSeleccionado) {
            return SeleccionIdiomaScreen(
              onContinuar: () async {
                Navigator.of(context).pushNamed('/');
              },
            );
          }

          // SEGUNDO: DOCUMENTOS LEGALES.
          if (!PreferenciasService
              .instance.documentosLegalesAceptados) {
            return FlujoLegalScreen(
              onFinalizar: () async {
                await PreferenciasService.instance
                    .guardarAceptacionDocumentosLegales();

                if (!context.mounted) return;

                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/bienvenida',
                  (route) => false,
                );
              },
            );
          }

          // TERCERO: COMPROBAR SESIONES GUARDADAS.
          return const PantallaInicioSesionRestaurada();
        },

        // BIENVENIDA: PRIMERA PANTALLA DEL USUARIO.
        '/bienvenida': (context) {
          return const BienvenidaScreen();
        },

        // INICIO PRINCIPAL DEL USUARIO AUTENTICADO.
        // SIEMPRE COMIENZA EN LA PESTAÑA INICIO.
        '/inicio': (context) {
          return const PublicShellScreen(
            initialIndex: 0,
          );
        },

        // ADMINISTRADOR.
        '/admin': (context) {
          return const PantallaAdministrador(
            nombre: 'Administrador',
            email: 'admin@mirutacafetera.com',
          );
        },

        // SITIO TURÍSTICO.
        '/sitio-login': (context) {
          return const SitioLoginScreen();
        },

        '/panel-sitio': (context) {
          return const PanelSitioScreen();
        },

        // MAPA.
        // SE CONSERVA ESTA RUTA PARA LOS ACCESOS DIRECTOS.
        '/mapa': (context) {
          if (UsuarioSesionService.instance.sesionActual.value == null) {
            return const LoginUsuarioScreen();
          }

          return const MapaScreen2();
        },

        // USUARIO.
        '/login-usuario': (context) {
          return const LoginUsuarioScreen();
        },

        '/registro-usuario': (context) {
          return const RegistroUsuarioScreen();
        },
      },
    );
  }
}

// COMPROBAR LAS SESIONES GUARDADAS AL INICIAR LA APLICACIÓN.
class PantallaInicioSesionRestaurada extends StatefulWidget {
  const PantallaInicioSesionRestaurada({super.key});

  @override
  State<PantallaInicioSesionRestaurada> createState() =>
      _PantallaInicioSesionRestauradaState();
}

class _PantallaInicioSesionRestauradaState
    extends State<PantallaInicioSesionRestaurada> {
  @override
  void initState() {
    super.initState();
    _comprobarSesiones();
  }

  Future<void> _comprobarSesiones() async {
    // ADMINISTRADOR.
    final tokenAdmin = AdminServicioAutenticacion.tokenAdmin;

    if (tokenAdmin != null && tokenAdmin.isNotEmpty) {
      _navegar('/admin');
      return;
    }

    // USUARIO.
    // SI TIENE SESIÓN, ENTRAR A INICIO, NO AL MAPA.
    if (UsuarioSesionService.instance.sesionActual.value != null) {
      _navegar('/inicio');
      return;
    }

    // SITIO TURÍSTICO.
    final servicioSitio = SitioSesionService();
    final haySesionSitio = await servicioSitio.haySesionActiva();

    if (!mounted) return;

    if (haySesionSitio) {
      _navegar('/panel-sitio');
      return;
    }

    // SI NO HAY SESIONES, IR A BIENVENIDA.
    _navegar('/bienvenida');
  }

  void _navegar(String ruta) {
    if (!mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Navigator.of(context).pushNamedAndRemoveUntil(
        ruta,
        (route) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
