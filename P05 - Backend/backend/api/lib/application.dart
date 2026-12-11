import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'routes/health_routes.dart';
import 'routes/genero_routes.dart';
import 'routes/pelicula_routes.dart';

import 'services/generos_service.dart';
import 'services/peliculas_service.dart';

Handler createHandler({
  required GenerosService generosService,
  required PeliculasService peliculasService,
}) {
  // Crear el router.
  final router = Router(
    notFoundHandler: (Request request) {
      return Response(
        404,
        body: 'Ruta no encontrada: /${request.url.path}',
      );
    },
  );

  // Registrar las rutas.
  registerHealthRoutes(router);

  registerGeneroRoutes(
    router,
    generosService,
  );

  registerPeliculaRoutes(
    router,
    peliculasService,
  );

  // Construir la aplicación Shelf.
  return const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(router.call);
}