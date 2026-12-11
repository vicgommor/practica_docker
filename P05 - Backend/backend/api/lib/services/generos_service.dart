import '../models/genero.dart';
import '../repositories/generos_repository.dart';

class GenerosService {
  final GenerosRepository _repository;

  GenerosService(this._repository);

  // Obtener todos los generos.
  Future<List<Genero>> getAllGeneros() {
    return _repository.findAll();
  }

  // Obtener un genero por identificador.
  Future<Genero?> getGeneroById(int id) {
    _validateId(id);
    return _repository.findById(id);
  }

  // Crear un genero.
  Future<Genero> createGenero({required String nombre}) async {
    final cleanNombre = _validateNombre(nombre);

    return _repository.create(nombre: cleanNombre);
  }

  // Actualizar un genero.
  Future<Genero?> updateGenero({
    required int id,
    required String nombre,
  }) async {
    _validateId(id);

    final cleanNombre = _validateNombre(nombre);

    return _repository.update(id: id, nombre: cleanNombre);
  }

  // Validar el identificador.
  void _validateId(int id) {
    if (id <= 0) {
      throw ArgumentError('El identificador debe ser un número positivo.');
    }
  }

  // Validar y normalizar el nombre.
  String _validateNombre(String nombre) {
    final cleanNombre = nombre.trim();

    if (cleanNombre.isEmpty) {
      throw ArgumentError('El nombre es obligatorio.');
    }

    if (cleanNombre.length > 50) {
      throw ArgumentError('El nombre no puede superar los 50 caracteres.');
    }

    return cleanNombre;
  }
}