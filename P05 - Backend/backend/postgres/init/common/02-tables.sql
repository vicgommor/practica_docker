-- Recuperar los nombres de los usuarios y la base de datos.
\getenv app_user POSTGRES_APP_USER
\getenv admin_user POSTGRES_USER
\getenv db_name POSTGRES_DB

-- Crear la tabla de generos.
CREATE TABLE IF NOT EXISTS public.generos (
    id_genero SERIAL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL
);

-- Crear la tabla de peliculas.
CREATE TABLE IF NOT EXISTS public.peliculas (
    id_pelicula SERIAL PRIMARY KEY,
    titulo VARCHAR(100) NOT NULL,
    anio INT,
    duracion INT,
    id_genero INT REFERENCES public.generos(id_genero)
);

-- Permitir la conexión a la base de datos.
GRANT CONNECT ON DATABASE :"db_name"
TO :"app_user";

-- Permitir utilizar el esquema public.
GRANT USAGE ON SCHEMA public
TO :"app_user";

-- Permisos sobre las tablas existentes.
GRANT SELECT, INSERT, UPDATE, DELETE
ON ALL TABLES IN SCHEMA public
TO :"app_user";

-- Permisos sobre las secuencias.
GRANT USAGE, SELECT
ON ALL SEQUENCES IN SCHEMA public
TO :"app_user";

-- Permisos por defecto para futuras tablas.
ALTER DEFAULT PRIVILEGES
FOR ROLE :"admin_user"
IN SCHEMA public
GRANT SELECT, INSERT, UPDATE, DELETE
ON TABLES TO :"app_user";

-- Permisos por defecto para futuras secuencias.
ALTER DEFAULT PRIVILEGES
FOR ROLE :"admin_user"
IN SCHEMA public
GRANT USAGE, SELECT
ON SEQUENCES TO :"app_user";