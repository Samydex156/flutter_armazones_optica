import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/armazon.dart';

// Definimos el repositorio
class ArmazonRepository {
  // Obtenemos la instancia cliente de Supabase
  final _supabase = Supabase.instance.client;

  // Función asíncrona que devuelve una Lista de Armazones.
  // Future<List<Armazon>> es como Promise<Armazon[]> en TS.
  Future<List<Armazon>> getArmazones() async {
    try {
      // .from('tabla').select() es la sintaxis fluida de Supabase (PostgREST)
      // Equivale a: SELECT * FROM armazon_lente ORDER BY cod_armazon DESC
      final response = await _supabase
          .from('armazon_lente')
          .select()
          .order('cod_armazon', ascending: false);

      // 'response' es una List<dynamic> (lista de mapas JSON).
      // Usamos .map() (programación funcional) para convertir cada JSON en un objeto Armazon.
      final data = response as List<dynamic>;
      return data.map((json) => Armazon.fromMap(json)).toList();
    } catch (e) {
      // En un entorno real, aquí enviaríamos el error a Crashlytics o Sentry
      throw Exception('Error cargando armazones: $e');
    }
  }

  // Función para insertar un nuevo armazón
  Future<void> addArmazon(String nombre) async {
    try {
      await _supabase.from('armazon_lente').insert({
        'nombre_armazon': nombre,
        // 'fecha_timestamp' se genera automáticamente en la BD (default now())
      });
    } catch (e) {
      throw Exception('Error al agregar armazón: $e');
    }
  }

  // Función para actualizar un armazón existente
  Future<void> updateArmazon(int id, String nombre) async {
    try {
      await _supabase
          .from('armazon_lente')
          .update({'nombre_armazon': nombre})
          .eq('cod_armazon', id);
    } catch (e) {
      throw Exception('Error al actualizar armazón: $e');
    }
  }

  // Función para eliminar un armazón
  Future<void> deleteArmazon(int id) async {
    try {
      await _supabase.from('armazon_lente').delete().eq('cod_armazon', id);
    } catch (e) {
      throw Exception('Error al eliminar armazón: $e');
    }
  }
}

// RIVERPOD: Creamos un "Provider" para exponer los datos a la UI.
// 'futureProvider' es especial para llamadas asíncronas. Maneja automáticamente:
// 1. Estado de carga (Loading)
// 2. Estado de error (Error)
// 3. Estado de datos listos (Data)
final armazonesProvider = FutureProvider<List<Armazon>>((ref) async {
  final repository = ArmazonRepository();
  return repository.getArmazones();
});
