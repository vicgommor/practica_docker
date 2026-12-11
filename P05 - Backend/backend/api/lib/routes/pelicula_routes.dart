import 'dart:convert';
import 'dart:io';

import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../services/peliculas_service.dart';
import '../utils/json_response.dart';


// ===================================
// REGISTRO DE RUTAS
// ===================================

void registerPeliculaRoutes(
  Router router,
  PeliculasService service,
) {

  // ---------------------------------
  // GET /api/peliculas
  // Obtener todas las peliculas.
  // ---------------------------------

  router.get('/api/peliculas', (Request request) async {
    try {
      final peliculas = await service.getAllPeliculas();

      return jsonResponse({
        'total': peliculas.length,
        'data': peliculas.map((pelicula) => pelicula.toJson()).toList(),
      });

    } catch (error) {
      return _handleError(error);
    }
  });


  // ---------------------------------
  // GET /api/peliculas/:id
  // Obtener una pelicula por ID.
  // ---------------------------------

  router.get('/api/peliculas/<id>', (
    Request request,
    String id,
  ) async {
    final peliculaId = int.tryParse(id);

    if (peliculaId == null) {
      return jsonResponse(
        {'error': 'El identificador no es válido.'},
        statusCode: 400,
      );
    }

    try {
      final pelicula = await service.getPeliculaById(peliculaId);

      if (pelicula == null) {
        return jsonResponse(
          {'error': 'Pelicula no encontrada.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'data': pelicula.toJson(),
      });

    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );

    } catch (error) {
      return _handleError(error);
    }
  });


  // ---------------------------------
  // POST /api/peliculas
  // Crear una pelicula.
  // ---------------------------------

  router.post('/api/peliculas', (Request request) async {
    final parsed = await _readJsonBody(request);

    if (parsed.errorResponse != null) {
      return parsed.errorResponse!;
    }

    final body = parsed.data!;

    final titulo = body['titulo'];
    final anio = body['anio'];
    final duracion = body['duracion'];
    final idGenero = body['idGenero'];

    if (titulo is! String ||
        (anio != null && anio is! int) ||
        (duracion != null && duracion is! int) ||
        (idGenero != null && idGenero is! int)) {
      return jsonResponse(
        {'error': 'Los campos de la pelicula no son válidos.'},
        statusCode: 400,
      );
    }

    try {
      final pelicula = await service.createPelicula(
        titulo: titulo,
        anio: anio as int?,
        duracion: duracion as int?,
        idGenero: idGenero as int?,
      );

      return jsonResponse(
        {'data': pelicula.toJson()},
        statusCode: 201,
        headers: {
          'location': '/api/peliculas/${pelicula.idPelicula}',
        },
      );

    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );

    } catch (error) {
      return _handleError(error);
    }
  });


  // ---------------------------------
  // PUT /api/peliculas/:id
  // Actualizar una pelicula.
  // ---------------------------------

  router.put('/api/peliculas/<id>', (
    Request request,
    String id,
  ) async {
    final peliculaId = int.tryParse(id);

    if (peliculaId == null) {
      return jsonResponse(
        {'error': 'El identificador no es válido.'},
        statusCode: 400,
      );
    }

    final parsed = await _readJsonBody(request);

    if (parsed.errorResponse != null) {
      return parsed.errorResponse!;
    }

    final body = parsed.data!;

    final titulo = body['titulo'];
    final anio = body['anio'];
    final duracion = body['duracion'];
    final idGenero = body['idGenero'];

    if (titulo is! String ||
        (anio != null && anio is! int) ||
        (duracion != null && duracion is! int) ||
        (idGenero != null && idGenero is! int)) {
      return jsonResponse(
        {'error': 'Los campos de la pelicula no son válidos.'},
        statusCode: 400,
      );
    }

    try {
      final pelicula = await service.updatePelicula(
        id: peliculaId,
        titulo: titulo,
        anio: anio as int?,
        duracion: duracion as int?,
        idGenero: idGenero as int?,
      );

      if (pelicula == null) {
        return jsonResponse(
          {'error': 'Pelicula no encontrada.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'data': pelicula.toJson(),
      });

    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );

    } catch (error) {
      return _handleError(error);
    }
  });
}


// ===================================
// VALIDACIÓN DEL CUERPO JSON
// ===================================

class _JsonBodyResult {
  final Map<String, dynamic>? data;
  final Response? errorResponse;

  const _JsonBodyResult.success(this.data)
      : errorResponse = null;

  const _JsonBodyResult.failure(this.errorResponse)
      : data = null;
}

Future<_JsonBodyResult> _readJsonBody(
  Request request,
) async {

  // Comprobar Content-Type.
  final contentType = request.headers['content-type'] ?? '';

  if (!contentType.toLowerCase().contains('application/json')) {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'Se requiere Content-Type application/json.'},
        statusCode: 415,
      ),
    );
  }

  // Decodificar JSON.
  dynamic decoded;

  try {
    decoded = jsonDecode(await request.readAsString());

  } on FormatException {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'El cuerpo no contiene JSON válido.'},
        statusCode: 400,
      ),
    );
  }

  // Comprobar que sea un objeto JSON.
  if (decoded is! Map<String, dynamic>) {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'Se esperaba un objeto JSON.'},
        statusCode: 400,
      ),
    );
  }

  return _JsonBodyResult.success(decoded);
}


// ===================================
// GESTIÓN DE ERRORES
// ===================================

Response _handleError(Object error) {
  stderr.writeln('Error en PeliculasRepository/PeliculasService: $error');

  // Genero inexistente.
  if (error is ServerException && error.code == '23503') {
    return jsonResponse(
      {
        'error': 'El genero indicado no existe.',
      },
      statusCode: 400,
    );
  }

  // Error interno.
  return jsonResponse(
    {'error': 'Error interno del servidor.'},
    statusCode: 500,
  );
}