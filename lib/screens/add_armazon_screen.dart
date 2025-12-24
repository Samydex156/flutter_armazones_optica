import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/armazon_repository.dart';
import '../models/armazon.dart';

class ArmazonFormScreen extends ConsumerStatefulWidget {
  final Armazon?
  armazon; // Si es null, es modo CREAR. Si tiene datos, es modo EDITAR.

  const ArmazonFormScreen({super.key, this.armazon});

  @override
  ConsumerState<ArmazonFormScreen> createState() => _ArmazonFormScreenState();
}

class _ArmazonFormScreenState extends ConsumerState<ArmazonFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Inicializamos el controlador con el nombre si estamos editando
    _nombreController = TextEditingController(
      text: widget.armazon?.nombre ?? '',
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _saveArmazon() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final repository = ArmazonRepository();

      if (widget.armazon == null) {
        // Modo CREAR
        await repository.addArmazon(_nombreController.text.trim());
      } else {
        // Modo EDITAR
        await repository.updateArmazon(
          widget.armazon!.id,
          _nombreController.text.trim(),
        );
      }

      // Invalidamos el provider para que la lista se recargue al volver
      ref.invalidate(armazonesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.armazon == null
                  ? 'Armazón agregado correctamente'
                  : 'Armazón actualizado correctamente',
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.armazon != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Armazón' : 'Nuevo Armazón'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: SingleChildScrollView(
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isEditing ? Icons.edit_note : Icons.add_circle_outline,
                        size: 64,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        isEditing ? 'Editar Detalles' : 'Nuevo Registro',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      const SizedBox(height: 32),
                      TextFormField(
                        controller: _nombreController,
                        autofocus:
                            !isEditing, // Auto-focus if adding new armazon
                        decoration: const InputDecoration(
                          labelText: 'Nombre del Armazón',
                          prefixIcon: Icon(Icons.remove_red_eye),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Por favor ingrese un nombre';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveArmazon,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            elevation: 2,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  isEditing
                                      ? 'Actualizar Armazón'
                                      : 'Guardar Armazón',
                                  style: const TextStyle(fontSize: 16),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
