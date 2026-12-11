class Pelicula {
  final int idPelicula;
  final String titulo;
  final int? anio;
  final int? duracion;
  final int? idGenero;

  const Pelicula({
    required this.idPelicula,
    required this.titulo,
    required this.anio,
    required this.duracion,
    required this.idGenero,
  });

  // Construir una pelicula a partir de un registro de PostgreSQL.
  factory Pelicula.fromMap(Map<String, dynamic> map) {
    return Pelicula(
      idPelicula: (map['id_pelicula'] as num).toInt(),
      titulo: map['titulo'] as String,
      anio: (map['anio'] as num?)?.toInt(),
      duracion: (map['duracion'] as num?)?.toInt(),
      idGenero: (map['id_genero'] as num?)?.toInt(),
    );
  }

  // Convertir la pelicula en un objeto JSON.
  Map<String, dynamic> toJson() {
    return {
      'idPelicula': idPelicula,
      'titulo': titulo,
      'anio': anio,
      'duracion': duracion,
      'idGenero': idGenero,
    };
  }
}