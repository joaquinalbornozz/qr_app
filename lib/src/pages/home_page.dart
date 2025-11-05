import 'package:flutter/material.dart';
import '/src/pages/generador_page.dart';
import '/src/pages/scaner_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Dos pestañas: Generar y Escanear
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Gestor de Códigos QR'),
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.qr_code_2), text: 'Generar QR'),
              Tab(icon: Icon(Icons.qr_code_scanner), text: 'Escanear QR'),
            ],
            labelColor: Colors.white,
            unselectedLabelColor: Colors.indigoAccent,
            indicatorColor: Colors.white,
          ),
        ),
        body: const TabBarView(children: [GeneradorPage(), ScanerPage()]),
      ),
    );
  }
}
