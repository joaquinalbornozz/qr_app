import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/responsive.dart';

class ScanerPage extends StatefulWidget {
  const ScanerPage({super.key});

  @override
  State<ScanerPage> createState() => _ScanerPageState();
}

class _ScanerPageState extends State<ScanerPage> {
  String? scanResult;
  bool isScanning = true;

  // Función auxiliar para verificar si el texto es una URL
  bool _isUrl(String text) {
    // Expresión regular más flexible para detectar URLs con o sin protocolo.
    final urlRegex = RegExp(
      r'^(?:(?:https?|ftp):\/\/)?' // protocolo opcional
      r'(?:www\.)?' // "www." opcional
      r'[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}' // dominio principal
      r'(?:\/[^\s]*)?$', // ruta opcional
      caseSensitive: false,
    );

    return urlRegex.hasMatch(text.trim());
  }

  // Función para copiar el resultado al portapapeles
  void _copyToClipboard() {
    if (scanResult != null) {
      Clipboard.setData(ClipboardData(text: scanResult!));
      _showSnackbar("Resultado copiado al portapapeles.", Colors.greenAccent);
    }
  }

  // Función para abrir la URL
  Future<void> _launchUrl() async {
    if (scanResult == null) return;

    // Aseguramos que la URL tenga el esquema (http/https) para launchUrl
    String url = scanResult!;
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    final uri = Uri.parse(url);
    print('Intentando abrir URL: $uri');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      _showSnackbar('No se pudo abrir el enlace: $url', Colors.red);
    }
  }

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
    final responsive = Responsive.of(context);

    return Padding(
      padding: EdgeInsets.all(responsive.wp(4)),
      child: Column(
        children: [
          // 1. Visor de la cámara con MobileScanner
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.indigo,
                  width: responsive.dp(0.25),
                ),
                borderRadius: BorderRadius.circular(responsive.dp(1.2)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(responsive.dp(1)),
                child: MobileScanner(
                  // Desactivar el escaneo si ya encontramos un resultado
                  key: ValueKey(isScanning),
                  controller: MobileScannerController(
                    detectionSpeed: DetectionSpeed.normal,
                    facing: CameraFacing.back,
                    autoStart: isScanning,
                  ),
                  onDetect: (capture) {
                    final List<Barcode> barcodes = capture.barcodes;
                    if (barcodes.isNotEmpty && isScanning) {
                      final code = barcodes.first.rawValue;
                      if (code != null) {
                        setState(() {
                          scanResult = code;
                          isScanning =
                              false; // Detener escaneo después del primer éxito
                        });
                      }
                    }
                  },
                  errorBuilder: (context, error) {
                    return Center(
                      child: Text(
                        "Error de Cámara",
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: responsive.dp(1.6),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          SizedBox(height: responsive.hp(2.2)),

          // 2. Contenedor de Resultado
          Container(
            padding: EdgeInsets.all(responsive.wp(3)),
            width: double.infinity,
            decoration: BoxDecoration(
              color: scanResult == null
                  ? Colors.grey.shade100
                  : Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(responsive.dp(1)),
              border: Border.all(
                color: Colors.indigo.shade200,
                width: responsive.dp(0.12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resultado del Escaneo:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: responsive.dp(1.8),
                  ),
                ),
                SizedBox(height: responsive.hp(1)),
                Text(
                  scanResult ?? 'Escaneando...',
                  style: TextStyle(
                    color: scanResult == null
                        ? Colors.grey.shade600
                        : Colors.black87,
                    fontSize: responsive.dp(1.6),
                  ),
                  softWrap: true,
                ),
              ],
            ),
          ),
          SizedBox(height: responsive.hp(1.2)),

          if (scanResult != null)
            Row(
              children: [
                // Botón Copiar
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.copy, size: responsive.dp(1.8)),
                    label: Text(
                      'Copiar',
                      style: TextStyle(fontSize: responsive.dp(1.6)),
                    ),
                    onPressed: _copyToClipboard,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(responsive.dp(1)),
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: responsive.hp(1.6),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: responsive.wp(2)),

                // Botón Abrir Enlace (solo si es un link)
                if (scanResult != null && _isUrl(scanResult!))
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.open_in_new, size: responsive.dp(1.8)),
                      label: Text(
                        'Abrir Enlace',
                        style: TextStyle(fontSize: responsive.dp(1.6)),
                      ),
                      onPressed: _launchUrl,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(responsive.dp(1)),
                        ),
                        padding: EdgeInsets.symmetric(
                          vertical: responsive.hp(1.6),
                        ),
                      ),
                    ),
                  ),
              ],
            ),

          SizedBox(height: responsive.hp(1.6)),

          // 3. Botón para reiniciar escaneo
          ElevatedButton.icon(
            icon: Icon(Icons.replay, size: responsive.dp(1.9)),
            label: Text(
              'Escanear de Nuevo',
              style: TextStyle(fontSize: responsive.dp(1.7)),
            ),
            onPressed: () {
              setState(() {
                scanResult = null;
                isScanning = true; // Reiniciar el estado para iniciar la cámara
              });
            },
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, responsive.hp(6)),
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(responsive.dp(1)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
