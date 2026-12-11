import 'package:postgres/postgres.dart';

import '../database/postgres/postgres_database.dart';
import '../models/genero.dart';

class GenerosRepository {
  final PostgresDatabase _database;

  GenerosRepository(this._database);

  // Obtener todos los generos.
  Future<List<Genero>> findAll() async {
    final result = await _database.pool.execute('''
      SELECT id_genero, nombre
      FROM public.generos
      ORDER BY id_genero
      ''');

    return [for (final row in result) Genero.fromMap(row.toColumnMap())];
  }

  // Buscar un genero por identificador.
  Future<Genero?> findById(int id) async {
    final result = await _database.pool.execute(
      Sql.named('''
        SELECT id_genero, nombre
        FROM public.generos
        WHERE id_genero = @id
        '''),
      parameters: {'id': id},
    );

    if (result.isEmpty) {
      return null;
    }

    return Genero.fromMap(result.first.toColumnMap());
  }

  // Crear un genero.
  Future<Genero> create({required String nombre}) async {
    final result = await _database.pool.execute(
      Sql.named('''
        INSERT INTO public.generos (nombre)
        VALUES (@nombre)
        RETURNING id_genero, nombre
        '''),
      parameters: {'nombre': nombre},
    );

    return Genero.fromMap(result.first.toColumnMap());
  }

  // Actualizar un genero.
  Future<Genero?> update({
    required int id,
    required String nombre,
  }) async {
    final result = await _database.pool.execute(
      Sql.named('''
        UPDATE public.generos
        SET nombre = @nombre
        WHERE id_genero = @id
        RETURNING id_genero, nombre
        '''),
      parameters: {'id': id, 'nombre': nombre},
    );

    if (result.isEmpty) {
      return null;
    }

    return Genero.fromMap(result.first.toColumnMap());
  }
}