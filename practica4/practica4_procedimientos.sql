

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




-- Ejercicio 12. Realiza un procedimiento que tenga un parámetro de entrada y otro de salida. El parámetro de
-- entrada será un número de 1 a 12. Y el de salida será una cadena que indique el trimestre al que pertenece el
-- mes correspondiente de ese número. Ejemplo: Si el número es 1, la salida será: ‘Primer trimestre’.


DROP PROCEDURE IF EXISTS trimestre;

DELIMITER $

CREATE PROCEDURE trimestre(IN p_mes INT, OUT p_trimestre VARCHAR(30))
BEGIN
    IF p_mes BETWEEN 1 AND 3 THEN
        SET p_trimestre = 'Primer trimestre';
    ELSEIF p_mes BETWEEN 4 AND 6 THEN
        SET p_trimestre = 'Segundo trimestre';
    ELSEIF p_mes BETWEEN 7 AND 9 THEN
        SET p_trimestre = 'Tercer trimestre';
    ELSEIF p_mes BETWEEN 10 AND 12 THEN
        SET p_trimestre = 'Cuarto trimestre';
    ELSE
        SET p_trimestre = 'Mes no válido';
    END IF;
END $

DELIMITER ;

CALL trimestre(1, @trimestre);
SELECT @trimestre AS trimestre;


-- Ejercicio 13. Crear un procedimiento que tenga dos parámetros de entrada y uno de salida. Uno de los
-- parámetros de entrada será el nombre de un desarrollador y el otro el nombre de una plataforma. El
-- parámetro de salida debe contener un texto que indique el número de juegos realizados por dicho
-- desarrollador para esa plataforma. Si no hay ninguno, debe devolver ‘No ha desarrollado ninguno’.



DROP PROCEDURE IF EXISTS Ejercicio_13;

DELIMITER $

CREATE PROCEDURE Ejercicio_13(IN p_desarrollador VARCHAR(100), IN p_plataforma VARCHAR(50), OUT p_mensaje VARCHAR(255))
BEGIN
    DECLARE v_total INT;

    SELECT COUNT(DISTINCT dj.id_juego) INTO v_total
    FROM desarrollador d
    JOIN desarrollador_juego dj ON d.id_desarrollador = dj.id_desarrollador
    JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    JOIN plataforma p ON pj.id_plataforma = p.id_plataforma
    WHERE d.nombre_desarrollador = p_desarrollador
      AND p.nombre_plataforma = p_plataforma;

    IF v_total = 0 THEN
        SET p_mensaje = 'No ha desarrollado ninguno';
    ELSE
        SET p_mensaje = CONCAT('Número de juegos desarrollados: ', v_total);
    END IF;
END $

DELIMITER ;

CALL Ejercicio_13('Blizzard', 'PC', @mensaje);
SELECT @mensaje AS resultado;




-- Ejercicio 14. Crea un procedimiento que tenga como parámetro de entrada el nombre de un juego y devuelva
-- en un parámetro de salida la edad recomendada del juego en función del género. Si el género es ‘Estrategia’, la
-- edad recomendada será 7; para ‘MOBA’ será 13; para ‘ARPG’, 16 y para ‘Mundo abierto’, 18. Realiza el
-- procedimiento de dos formas, con IF y con SWITCH.




DELIMITER $
CREATE PROCEDURE Ejercicio_14_if(IN p_juego VARCHAR(200), OUT p_edad INT)
BEGIN
    DECLARE v_genero VARCHAR(50);

    SELECT g.nombre_genero INTO v_genero
    FROM juego j
    JOIN genero g ON j.id_genero = g.id_genero
    WHERE j.nombre_juego = p_juego
    LIMIT 1;

    IF v_genero = 'Estrategia' THEN
        SET p_edad = 7;
    ELSEIF v_genero = 'MOBA' THEN
        SET p_edad = 13;
    ELSEIF v_genero = 'ARPG' THEN
        SET p_edad = 16;
    ELSEIF v_genero = 'Mundo abierto' THEN
        SET p_edad = 18;
    ELSE
        SET p_edad = NULL;
    END IF;
END $
DELIMITER ;
CALL Ejercicio_14_if('League of Legends', @edad);
SELECT @edad AS edad_recomendada;




-- Ejercicio 15. Crea un procedimiento que reciba por parámetro el nombre de una plataforma y un año y
-- devuelva el número de juegos que se han desarrollado para esa plataforma hasta ese año. Si no hay ninguno,
-- devolver ‘No hay juegos para la plataforma X antes del año Y’.



DROP PROCEDURE IF EXISTS Ejercicio_15;

DELIMITER $

CREATE PROCEDURE Ejercicio_15(IN p_plataforma VARCHAR(50), IN p_anio INT, OUT p_mensaje VARCHAR(255))
BEGIN
    DECLARE v_total INT;

    SELECT COUNT(DISTINCT dj.id_juego) INTO v_total
    FROM desarrollador_juego dj
    JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    JOIN plataforma p ON pj.id_plataforma = p.id_plataforma
    WHERE p.nombre_plataforma = p_plataforma
      AND pj.anio_lanzamiento <= p_anio;

    IF v_total = 0 THEN
        SET p_mensaje = CONCAT('No hay juegos para la plataforma ', p_plataforma, ' antes del año ', p_anio);
    ELSE
        SET p_mensaje = CONCAT('Número de juegos: ', v_total);
    END IF;
END $

DELIMITER ;

CALL Ejercicio_15('PC', 2015, @mensaje);
SELECT @mensaje AS resultado;



-- Ejercicio 16. Crea un procedimiento que reciba por parámetro el nombre de un juego y devuelva en un
-- parámetro de salida un mensaje en función del número de plataformas en las que se ha publicado. Si es en 1 o
-- menos mostrar ‘Pocas’, si es en 2 ‘Algunas’ y si es en 3 o más ‘Muchas’. Realiza el procedimiento de dos formas,
-- con IF y con SWITCH.




DROP PROCEDURE IF EXISTS ej16_if;
DROP PROCEDURE IF EXISTS ej16_case;
DELIMITER $
-- Con IF
CREATE PROCEDURE ej16_if(IN p_juego VARCHAR(200), OUT p_mensaje VARCHAR(20))
BEGIN
    DECLARE v_total INT;

    SELECT COUNT(DISTINCT pj.id_plataforma) INTO v_total
    FROM juego j
    JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    WHERE j.nombre_juego = p_juego;

    IF v_total <= 1 THEN
        SET p_mensaje = 'Pocas';
    ELSEIF v_total = 2 THEN
        SET p_mensaje = 'Algunas';
    ELSE
        SET p_mensaje = 'Muchas';
    END IF;
END $
-- Con CASE
CREATE PROCEDURE ej16_case(IN p_juego VARCHAR(200), OUT p_mensaje VARCHAR(20))
BEGIN
    DECLARE v_total INT;

    SELECT COUNT(DISTINCT pj.id_plataforma) INTO v_total
    FROM juego j
    JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    WHERE j.nombre_juego = p_juego;

    CASE
        WHEN v_total <= 1 THEN SET p_mensaje = 'Pocas';
        WHEN v_total = 2 THEN SET p_mensaje = 'Algunas';
        ELSE SET p_mensaje = 'Muchas';
    END CASE;
END $

DELIMITER ;

CALL ej16_if('Hearthstone', @mensaje);
SELECT @mensaje AS con_if;

CALL ej16_case('Hearthstone', @mensaje);
SELECT @mensaje AS con_case;




-- Ejercicio 17. Añade a la tabla juego el campo ‘edad_recomendada’ de tipo INT. Crea un procedimiento que
-- tenga como parámetro de entrada el nombre de un juego. Dicho procedimiento debe actualizar el valor de
-- edad_recomendada según el género del juego introducido: si el género es ‘Estrategia’, la edad recomendada
-- será 7; para ‘MOBA’ será 13; para ‘ARPG’, 16 y para ‘Mundo abierto’, 18.


ALTER TABLE juego ADD COLUMN edad_recomendada INT;

DROP PROCEDURE IF EXISTS ej17;

DELIMITER $

CREATE PROCEDURE ej17(IN p_juego VARCHAR(200))
BEGIN
    DECLARE v_genero VARCHAR(50);
    DECLARE v_edad INT;

    SELECT g.nombre_genero INTO v_genero
    FROM juego j
    JOIN genero g ON j.id_genero = g.id_genero
    WHERE j.nombre_juego = p_juego
    LIMIT 1;

    IF v_genero = 'Estrategia' THEN
        SET v_edad = 7;
    ELSEIF v_genero = 'MOBA' THEN
        SET v_edad = 13;
    ELSEIF v_genero = 'ARPG' THEN
        SET v_edad = 16;
    ELSEIF v_genero = 'Mundo abierto' THEN
        SET v_edad = 18;
    END IF;

    IF v_edad IS NOT NULL THEN
        UPDATE juego
        SET edad_recomendada = v_edad
        WHERE nombre_juego = p_juego;
    END IF;
END $

DELIMITER ;

CALL ej17('League of Legends');
SELECT * FROM juego;



-- Ejercicios con funciones de control de flujo
-- Ejercicio 18. Crea un procedimiento que muestre el nombre de todos los videojuegos junto con su edad
-- recomendada y un mensaje textual que indique ‘Adultos’ si el juego es para mayores de 18 u ‘Otros’ en caso
-- contrario. Ejemplo de salida:




DROP PROCEDURE IF EXISTS ej18;

DELIMITER $

CREATE PROCEDURE ej18()
BEGIN
    SELECT nombre_juego, edad_recomendada,
           IF(edad_recomendada >= 18, 'Adultos', 'Otros') AS rango_edad
    FROM juego;
END $

DELIMITER ;

CALL ej18();




-- Ejercicio 19. Realiza un procedimiento que muestre el nombre de los juegos, su desarrollador, la plataforma
-- para la que se ha lanzado y un mensaje textual que indique ‘Antiguo’ si se lanzó en 2015 o antes, ‘Moderno’ si se
-- lanzó entre 2016 y 2020 o ‘Nuevo’ si se lanzó a partir de 2021 (incluido). Ejemplo de salida:

DROP PROCEDURE IF EXISTS ej19;

DELIMITER $

CREATE PROCEDURE ej19()
BEGIN
    SELECT j.nombre_juego, d.nombre_desarrollador, p.nombre_plataforma, pj.anio_lanzamiento,
           CASE
               WHEN pj.anio_lanzamiento <= 2015 THEN 'Antiguo'
               WHEN pj.anio_lanzamiento <= 2020 THEN 'Moderno'
               WHEN pj.anio_lanzamiento >= 2021 THEN 'Nuevo'
           END AS rango_antiguedad
    FROM juego j
    JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    JOIN desarrollador d ON dj.id_desarrollador = d.id_desarrollador
    JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    JOIN plataforma p ON pj.id_plataforma = p.id_plataforma;
END $

DELIMITER ;

CALL ej19();



-- Ejercicio 20. Crea un procedimiento que reciba dos parámetros de entrada y uno de salida. Los parámetro de
-- entrada serán el nombre de un desarrollador y el nombre de un género. El parámetro de salida debe devolver
-- una cadena de texto que indique ‘El desarrollador X ha creado ‘num_juegos’ juegos del género Y’ o ‘El
-- desarrollador X no ha desarrollado ningún juego del género Y’




DELIMITER $

CREATE PROCEDURE ej20(IN p_desarrollador VARCHAR(100), IN p_genero VARCHAR(50), OUT p_mensaje VARCHAR(255))
BEGIN
    DECLARE v_total INT;

    SELECT COUNT(DISTINCT j.id_juego) INTO v_total
    FROM juego j
    JOIN genero g ON j.id_genero = g.id_genero
    JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    JOIN desarrollador d ON dj.id_desarrollador = d.id_desarrollador
    WHERE d.nombre_desarrollador = p_desarrollador
      AND g.nombre_genero = p_genero;

    SET p_mensaje = IF(v_total > 0,
        CONCAT('El desarrollador ', p_desarrollador, ' ha creado ', v_total, ' juegos del género ', p_genero),
        CONCAT('El desarrollador ', p_desarrollador, ' no ha desarrollado ningún juego del género ', p_genero));
END $

DELIMITER ;

CALL ej20('Supercell', 'Estrategia', @mensaje);
SELECT @mensaje AS resultado;




-- Ejercicio 21. Crea un procedimiento muestre el nombre de todos los juegos y la edad recomendada. Si algún
-- juego no tiene informado el campo edad recomendada, debe indicar el valor 99.



DROP PROCEDURE IF EXISTS ej21;

DELIMITER $

CREATE PROCEDURE ej21()
BEGIN
    SELECT nombre_juego, IFNULL(edad_recomendada, 99) AS edad_recomendada
    FROM juego;
END $

DELIMITER ;

CALL ej21();




-- Ejercicio 22. Crea un procedimiento que tenga como parámetro de entrada el nombre de un juego. Dicho
-- procedimiento debe actualizar el valor de edad_recomendada según el género del juego introducido: si el
-- género es ‘Estrategia’, la edad recomendada será 7; para ‘MOBA’ será 13; para ‘ARPG’, 16 y para ‘Mundo abierto’,
-- 18. Haz uso de la sentencia CASE dentro del UPDATE.

DROP PROCEDURE IF EXISTS ej22;

DELIMITER $

CREATE PROCEDURE ej22(IN p_juego VARCHAR(200))
BEGIN
    UPDATE juego j
    JOIN genero g ON j.id_genero = g.id_genero
    SET j.edad_recomendada = CASE g.nombre_genero
            WHEN 'Estrategia' THEN 7
            WHEN 'MOBA' THEN 13
            WHEN 'ARPG' THEN 16
            WHEN 'Mundo abierto' THEN 18
            ELSE j.edad_recomendada
        END
    WHERE j.nombre_juego = p_juego;
END $

DELIMITER ;

CALL ej22('League of Legends');
SELECT * FROM juego;


-- Ejercicio 23. Crea un procedimiento reciba por el nombre de un juego y una edad recomendada. Si el juego
-- indicado no tiene informado el campo edad_recomendada, debe actualizarse esa tupla para establecer la
-- edad indicada por parámetro.


DROP PROCEDURE IF EXISTS ej23;

DELIMITER $

CREATE PROCEDURE ej23(IN p_juego VARCHAR(200), IN p_edad INT)
BEGIN
    UPDATE juego
    SET edad_recomendada = IFNULL(edad_recomendada, p_edad)
    WHERE nombre_juego = p_juego;
END $

DELIMITER ;

CALL ej23('Hearthstone', 7);
SELECT * FROM juego;


-- Ejercicio 24. Crea un procedimiento que reciba por parámetro el nombre de un género. Dicho procedimiento
-- debe mostrar el nombre de todos los juegos y su género. En caso de que el género sea igual al introducido por
-- parámetro, se mostrará NULL.


DROP PROCEDURE IF EXISTS ej24;

DELIMITER $

CREATE PROCEDURE ej24(IN p_genero VARCHAR(50))
BEGIN
    SELECT j.nombre_juego, NULLIF(g.nombre_genero, p_genero) AS genero
    FROM juego j
    JOIN genero g ON j.id_genero = g.id_genero;
END $

DELIMITER ;

CALL ej24('MOBA');