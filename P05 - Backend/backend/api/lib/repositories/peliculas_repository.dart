import 'package:postgres/postgres.dart';

import '../database/postgres/postgres_database.dart';
import '../models/pelicula.dart';

class PeliculasRepository {
  final PostgresDatabase _database;

  PeliculasRepository(this._database);

  // Obtener todas las peliculas.
  Future<List<Pelicula>> findAll() async {
    final result = await _database.pool.execute('''
      SELECT id_pelicula, titulo, anio, duracion, id_genero
      FROM public.peliculas
      ORDER BY id_pelicula
      ''');

    return [for (final row in result) Pelicula.fromMap(row.toColumnMap())];
  }

  // Buscar una pelicula por identificador.
  Future<Pelicula?> findById(int id) async {
    final result = await _database.pool.execute(
      Sql.named('''
        SELECT id_pelicula, titulo, anio, duracion, id_genero
        FROM public.peliculas
        WHERE id_pelicula = @id
        '''),
      parameters: {'id': id},
    );

    if (result.isEmpty) {
      return null;
    }

    return Pelicula.fromMap(result.first.toColumnMap());
  }

  // Crear una pelicula.
  Future<Pelicula> create({
    required String titulo,
    required int? anio,
    required int? duracion,
    required int? idGenero,
  }) async {
    final result = await _database.pool.execute(
      Sql.named('''
        INSERT INTO public.peliculas (titulo, anio, duracion, id_genero)
        VALUES (@titulo, @anio, @duracion, @idGenero)
        RETURNING id_pelicula, titulo, anio, duracion, id_genero
        '''),
      parameters: {
        'titulo': titulo,
        'anio': anio,
        'duracion': duracion,
        'idGenero': idGenero,
      },
    );

    return Pelicula.fromMap(result.first.toColumnMap());
  }

  // Actualizar una pelicula.
  Future<Pelicula?> update({
    required int id,
    required String titulo,
    required int? anio,
    required int? duracion,
    required int? idGenero,
  }) async {
    final result = await _database.pool.execute(
      Sql.named('''
        UPDATE public.peliculas
        SET titulo = @titulo,
            anio = @anio,
            duracion = @duracion,
            id_genero = @idGenero
        WHERE id_pelicula = @id
        RETURNING id_pelicula, titulo, anio, duracion, id_genero
        '''),
      parameters: {
        'id': id,
        'titulo': titulo,
        'anio': anio,
        'duracion': duracion,
        'idGenero': idGenero,
      },
    );

    if (result.isEmpty) {
      return null;
    }

    return Pelicula.fromMap(result.first.toColumnMap());
  }
}