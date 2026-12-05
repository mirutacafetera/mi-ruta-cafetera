
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/usuario/preferencias_service.dart';
import '../../theme/app_colors.dart';

class SeleccionIdiomaScreen extends StatefulWidget {
  final Future<void> Function() onContinuar;

  const SeleccionIdiomaScreen({
    super.key,
    required this.onContinuar,
  });

  @override
  State<SeleccionIdiomaScreen> createState() =>
      _SeleccionIdiomaScreenState();
}

class _SeleccionIdiomaScreenState
    extends State<SeleccionIdiomaScreen> {
  IdiomaApp _idiomaSeleccionado = IdiomaApp.es;
  bool _cargando = false;
  bool _dialogoAbierto = false;

  // Muestra directamente la confirmación para salir.
  Future<void> _solicitarSalida() async {
    if (_dialogoAbierto) return;

    _dialogoAbierto = true;

    final esEspanol = _idiomaSeleccionado == IdiomaApp.es;

    final salir = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            esEspanol
                ? '¿Deseas salir?'
                : 'Do you want to exit?',
          ),
          content: Text(
            esEspanol
                ? '¿Estás segura de que deseas salir de Mi Ruta Cafetera?'
                : 'Are you sure you want to leave Mi Ruta Cafetera?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: Text(
                esEspanol ? 'Seguir aquí' : 'Stay here',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(
                esEspanol ? 'Salir' : 'Exit',
              ),
            ),
          ],
        );
      },
    );

    _dialogoAbierto = false;

    if (!mounted) return;

    if (salir == true) {
      await SystemNavigator.pop();
    }
  }

  // Controla el botón físico de retroceso.
  void _manejarRetroceso(bool didPop) {
    if (!didPop) {
      _solicitarSalida();
    }
  }

  // Detecta el gesto de deslizar de izquierda a derecha.
  void _manejarDeslizamiento(DragEndDetails details) {
    final velocidad = details.primaryVelocity ?? 0;

    if (velocidad > 250) {
      _solicitarSalida();
    }
  }

  // Guarda el idioma seleccionado y continúa.
  Future<void> _continuar() async {
    if (_cargando) return;

    setState(() => _cargando = true);

    try {
      final preferencias = PreferenciasService.instance;

      await preferencias.cambiarIdioma(_idiomaSeleccionado);
      await preferencias.guardarSeleccionInicialIdioma();

      if (!mounted) return;

      await widget.onContinuar();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _idiomaSeleccionado == IdiomaApp.en
                ? 'The language could not be saved. Please try again.'
                : 'No se pudo guardar el idioma. Inténtalo nuevamente.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  // Tarjeta para seleccionar cada idioma.
  Widget _opcionIdioma({
    required IdiomaApp idioma,
    required String bandera,
    required String titulo,
    required String descripcion,
  }) {
    final seleccionado = _idiomaSeleccionado == idioma;

    return InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: _cargando
          ? null
          : () {
              setState(() {
                _idiomaSeleccionado = idioma;
              });
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: seleccionado
              ? AppColors.creamLight
              : AppColors.surface,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: seleccionado
                ? AppColors.secondary
                : AppColors.border,
            width: seleccionado ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow.withValues(alpha: 0.5),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                bandera,
                style: const TextStyle(fontSize: 32),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    descripcion,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              seleccionado
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: seleccionado
                  ? AppColors.secondary
                  : AppColors.textSecondary,
              size: 25,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esEspanol = _idiomaSeleccionado == IdiomaApp.es;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        _manejarRetroceso(didPop);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: _manejarDeslizamiento,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: AppColors.primary,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
            systemNavigationBarColor: AppColors.background,
            systemNavigationBarIconBrightness: Brightness.dark,
          ),
          child: Scaffold(
            backgroundColor: AppColors.primary,
            body: SafeArea(
              child: Column(
                children: [
                  // ENCABEZADO VERDE
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(
                      24, 30, 24, 30,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(25),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Icon(
                            Icons.language_rounded,
                            color: Colors.white,
                            size: 43,
                          ),
                        ),
                        const SizedBox(height: 19),
                        const Text(
                          'MI RUTA CAFETERA',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          esEspanol
                              ? 'Selecciona tu idioma'
                              : 'Choose your language',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          esEspanol
                              ? 'Elige cómo deseas disfrutar tu experiencia.'
                              : 'Choose how you would like to enjoy your experience.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // CONTENIDO BEIGE
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      color: AppColors.background,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(
                              22, 28, 22, 24,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight - 52,
                              ),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 430,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(19),
                                        decoration: BoxDecoration(
                                          color: AppColors.creamLight,
                                          borderRadius: BorderRadius.circular(18),
                                          border: Border.all(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              esEspanol
                                                  ? '¿En qué idioma prefieres continuar?'
                                                  : 'Which language would you prefer?',
                                              style: const TextStyle(
                                                color: AppColors.textPrimary,
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 7),
                                            Text(
                                              esEspanol
                                                  ? 'Podrás disfrutar la aplicación en el idioma que elijas.'
                                                  : 'You can enjoy the app in the language you choose.',
                                              style: const TextStyle(
                                                color: AppColors.textSecondary,
                                                fontSize: 12,
                                                height: 1.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 20),

                                      _opcionIdioma(
                                        idioma: IdiomaApp.es,
                                        bandera: '🇨🇴',
                                        titulo: 'Español',
                                        descripcion: 'Continuar en español',
                                      ),

                                      const SizedBox(height: 14),

                                      _opcionIdioma(
                                        idioma: IdiomaApp.en,
                                        bandera: '🇺🇸',
                                        titulo: 'English',
                                        descripcion: 'Continue in English',
                                      ),

                                      const SizedBox(height: 30),

                                      SizedBox(
                                        height: 54,
                                        child: ElevatedButton.icon(
                                          onPressed:
                                              _cargando ? null : _continuar,
                                          icon: _cargando
                                              ? const SizedBox(
                                                  width: 19,
                                                  height: 19,
                                                  child:
                                                      CircularProgressIndicator(
                                                    color: Colors.white,
                                                    strokeWidth: 2.3,
                                                  ),
                                                )
                                              : const Icon(
                                                  Icons.arrow_forward_rounded,
                                                  size: 20,
                                                ),
                                          label: Text(
                                            esEspanol
                                                ? 'Continuar'
                                                : 'Continue',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primary,
                                            foregroundColor: Colors.white,
                                            disabledBackgroundColor:
                                                AppColors.primary.withValues(
                                              alpha: 0.6,
                                            ),
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 22),

                                      Text(
                                        esEspanol
                                            ? 'Tu aventura por la Ruta Mágica del Café comienza aquí.'
                                            : 'Your adventure along the Magical Coffee Route starts here.',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 11,
                                          height: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
