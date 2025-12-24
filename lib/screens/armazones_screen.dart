import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/armazon_repository.dart';
import '../models/armazon.dart';
import 'add_armazon_screen.dart';

class ArmazonesScreen extends ConsumerStatefulWidget {
  const ArmazonesScreen({super.key});

  @override
  ConsumerState<ArmazonesScreen> createState() => _ArmazonesScreenState();
}

class _ArmazonesScreenState extends ConsumerState<ArmazonesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final armazonesValue = ref.watch(armazonesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario de Armazones'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Buscar armazón',
                hintText: 'Escribe para filtrar...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: armazonesValue.when(
              data: (armazones) {
                final filteredList = armazones.where((item) {
                  return item.nombre.toLowerCase().contains(_searchQuery);
                }).toList();

                filteredList.sort(
                  (a, b) =>
                      a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()),
                );

                return _buildListView(filteredList);
              },
              error: (err, stack) => Center(child: Text('Error: $err')),
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ArmazonFormScreen()),
          );
        },
        label: const Text('Nuevo Armazón'),
        icon: const Icon(Icons.add),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildListView(List<Armazon> armazones) {
    if (armazones.isEmpty) {
      return const Center(child: Text("No se encontraron armazones"));
    }

    return ListView.builder(
      itemCount: armazones.length,
      itemBuilder: (context, index) {
        final item = armazones[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              radius: 25,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.1),
              child: Text(
                item.nombre.isNotEmpty
                    ? item.nombre.substring(0, 1).toUpperCase()
                    : '?',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            title: Text(
              item.nombre,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    item.fechaRegistro != null
                        ? item.fechaRegistro.toString().split(' ')[0]
                        : 'Sin fecha',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            trailing: const Icon(Icons.more_vert, color: Colors.grey),
            onTap: () => _showOptions(context, item),
          ),
        );
      },
    );
  }

  void _showOptions(BuildContext context, Armazon item) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text('Editar'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ArmazonFormScreen(armazon: item),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Eliminar'),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDelete(item);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(Armazon item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de que deseas eliminar "${item.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final repository = ArmazonRepository();
        await repository.deleteArmazon(item.id);
        ref.invalidate(armazonesProvider); // Recargar lista

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Armazón eliminado correctamente')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error al eliminar: $e')));
        }
      }
    }
  }
}
