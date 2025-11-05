import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:qr_flutter/qr_flutter.dart';

class GeneradorPage extends StatefulWidget {
  const GeneradorPage({super.key});

  @override
  State<GeneradorPage> createState() => _GeneradorPageState();
}

class _GeneradorPageState extends State<GeneradorPage> {
  // Key global para capturar el widget de QR y convertirlo en imagen.
  final GlobalKey qrKey = GlobalKey();
  String qrData = '';
  final TextEditingController _controller = TextEditingController();

  // Función para guardar el QR en la galería/disco
  Future<void> _saveQR() async {
    try {
      if (qrData.isEmpty) {
        throw Exception("No hay un código QR para guardar.");
      }

      // 1. Renderizar el widget como imagen
      RenderRepaintBoundary boundary =
          qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      // 2. Usar image_gallery_saver para guardar
      final result = await ImageGallerySaverPlus.saveImage(
        pngBytes,
        quality: 100,
        name: "qr_generado_${DateTime.now().millisecondsSinceEpoch}",
      );

      // 3. Mostrar mensaje de éxito
      if (result['isSuccess'] == true) {
        _showSnackbar("¡QR Guardado!", Colors.green);
      } else {
        throw Exception("Fallo al guardar la imagen.");
      }
    } catch (e) {
      _showSnackbar("Error al guardar: ${e.toString()}", Colors.red);
    }
  }

  // Helper para mostrar mensajes temporales
  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // 1. Campo de entrada de texto
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'Introduce Texto o URL',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              prefixIcon: Icon(Icons.link),
            ),
            maxLines: 3,
            onChanged: (value) {
              // Generación instantánea (opcional) o se puede usar un botón.
              // setState(() { qrData = value; });
            },
          ),
          const SizedBox(height: 16),

          // 2. Botón de Generar
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text('Generar QR', style: TextStyle(fontSize: 16)),
            onPressed: () {
              setState(() {
                qrData = _controller.text.trim();
              });
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 30),

          // 3. Visualización del QR y botón de Descarga
          if (qrData.isNotEmpty) ...[
            // Contenedor RepaintBoundary para capturar el widget como imagen
            RepaintBoundary(
              key: qrKey,
              child: QrImageView(
                data: qrData,
                version: QrVersions.auto,
                size: 250.0,
                // Opciones de estilo
                gapless: true,
                embeddedImage: const AssetImage(
                  'assets/logo.png',
                ), // Asume que tienes un logo en assets/
                embeddedImageStyle: const QrEmbeddedImageStyle(
                  size: Size(50, 50),
                ),
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 30),

            ElevatedButton.icon(
              icon: const Icon(Icons.download),
              label: const Text('Descargar QR', style: TextStyle(fontSize: 16)),
              onPressed: _saveQR,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ] else
            // Mensaje de espera
            Container(
              height: 250,
              width: 250,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.grey.shade300,
                  style: BorderStyle.solid,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  'Ingresa texto o URL\ny haz clic en Generar',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
