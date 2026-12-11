class Genero {
  final int idGenero;
  final String nombre;

  const Genero({
    required this.idGenero,
    required this.nombre,
  });

  // Construir un genero a partir de un registro de PostgreSQL.
  factory Genero.fromMap(Map<String, dynamic> map) {
    return Genero(
      idGenero: (map['id_genero'] as num).toInt(),
      nombre: map['nombre'] as String,
    );
  }

  // Convertir el genero en un objeto JSON.
  Map<String, dynamic> toJson() {
    return {
      'idGenero': idGenero,
      'nombre': nombre,
    };
  }
}