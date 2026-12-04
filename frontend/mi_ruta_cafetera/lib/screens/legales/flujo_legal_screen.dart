
import 'package:flutter/material.dart';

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

  // Avanza únicamente al pulsar el botón Siguiente.
  void _siguiente() {
    if (_pantallaActual < 2) {
      setState(() {
        _pantallaActual++;
      });
    }
  }

  // Regresa a la pantalla anterior.
  void _atras() {
    if (_pantallaActual > 0) {
      setState(() {
        _pantallaActual--;
      });
    }
  }

  // Cualquier deslizamiento horizontal regresa.
  void _manejarDeslizamiento(DragEndDetails details) {
    final velocidad = details.primaryVelocity ?? 0;

    if (velocidad.abs() > 100) {
      _atras();
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget pantalla;

    switch (_pantallaActual) {
      case 0:
        pantalla = PoliticaDatosScreen(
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

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: _manejarDeslizamiento,
      child: pantalla,
    );
  }
}
