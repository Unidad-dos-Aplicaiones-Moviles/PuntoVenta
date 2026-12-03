import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'datos/base_datos.dart';
import 'datos/repositorio_productos.dart';
import 'datos/repositorio_ventas.dart';
import 'dominio/producto.dart';
import 'presentacion/caja_viewmodel.dart';
import 'presentacion/pantalla_venta.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Base de datos en un archivo del teléfono: las ventas y el inventario
  // se conservan aunque se cierre la app.
  final ruta = join(await getDatabasesPath(), 'punto_venta_dolores.db');
  final db = await openDatabase(
    ruta,
    version: 1,
    onCreate: BaseDatos.crearTablas,
  );

  final repoProductos = RepositorioProductos(db);
  final repoVentas = RepositorioVentas(db);

  const productosCatalogo = [
    Producto(
      codigo: 'NV-001',
      nombre: 'Nieve de limón',
      precioCentavos: 2500,
      existencias: 20,
    ),
    Producto(
      codigo: 'NV-002',
      nombre: 'Nieve de tequila',
      precioCentavos: 3500,
      existencias: 15,
    ),
    Producto(
      codigo: 'NV-003',
      nombre: 'Nieve de mantecado',
      precioCentavos: 3000,
      existencias: 12,
    ),
  ];

  // Solo se agregan la primera vez; si ya existen no se duplican.
  final productos = <Producto>[];
  for (final p in productosCatalogo) {
    var guardado = await repoProductos.buscarPorCodigo(p.codigo);
    if (guardado == null) {
      await repoProductos.agregar(p);
      guardado = await repoProductos.buscarPorCodigo(p.codigo);
    }
    productos.add(guardado!);
  }

  final cajaViewModel = CajaViewModel(repoProductos, repoVentas);

  runApp(PuntoVentaApp(
    viewModel: cajaViewModel,
    productosIniciales: productos,
  ));
}

class PuntoVentaApp extends StatelessWidget {
  final CajaViewModel viewModel;
  final List<Producto> productosIniciales;

  const PuntoVentaApp({
    super.key,
    required this.viewModel,
    required this.productosIniciales,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Punto de Venta - Dolores',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF191970),
        ),
        useMaterial3: true,
      ),
      home: PantallaVentaConViewModel(
        viewModel: viewModel,
        productosIniciales: productosIniciales,
      ),
    );
  }
}
