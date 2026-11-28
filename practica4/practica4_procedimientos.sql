

-- Ejercicio 1. Crear un procedimiento que obtenga los videojuegos que pertenecen al género MOBA.


DELIMITER //

CREATE PROCEDURE sp_videojuegos_moba()
BEGIN
    SELECT j.id_juego, j.nombre_juego, g.nombre_genero
    FROM juego j
    JOIN genero g ON j.id_genero = g.id_genero
    WHERE g.nombre_genero = 'MOBA';
END //
DELIMITER ;


-- Ejercicio 2. Crear un procedimiento que obtenga los videojuegos desarrollados por Supercell.

DELIMITER //

CREATE PROCEDURE sp_videojuegos_supercell()
BEGIN
    SELECT j.id_juego, j.nombre_juego, d.nombre_desarrollador
    FROM juego j
    JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    JOIN desarrollador d ON dj.id_desarrollador = d.id_desarrollador
    WHERE d.nombre_desarrollador = 'Supercell';
END //


DELIMITER ;

-- Ejercicio 3. Crear un procedimiento que obtenga el nombre de los videojuegos y el género 
-- de los publicados en la plataforma 'PlayStation'.


DELIMITER //

CREATE PROCEDURE sp_videojuegos_playstation()
BEGIN

SELECT DISTINCT j.nombre_juego, g.nombre_genero, p.nombre_plataforma
    FROM juego j
    JOIN genero g ON j.id_genero = g.id_genero
    JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    JOIN plataforma p ON pj.id_plataforma = p.id_plataforma
    WHERE p.nombre_plataforma LIKE '%PlayStation%';


END //

DELIMITER ;


-- Ejercicio 4. Crear un procedimiento que obtenga el número de videojuegos lanzados en el año 2022.

DELIMITER //

CREATE PROCEDURE sp_videojuegos_lanzados()
BEGIN

 SELECT COUNT(DISTINCT dj.id_juego) INTO @juegos2022
    FROM desarrollador_juego dj
    JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    WHERE pj.anio_lanzamiento = 2022;

    SELECT @juegos2022 AS juegos_2022;



END //


DELIMITER ;




-- Ejercicio 5. Crear un procedimiento que obtenga el porcentaje de videojuegos lanzados en 2022 llamando al
-- ejercicio 4 dentro del procedimiento y utilizando el resultado que devuelve para hacer el cálculo. (Damos por
-- hecho que cada juego solo se lanza una vez, independientemente de que se lance en tres plataformas
-- diferentes)


DELIMITER //

CREATE PROCEDURE sp_videojuegos_playstation()
BEGIN

 DECLARE v_total INT;

    CALL sp_videojuegos_playstation();

    SELECT COUNT(*) INTO v_total FROM juego;

    SELECT ROUND(@juegos2022 * 100 / v_total, 2) AS porcentaje_2022;



END //

DELIMITER ;






--Ejercicio 6. Crear un procedimiento que tenga dos parámetros de entrada y uno de salida. Los dos de entrada
--serán dos cadenas de caracteres y el de salida será una cadena formada por las dos cadenas de entrada
--concatenadas.


DROP PROCEDURE IF EXISTS concatena_cadena;

DELIMITER $

CREATE PROCEDURE concatena_cadena(IN p_cadena1 VARCHAR(100), IN p_cadena2 VARCHAR(100), OUT p_resultado VARCHAR(200))
BEGIN
    SET p_resultado = CONCAT(p_cadena1, p_cadena2);
END $

DELIMITER ;

CALL concatena_cadena('Hola ', 'mundo', @cadena);
SELECT @cadena;



--Ejercicio 7. Crear un procedimiento que tenga de parámetro el nombre de un género y retorne en una
--parámetro de salida el número de juegos que existen de ese género.




CREATE PROCEDURE número_de_juegos_género(IN p_genero VARCHAR(50), OUT p_total INT)
BEGIN
    SELECT COUNT(*) INTO p_total
    FROM juego j
    JOIN genero g ON j.id_genero = g.id_genero
    WHERE g.nombre_genero = p_genero;
END $

DELIMITER ;

CALL número_de_juegos_género('MOBA', @total);
SELECT @total AS total_juegos;


--Ejercicio 8. Crear un procedimiento que reciba como parámetro el nombre de un juego y retorne en ese
--mismo parámetro el nombre del juego concatenado con el nombre del género al que corresponde.


DROP PROCEDURE IF EXISTS nombre_juego;

DELIMITER //

CREATE PROCEDURE nombre_juego(INOUT p_juego VARCHAR(255))
BEGIN
    SELECT CONCAT(j.nombre_juego, ' - ', g.nombre_genero) INTO p_juego
    FROM juego j
    JOIN genero g ON j.id_genero = g.id_genero
    WHERE j.nombre_juego = p_juego
    LIMIT 1;
END //

DELIMITER ;

SET @juego = 'League of Legends';
CALL nombre_juego(@juego);
SELECT @juego AS resultado;



--Ejercicio 9. Crear un procedimiento que reciba como parámetros el nombre de una plataforma, un año de
--inicio y un año de fin y retorne el número de juegos que se publicaron para esa plataforma y entre el año de
--inicio y el año de fin





DROP PROCEDURE IF EXISTS número_juegos_publicados;

DELIMITER $

CREATE PROCEDURE número_juegos_publicados(IN p_plataforma VARCHAR(50), IN p_inicio INT, IN p_fin INT, OUT p_total INT)
BEGIN
    SELECT COUNT(DISTINCT dj.id_juego) INTO p_total
    FROM desarrollador_juego dj
    JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    JOIN plataforma p ON pj.id_plataforma = p.id_plataforma
    WHERE p.nombre_plataforma = p_plataforma
      AND pj.anio_lanzamiento BETWEEN p_inicio AND p_fin;
END $

DELIMITER ;

CALL número_juegos_publicados('PC', 2000, 2022, @total);
SELECT @total AS total_juegos;



--Ejercicio 10. Crear un procedimiento que tenga de parámetro el nombre de un desarrollador y que devuelva el
--número de juegos que han creado.


DROP PROCEDURE IF EXISTS juegos_creados_desarrollador;

DELIMITER $

CREATE PROCEDURE juegos_creados_desarrollador(IN p_desarrollador VARCHAR(100), OUT p_total INT)
BEGIN
    SELECT COUNT(DISTINCT dj.id_juego) INTO p_total
    FROM desarrollador_juego dj
    JOIN desarrollador d ON dj.id_desarrollador = d.id_desarrollador
    WHERE d.nombre_desarrollador = p_desarrollador;
END $

DELIMITER ;

CALL juegos_creados_desarrollador('Supercell', @total);
SELECT @total AS total_juegos;




--Ejercicio 11. Crear un procedimiento que tenga dos parámetros de entrada, uno será el identificador de un
--desarrollador y el otro el nuevo nombre que se le debe asignar en la base de datos a ese desarrollador.


DROP PROCEDURE IF EXISTS desarrollador_identificador;

DELIMITER $

CREATE PROCEDURE desarrollador_identificador(IN p_id INT, IN p_nombre VARCHAR(100))
BEGIN
    UPDATE desarrollador
    SET nombre_desarrollador = p_nombre
    WHERE id_desarrollador = p_id;
END $

DELIMITER ;

CALL desarrollador_identificador(1, 'Nuevo nombre');
SELECT * FROM desarrollador WHERE id_desarrollador = 1;





