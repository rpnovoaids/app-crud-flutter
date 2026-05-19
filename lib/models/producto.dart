import 'package:cloud_firestore/cloud_firestore.dart';

class Producto {
  final String id;
  final String nombre;
  final double precio;
  final int stock;
  final DateTime? lastUpdated;

  Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.stock,
    this.lastUpdated,
  });

  factory Producto.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc,
      ) {
    final data = doc.data() ?? {};

    return Producto(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      precio: (data['precio'] ?? 0).toDouble(),
      stock: (data['stock'] ?? 0).toInt(),
      lastUpdated: data['last_updated'] is Timestamp
          ? (data['last_updated'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'precio': precio,
      'stock': stock,
      'last_updated': FieldValue.serverTimestamp(),
    };
  }
}