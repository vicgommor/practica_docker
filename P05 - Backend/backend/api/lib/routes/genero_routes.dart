import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../services/generos_service.dart';
import '../utils/json_response.dart';


// ===================================
// REGISTRO DE RUTAS
// ===================================

void registerGeneroRoutes(
  Router router,
  GenerosService service,
) {

  // ---------------------------------
  // GET /api/generos
  // Obtener todos los generos.
  // ---------------------------------

  router.get('/api/generos', (Request request) async {
    try {
      final generos = await service.getAllGeneros();

      return jsonResponse({
        'total': generos.length,
        'data': generos.map((genero) => genero.toJson()).toList(),
      });

    } catch (error) {
      return _handleError(error);
    }
  });


  // ---------------------------------
  // GET /api/generos/:id
  // Obtener un genero por ID.
  // ---------------------------------

  router.get('/api/generos/<id>', (
    Request request,
    String id,
  ) async {
    final generoId = int.tryParse(id);

    if (generoId == null) {
      return jsonResponse(
        {'error': 'El identificador no es válido.'},
        statusCode: 400,
      );
    }

    try {
      final genero = await service.getGeneroById(generoId);

      if (genero == null) {
        return jsonResponse(
          {'error': 'Genero no encontrado.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'data': genero.toJson(),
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
  // POST /api/generos
  // Crear un genero.
  // ---------------------------------

  router.post('/api/generos', (Request request) async {
    final parsed = await _readJsonBody(request);

    if (parsed.errorResponse != null) {
      return parsed.errorResponse!;
    }

    final body = parsed.data!;

    final nombre = body['nombre'];

    if (nombre is! String) {
      return jsonResponse(
        {'error': 'El campo nombre es obligatorio.'},
        statusCode: 400,
      );
    }

    try {
      final genero = await service.createGenero(
        nombre: nombre,
      );

      return jsonResponse(
        {'data': genero.toJson()},
        statusCode: 201,
        headers: {
          'location': '/api/generos/${genero.idGenero}',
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
  // PUT /api/generos/:id
  // Actualizar un genero.
  // ---------------------------------

  router.put('/api/generos/<id>', (
    Request request,
    String id,
  ) async {
    final generoId = int.tryParse(id);

    if (generoId == null) {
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

    final nombre = body['nombre'];

    if (nombre is! String) {
      return jsonResponse(
        {'error': 'El campo nombre es obligatorio.'},
        statusCode: 400,
      );
    }

    try {
      final genero = await service.updateGenero(
        id: generoId,
        nombre: nombre,
      );

      if (genero == null) {
        return jsonResponse(
          {'error': 'Genero no encontrado.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'data': genero.toJson(),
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
  stderr.writeln('Error en GenerosRepository/GenerosService: $error');

  // Error interno.
  return jsonResponse(
    {'error': 'Error interno del servidor.'},
    statusCode: 500,
  );
}