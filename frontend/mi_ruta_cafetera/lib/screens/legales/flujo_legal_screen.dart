
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'politica_datos_screen.dart';
import 'terminos_condiciones_screen.dart';
import 'autorizacion_datos_screen.dart';

class FlujoLegalScreen extends StatefulWidget {
  final VoidCallback onFinalizar;

  const FlujoLegalScreen({
    super.key,
    required this.onFinalizar,
  });

  @override
  State<FlujoLegalScreen> createState() => _FlujoLegalScreenState();
}

class _FlujoLegalScreenState extends State<FlujoLegalScreen> {
  int _pantallaActual = 0;

  DateTime? _ultimoIntentoSalida;

  // Avanza al siguiente documento.
  void _siguiente() {
    if (_pantallaActual < 2) {
      setState(() {
        _pantallaActual++;
      });
    }
  }

  // Retrocede únicamente entre documentos legales.
  void _atras() {
    if (_pantallaActual > 0) {
      setState(() {
        _pantallaActual--;
      });
    }
  }

  // Solicita confirmación para salir de la aplicación.
  Future<void> _solicitarSalida() async {
    final ahora = DateTime.now();

    if (_ultimoIntentoSalida == null ||
        ahora.difference(_ultimoIntentoSalida!) >
            const Duration(seconds: 2)) {
      _ultimoIntentoSalida = ahora;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Si deseas salir de Mi Ruta Cafetera, '
              'vuelve a intentarlo.',
            ),
            duration: Duration(seconds: 2),
          ),
        );

      return;
    }

    _ultimoIntentoSalida = null;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    final salir = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('¿Deseas salir?'),
          content: const Text(
            '¿Estás segura de que deseas salir de Mi Ruta Cafetera?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Seguir aquí'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Salir'),
            ),
          ],
        );
      },
    );

    if (salir == true) {
      await SystemNavigator.pop();
    }
  }

  // Controla el botón físico de retroceso.
  void _manejarRetroceso(bool didPop) {
    if (didPop) return;

    if (_pantallaActual > 0) {
      _atras();
    } else {
      _solicitarSalida();
    }
  }

  // Detecta el gesto de deslizar de izquierda a derecha.
  void _manejarDeslizamiento(DragEndDetails details) {
    final velocidad = details.primaryVelocity ?? 0;

    if (velocidad > 250) {
      if (_pantallaActual > 0) {
        _atras();
      } else {
        _solicitarSalida();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget pantalla;

    switch (_pantallaActual) {
      case 0:
        pantalla = PoliticaDatosScreen(
          onAtras: null,
          onSiguiente: _siguiente,
        );
        break;

      case 1:
        pantalla = TerminosCondicionesScreen(
          onAtras: _atras,
          onSiguiente: _siguiente,
        );
        break;

      case 2:
        pantalla = AutorizacionDatosScreen(
          onAtras: _atras,
          onAceptar: widget.onFinalizar,
        );
        break;

      default:
        pantalla = const SizedBox.shrink();
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        _manejarRetroceso(didPop);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: _manejarDeslizamiento,
        child: pantalla,
      ),
    );
  }
}
