class Armazon {
  // 'final' significa que la variable solo se asigna una vez (inmutabilidad).
  // Es similar a 'val' en Kotlin.
  final int id;
  final String nombre;
  final DateTime? fechaRegistro; // El '?' indica que puede ser null (Nullable)

  // Constructor estándar con parámetros nombrados ({...}).
  // 'required' obliga a pasar el dato.
  Armazon({
    required this.id,
    required this.nombre,
    this.fechaRegistro,
  });

  // Factory Constructor: Un patrón muy usado en Dart.
  // A diferencia de un constructor normal, 'factory' puede procesar datos antes de
  // devolver una instancia. Ideal para convertir JSON (Map) en Objetos.
  factory Armazon.fromMap(Map<String, dynamic> map) {
    return Armazon(
      // Mapeamos las columnas exactas de tu tabla Supabase
      id: map['cod_armazon'] as int,
      nombre: map['nombre_armazon'] as String,
      // DateTime.tryParse evita que la app explote si el formato de fecha es raro
      fechaRegistro: map['fecha_timestamp'] != null 
          ? DateTime.tryParse(map['fecha_timestamp']) 
          : null,
    );
  }
}