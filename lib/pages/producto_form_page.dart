import 'package:flutter/material.dart';

import '../models/producto.dart';
import '../services/producto_service.dart';

class ProductoFormPage extends StatefulWidget {
  final Producto? producto;

  const ProductoFormPage({
    super.key,
    this.producto,
  });

  @override
  State<ProductoFormPage> createState() => _ProductoFormPageState();
}

class _ProductoFormPageState extends State<ProductoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final ProductoService _productoService = ProductoService();

  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _precioController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();

  bool _guardando = false;

  bool get _modoEdicion => widget.producto != null;

  @override
  void initState() {
    super.initState();

    if (_modoEdicion) {
      _nombreController.text = widget.producto!.nombre;
      _precioController.text = widget.producto!.precio.toString();
      _stockController.text = widget.producto!.stock.toString();
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _guardarProducto() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _guardando = true;
    });

    final nombre = _nombreController.text.trim();
    final precio = double.parse(_precioController.text.trim());
    final stock = int.parse(_stockController.text.trim());

    try {
      if (_modoEdicion) {
        await _productoService.actualizarProducto(
          id: widget.producto!.id,
          nombre: nombre,
          precio: precio,
          stock: stock,
        );
      } else {
        await _productoService.crearProducto(
          nombre: nombre,
          precio: precio,
          stock: stock,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _modoEdicion
                ? 'Producto actualizado correctamente'
                : 'Producto registrado correctamente',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  String? _validarNombre(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El nombre es obligatorio';
    }

    return null;
  }

  String? _validarPrecio(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El precio es obligatorio';
    }

    final precio = double.tryParse(value.trim());

    if (precio == null) {
      return 'Ingresa un precio válido';
    }

    if (precio < 0) {
      return 'El precio no puede ser negativo';
    }

    return null;
  }

  String? _validarStock(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El stock es obligatorio';
    }

    final stock = int.tryParse(value.trim());

    if (stock == null) {
      return 'Ingresa un stock válido';
    }

    if (stock < 0) {
      return 'El stock no puede ser negativo';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _modoEdicion ? 'Editar producto' : 'Registrar producto',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del producto',
                  border: OutlineInputBorder(),
                ),
                validator: _validarNombre,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _precioController,
                decoration: const InputDecoration(
                  labelText: 'Precio',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: _validarPrecio,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _stockController,
                decoration: const InputDecoration(
                  labelText: 'Stock',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: _validarStock,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: _guardando
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.save),
                  label: Text(
                    _guardando
                        ? 'Guardando...'
                        : _modoEdicion
                        ? 'Actualizar'
                        : 'Registrar',
                  ),
                  onPressed: _guardando ? null : _guardarProducto,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}