import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/producto.dart';

class ProductoService {
  final CollectionReference<Map<String, dynamic>> _productosRef =
  FirebaseFirestore.instance.collection('productos');

  Stream<List<Producto>> obtenerProductos() {
    return _productosRef
        .orderBy('nombre')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => Producto.fromFirestore(doc))
          .toList(),
    );
  }

  Future<void> crearProducto({
    required String nombre,
    required double precio,
    required int stock,
  }) async {
    await _productosRef.add({
      'nombre': nombre,
      'precio': precio,
      'stock': stock,
      'last_updated': FieldValue.serverTimestamp(),
    });
  }

  Future<void> actualizarProducto({
    required String id,
    required String nombre,
    required double precio,
    required int stock,
  }) async {
    await _productosRef.doc(id).update({
      'nombre': nombre,
      'precio': precio,
      'stock': stock,
      'last_updated': FieldValue.serverTimestamp(),
    });
  }

  Future<void> eliminarProducto(String id) async {
    await _productosRef.doc(id).delete();
  }
}