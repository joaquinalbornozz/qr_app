import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';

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
    // Usamos una expresión regular simple para detectar patrones de URL
    final urlRegex = RegExp(
      r'^(?:http|https):\/\/'
      r'(?:[a-zA-Z0-9-]+\.)+[a-zA-Z]{2,}(?:\/[\w-]*)*',
      caseSensitive: false,
    );
    return urlRegex.hasMatch(text);
  }

  // Función para copiar el resultado al portapapeles
  void _copyToClipboard() {
    if (scanResult != null) {
      Clipboard.setData(ClipboardData(text: scanResult!));
      _showSnackbar("Resultado copiado al portapapeles.", Colors.blue);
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
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // 1. Visor de la cámara con MobileScanner
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.indigo, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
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
                        style: TextStyle(color: Colors.red),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 2. Contenedor de Resultado
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: scanResult == null
                  ? Colors.grey.shade100
                  : Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.indigo.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Resultado del Escaneo:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  scanResult ?? 'Escaneando...',
                  style: TextStyle(
                    color: scanResult == null
                        ? Colors.grey.shade600
                        : Colors.black87,
                  ),
                  softWrap: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          if (scanResult != null)
            Row(
              children: [
                // Botón Copiar
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.copy),
                    label: const Text('Copiar'),
                    onPressed: _copyToClipboard,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Botón Abrir Enlace (solo si es un link)
                if (scanResult != null && _isUrl(scanResult!))
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Abrir Enlace'),
                      onPressed: _launchUrl,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
              ],
            ),

          // 3. Botón para reiniciar escaneo
          ElevatedButton.icon(
            icon: const Icon(Icons.replay),
            label: const Text('Escanear de Nuevo'),
            onPressed: () {
              setState(() {
                scanResult = null;
                isScanning = true; // Reiniciar el estado para iniciar la cámara
              });
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 45),
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
