-- Insertar generos y peliculas de demostración.

-- Insertar los generos.
INSERT INTO public.generos (nombre)
VALUES
    ('Ciencia ficcion'),
    ('Drama'),
    ('Terror'),
    ('Animacion'),
    ('Comedia');

-- Insertar las peliculas.
INSERT INTO public.peliculas (titulo, anio, duracion, id_genero)
VALUES
    ('Interstellar', 2014, 169, 1),
    ('Matrix', 1999, 136, 1),
    ('Titanic', 1997, 194, 2),
    ('Oppenheimer', 2023, 180, 2),
    ('El conjuro', 2013, 112, 3),
    ('Hereditary', 2018, 127, 3),
    ('Shrek', 2001, 90, 4),
    ('Coco', 2017, 105, 4),
    ('Resacon en Las Vegas', 2009, 100, 5),
    ('Superbad', 2007, 113, 5);