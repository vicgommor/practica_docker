import '../models/pelicula.dart';
import '../repositories/peliculas_repository.dart';

class PeliculasService {
  final PeliculasRepository _repository;

  PeliculasService(this._repository);

  // Obtener todas las peliculas.
  Future<List<Pelicula>> getAllPeliculas() {
    return _repository.findAll();
  }

  // Obtener una pelicula por identificador.
  Future<Pelicula?> getPeliculaById(int id) {
    _validateId(id);
    return _repository.findById(id);
  }

  // Crear una pelicula.
  Future<Pelicula> createPelicula({
    required String titulo,
    required int? anio,
    required int? duracion,
    required int? idGenero,
  }) async {
    final cleanTitulo = _validateTitulo(titulo);

    return _repository.create(
      titulo: cleanTitulo,
      anio: anio,
      duracion: duracion,
      idGenero: idGenero,
    );
  }

  // Actualizar una pelicula.
  Future<Pelicula?> updatePelicula({
    required int id,
    required String titulo,
    required int? anio,
    required int? duracion,
    required int? idGenero,
  }) async {
    _validateId(id);

    final cleanTitulo = _validateTitulo(titulo);

    return _repository.update(
      id: id,
      titulo: cleanTitulo,
      anio: anio,
      duracion: duracion,
      idGenero: idGenero,
    );
  }

  // Validar el identificador.
  void _validateId(int id) {
    if (id <= 0) {
      throw ArgumentError('El identificador debe ser un número positivo.');
    }
  }

  // Validar y normalizar el titulo.
  String _validateTitulo(String titulo) {
    final cleanTitulo = titulo.trim();

    if (cleanTitulo.isEmpty) {
      throw ArgumentError('El titulo es obligatorio.');
    }

    if (cleanTitulo.length > 100) {
      throw ArgumentError('El titulo no puede superar los 100 caracteres.');
    }

    return cleanTitulo;
  }
}