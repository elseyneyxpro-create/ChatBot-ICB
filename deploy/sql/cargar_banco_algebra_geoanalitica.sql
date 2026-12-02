-- Banco de preguntas de los profesores: Álgebra (mundo 2) y Geometría analítica (mundo 4).
-- 193 preguntas. Generado desde Banco_Algebra_GeoAnalitica.xlsx. Se puede correr más de una vez:
-- no duplica (salta una pregunta si ya existe el mismo enunciado en el mismo mundo y tipo).
BEGIN;

-- Las preguntas de test de muestra de estos dos mundos se desactivan (no se borran): las reemplaza el banco.
UPDATE niv_banco.pregunta SET activa = false WHERE creado_por = 'muestra' AND tipo = 'test' AND mundo_id IN (2, 4);

INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Principiante', '¿Cuál de los siguientes términos es semejante a $-3a^3b$?',
         jsonb_build_array('$-3ab^3$', '$\frac{5}{2}a^3b$', '$3a^3b^2$', '$-3a^3$'), '$\frac{5}{2}a^3b$', 'Son semejantes los términos con el mismo factor literal: $\frac{5}{2}a^3b$ tiene factor literal $a^3b$, igual que $-3a^3b$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = '¿Cuál de los siguientes términos es semejante a $-3a^3b$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Principiante', '¿Cuál es el coeficiente numérico del término $\sqrt{2}\,a^2b^5$?',
         jsonb_build_array('$2$', '$5$', '$\sqrt{2}$', '$a^2b^5$'), '$\sqrt{2}$', 'El coeficiente numérico es el número que multiplica a las letras: $\sqrt{2}$. Las letras $a^2b^5$ forman el factor literal.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = '¿Cuál es el coeficiente numérico del término $\sqrt{2}\,a^2b^5$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Principiante', 'Reduzca la expresión $5a^2b^3 - 4ac + 3a^2b^3 + 3ac$.',
         jsonb_build_array('$8a^2b^3 + ac$', '$8a^4b^6 - ac$', '$8a^2b^3 + 7ac$', '$8a^2b^3 - ac$'), '$8a^2b^3 - ac$', 'Se asocian los términos semejantes: $(5+3)a^2b^3 + (3-4)ac = 8a^2b^3 - ac$. Los exponentes no cambian.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Reduzca la expresión $5a^2b^3 - 4ac + 3a^2b^3 + 3ac$.');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Principiante', 'Evalúe la expresión $5x^2y - 8xy^2 - 9y^3$ en $x = 2$ e $y = -1$.',
         jsonb_build_array('$-27$', '$-45$', '$5$', '$-13$'), '$-27$', '$5\cdot 4\cdot(-1) - 8\cdot 2\cdot 1 - 9\cdot(-1) = -20 - 16 + 9 = -27$. Reemplazar usando paréntesis evita errores de signo.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Evalúe la expresión $5x^2y - 8xy^2 - 9y^3$ en $x = 2$ e $y = -1$.');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Principiante', 'Multiplique: $7x\cdot(-4xy)\cdot(-3y^2)$',
         jsonb_build_array('$-84x^2y^3$', '$84x^2y^2$', '$84xy^3$', '$84x^2y^3$'), '$84x^2y^3$', 'Signos: $(+)(-)(-) = +$. Coeficientes: $7\cdot 4\cdot 3 = 84$. Letras: $x\cdot x = x^2$ e $y\cdot y^2 = y^3$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Multiplique: $7x\cdot(-4xy)\cdot(-3y^2)$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Intermedio', 'Simplifique: $2a - \{2ab - [3ab - (2a - 3ab)]\}$',
         jsonb_build_array('$-2ab$', '$4ab$', '$4a - 4ab$', '$4a + 4ab$'), '$4ab$', '$2a - 2ab + 3ab - (2a - 3ab) = 2a - 2ab + 3ab - 2a + 3ab = 4ab$. Un signo menos delante de un paréntesis cambia todos los signos interiores.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Simplifique: $2a - \{2ab - [3ab - (2a - 3ab)]\}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Intermedio', 'Considerando $x = \frac{1}{2}$ e $y = \frac{2}{3}$, ¿cuál es el valor de $x^2 - 9y^2$?',
         jsonb_build_array('$-\frac{15}{4}$', '$-\frac{143}{4}$', '$-\frac{23}{4}$', '$-3$'), '$-\frac{15}{4}$', '$x^2 = \frac{1}{4}$ y $9y^2 = 9\cdot\frac{4}{9} = 4$, así que $\frac{1}{4} - 4 = -\frac{15}{4}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Considerando $x = \frac{1}{2}$ e $y = \frac{2}{3}$, ¿cuál es el valor de $x^2 - 9y^2$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Intermedio', 'Considerando $x = \frac{1}{2}$ e $y = \frac{2}{3}$, ¿cuál es el valor de $4x^2 - 4xy + y^2$?',
         jsonb_build_array('$\frac{25}{9}$', '$\frac{1}{3}$', '$\frac{1}{9}$', '$\frac{28}{9}$'), '$\frac{1}{9}$', '$4x^2 = 1$, $4xy = \frac{4}{3}$, $y^2 = \frac{4}{9}$: $1 - \frac{4}{3} + \frac{4}{9} = \frac{1}{9}$. También: es $(2x - y)^2 = \left(\frac{1}{3}\right)^2$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Considerando $x = \frac{1}{2}$ e $y = \frac{2}{3}$, ¿cuál es el valor de $4x^2 - 4xy + y^2$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Intermedio', 'Multiplique: $(y+2)(y^2+2y-1)$',
         jsonb_build_array('$y^3 + 4y^2 + 3y + 2$', '$y^3 + 4y^2 + 3y - 2$', '$y^3 + 4y^2 - y - 2$', '$y^3 + 2y^2 - y - 2$'), '$y^3 + 4y^2 + 3y - 2$', '$y(y^2+2y-1) + 2(y^2+2y-1) = y^3 + 2y^2 - y + 2y^2 + 4y - 2 = y^3 + 4y^2 + 3y - 2$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Multiplique: $(y+2)(y^2+2y-1)$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Avanzado', '¿Cuál es el valor de $-x^2 - 3x$ para $x = -2$?',
         jsonb_build_array('$2$', '$10$', '$-10$', '$-2$'), '$2$', '$-(-2)^2 - 3(-2) = -4 + 6 = 2$. El signo menos de $-x^2$ no queda elevado al cuadrado.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = '¿Cuál es el valor de $-x^2 - 3x$ para $x = -2$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Avanzado', 'Simplifique: $-(a - b) - (-a - b)$',
         jsonb_build_array('$-2b$', '$0$', '$2a$', '$2b$'), '$2b$', '$-(a-b) = -a + b$ y $-(-a-b) = a + b$. Sumando: $-a + b + a + b = 2b$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Simplifique: $-(a - b) - (-a - b)$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Avanzado', '¿Cuál de las siguientes igualdades es correcta?',
         jsonb_build_array('$(-3x)\cdot(-7x^3) = -21x^4$', '$4x^2y^5\cdot(-3xy^2) = -12x^2y^{10}$', '$(-4a^2)\cdot 3a^3\cdot 2 = -24a^5$', '$(x^2+5)(x^2-3) = x^4 - 15$'), '$(-4a^2)\cdot 3a^3\cdot 2 = -24a^5$', '$(-4)\cdot 3\cdot 2 = -24$ y $a^2\cdot a^3 = a^5$. En las otras: $(-3x)(-7x^3) = 21x^4$; $-12x^3y^7$; $x^4 + 2x^2 - 15$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = '¿Cuál de las siguientes igualdades es correcta?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Avanzado', 'Si $a = -2$ y $b = 3$, ¿cuál es el valor de $a^2b - ab^2 - b^3$?',
         jsonb_build_array('$-21$', '$3$', '$-33$', '$21$'), '$3$', '$(-2)^2\cdot 3 - (-2)\cdot 9 - 27 = 12 + 18 - 27 = 3$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Si $a = -2$ y $b = 3$, ¿cuál es el valor de $a^2b - ab^2 - b^3$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Avanzado', 'El número de diagonales de un polígono convexo de $n$ lados es $d = \frac{n(n-3)}{2}$. ¿Para qué valor de $n$ el polígono tiene tantas diagonales como lados?',
         jsonb_build_array('$n = 3$', '$n = 4$', '$n = 6$', '$n = 5$'), '$n = 5$', 'Se plantea $\frac{n(n-3)}{2} = n$; como $n \neq 0$, $n - 3 = 2$ y $n = 5$: el pentágono tiene 5 diagonales.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'El número de diagonales de un polígono convexo de $n$ lados es $d = \frac{n(n-3)}{2}$. ¿Para qué valor de $n$ el polígono tiene tantas diagonales como lados?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 1), 'nodo', NULL, 'Avanzado', 'Un rectángulo tiene ancho $2x$ y largo $z$, y su área es $A$. Si el ancho se triplica y el largo se reduce a la mitad, la nueva área es:',
         jsonb_build_array('$3A$', '$\frac{1}{2}A$', '$\frac{3}{2}A$', '$\frac{2}{3}A$'), '$\frac{3}{2}A$', 'Nueva área: $6x\cdot\frac{z}{2} = 3xz$. Como $A = 2xz$, la nueva área es $\frac{3}{2}A$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Un rectángulo tiene ancho $2x$ y largo $z$, y su área es $A$. Si el ancho se triplica y el largo se reduce a la mitad, la nueva área es:');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Principiante', '¿Cuál es el desarrollo de $(a+b)^2$?',
         jsonb_build_array('$a^2 + 2ab + b^2$', '$a^2 + b^2$', '$a^2 + ab + b^2$', '$a^2 - 2ab + b^2$'), '$a^2 + 2ab + b^2$', 'Cuadrado del binomio: $(a+b)^2 = a^2 + 2ab + b^2$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = '¿Cuál es el desarrollo de $(a+b)^2$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Principiante', 'El producto $(a+b)(a-b)$ es igual a:',
         jsonb_build_array('$a^2 - b^2$', '$a^2 + b^2$', '$a^2 - 2ab + b^2$', '$a^2 - 2ab - b^2$'), '$a^2 - b^2$', 'Suma por diferencia: $(a+b)(a-b) = a^2 - b^2$. Los términos $ab$ se cancelan.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'El producto $(a+b)(a-b)$ es igual a:');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Principiante', 'Desarrolle $(3y - 5)^2$.',
         jsonb_build_array('$9y^2 - 25$', '$9y^2 - 30y + 25$', '$9y^2 - 15y + 25$', '$3y^2 - 30y + 25$'), '$9y^2 - 30y + 25$', '$(3y)^2 - 2\cdot 3y\cdot 5 + 5^2 = 9y^2 - 30y + 25$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Desarrolle $(3y - 5)^2$.');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Principiante', 'Desarrolle $(x+2)(x-3)$.',
         jsonb_build_array('$x^2 + x - 6$', '$x^2 - x + 6$', '$x^2 - x - 6$', '$x^2 - 6$'), '$x^2 - x - 6$', 'Binomio con término común: $x^2 + (2 - 3)x + 2\cdot(-3) = x^2 - x - 6$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Desarrolle $(x+2)(x-3)$.');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Principiante', 'Desarrolle $(2x-3)(2x+3)$.',
         jsonb_build_array('$2x^2 - 9$', '$4x^2 - 12x - 9$', '$4x^2 + 9$', '$4x^2 - 9$'), '$4x^2 - 9$', 'Suma por diferencia: $(2x)^2 - 3^2 = 4x^2 - 9$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Desarrolle $(2x-3)(2x+3)$.');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Intermedio', 'Desarrolle $(y-5)^3$.',
         jsonb_build_array('$y^3 - 15y^2 + 75y - 125$', '$y^3 - 125$', '$y^3 - 15y^2 + 75y + 125$', '$y^3 - 5y^2 + 25y - 125$'), '$y^3 - 15y^2 + 75y - 125$', '$(a-b)^3 = a^3 - 3a^2b + 3ab^2 - b^3$: $y^3 - 3\cdot 5y^2 + 3\cdot 25y - 125$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Desarrolle $(y-5)^3$.');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Intermedio', 'Desarrolle $(x - 3y)^3$.',
         jsonb_build_array('$x^3 - 27y^3$', '$x^3 - 9x^2y + 27xy^2 - 27y^3$', '$x^3 - 9x^2y + 9xy^2 - 27y^3$', '$x^3 - 3x^2y + 3xy^2 - y^3$'), '$x^3 - 9x^2y + 27xy^2 - 27y^3$', '$x^3 - 3x^2(3y) + 3x(3y)^2 - (3y)^3 = x^3 - 9x^2y + 27xy^2 - 27y^3$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Desarrolle $(x - 3y)^3$.');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Intermedio', 'Desarrolle $\left(2x - \frac{3}{x}\right)^2$.',
         jsonb_build_array('$4x^2 + \frac{9}{x^2}$', '$4x^2 - 12x + \frac{9}{x^2}$', '$4x^2 - 6 + \frac{9}{x^2}$', '$4x^2 - 12 + \frac{9}{x^2}$'), '$4x^2 - 12 + \frac{9}{x^2}$', '$(2x)^2 - 2\cdot 2x\cdot\frac{3}{x} + \left(\frac{3}{x}\right)^2 = 4x^2 - 12 + \frac{9}{x^2}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Desarrolle $\left(2x - \frac{3}{x}\right)^2$.');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Intermedio', 'Desarrolle $(x^{-1} - 1)(x^{-1} + 1)$.',
         jsonb_build_array('$x^2 - 1$', '$x^{-2} + 1$', '$x^{-2} - 1$', '$x^{-2} - 2x^{-1} + 1$'), '$x^{-2} - 1$', 'Suma por diferencia con $a = x^{-1}$: $(x^{-1})^2 - 1^2 = x^{-2} - 1$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Desarrolle $(x^{-1} - 1)(x^{-1} + 1)$.');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Avanzado', 'Al racionalizar $\frac{1}{\sqrt{5} + \sqrt{3}}$ se obtiene:',
         jsonb_build_array('$\frac{\sqrt{5} - \sqrt{3}}{8}$', '$\frac{\sqrt{5} - \sqrt{3}}{2}$', '$\frac{\sqrt{5} + \sqrt{3}}{2}$', '$\frac{\sqrt{5} - \sqrt{3}}{\sqrt{2}}$'), '$\frac{\sqrt{5} - \sqrt{3}}{2}$', 'Se amplifica por $\sqrt{5} - \sqrt{3}$: el denominador queda $(\sqrt{5})^2 - (\sqrt{3})^2 = 2$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Al racionalizar $\frac{1}{\sqrt{5} + \sqrt{3}}$ se obtiene:');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Avanzado', 'Desarrolle $(a + b + c)^2$.',
         jsonb_build_array('$a^2 + b^2 + c^2$', '$a^2 + b^2 + c^2 + ab + ac + bc$', '$a^2 + b^2 + c^2 + 2abc$', '$a^2 + b^2 + c^2 + 2ab + 2ac + 2bc$'), '$a^2 + b^2 + c^2 + 2ab + 2ac + 2bc$', 'Agrupando $((a+b) + c)^2 = (a+b)^2 + 2(a+b)c + c^2 = a^2 + 2ab + b^2 + 2ac + 2bc + c^2$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Desarrolle $(a + b + c)^2$.');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Avanzado', '¿Qué expresión completa la igualdad $(x+2)\cdot(\;\;?\;\;) = x^3 + 8$?',
         jsonb_build_array('$x^2 - 2x + 4$', '$x^2 - 4x + 4$', '$x^2 + 2x + 4$', '$x^2 + 4$'), '$x^2 - 2x + 4$', 'Suma de cubos: $a^3 + b^3 = (a+b)(a^2 - ab + b^2)$ con $a = x$, $b = 2$: $x^2 - 2x + 4$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = '¿Qué expresión completa la igualdad $(x+2)\cdot(\;\;?\;\;) = x^3 + 8$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Avanzado', 'Desarrolle $\left(\frac{2}{3}j - \frac{2}{7}m^4\right)\left(\frac{2}{3}j + \frac{2}{7}m^4\right)$.',
         jsonb_build_array('$\frac{4}{9}j^2 - \frac{4}{49}m^{16}$', '$\frac{4}{9}j^2 + \frac{4}{49}m^8$', '$\frac{4}{9}j^2 - \frac{4}{49}m^8$', '$\frac{4}{3}j^2 - \frac{4}{7}m^8$'), '$\frac{4}{9}j^2 - \frac{4}{49}m^8$', 'Suma por diferencia: $\left(\frac{2}{3}j\right)^2 - \left(\frac{2}{7}m^4\right)^2 = \frac{4}{9}j^2 - \frac{4}{49}m^8$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Desarrolle $\left(\frac{2}{3}j - \frac{2}{7}m^4\right)\left(\frac{2}{3}j + \frac{2}{7}m^4\right)$.');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Avanzado', 'Si $a + b = 7$ y $ab = 10$, ¿cuál es el valor de $a^2 + b^2$?',
         jsonb_build_array('$29$', '$49$', '$39$', '$69$'), '$29$', '$(a+b)^2 = a^2 + 2ab + b^2$, así que $a^2 + b^2 = 49 - 20 = 29$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Si $a + b = 7$ y $ab = 10$, ¿cuál es el valor de $a^2 + b^2$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 2), 'nodo', NULL, 'Avanzado', 'Desarrolle $\left(\frac{1}{3}ab^2 + 2\right)^3$.',
         jsonb_build_array('$\frac{1}{27}a^3b^6 + 8$', '$\frac{1}{27}a^3b^6 + \frac{2}{9}a^2b^4 + \frac{4}{3}ab^2 + 8$', '$\frac{1}{3}a^3b^6 + 2a^2b^4 + 4ab^2 + 8$', '$\frac{1}{27}a^3b^6 + \frac{2}{3}a^2b^4 + 4ab^2 + 8$'), '$\frac{1}{27}a^3b^6 + \frac{2}{3}a^2b^4 + 4ab^2 + 8$', '$(a+b)^3$: $\frac{1}{27}a^3b^6 + 3\cdot\frac{1}{9}a^2b^4\cdot 2 + 3\cdot\frac{1}{3}ab^2\cdot 4 + 8$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Desarrolle $\left(\frac{1}{3}ab^2 + 2\right)^3$.');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Principiante', '¿Cuál es el factor común de $a^2bc + ab^2c + abc^2$?',
         jsonb_build_array('$a^2b^2c^2$', '$abc$', '$a + b + c$', '$a$'), '$abc$', 'Las tres letras aparecen en todos los términos con exponente mínimo 1: $abc(a + b + c)$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = '¿Cuál es el factor común de $a^2bc + ab^2c + abc^2$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Principiante', 'La factorización de $a^2 - b^2$ es:',
         jsonb_build_array('$(a-b)^2$', '$(a+b)^2$', '$(a+b)(a-b)$', '$(a+b)(b-a)$'), '$(a+b)(a-b)$', 'Diferencia de cuadrados: $a^2 - b^2 = (a+b)(a-b)$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'La factorización de $a^2 - b^2$ es:');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Principiante', 'Factorice: $6a^4b^2 - 18a^2b^3$',
         jsonb_build_array('$6a^2b^2(a^2 - 3)$', '$6a^2b^2(a^2 - 18b)$', '$6a^2b^2(a^2 - 3b)$', '$18a^2b^2(a^2 - b)$'), '$6a^2b^2(a^2 - 3b)$', 'Factor común: $\text{mcd}(6,18) = 6$, $a^2$ y $b^2$. Dividiendo cada término: $a^2$ y $-3b$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice: $6a^4b^2 - 18a^2b^3$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Principiante', 'Factorice: $x^2 + 8x + 16$',
         jsonb_build_array('$(x+4)^2$', '$(x+8)^2$', '$(x+4)(x-4)$', '$(x+2)(x+8)$'), '$(x+4)^2$', 'Es un cuadrado perfecto: $x^2 + 2\cdot 4\cdot x + 4^2 = (x+4)^2$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice: $x^2 + 8x + 16$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Principiante', 'Factorice: $x^2 + 3x - 10$',
         jsonb_build_array('$(x-5)(x+2)$', '$(x+5)(x-2)$', '$(x+10)(x-1)$', '$(x+5)(x+2)$'), '$(x+5)(x-2)$', 'Buscamos dos números con producto $-10$ y suma $3$: $5$ y $-2$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice: $x^2 + 3x - 10$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Intermedio', 'Factorice: $144x^2 - 96x + 16$',
         jsonb_build_array('$(12x + 4)^2$', '$16(3x+1)(3x-1)$', '$(12x - 8)^2$', '$16(3x - 1)^2$'), '$16(3x - 1)^2$', 'Factor común 16: $16(9x^2 - 6x + 1) = 16(3x - 1)^2$, pues $2\cdot 3x\cdot 1 = 6x$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice: $144x^2 - 96x + 16$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Intermedio', 'Factorice completamente: $x^4 - 16$',
         jsonb_build_array('$(x+2)^2(x-2)^2$', '$(x^2 + 4)(x - 2)^2$', '$(x^2 + 8)(x^2 - 8)$', '$(x^2 + 4)(x + 2)(x - 2)$'), '$(x^2 + 4)(x + 2)(x - 2)$', '$x^4 - 16 = (x^2+4)(x^2-4)$ y a su vez $x^2 - 4 = (x+2)(x-2)$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice completamente: $x^4 - 16$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Intermedio', 'Factorice: $x^3 + 8$',
         jsonb_build_array('$(x + 2)(x^2 + 2x + 4)$', '$(x + 2)^3$', '$(x + 2)(x^2 - 2x + 4)$', '$(x + 2)(x^2 - 4x + 4)$'), '$(x + 2)(x^2 - 2x + 4)$', 'Suma de cubos con $a = x$, $b = 2$: $(a+b)(a^2 - ab + b^2)$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice: $x^3 + 8$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Intermedio', 'Factorice: $x(b+2) - b - 2 + 3(b+2)$',
         jsonb_build_array('$(b + 2)(x + 2)$', '$(b + 2)(x + 3)$', '$(b + 2)(x + 4)$', '$(b + 2)(x - 1)$'), '$(b + 2)(x + 2)$', '$-b - 2 = -1\cdot(b+2)$, así que el factor común $(b+2)$ multiplica a $x - 1 + 3 = x + 2$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice: $x(b+2) - b - 2 + 3(b+2)$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Avanzado', 'Factorice: $x^6 + 5x^3 + 6$',
         jsonb_build_array('$(x^3 - 2)(x^3 - 3)$', '$(x^3 + 2)(x^3 + 3)$', '$(x^3 + 1)(x^3 + 6)$', '$(x^3 + 5)(x^3 + 1)$'), '$(x^3 + 2)(x^3 + 3)$', 'Con $u = x^3$ queda $u^2 + 5u + 6 = (u+2)(u+3)$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice: $x^6 + 5x^3 + 6$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Avanzado', 'Factorice: $a^{12} + b^{12}$',
         jsonb_build_array('$(a^6 + b^6)^2$', '$(a^4 + b^4)(a^8 + a^4b^4 + b^8)$', '$(a^4 + b^4)(a^8 - a^4b^4 + b^8)$', '$(a^6 + b^6)(a^6 - b^6)$'), '$(a^4 + b^4)(a^8 - a^4b^4 + b^8)$', '$a^{12} + b^{12} = (a^4)^3 + (b^4)^3$: suma de cubos. Una suma de cuadrados no se factoriza como diferencia.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice: $a^{12} + b^{12}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Avanzado', 'Factorice completamente: $z^6 - 1$',
         jsonb_build_array('$(z^3 - 1)^2$', '$(z - 1)(z^2 + z + 1)(z + 1)(z^2 - z + 1)$', '$(z - 1)(z^2 - z + 1)(z + 1)(z^2 + z + 1)$', '$(z - 1)(z + 1)(z^2 + 1)^2$'), '$(z - 1)(z^2 + z + 1)(z + 1)(z^2 - z + 1)$', '$z^6 - 1 = (z^3 - 1)(z^3 + 1)$; luego diferencia de cubos $(z-1)(z^2+z+1)$ y suma de cubos $(z+1)(z^2-z+1)$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice completamente: $z^6 - 1$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Avanzado', 'Factorice: $x^6 - (x^3 + y^3)^2$',
         jsonb_build_array('$-y^6$', '$y^3(2x^3 + y^3)$', '$-y^3(2x^3 - y^3)$', '$-y^3(2x^3 + y^3)$'), '$-y^3(2x^3 + y^3)$', 'Diferencia de cuadrados: $(x^3 - x^3 - y^3)(x^3 + x^3 + y^3) = (-y^3)(2x^3 + y^3)$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice: $x^6 - (x^3 + y^3)^2$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Avanzado', 'Sin usar calculadora, ¿cuánto vale $\frac{2026^2 - 2024^2}{2025}$?',
         jsonb_build_array('$4$', '$2$', '$8$', '$4050$'), '$4$', '$2026^2 - 2024^2 = (2026 - 2024)(2026 + 2024) = 2\cdot 4050$, y $\frac{2\cdot 4050}{2025} = 4$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Sin usar calculadora, ¿cuánto vale $\frac{2026^2 - 2024^2}{2025}$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 3), 'nodo', NULL, 'Avanzado', 'Si $a - b = 3$ y $a^2 + ab + b^2 = 7$, ¿cuánto vale $a^3 - b^3$?',
         jsonb_build_array('$10$', '$4$', '$21$', '$27$'), '$21$', 'Diferencia de cubos: $a^3 - b^3 = (a-b)(a^2 + ab + b^2) = 3\cdot 7 = 21$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Si $a - b = 3$ y $a^2 + ab + b^2 = 7$, ¿cuánto vale $a^3 - b^3$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Principiante', '¿Cuál es el grado del término algebraico $a^2b^3$?',
         jsonb_build_array('$6$', '$3$', '$2$', '$5$'), '$5$', 'El grado de un término es la suma de los exponentes de sus letras: $2 + 3 = 5$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = '¿Cuál es el grado del término algebraico $a^2b^3$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Principiante', '¿Cuál es el grado de la expresión $a^5b^2c + ab + ac^4$?',
         jsonb_build_array('$8$', '$15$', '$5$', '$3$'), '$8$', 'Grados de los términos: $8$, $2$ y $5$. El grado de la expresión es el mayor: $8$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = '¿Cuál es el grado de la expresión $a^5b^2c + ab + ac^4$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Principiante', '¿Cuál es el m.c.m. entre $a^2b$ y $ab^2$?',
         jsonb_build_array('$a^3b^3$', '$a^2b^2$', '$ab$', '$a^2b$'), '$a^2b^2$', 'Se toma cada factor con su mayor exponente: $a^2$ y $b^2$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = '¿Cuál es el m.c.m. entre $a^2b$ y $ab^2$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Principiante', 'Factorice y simplifique: $\frac{x^2 + xy}{xy + y^2}$',
         jsonb_build_array('$\frac{x}{y}$', '$1$', '$\frac{x^2}{y^2}$', '$\frac{x + y}{y}$'), '$\frac{x}{y}$', '$\frac{x(x + y)}{y(x + y)} = \frac{x}{y}$, con $x + y \neq 0$ e $y \neq 0$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice y simplifique: $\frac{x^2 + xy}{xy + y^2}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Principiante', 'Factorice y simplifique: $\frac{72x + 56y}{9x + 7y}$',
         jsonb_build_array('$8x + 8y$', '$8xy$', '$8$', '$\frac{8x}{9}$'), '$8$', '$72x + 56y = 8(9x + 7y)$, y el factor $(9x + 7y)$ se simplifica.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice y simplifique: $\frac{72x + 56y}{9x + 7y}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Intermedio', '¿Cuál es el m.c.m. entre $x^2 - y^2$ y $x^2 + xy$?',
         jsonb_build_array('$x(x+y)^2(x-y)$', '$x + y$', '$x(x - y)$', '$x(x+y)(x-y)$'), '$x(x+y)(x-y)$', '$x^2 - y^2 = (x+y)(x-y)$ y $x^2 + xy = x(x+y)$. El m.c.m. toma cada factor una vez: $x(x+y)(x-y)$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = '¿Cuál es el m.c.m. entre $x^2 - y^2$ y $x^2 + xy$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Intermedio', 'Factorice y simplifique: $\frac{a^2 - a - 20}{a^2 - 7a + 10}$',
         jsonb_build_array('$-2$', '$\frac{a + 4}{a - 2}$', '$\frac{a - 4}{a - 2}$', '$\frac{a - 4}{a + 2}$'), '$\frac{a + 4}{a - 2}$', '$\frac{(a - 5)(a + 4)}{(a - 5)(a - 2)} = \frac{a + 4}{a - 2}$, con $a \neq 5$ y $a \neq 2$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice y simplifique: $\frac{a^2 - a - 20}{a^2 - 7a + 10}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Intermedio', 'Factorice y simplifique: $\frac{x^3 - a^3}{2x^2 - 2a^2}$',
         jsonb_build_array('$\frac{x^2 + ax + a^2}{2(x + a)}$', '$\frac{x - a}{2}$', '$\frac{x^2 - ax + a^2}{2(x + a)}$', '$\frac{x + a}{2}$'), '$\frac{x^2 + ax + a^2}{2(x + a)}$', '$\frac{(x - a)(x^2 + ax + a^2)}{2(x - a)(x + a)}$: se simplifica $(x - a)$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice y simplifique: $\frac{x^3 - a^3}{2x^2 - 2a^2}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Intermedio', '¿Cuál es el m.c.m. de $x^2 + x - 2$, $x^2 + 2x - 3$ y $x^2 + 5x + 6$?',
         jsonb_build_array('$(x - 1)^2(x + 2)^2(x + 3)^2$', '$(x - 1)(x + 2)(x + 3)$', '$(x + 1)(x - 2)(x - 3)$', '$(x - 1)(x + 2)$'), '$(x - 1)(x + 2)(x + 3)$', '$(x + 2)(x - 1)$, $(x + 3)(x - 1)$ y $(x + 2)(x + 3)$: cada factor distinto aparece una vez.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = '¿Cuál es el m.c.m. de $x^2 + x - 2$, $x^2 + 2x - 3$ y $x^2 + 5x + 6$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Avanzado', 'Simplifique $\frac{x^3 + 3x^2 - 10x}{x^3 - 4x^2 + 4x}$ e indique para qué valores de $x$ está bien definida.',
         jsonb_build_array('$\frac{x + 5}{x - 2}$, con $x \neq 2$', '$\frac{x + 5}{x - 2}$, con $x \neq -5$, $x \neq 0$ y $x \neq 2$', '$\frac{x - 5}{x + 2}$, con $x \neq 0$ y $x \neq -2$', '$\frac{x + 5}{x - 2}$, con $x \neq 0$ y $x \neq 2$'), '$\frac{x + 5}{x - 2}$, con $x \neq 0$ y $x \neq 2$', '$\frac{x(x + 5)(x - 2)}{x(x - 2)^2}$. Las restricciones salen del denominador original: $x \neq 0$ y $x \neq 2$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Simplifique $\frac{x^3 + 3x^2 - 10x}{x^3 - 4x^2 + 4x}$ e indique para qué valores de $x$ está bien definida.');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Avanzado', 'Factorice y simplifique: $\frac{3m^2 + 3n^2}{m^4 - n^4}$',
         jsonb_build_array('$\frac{3}{m^2 + n^2}$', '$\frac{3}{(m - n)^2}$', '$\frac{3}{m^2 - n^2}$', '$3(m^2 - n^2)$'), '$\frac{3}{m^2 - n^2}$', '$\frac{3(m^2 + n^2)}{(m^2 + n^2)(m^2 - n^2)} = \frac{3}{m^2 - n^2}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Factorice y simplifique: $\frac{3m^2 + 3n^2}{m^4 - n^4}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Avanzado', '¿Cuál de las siguientes simplificaciones es correcta?',
         jsonb_build_array('$\frac{x + 3}{x + 5} = \frac{3}{5}$', '$\frac{2x + 4}{2} = x + 4$', '$\frac{x^2 + y^2}{x + y} = x + y$', '$\frac{x^2 - 9}{x - 3} = x + 3$, con $x \neq 3$'), '$\frac{x^2 - 9}{x - 3} = x + 3$, con $x \neq 3$', '$x^2 - 9 = (x + 3)(x - 3)$ y el factor $(x - 3)$ se simplifica. Solo se pueden simplificar factores, no términos.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = '¿Cuál de las siguientes simplificaciones es correcta?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Avanzado', '¿Cuál es el m.c.m. de $xy - y^2$, $y$ y $(x - y)^2$?',
         jsonb_build_array('$y(x - y)^2$', '$y^2(x - y)^3$', '$y(x - y)$', '$y^2(x - y)^2$'), '$y(x - y)^2$', '$xy - y^2 = y(x - y)$. Factores: $y$ con exponente 1 y $(x - y)$ con exponente 2.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = '¿Cuál es el m.c.m. de $xy - y^2$, $y$ y $(x - y)^2$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Avanzado', 'Respecto de la fracción $\frac{x^2 - 4}{x^3 - 4x}$, ¿cuál afirmación es correcta?',
         jsonb_build_array('Se simplifica a $\frac{1}{x}$ y solo no está definida en $x = 0$', 'Se simplifica a $\frac{1}{x}$ y no está definida en $x = 0$, $x = 2$ ni $x = -2$', 'Se simplifica a $x$ y no está definida en $x = \pm 2$', 'Se simplifica a $\frac{1}{x}$ y no está definida en $x = 4$'), 'Se simplifica a $\frac{1}{x}$ y no está definida en $x = 0$, $x = 2$ ni $x = -2$', '$\frac{(x - 2)(x + 2)}{x(x - 2)(x + 2)} = \frac{1}{x}$. Las restricciones se leen en el denominador original: $x \neq 0, \pm 2$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Respecto de la fracción $\frac{x^2 - 4}{x^3 - 4x}$, ¿cuál afirmación es correcta?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 4), 'nodo', NULL, 'Avanzado', 'Si $x, y \neq 0$ y $\frac{x^2 - y^2}{x^2 + xy} = \frac{3}{5}$, ¿cuánto vale $\frac{y}{x}$?',
         jsonb_build_array('$\frac{3}{5}$', '$\frac{5}{3}$', '$\frac{2}{5}$', '$\frac{8}{5}$'), '$\frac{2}{5}$', '$\frac{(x - y)(x + y)}{x(x + y)} = \frac{x - y}{x} = 1 - \frac{y}{x} = \frac{3}{5}$, así que $\frac{y}{x} = \frac{2}{5}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Si $x, y \neq 0$ y $\frac{x^2 - y^2}{x^2 + xy} = \frac{3}{5}$, ¿cuánto vale $\frac{y}{x}$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Principiante', 'La división $\frac{A}{B} : \frac{C}{D}$ es igual a:',
         jsonb_build_array('$\frac{A\cdot D}{B\cdot C}$', '$\frac{A\cdot C}{B\cdot D}$', '$\frac{B\cdot C}{A\cdot D}$', '$\frac{A + C}{B + D}$'), '$\frac{A\cdot D}{B\cdot C}$', 'Dividir es multiplicar por el inverso: $\frac{A}{B}\cdot\frac{D}{C}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'La división $\frac{A}{B} : \frac{C}{D}$ es igual a:');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Principiante', 'Calcule: $\frac{a^2 - b}{b + 1} + \frac{a + b}{b + 1}$',
         jsonb_build_array('$\frac{a^2 + a}{2b + 2}$', '$\frac{a^2 + a}{b + 1}$', '$\frac{a^2 + a}{(b + 1)^2}$', '$\frac{a^2 + a + 2b}{b + 1}$'), '$\frac{a^2 + a}{b + 1}$', 'Mismo denominador: se suman los numeradores, $(a^2 - b) + (a + b) = a^2 + a$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Calcule: $\frac{a^2 - b}{b + 1} + \frac{a + b}{b + 1}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Principiante', 'Calcule: $\frac{1}{a + 1} + \frac{1}{a - 1}$',
         jsonb_build_array('$\frac{2}{2a}$', '$\frac{2}{a^2 - 1}$', '$\frac{2a}{a^2 - 1}$', '$\frac{2a}{a^2 + 1}$'), '$\frac{2a}{a^2 - 1}$', '$\frac{(a - 1) + (a + 1)}{(a + 1)(a - 1)} = \frac{2a}{a^2 - 1}$, con $a \neq \pm 1$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Calcule: $\frac{1}{a + 1} + \frac{1}{a - 1}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Principiante', 'Calcule: $\frac{a - b}{b^2} : \frac{a^2}{a + b}$',
         jsonb_build_array('$\frac{a^2(a - b)}{b^2(a + b)}$', '$\frac{a^2b^2}{a^2 - b^2}$', '$\frac{a^2 - b^2}{a^2 + b^2}$', '$\frac{a^2 - b^2}{a^2b^2}$'), '$\frac{a^2 - b^2}{a^2b^2}$', '$\frac{a - b}{b^2}\cdot\frac{a + b}{a^2} = \frac{(a - b)(a + b)}{a^2b^2} = \frac{a^2 - b^2}{a^2b^2}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Calcule: $\frac{a - b}{b^2} : \frac{a^2}{a + b}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Principiante', 'Calcule: $\frac{b}{a + 1} + \frac{a}{a - 1}$',
         jsonb_build_array('$\frac{a^2 + ab + a - b}{a^2 - 1}$', '$\frac{a + b}{2a}$', '$\frac{a^2 + ab - a + b}{a^2 - 1}$', '$\frac{a + b}{a^2 - 1}$'), '$\frac{a^2 + ab + a - b}{a^2 - 1}$', '$\frac{b(a - 1) + a(a + 1)}{(a + 1)(a - 1)} = \frac{ab - b + a^2 + a}{a^2 - 1}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Calcule: $\frac{b}{a + 1} + \frac{a}{a - 1}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Intermedio', 'Opere y simplifique: $\frac{2x - 1}{x + 1} + \frac{6x}{x^2 - 1}$',
         jsonb_build_array('$\frac{8x - 1}{x^2 + x}$', '$\frac{2x - 1}{x - 1}$', '$\frac{2x + 1}{x - 1}$', '$\frac{2x + 1}{x + 1}$'), '$\frac{2x + 1}{x - 1}$', '$\frac{(2x - 1)(x - 1) + 6x}{x^2 - 1} = \frac{2x^2 + 3x + 1}{(x + 1)(x - 1)} = \frac{(2x + 1)(x + 1)}{(x + 1)(x - 1)}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Opere y simplifique: $\frac{2x - 1}{x + 1} + \frac{6x}{x^2 - 1}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Intermedio', 'Opere y simplifique: $\frac{x - 1}{4x + 4} - \frac{x + 2}{8x - 8}$',
         jsonb_build_array('$\frac{x^2 - x + 4}{8(x^2 - 1)}$', '$\frac{-3}{12 - 4x}$', '$\frac{x(x - 7)}{32(x^2 - 1)}$', '$\frac{x(x - 7)}{8(x^2 - 1)}$'), '$\frac{x(x - 7)}{8(x^2 - 1)}$', 'm.c.m. $= 8(x + 1)(x - 1)$. Numerador: $2(x - 1)^2 - (x + 2)(x + 1) = x^2 - 7x$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Opere y simplifique: $\frac{x - 1}{4x + 4} - \frac{x + 2}{8x - 8}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Intermedio', 'Simplifique: $\dfrac{\frac{1}{a} + \frac{1}{b}}{\frac{1}{a} - \frac{1}{b}}$',
         jsonb_build_array('$\frac{a + b}{a - b}$', '$\frac{b + a}{b - a}$', '$-1$', '$\frac{b - a}{b + a}$'), '$\frac{b + a}{b - a}$', 'Numerador $\frac{b + a}{ab}$, denominador $\frac{b - a}{ab}$; al dividir se cancela $ab$. Restricciones: $a, b \neq 0$, $a \neq b$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Simplifique: $\dfrac{\frac{1}{a} + \frac{1}{b}}{\frac{1}{a} - \frac{1}{b}}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Intermedio', 'Reduzca: $\left(a + \frac{a}{b}\right)\cdot\left(a - \frac{a}{b + 1}\right)$',
         jsonb_build_array('$a^2$', '$\frac{a^2}{b}$', '$a^2(b + 1)$', '$\frac{a^2}{b + 1}$'), '$a^2$', '$\frac{a(b + 1)}{b}\cdot\frac{a(b + 1) - a}{b + 1} = \frac{a(b + 1)}{b}\cdot\frac{ab}{b + 1} = a^2$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Reduzca: $\left(a + \frac{a}{b}\right)\cdot\left(a - \frac{a}{b + 1}\right)$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Avanzado', 'Opere y simplifique: $\frac{3}{1 - x} + \frac{6}{2x + 5}$',
         jsonb_build_array('$\frac{9}{x + 6}$', '$\frac{21}{(1 - x)(2x + 5)}$', '$\frac{21}{(x - 1)(2x + 5)}$', '$\frac{12x + 21}{(1 - x)(2x + 5)}$'), '$\frac{21}{(1 - x)(2x + 5)}$', '$3(2x + 5) + 6(1 - x) = 6x + 15 + 6 - 6x = 21$. Restricciones: $x \neq 1$ y $x \neq -\frac{5}{2}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Opere y simplifique: $\frac{3}{1 - x} + \frac{6}{2x + 5}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Avanzado', 'Opere: $\frac{1}{a^3 - b^3} - \frac{1}{a - b}$',
         jsonb_build_array('$\frac{-a^2 - ab - b^2}{a^3 - b^3}$', '$\frac{1 + a^2 + ab + b^2}{a^3 - b^3}$', '$\frac{1 - a^2 - ab - b^2}{a^3 - b^3}$', '$\frac{1 - a^2 + ab - b^2}{a^3 - b^3}$'), '$\frac{1 - a^2 - ab - b^2}{a^3 - b^3}$', '$a^3 - b^3 = (a - b)(a^2 + ab + b^2)$, así que se amplifica la segunda fracción por $a^2 + ab + b^2$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Opere: $\frac{1}{a^3 - b^3} - \frac{1}{a - b}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Avanzado', 'Reduzca: $\left(x - \frac{2}{x + 1}\right) : \left(x - \frac{x}{x + 1}\right)$',
         jsonb_build_array('$\frac{(x - 2)(x + 1)}{x^2}$', '$\frac{(x + 2)(x - 1)}{x}$', '$\frac{2}{x}$', '$\frac{(x + 2)(x - 1)}{x^2}$'), '$\frac{(x + 2)(x - 1)}{x^2}$', '$\frac{x^2 + x - 2}{x + 1} : \frac{x^2}{x + 1} = \frac{(x + 2)(x - 1)}{x^2}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Reduzca: $\left(x - \frac{2}{x + 1}\right) : \left(x - \frac{x}{x + 1}\right)$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Avanzado', 'Reduzca: $\dfrac{x + 4 + \frac{3}{x}}{x - 4 - \frac{5}{x}}$',
         jsonb_build_array('$\frac{x + 3}{x - 5}$', '$-\frac{3}{5}$', '$\frac{x + 1}{x - 5}$', '$\frac{x + 3}{x + 5}$'), '$\frac{x + 3}{x - 5}$', 'Multiplicando por $x$: $\frac{x^2 + 4x + 3}{x^2 - 4x - 5} = \frac{(x + 1)(x + 3)}{(x + 1)(x - 5)}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Reduzca: $\dfrac{x + 4 + \frac{3}{x}}{x - 4 - \frac{5}{x}}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Avanzado', 'Simplifique: $\dfrac{\frac{3}{a - 2} - \frac{2}{a - 3}}{\frac{1}{a - 3} - \frac{1}{a - 2}}$',
         jsonb_build_array('$a - 13$', '$5 - a$', '$a - 5$', '$\frac{a - 5}{(a - 2)(a - 3)}$'), '$a - 5$', 'Numerador: $\frac{3(a - 3) - 2(a - 2)}{(a - 2)(a - 3)} = \frac{a - 5}{(a-2)(a-3)}$. Denominador: $\frac{1}{(a-2)(a-3)}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Simplifique: $\dfrac{\frac{3}{a - 2} - \frac{2}{a - 3}}{\frac{1}{a - 3} - \frac{1}{a - 2}}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 2 AND orden = 5), 'nodo', NULL, 'Avanzado', 'Opere y simplifique: $\frac{1}{x^2 - xy} - \frac{1}{x^2 + xy} - \frac{2y}{x^3 - xy^2}$',
         jsonb_build_array('$-\frac{2y}{x^3 - xy^2}$', '$0$', '$\frac{4y}{x^3 - xy^2}$', '$\frac{1}{x}$'), '$0$', 'm.c.m. $= x(x - y)(x + y)$. Numerador: $(x + y) - (x - y) - 2y = 0$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'nodo' AND enunciado = 'Opere y simplifique: $\frac{1}{x^2 - xy} - \frac{1}{x^2 + xy} - \frac{2y}{x^3 - xy^2}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, NULL, 'test', 1, 'Principiante', '¿Cuál es el desarrollo de $(x + 3)^2$?',
         jsonb_build_array('$x^2 + 9$', '$x^2 + 3x + 9$', '$x^2 + 6x + 6$', '$x^2 + 6x + 9$'), '$x^2 + 6x + 9$', '$(a + b)^2 = a^2 + 2ab + b^2$: $x^2 + 2\cdot 3x + 9$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'test' AND enunciado = '¿Cuál es el desarrollo de $(x + 3)^2$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, NULL, 'test', 1, 'Principiante', 'Evalúe $3a^2 - 2ab$ en $a = -1$ y $b = 2$.',
         jsonb_build_array('$-1$', '$1$', '$7$', '$-7$'), '$7$', '$3(-1)^2 - 2(-1)(2) = 3 + 4 = 7$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'test' AND enunciado = 'Evalúe $3a^2 - 2ab$ en $a = -1$ y $b = 2$.');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, NULL, 'test', 1, 'Principiante', 'Factorice: $x^2 - 5x + 6$',
         jsonb_build_array('$(x - 2)(x - 3)$', '$(x + 2)(x + 3)$', '$(x - 1)(x - 6)$', '$(x + 1)(x - 6)$'), '$(x - 2)(x - 3)$', 'Dos números con producto $6$ y suma $-5$: $-2$ y $-3$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'test' AND enunciado = 'Factorice: $x^2 - 5x + 6$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, NULL, 'test', 1, 'Intermedio', 'Simplifique: $\frac{x^2 - 9}{x^2 + 6x + 9}$',
         jsonb_build_array('$-1$', '$\frac{x - 3}{x + 3}$', '$\frac{x + 3}{x - 3}$', '$\frac{x - 3}{(x + 3)^2}$'), '$\frac{x - 3}{x + 3}$', '$\frac{(x + 3)(x - 3)}{(x + 3)^2} = \frac{x - 3}{x + 3}$, con $x \neq -3$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'test' AND enunciado = 'Simplifique: $\frac{x^2 - 9}{x^2 + 6x + 9}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, NULL, 'test', 1, 'Intermedio', 'Reduzca: $(2a - b)^2 - (2a + b)^2$',
         jsonb_build_array('$0$', '$2b^2$', '$8ab$', '$-8ab$'), '$-8ab$', '$(4a^2 - 4ab + b^2) - (4a^2 + 4ab + b^2) = -8ab$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'test' AND enunciado = 'Reduzca: $(2a - b)^2 - (2a + b)^2$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, NULL, 'test', 1, 'Intermedio', 'Calcule: $\frac{2}{x} + \frac{3}{x^2}$',
         jsonb_build_array('$\frac{5}{x^3}$', '$\frac{2x + 3}{x^2}$', '$\frac{5}{x^2}$', '$\frac{2 + 3x}{x^2}$'), '$\frac{2x + 3}{x^2}$', 'm.c.m. $= x^2$: $\frac{2x}{x^2} + \frac{3}{x^2} = \frac{2x + 3}{x^2}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'test' AND enunciado = 'Calcule: $\frac{2}{x} + \frac{3}{x^2}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, NULL, 'test', 1, 'Avanzado', '¿Cuál es el m.c.m. de $a + 1$, $a - 1$ y $a^2 - 1$?',
         jsonb_build_array('$a^2 - 1$', '$(a^2 - 1)^2$', '$(a + 1)^2(a - 1)$', '$a^2 + 1$'), '$a^2 - 1$', '$a^2 - 1 = (a + 1)(a - 1)$ ya contiene a los otros dos factores.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'test' AND enunciado = '¿Cuál es el m.c.m. de $a + 1$, $a - 1$ y $a^2 - 1$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, NULL, 'test', 2, 'Intermedio', 'Factorice y simplifique: $(x^4 - y^4) : (x^2 - y^2)$',
         jsonb_build_array('$x^2 - y^2$', '$x^2$', '$(x + y)^2$', '$x^2 + y^2$'), '$x^2 + y^2$', '$x^4 - y^4 = (x^2 + y^2)(x^2 - y^2)$, así que el cociente es $x^2 + y^2$ (con $x^2 \neq y^2$).', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'test' AND enunciado = 'Factorice y simplifique: $(x^4 - y^4) : (x^2 - y^2)$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, NULL, 'test', 2, 'Avanzado', 'Opere y simplifique: $\frac{x}{x^2 - 1} - \frac{x + 1}{(x - 1)^2}$',
         jsonb_build_array('$\frac{-x - 1}{(x + 1)(x - 1)^2}$', '$\frac{x + 1}{(x + 1)(x - 1)^2}$', '$\frac{-3x - 1}{(x + 1)(x - 1)^2}$', '$\frac{-3x - 1}{(x^2 - 1)^2}$'), '$\frac{-3x - 1}{(x + 1)(x - 1)^2}$', 'm.c.m. $= (x + 1)(x - 1)^2$. Numerador: $x(x - 1) - (x + 1)^2 = -3x - 1$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'test' AND enunciado = 'Opere y simplifique: $\frac{x}{x^2 - 1} - \frac{x + 1}{(x - 1)^2}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, NULL, 'test', 2, 'Avanzado', 'Opere: $\frac{x + 3}{6x^2 + x - 2} - \frac{1}{4x^2 - 4x + 1}$',
         jsonb_build_array('$\frac{2x^2 + 2x - 5}{(2x - 1)^2(3x + 2)}$', '$\frac{2x^2 + 2x - 1}{(2x - 1)^2(3x + 2)}$', '$\frac{x + 2}{(2x - 1)^2(3x + 2)}$', '$\frac{2x^2 + 2x - 5}{(2x - 1)^3(3x + 2)}$'), '$\frac{2x^2 + 2x - 5}{(2x - 1)^2(3x + 2)}$', '$6x^2 + x - 2 = (2x - 1)(3x + 2)$ y $4x^2 - 4x + 1 = (2x - 1)^2$. Numerador: $(x + 3)(2x - 1) - (3x + 2)$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'test' AND enunciado = 'Opere: $\frac{x + 3}{6x^2 + x - 2} - \frac{1}{4x^2 - 4x + 1}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, NULL, 'test', 2, 'Avanzado', 'Reduzca: $\dfrac{a - x + \frac{x^2}{a + x}}{a^2 - \frac{a^2}{a + x}}$',
         jsonb_build_array('$\frac{1}{a + x}$', '$a + x - 1$', '$\frac{1}{a + x + 1}$', '$\frac{1}{a + x - 1}$'), '$\frac{1}{a + x - 1}$', 'Numerador: $\frac{a^2 - x^2 + x^2}{a + x} = \frac{a^2}{a + x}$. Denominador: $\frac{a^2(a + x - 1)}{a + x}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'test' AND enunciado = 'Reduzca: $\dfrac{a - x + \frac{x^2}{a + x}}{a^2 - \frac{a^2}{a + x}}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, NULL, 'test', 2, 'Avanzado', 'Reduzca: $\dfrac{\frac{1}{a} - \frac{9}{a^2} + \frac{20}{a^3}}{\frac{16}{a} - a}$',
         jsonb_build_array('$\frac{a - 5}{a^2(a + 4)}$', '$\frac{5 - a}{a^2(a + 4)}$', '$\frac{5 - a}{a^3(a + 4)}$', '$\frac{a - 5}{a + 4}$'), '$\frac{5 - a}{a^2(a + 4)}$', '$\frac{(a - 4)(a - 5)}{a^3}\cdot\frac{a}{(4 - a)(4 + a)}$ y $\frac{a - 4}{4 - a} = -1$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'test' AND enunciado = 'Reduzca: $\dfrac{\frac{1}{a} - \frac{9}{a^2} + \frac{20}{a^3}}{\frac{16}{a} - a}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, NULL, 'test', 2, 'Avanzado', 'Reduzca: $\left(x + \frac{2}{x + 3}\right) : \left(x + \frac{3}{x + 4}\right)$',
         jsonb_build_array('$\frac{x + 2}{x + 3}$', '$\frac{(x + 2)(x + 3)}{(x + 4)^2}$', '$\frac{(x + 2)(x + 4)}{(x + 3)^2}$', '$\frac{(x + 1)(x + 2)(x + 4)}{(x + 3)^2}$'), '$\frac{(x + 2)(x + 4)}{(x + 3)^2}$', '$\frac{(x + 1)(x + 2)}{x + 3}\cdot\frac{x + 4}{(x + 1)(x + 3)} = \frac{(x + 2)(x + 4)}{(x + 3)^2}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'test' AND enunciado = 'Reduzca: $\left(x + \frac{2}{x + 3}\right) : \left(x + \frac{3}{x + 4}\right)$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 2, NULL, 'test', 2, 'Avanzado', 'Reduzca: $\dfrac{x - 1 - \frac{5}{x + 3}}{x + 5 - \frac{35}{x + 3}}$',
         jsonb_build_array('$\frac{x + 4}{x + 10}$', '$\frac{x - 4}{x + 10}$', '$\frac{1}{7}$', '$\frac{x + 4}{x - 10}$'), '$\frac{x + 4}{x + 10}$', 'Multiplicando por $x + 3$: $\frac{x^2 + 2x - 8}{x^2 + 8x - 20} = \frac{(x + 4)(x - 2)}{(x + 10)(x - 2)}$.', 'Katy'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 2 AND tipo = 'test' AND enunciado = 'Reduzca: $\dfrac{x - 1 - \frac{5}{x + 3}}{x + 5 - \frac{35}{x + 3}}$');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Principiante', '¿En qué cuadrante se ubica el punto $(-3, 2)$?',
         jsonb_build_array('Primer cuadrante', 'Tercer cuadrante', 'Segundo cuadrante', 'Cuarto cuadrante'), 'Segundo cuadrante', 'Abscisa negativa y ordenada positiva: segundo cuadrante (se numeran en sentido antihorario).', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿En qué cuadrante se ubica el punto $(-3, 2)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Principiante', '¿Cuál es la distancia entre los puntos $A(1, 1)$ y $B(4, 5)$?',
         jsonb_build_array('$5$', '$7$', '$25$', '$\sqrt{7}$'), '$5$', '$d = \sqrt{(4-1)^2 + (5-1)^2} = \sqrt{9 + 16} = 5$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la distancia entre los puntos $A(1, 1)$ y $B(4, 5)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Principiante', '¿Cuál es la distancia entre $A(-1, 2)$ y $B(3, 5)$?',
         jsonb_build_array('$\sqrt{13}$', '$25$', '$7$', '$5$'), '$5$', '$d = \sqrt{(3 - (-1))^2 + (5 - 2)^2} = \sqrt{16 + 9} = 5$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la distancia entre $A(-1, 2)$ y $B(3, 5)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Principiante', '¿Cuál es el punto medio del segmento de extremos $A(-1, 2)$ y $B(3, 5)$?',
         jsonb_build_array('$\left(2, \frac{3}{2}\right)$', '$\left(1, \frac{7}{2}\right)$', '$(2, 7)$', '$\left(\frac{7}{2}, 1\right)$'), '$\left(1, \frac{7}{2}\right)$', '$M = \left(\frac{-1 + 3}{2}, \frac{2 + 5}{2}\right) = \left(1, \frac{7}{2}\right)$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es el punto medio del segmento de extremos $A(-1, 2)$ y $B(3, 5)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Principiante', 'El punto medio del segmento $\overline{AB}$ es $M(2, 3)$ y $A(0, 1)$. ¿Cuáles son las coordenadas de $B$?',
         jsonb_build_array('$(1, 2)$', '$(2, 2)$', '$(4, 5)$', '$(-2, -1)$'), '$(4, 5)$', '$\frac{0 + x}{2} = 2$ y $\frac{1 + y}{2} = 3$, así que $B = (4, 5)$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'El punto medio del segmento $\overline{AB}$ es $M(2, 3)$ y $A(0, 1)$. ¿Cuáles son las coordenadas de $B$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Intermedio', '¿Qué tipo de triángulo forman los puntos $A(1, 1)$, $B(4, 5)$ y $C(8, 2)$?',
         jsonb_build_array('Isósceles y rectángulo', 'Equilátero', 'Escaleno y rectángulo', 'Isósceles, pero no rectángulo'), 'Isósceles y rectángulo', '$AB = BC = 5$ y $AC = \sqrt{50}$. Como $5^2 + 5^2 = 50$, por el recíproco de Pitágoras es rectángulo en $B$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Qué tipo de triángulo forman los puntos $A(1, 1)$, $B(4, 5)$ y $C(8, 2)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Intermedio', '¿Cuál es el perímetro del triángulo de vértices $P(-2, -1)$, $Q(2, 2)$ y $R(5, -2)$?',
         jsonb_build_array('$15$', '$10 + 5\sqrt{2}$', '$18$', '$100$'), '$10 + 5\sqrt{2}$', '$PQ = \sqrt{16 + 9} = 5$, $QR = \sqrt{9 + 16} = 5$ y $PR = \sqrt{49 + 1} = 5\sqrt{2}$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es el perímetro del triángulo de vértices $P(-2, -1)$, $Q(2, 2)$ y $R(5, -2)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Intermedio', 'Sean $A(-2, 3)$ y $B(4, 1)$. ¿A qué distancia del origen está el punto medio de $\overline{AB}$?',
         jsonb_build_array('$5$', '$\sqrt{10}$', '$3$', '$\sqrt{5}$'), '$\sqrt{5}$', '$M = \left(\frac{-2 + 4}{2}, \frac{3 + 1}{2}\right) = (1, 2)$ y $d(O, M) = \sqrt{1 + 4} = \sqrt{5}$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Sean $A(-2, 3)$ y $B(4, 1)$. ¿A qué distancia del origen está el punto medio de $\overline{AB}$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Intermedio', 'Un diámetro de una circunferencia tiene extremos $(-1, 2)$ y $(3, 5)$. ¿Cuál es su radio?',
         jsonb_build_array('$5$', '$\frac{5}{2}$', '$25$', '$\frac{7}{2}$'), '$\frac{5}{2}$', 'El diámetro mide $\sqrt{16 + 9} = 5$, así que el radio es $\frac{5}{2}$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Un diámetro de una circunferencia tiene extremos $(-1, 2)$ y $(3, 5)$. ¿Cuál es su radio?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Avanzado', '¿Para qué valores de $k$ la distancia entre $(1, k)$ y $(4, 6)$ es igual a $5$?',
         jsonb_build_array('Solo $k = 2$', 'Solo $k = 10$', '$k = 2$ o $k = 10$', '$k = 4$ o $k = 8$'), '$k = 2$ o $k = 10$', '$9 + (6 - k)^2 = 25$, así que $(6 - k)^2 = 16$ y $6 - k = \pm 4$: $k = 2$ o $k = 10$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Para qué valores de $k$ la distancia entre $(1, k)$ y $(4, 6)$ es igual a $5$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Avanzado', '¿Cuál afirmación sobre los puntos $(2, 5)$ y $(5, 2)$ es correcta?',
         jsonb_build_array('Son el mismo punto, pues tienen las mismas coordenadas', 'Están en cuadrantes distintos', 'Su punto medio es el origen', 'Son puntos distintos que están a la misma distancia del origen'), 'Son puntos distintos que están a la misma distancia del origen', 'El orden importa: son puntos distintos. Ambos están a $\sqrt{4 + 25} = \sqrt{29}$ del origen.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál afirmación sobre los puntos $(2, 5)$ y $(5, 2)$ es correcta?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Avanzado', 'Si $a > 0$, ¿cuál es la distancia entre $A(a, 0)$ y $B(0, a)$?',
         jsonb_build_array('$a\sqrt{2}$', '$2a$', '$0$', '$\sqrt{2a}$'), '$a\sqrt{2}$', '$d = \sqrt{a^2 + a^2} = \sqrt{2a^2} = a\sqrt{2}$, porque $a > 0$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Si $a > 0$, ¿cuál es la distancia entre $A(a, 0)$ y $B(0, a)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Avanzado', '¿Qué punto del eje $X$ está a la misma distancia de $A(1, 2)$ que de $B(5, 4)$?',
         jsonb_build_array('$\left(\frac{9}{2}, 0\right)$', '$(3, 0)$', '$(3, 3)$', '$\left(-\frac{9}{2}, 0\right)$'), '$\left(\frac{9}{2}, 0\right)$', '$(x - 1)^2 + 4 = (x - 5)^2 + 16 \Rightarrow 8x = 36 \Rightarrow x = \frac{9}{2}$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Qué punto del eje $X$ está a la misma distancia de $A(1, 2)$ que de $B(5, 4)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Avanzado', 'Los puntos $A(1, 1)$, $B(11, 3)$, $C(10, 8)$ y $D(0, 6)$ son los vértices de un rectángulo. ¿Cuál es su área?',
         jsonb_build_array('$104$', '$52$', '$2\sqrt{104} + 2\sqrt{26}$', '$80$'), '$52$', '$AB = \sqrt{100 + 4} = \sqrt{104}$, $BC = \sqrt{1 + 25} = \sqrt{26}$; área $= \sqrt{104\cdot 26} = \sqrt{2704} = 52$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Los puntos $A(1, 1)$, $B(11, 3)$, $C(10, 8)$ y $D(0, 6)$ son los vértices de un rectángulo. ¿Cuál es su área?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 1), 'nodo', NULL, 'Avanzado', 'Se quiere formar el paralelogramo $ABCD$ con $A(0, 0)$, $B(4, 1)$ y $C(5, 4)$. ¿Cuál es el vértice $D$?',
         jsonb_build_array('$(9, 5)$', '$(1, -3)$', '$(1, 3)$', '$(-1, 3)$'), '$(1, 3)$', 'Las diagonales de un paralelogramo se dividen en su punto medio: el punto medio de $AC$ es $\left(\frac{5}{2}, 2\right)$, así que $D = A + C - B = (1, 3)$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Se quiere formar el paralelogramo $ABCD$ con $A(0, 0)$, $B(4, 1)$ y $C(5, 4)$. ¿Cuál es el vértice $D$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Principiante', '¿Cuáles son el centro y el radio de la circunferencia $x^2 + y^2 = 9$?',
         jsonb_build_array('Centro $(0, 0)$ y radio $9$', 'Centro $(3, 3)$ y radio $3$', 'Centro $(0, 0)$ y radio $81$', 'Centro $(0, 0)$ y radio $3$'), 'Centro $(0, 0)$ y radio $3$', 'La forma es $x^2 + y^2 = r^2$ con centro en el origen; $r = \sqrt{9} = 3$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuáles son el centro y el radio de la circunferencia $x^2 + y^2 = 9$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Principiante', '¿Cuál es la ecuación de la circunferencia de centro $C(2, -1)$ y radio $3$?',
         jsonb_build_array('$(x + 2)^2 + (y - 1)^2 = 9$', '$(x - 2)^2 + (y + 1)^2 = 3$', '$(x - 2)^2 + (y + 1)^2 = 9$', '$(x - 2)^2 + (y - 1)^2 = 9$'), '$(x - 2)^2 + (y + 1)^2 = 9$', '$(x - h)^2 + (y - k)^2 = r^2$ con $h = 2$, $k = -1$ y $r^2 = 9$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la ecuación de la circunferencia de centro $C(2, -1)$ y radio $3$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Principiante', '¿Cuáles son el centro y el radio de $(x + 2)^2 + (y - 1)^2 = 4$?',
         jsonb_build_array('Centro $(2, -1)$ y radio $2$', 'Centro $(-2, 1)$ y radio $2$', 'Centro $(-2, 1)$ y radio $4$', 'Centro $(2, 1)$ y radio $2$'), 'Centro $(-2, 1)$ y radio $2$', '$x + 2 = x - (-2)$ e $y - 1$: centro $(-2, 1)$; $r = \sqrt{4} = 2$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuáles son el centro y el radio de $(x + 2)^2 + (y - 1)^2 = 4$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Principiante', '¿Cuál de los siguientes puntos pertenece a la circunferencia $(x - 2)^2 + (y + 1)^2 = 9$?',
         jsonb_build_array('$(4, 1)$', '$(2, -1)$', '$(5, 2)$', '$(2, 2)$'), '$(2, 2)$', 'Reemplazando: $(2 - 2)^2 + (2 + 1)^2 = 0 + 9 = 9$. Se cumple la ecuación.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál de los siguientes puntos pertenece a la circunferencia $(x - 2)^2 + (y + 1)^2 = 9$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Principiante', '¿Dónde está el punto $(4, 1)$ respecto de la circunferencia $(x - 2)^2 + (y + 1)^2 = 9$?',
         jsonb_build_array('Dentro del círculo', 'Sobre la circunferencia', 'Fuera del círculo', 'No se puede saber sin graficar'), 'Dentro del círculo', '$(4 - 2)^2 + (1 + 1)^2 = 8 < 9$: su distancia al centro es menor que el radio.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Dónde está el punto $(4, 1)$ respecto de la circunferencia $(x - 2)^2 + (y + 1)^2 = 9$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Intermedio', '¿Qué curva describe la ecuación $x^2 + y^2 - 6x + 4y - 3 = 0$?',
         jsonb_build_array('La circunferencia de centro $(-3, 2)$ y radio $4$', 'La circunferencia de centro $(3, -2)$ y radio $4$', 'La circunferencia de centro $(3, -2)$ y radio $16$', 'La circunferencia de centro $(3, -2)$ y radio $\sqrt{3}$'), 'La circunferencia de centro $(3, -2)$ y radio $4$', '$(x^2 - 6x + 9) + (y^2 + 4y + 4) = 3 + 9 + 4$, es decir, $(x - 3)^2 + (y + 2)^2 = 16$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Qué curva describe la ecuación $x^2 + y^2 - 6x + 4y - 3 = 0$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Intermedio', '¿Cuál es la ecuación del lugar geométrico de los puntos que equidistan de $A(1, 0)$ y $B(5, 4)$?',
         jsonb_build_array('$x + y = 3$', '$x - y = 1$', '$(x - 3)^2 + (y - 2)^2 = 8$', '$x + y = 5$'), '$x + y = 5$', '$(x - 1)^2 + y^2 = (x - 5)^2 + (y - 4)^2$ se reduce a $8x + 8y = 40$: es la mediatriz de $\overline{AB}$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la ecuación del lugar geométrico de los puntos que equidistan de $A(1, 0)$ y $B(5, 4)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Intermedio', '¿Cuál es la ecuación de la circunferencia de centro $(1, -2)$ que pasa por el punto $(4, 2)$?',
         jsonb_build_array('$(x - 1)^2 + (y + 2)^2 = 25$', '$(x - 1)^2 + (y + 2)^2 = 5$', '$(x + 1)^2 + (y - 2)^2 = 25$', '$(x - 4)^2 + (y - 2)^2 = 25$'), '$(x - 1)^2 + (y + 2)^2 = 25$', '$r = \sqrt{(4 - 1)^2 + (2 + 2)^2} = 5$, así que $r^2 = 25$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la ecuación de la circunferencia de centro $(1, -2)$ que pasa por el punto $(4, 2)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Intermedio', '¿Cuál es la ecuación de la circunferencia de centro $(-3, 4)$ que es tangente al eje $X$?',
         jsonb_build_array('$(x + 3)^2 + (y - 4)^2 = 9$', '$(x + 3)^2 + (y - 4)^2 = 4$', '$(x + 3)^2 + (y - 4)^2 = 16$', '$(x - 3)^2 + (y + 4)^2 = 16$'), '$(x + 3)^2 + (y - 4)^2 = 16$', 'Si toca al eje $X$, el radio es la distancia del centro al eje: $|4| = 4$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la ecuación de la circunferencia de centro $(-3, 4)$ que es tangente al eje $X$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Avanzado', '¿Qué puntos del plano satisfacen la ecuación $x^2 + y^2 = 0$?',
         jsonb_build_array('Ningún punto', 'Solo el origen', 'La circunferencia de radio 1', 'Los ejes coordenados'), 'Solo el origen', 'Una suma de cuadrados vale 0 solo si ambos son 0: $x = 0$ e $y = 0$. No toda ecuación describe una curva.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Qué puntos del plano satisfacen la ecuación $x^2 + y^2 = 0$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Avanzado', '¿Cuál de las siguientes ecuaciones representa una circunferencia?',
         jsonb_build_array('$x^2 + y^2 - 2x + 4y + 10 = 0$', '$x^2 - y^2 = 4$', '$x^2 + 2y^2 = 4$', '$x^2 + y^2 + 4x - 6y + 4 = 0$'), '$x^2 + y^2 + 4x - 6y + 4 = 0$', 'Completando cuadrados: $(x + 2)^2 + (y - 3)^2 = 9$, circunferencia de centro $(-2, 3)$ y radio 3.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál de las siguientes ecuaciones representa una circunferencia?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Avanzado', 'Un estudiante afirma que $(x - 1)^2 + (y + 3)^2 = 16$ tiene centro $(-1, 3)$ y radio $16$. ¿Cuál es la corrección adecuada?',
         jsonb_build_array('Centro $(1, -3)$ y radio $4$', 'Centro $(-1, 3)$ y radio $4$', 'Centro $(1, -3)$ y radio $16$', 'Centro $(1, 3)$ y radio $4$'), 'Centro $(1, -3)$ y radio $4$', 'En $(x - h)^2 + (y - k)^2 = r^2$: $h = 1$, $k = -3$ y $r = \sqrt{16} = 4$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Un estudiante afirma que $(x - 1)^2 + (y + 3)^2 = 16$ tiene centro $(-1, 3)$ y radio $16$. ¿Cuál es la corrección adecuada?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Avanzado', '¿Cuáles son el centro y el radio de $2x^2 + 2y^2 - 8x + 4y - 8 = 0$?',
         jsonb_build_array('Centro $(2, -1)$ y radio $9$', 'Centro $(4, -2)$ y radio $2\sqrt{7}$', 'Centro $(2, -1)$ y radio $3$', 'Centro $(-2, 1)$ y radio $3$'), 'Centro $(2, -1)$ y radio $3$', 'Dividiendo por 2: $x^2 + y^2 - 4x + 2y - 4 = 0$, es decir, $(x - 2)^2 + (y + 1)^2 = 9$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuáles son el centro y el radio de $2x^2 + 2y^2 - 8x + 4y - 8 = 0$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Avanzado', '¿Qué lugar geométrico forman los puntos $P$ cuya distancia a $A(0, 0)$ es el doble de su distancia a $B(3, 0)$?',
         jsonb_build_array('La recta $x = 2$', 'La circunferencia de centro $(2, 0)$ y radio $2$', 'La circunferencia de centro $(4, 0)$ y radio $4$', 'La circunferencia de centro $(4, 0)$ y radio $2$'), 'La circunferencia de centro $(4, 0)$ y radio $2$', '$x^2 + y^2 = 4[(x - 3)^2 + y^2]$ se reduce a $x^2 + y^2 - 8x + 12 = 0$, o sea $(x - 4)^2 + y^2 = 4$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Qué lugar geométrico forman los puntos $P$ cuya distancia a $A(0, 0)$ es el doble de su distancia a $B(3, 0)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 2), 'nodo', NULL, 'Avanzado', '¿En qué puntos se cortan la circunferencia $x^2 + y^2 = 25$ y la recta $y = x + 1$?',
         jsonb_build_array('$(3, 4)$ y $(-4, -3)$', 'Solo en $(3, 4)$', '$(4, 3)$ y $(-3, -4)$', '$(3, 4)$ y $(-4, 3)$'), '$(3, 4)$ y $(-4, -3)$', '$x^2 + (x + 1)^2 = 25 \Rightarrow x^2 + x - 12 = 0 \Rightarrow x = 3$ o $x = -4$; luego $y = x + 1$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿En qué puntos se cortan la circunferencia $x^2 + y^2 = 25$ y la recta $y = x + 1$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Principiante', '¿Cuál es la pendiente de la recta $y = -3x + 5$?',
         jsonb_build_array('$5$', '$-3$', '$3$', '$\frac{5}{3}$'), '$-3$', 'En la forma principal $y = mx + n$, la pendiente es el coeficiente de $x$: $m = -3$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la pendiente de la recta $y = -3x + 5$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Principiante', '¿Cuál es la pendiente de una recta vertical?',
         jsonb_build_array('$0$', '$1$', 'No está definida', '$-1$'), 'No está definida', 'En una recta vertical $\Delta x = 0$, así que $\frac{\Delta y}{\Delta x}$ no está definida.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la pendiente de una recta vertical?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Principiante', '¿Cuál es la pendiente del segmento que une $A(1, 2)$ y $B(3, 6)$?',
         jsonb_build_array('$2$', '$\frac{1}{2}$', '$4$', '$-2$'), '$2$', '$m = \frac{6 - 2}{3 - 1} = \frac{4}{2} = 2$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la pendiente del segmento que une $A(1, 2)$ y $B(3, 6)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Principiante', '¿Cuál es la ecuación de la recta que pasa por $A(1, 2)$ y $B(3, 6)$?',
         jsonb_build_array('$y = 2x + 2$', '$y = \frac{1}{2}x + \frac{3}{2}$', '$y = 2x$', '$y = 4x - 2$'), '$y = 2x$', '$m = 2$ y $y - 2 = 2(x - 1)$, es decir, $y = 2x$. Ambos puntos la satisfacen.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la ecuación de la recta que pasa por $A(1, 2)$ y $B(3, 6)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Principiante', '¿Cuáles son la pendiente y el corte con el eje $Y$ de la recta $3x - 2y = 12$?',
         jsonb_build_array('$m = 3$, corta al eje $Y$ en $(0, 12)$', '$m = -\frac{3}{2}$, corta al eje $Y$ en $(0, 6)$', '$m = \frac{3}{2}$, corta al eje $Y$ en $(0, 6)$', '$m = \frac{3}{2}$, corta al eje $Y$ en $(0, -6)$'), '$m = \frac{3}{2}$, corta al eje $Y$ en $(0, -6)$', 'Despejando: $-2y = -3x + 12$, es decir, $y = \frac{3}{2}x - 6$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuáles son la pendiente y el corte con el eje $Y$ de la recta $3x - 2y = 12$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Intermedio', 'La temperatura del aire es $20\,^{\circ}$C al nivel del suelo y $10\,^{\circ}$C a $1$ km de altura. Si los pares (altitud, temperatura) están sobre una recta, ¿qué temperatura hay a $2{,}5$ km?',
         jsonb_build_array('$45\,^{\circ}$C', '$-5\,^{\circ}$C', '$15\,^{\circ}$C', '$-25\,^{\circ}$C'), '$-5\,^{\circ}$C', '$m = \frac{10 - 20}{1 - 0} = -10$, así que $T = 20 - 10h$ y $T(2{,}5) = -5\,^{\circ}$C.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'La temperatura del aire es $20\,^{\circ}$C al nivel del suelo y $10\,^{\circ}$C a $1$ km de altura. Si los pares (altitud, temperatura) están sobre una recta, ¿qué temperatura hay a $2{,}5$ km?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Intermedio', '¿Cuáles son la pendiente y el corte con el eje $Y$ de la recta $-3x - 5y + 30 = 0$?',
         jsonb_build_array('$m = \frac{3}{5}$, corta al eje $Y$ en $(0, 6)$', '$m = -\frac{3}{5}$, corta al eje $Y$ en $(0, 30)$', '$m = -\frac{5}{3}$, corta al eje $Y$ en $(0, 6)$', '$m = -\frac{3}{5}$, corta al eje $Y$ en $(0, 6)$'), '$m = -\frac{3}{5}$, corta al eje $Y$ en $(0, 6)$', '$5y = -3x + 30$, así que $y = -\frac{3}{5}x + 6$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuáles son la pendiente y el corte con el eje $Y$ de la recta $-3x - 5y + 30 = 0$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Intermedio', '¿Cuáles son la pendiente y el corte con el eje $Y$ de la recta $\frac{1}{2}x - \frac{1}{3}y + 1 = 0$?',
         jsonb_build_array('$m = \frac{1}{2}$, corta al eje $Y$ en $(0, 1)$', '$m = \frac{3}{2}$, corta al eje $Y$ en $(0, 3)$', '$m = \frac{3}{2}$, corta al eje $Y$ en $(0, -3)$', '$m = -\frac{3}{2}$, corta al eje $Y$ en $(0, 3)$'), '$m = \frac{3}{2}$, corta al eje $Y$ en $(0, 3)$', 'Multiplicando por 6: $3x - 2y + 6 = 0$, así que $y = \frac{3}{2}x + 3$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuáles son la pendiente y el corte con el eje $Y$ de la recta $\frac{1}{2}x - \frac{1}{3}y + 1 = 0$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Intermedio', 'Un computador cuesta \$400.000 y a los 4 años vale \$20.000. Con depreciación lineal, ¿cuál es la pendiente de la recta (años, valor) y qué significa?',
         jsonb_build_array('$-95.000$: el computador pierde \$95.000 de valor cada año', '$-100.000$: pierde \$100.000 cada año', '$95.000$: gana \$95.000 cada año', '$-105.000$: pierde \$105.000 cada año'), '$-95.000$: el computador pierde \$95.000 de valor cada año', '$m = \frac{20.000 - 400.000}{4 - 0} = -95.000$ pesos por año: el valor baja \$95.000 cada año.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Un computador cuesta \$400.000 y a los 4 años vale \$20.000. Con depreciación lineal, ¿cuál es la pendiente de la recta (años, valor) y qué significa?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Avanzado', '¿Cuáles son la pendiente y el corte con el eje $Y$ de la recta $4y + 8 = 0$?',
         jsonb_build_array('$m = 4$, corta al eje $Y$ en $(0, 8)$', 'Pendiente no definida, es una recta vertical', '$m = 0$, corta al eje $Y$ en $(0, -2)$', '$m = 0$, corta al eje $Y$ en $(0, 2)$'), '$m = 0$, corta al eje $Y$ en $(0, -2)$', '$y = -2$ es una recta horizontal: pendiente 0 y corta al eje $Y$ en $(0, -2)$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuáles son la pendiente y el corte con el eje $Y$ de la recta $4y + 8 = 0$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Avanzado', '¿Qué se puede afirmar de la recta $2x - 6 = 0$?',
         jsonb_build_array('Tiene pendiente $2$ y corta al eje $Y$ en $(0, -6)$', 'Es vertical, su pendiente no está definida y no corta al eje $Y$', 'Es horizontal y corta al eje $Y$ en $(0, 3)$', 'Tiene pendiente $0$ y corta al eje $Y$ en $(0, 3)$'), 'Es vertical, su pendiente no está definida y no corta al eje $Y$', '$x = 3$: la primera coordenada es siempre 3. Es una recta vertical que corta al eje $X$ en $(3, 0)$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Qué se puede afirmar de la recta $2x - 6 = 0$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Avanzado', 'Un grillo produce 120 chirridos por minuto a $70\,^{\circ}$F y 168 a $80\,^{\circ}$F, con relación lineal. Si produce 150 chirridos por minuto, ¿qué temperatura hay?',
         jsonb_build_array('$76{,}25\,^{\circ}$F', '$75\,^{\circ}$F', '$31{,}25\,^{\circ}$F', '$6{,}25\,^{\circ}$F'), '$76{,}25\,^{\circ}$F', '$m = \frac{48}{10} = 4{,}8$ chirridos por grado. $150 - 120 = 30$ chirridos, que son $\frac{30}{4{,}8} = 6{,}25$ grados más que $70$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Un grillo produce 120 chirridos por minuto a $70\,^{\circ}$F y 168 a $80\,^{\circ}$F, con relación lineal. Si produce 150 chirridos por minuto, ¿qué temperatura hay?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Avanzado', '¿Cuál es la ecuación de la recta que corta al eje $X$ en $(6, 0)$ y al eje $Y$ en $(0, 3)$?',
         jsonb_build_array('$2x + y = 6$', '$x + 2y = 3$', '$x + 2y = 6$', '$3x + 6y = 1$'), '$x + 2y = 6$', 'Forma segmentaria: $\frac{x}{6} + \frac{y}{3} = 1$; multiplicando por 6, $x + 2y = 6$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la ecuación de la recta que corta al eje $X$ en $(6, 0)$ y al eje $Y$ en $(0, 3)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Avanzado', 'Las escalas se relacionan por $F = \frac{9}{5}C + 32$. ¿Existe una temperatura con el mismo número en ambas escalas?',
         jsonb_build_array('Sí, $40$', 'Sí, $-32$', 'No existe, las rectas son paralelas', 'Sí, $-40$'), 'Sí, $-40$', 'Se intersecta con $F = C$: $C = \frac{9}{5}C + 32 \Rightarrow -\frac{4}{5}C = 32 \Rightarrow C = -40$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Las escalas se relacionan por $F = \frac{9}{5}C + 32$. ¿Existe una temperatura con el mismo número en ambas escalas?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 3), 'nodo', NULL, 'Avanzado', '¿Cuál es el área del triángulo formado por los ejes coordenados y la recta $2y + 3x - 6 = 0$?',
         jsonb_build_array('$6$', '$\frac{3}{2}$', '$3$', '$9$'), '$3$', 'Cortes: $x = 2$ (con $y = 0$) e $y = 3$ (con $x = 0$). Área $= \frac{2\cdot 3}{2} = 3$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es el área del triángulo formado por los ejes coordenados y la recta $2y + 3x - 6 = 0$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Principiante', 'Dos rectas no verticales de pendientes $m_1$ y $m_2$ son perpendiculares si y solo si:',
         jsonb_build_array('$m_1 = m_2$', '$m_1 + m_2 = 0$', '$m_1\cdot m_2 = 1$', '$m_1\cdot m_2 = -1$'), '$m_1\cdot m_2 = -1$', 'Teorema: perpendiculares si y solo si $m_1 m_2 = -1$ (pendientes recíprocas y opuestas).', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Dos rectas no verticales de pendientes $m_1$ y $m_2$ son perpendiculares si y solo si:');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Principiante', '¿Cuál es la pendiente de una recta paralela a $y = 3x - 7$?',
         jsonb_build_array('$3$', '$-7$', '$-\frac{1}{3}$', '$\frac{1}{3}$'), '$3$', 'Las rectas paralelas tienen igual pendiente: $m = 3$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la pendiente de una recta paralela a $y = 3x - 7$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Principiante', '¿Cuál es la ecuación de la recta que pasa por $(-2, 5)$ y es paralela a $y = 3x - 7$?',
         jsonb_build_array('$y = 3x - 7$', '$y = 3x + 11$', '$y = -\frac{1}{3}x + \frac{13}{3}$', '$y = 3x - 1$'), '$y = 3x + 11$', '$m = 3$ y $y - 5 = 3(x + 2)$, es decir, $y = 3x + 11$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la ecuación de la recta que pasa por $(-2, 5)$ y es paralela a $y = 3x - 7$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Principiante', '¿En qué punto se cortan las rectas $x + y = 5$ y $2x - y = 1$?',
         jsonb_build_array('$(3, 2)$', '$(1, 4)$', '$(1, 1)$', '$(2, 3)$'), '$(2, 3)$', 'Sumando las ecuaciones: $3x = 6$, $x = 2$; luego $y = 3$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿En qué punto se cortan las rectas $x + y = 5$ y $2x - y = 1$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Principiante', '¿Cuál es la distancia del punto $P(1, 2)$ a la recta $3x + 4y - 1 = 0$?',
         jsonb_build_array('$10$', '$2$', '$\frac{10}{7}$', '$\frac{11}{5}$'), '$2$', '$d = \frac{|3 + 8 - 1|}{\sqrt{9 + 16}} = \frac{10}{5} = 2$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la distancia del punto $P(1, 2)$ a la recta $3x + 4y - 1 = 0$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Intermedio', '¿Cuál es la recta que pasa por $P(2, -1)$ y es perpendicular a $3x - 2y + 6 = 0$?',
         jsonb_build_array('$2x + 3y - 1 = 0$', '$3x - 2y - 8 = 0$', '$2x - 3y - 7 = 0$', '$2x + 3y + 1 = 0$'), '$2x + 3y - 1 = 0$', 'La recta dada tiene $m = \frac{3}{2}$; la perpendicular, $m = -\frac{2}{3}$: $y + 1 = -\frac{2}{3}(x - 2)$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la recta que pasa por $P(2, -1)$ y es perpendicular a $3x - 2y + 6 = 0$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Intermedio', '¿Cuál es la recta que pasa por el origen y es perpendicular a $2x + 5y = 1$?',
         jsonb_build_array('$y = -\frac{2}{5}x$', '$y = -\frac{5}{2}x$', '$y = \frac{5}{2}x$', '$y = \frac{2}{5}x$'), '$y = \frac{5}{2}x$', 'La recta dada tiene $m = -\frac{2}{5}$; la perpendicular, $m = \frac{5}{2}$, y pasa por $(0, 0)$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la recta que pasa por el origen y es perpendicular a $2x + 5y = 1$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Intermedio', '¿En qué punto se cortan las rectas $3x - y = 4$ y $x + 2y = 13$?',
         jsonb_build_array('$(5, 3)$', '$(2, 2)$', '$(1, 6)$', '$(3, 5)$'), '$(3, 5)$', 'De la primera, $y = 3x - 4$. Sustituyendo: $x + 6x - 8 = 13$, $x = 3$ e $y = 5$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿En qué punto se cortan las rectas $3x - y = 4$ y $x + 2y = 13$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Intermedio', '¿Cuál es la distancia del punto $(3, -2)$ a la recta $5x - 12y + 4 = 0$?',
         jsonb_build_array('$43$', '$\frac{43}{17}$', '$\frac{43}{13}$', '$\frac{5}{13}$'), '$\frac{43}{13}$', '$d = \frac{|15 + 24 + 4|}{\sqrt{25 + 144}} = \frac{43}{13}$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la distancia del punto $(3, -2)$ a la recta $5x - 12y + 4 = 0$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Avanzado', '¿Cuál es la distancia entre las rectas paralelas $3x - 4y + 2 = 0$ y $3x - 4y - 8 = 0$?',
         jsonb_build_array('$\frac{6}{5}$', '$2$', '$10$', '$0$'), '$2$', 'Tomamos $(2, 2)$ en la primera recta y calculamos su distancia a la segunda: $\frac{|6 - 8 - 8|}{5} = 2$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la distancia entre las rectas paralelas $3x - 4y + 2 = 0$ y $3x - 4y - 8 = 0$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Avanzado', 'Los puntos $A(-3, -1)$, $B(3, 3)$ y $C(-9, 8)$ forman un triángulo. ¿Cuál afirmación es correcta?',
         jsonb_build_array('Es rectángulo en $A$, pues $m_{AB}\cdot m_{AC} = -1$', 'Es rectángulo en $B$', 'Es rectángulo en $C$', 'No es rectángulo'), 'Es rectángulo en $A$, pues $m_{AB}\cdot m_{AC} = -1$', '$m_{AB} = \frac{4}{6} = \frac{2}{3}$ y $m_{AC} = \frac{9}{-6} = -\frac{3}{2}$; su producto es $-1$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Los puntos $A(-3, -1)$, $B(3, 3)$ y $C(-9, 8)$ forman un triángulo. ¿Cuál afirmación es correcta?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Avanzado', '¿Cuál de los siguientes pares de rectas es perpendicular?',
         jsonb_build_array('$y = 2x + 1$ y $x + 2y = 4$', '$y = 2x + 1$ e $y = -2x + 3$', '$y = 2x + 1$ e $y = \frac{1}{2}x - 1$', '$y = 2x + 1$ e $y = 2x - 5$'), '$y = 2x + 1$ y $x + 2y = 4$', '$x + 2y = 4$ tiene pendiente $-\frac{1}{2}$, y $2\cdot\left(-\frac{1}{2}\right) = -1$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál de los siguientes pares de rectas es perpendicular?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Avanzado', '¿Cuál es la ecuación de la mediatriz del segmento de extremos $(-2, 3)$ y $(4, 1)$?',
         jsonb_build_array('$x + 3y - 7 = 0$', '$3x - y - 10 = 0$', '$3x - y - 1 = 0$', '$3x + y - 5 = 0$'), '$3x - y - 1 = 0$', 'Punto medio $(1, 2)$; pendiente del segmento $-\frac{1}{3}$, perpendicular $3$: $y - 2 = 3(x - 1)$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la ecuación de la mediatriz del segmento de extremos $(-2, 3)$ y $(4, 1)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Avanzado', '¿Para qué valor de $k$ las rectas $kx + 2y = 5$ y $3x - 6y = 1$ son perpendiculares?',
         jsonb_build_array('$k = -1$', '$k = -4$', '$k = 12$', '$k = 4$'), '$k = 4$', 'Pendientes: $-\frac{k}{2}$ y $\frac{1}{2}$. Se exige $-\frac{k}{2}\cdot\frac{1}{2} = -1$, así que $k = 4$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Para qué valor de $k$ las rectas $kx + 2y = 5$ y $3x - 6y = 1$ son perpendiculares?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 4), 'nodo', NULL, 'Avanzado', '¿Cuál es el punto de la recta $y = 2x$ más cercano a $P(5, 0)$?',
         jsonb_build_array('$(2, 4)$', '$(1, 2)$', '$(5, 10)$', '$(0, 0)$'), '$(1, 2)$', 'El segmento más corto es perpendicular: recta $y = -\frac{1}{2}(x - 5)$. Intersectando con $y = 2x$: $x = 1$, $y = 2$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es el punto de la recta $y = 2x$ más cercano a $P(5, 0)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Principiante', 'Para que $y = ax^2 + bx + c$ describa una parábola, es necesario que:',
         jsonb_build_array('$a \neq 0$', '$b \neq 0$', '$c \neq 0$', '$a > 0$'), '$a \neq 0$', 'Si $a = 0$, la ecuación queda $y = bx + c$, que es una recta.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Para que $y = ax^2 + bx + c$ describa una parábola, es necesario que:');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Principiante', '¿Cuál es el vértice de la parábola $y = 2(x - 1)^2 - 8$?',
         jsonb_build_array('$(-1, -8)$', '$(1, 8)$', '$(2, -8)$', '$(1, -8)$'), '$(1, -8)$', 'En la forma canónica $y = a(x - h)^2 + k$ el vértice es $(h, k) = (1, -8)$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es el vértice de la parábola $y = 2(x - 1)^2 - 8$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Principiante', '¿Hacia dónde se abre la parábola $y = -x^2 + 3$?',
         jsonb_build_array('Hacia arriba; su vértice es el punto más bajo', 'Hacia abajo; su vértice es el punto más alto', 'Hacia abajo; su vértice es el punto más bajo', 'Hacia arriba; su vértice es el punto más alto'), 'Hacia abajo; su vértice es el punto más alto', '$a = -1 < 0$: se abre hacia abajo y el vértice $(0, 3)$ es el punto más alto.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Hacia dónde se abre la parábola $y = -x^2 + 3$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Principiante', '¿En qué punto corta al eje $Y$ la parábola $y = x^2 - 4x + 3$?',
         jsonb_build_array('$(3, 0)$', '$(0, -4)$', '$(0, 3)$', '$(1, 0)$'), '$(0, 3)$', 'Con $x = 0$ queda $y = c = 3$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿En qué punto corta al eje $Y$ la parábola $y = x^2 - 4x + 3$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Principiante', '¿Cuál es la forma general de $y = 2(x - 1)^2 - 8$?',
         jsonb_build_array('$y = 2x^2 - 4x - 7$', '$y = 2x^2 + 4x - 6$', '$y = 2x^2 - 4x - 6$', '$y = 2x^2 - 2x - 6$'), '$y = 2x^2 - 4x - 6$', '$2(x^2 - 2x + 1) - 8 = 2x^2 - 4x + 2 - 8 = 2x^2 - 4x - 6$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la forma general de $y = 2(x - 1)^2 - 8$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Intermedio', '¿Cuál es la forma factorizada de $y = 2x^2 - 8x + 6$?',
         jsonb_build_array('$y = (x - 1)(x - 3)$', '$y = 2(x + 1)(x + 3)$', '$y = 2(x - 1)(x + 3)$', '$y = 2(x - 1)(x - 3)$'), '$y = 2(x - 1)(x - 3)$', '$2x^2 - 8x + 6 = 2(x^2 - 4x + 3) = 2(x - 1)(x - 3)$. El coeficiente $a$ es el mismo en todas las formas.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la forma factorizada de $y = 2x^2 - 8x + 6$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Intermedio', '¿Cuál es la forma canónica de $y = 2x^2 - 8x + 6$?',
         jsonb_build_array('$y = 2(x - 2)^2 - 2$', '$y = 2(x - 2)^2 + 2$', '$y = 2(x + 2)^2 - 2$', '$y = 2(x - 4)^2 + 6$'), '$y = 2(x - 2)^2 - 2$', '$h = -\frac{-8}{4} = 2$ y $k = 2\cdot 4 - 16 + 6 = -2$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la forma canónica de $y = 2x^2 - 8x + 6$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Intermedio', '¿Cuál de las siguientes parábolas es la más angosta (más cerrada)?',
         jsonb_build_array('$y = \frac{1}{2}x^2$', '$y = -3x^2 + 1$', '$y = 2(x - 4)^2$', '$y = x^2 + 10$'), '$y = -3x^2 + 1$', 'Mientras mayor es $|a|$, más angosta es la parábola: $|-3| = 3$ es el mayor.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál de las siguientes parábolas es la más angosta (más cerrada)?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Intermedio', 'La parábola $y = (x + 4)^2 - 9$ se obtiene trasladando $y = x^2$:',
         jsonb_build_array('4 unidades a la derecha y 9 hacia abajo', '4 unidades a la izquierda y 9 hacia abajo', '4 unidades a la izquierda y 9 hacia arriba', '4 unidades a la derecha y 9 hacia arriba'), '4 unidades a la izquierda y 9 hacia abajo', '$x + 4 = x - (-4)$: $h = -4$ (izquierda) y $k = -9$ (abajo). El vértice pasa a $(-4, -9)$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'La parábola $y = (x + 4)^2 - 9$ se obtiene trasladando $y = x^2$:');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Avanzado', '¿Hacia dónde se abre la parábola $y = -(10x - x^2)$?',
         jsonb_build_array('Hacia abajo; su vértice es el punto más alto', 'Hacia abajo; su vértice es el punto más bajo', 'Hacia arriba; su vértice es el punto más alto', 'Hacia arriba; su vértice es el punto más bajo'), 'Hacia arriba; su vértice es el punto más bajo', '$y = -10x + x^2 = x^2 - 10x$: $a = 1 > 0$, se abre hacia arriba.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Hacia dónde se abre la parábola $y = -(10x - x^2)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Avanzado', '¿Hacia dónde se abre la parábola $y = \left(x + \frac{2}{5}\right)\left(\frac{1}{3} - x\right)$?',
         jsonb_build_array('Hacia abajo; su vértice es el punto más alto', 'Hacia arriba; su vértice es el punto más bajo', 'Hacia abajo; su vértice es el punto más bajo', 'No se puede saber sin desarrollar completamente'), 'Hacia abajo; su vértice es el punto más alto', 'El término en $x^2$ es $x\cdot(-x) = -x^2$: $a = -1 < 0$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Hacia dónde se abre la parábola $y = \left(x + \frac{2}{5}\right)\left(\frac{1}{3} - x\right)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Avanzado', '¿Cuál es el vértice de $y = -\left[-3\left(\frac{1}{2} - x\right)^2 - \frac{3}{4}\right]$ y hacia dónde se abre?',
         jsonb_build_array('Vértice $\left(-\frac{1}{2}, \frac{3}{4}\right)$; se abre hacia arriba', 'Vértice $\left(\frac{1}{2}, -\frac{3}{4}\right)$; se abre hacia abajo', 'Vértice $\left(\frac{1}{2}, \frac{3}{4}\right)$; se abre hacia arriba', 'Vértice $\left(\frac{1}{2}, \frac{3}{4}\right)$; se abre hacia abajo'), 'Vértice $\left(\frac{1}{2}, \frac{3}{4}\right)$; se abre hacia arriba', '$y = 3\left(\frac{1}{2} - x\right)^2 + \frac{3}{4} = 3\left(x - \frac{1}{2}\right)^2 + \frac{3}{4}$, con $a = 3 > 0$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es el vértice de $y = -\left[-3\left(\frac{1}{2} - x\right)^2 - \frac{3}{4}\right]$ y hacia dónde se abre?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Avanzado', 'Los puntos de una curva son $(0,1)$, $(1,2)$, $(2,4)$, $(3,8)$ y $(4,16)$. ¿Sobre qué tipo de curva pueden estar?',
         jsonb_build_array('Sobre una parábola, porque crece cada vez más', 'Sobre una recta', 'Sobre una parábola con $a = \frac{1}{2}$', 'Ni sobre una recta ni sobre una parábola'), 'Ni sobre una recta ni sobre una parábola', '$\Delta y$: $1, 2, 4, 8$ y sus cambios: $1, 2, 4$. No son constantes, así que no es parábola (ni recta).', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Los puntos de una curva son $(0,1)$, $(1,2)$, $(2,4)$, $(3,8)$ y $(4,16)$. ¿Sobre qué tipo de curva pueden estar?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Avanzado', 'Una parábola $y = ax^2 + bx + c$ pasa por $(0, 5)$, $(1, 2)$, $(2, -5)$ y $(3, -16)$. ¿Cuál es el valor de $a$?',
         jsonb_build_array('$a = -4$', '$a = 2$', '$a = -2$', '$a = -3$'), '$a = -2$', '$\Delta y$: $-3, -7, -11$; el cambio de los cambios es $-4 = 2a$, así que $a = -2$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Una parábola $y = ax^2 + bx + c$ pasa por $(0, 5)$, $(1, 2)$, $(2, -5)$ y $(3, -16)$. ¿Cuál es el valor de $a$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 5), 'nodo', NULL, 'Avanzado', '¿Cuál es la ecuación de la parábola de vértice $(2, 3)$ que pasa por el punto $(0, -1)$?',
         jsonb_build_array('$y = (x - 2)^2 + 3$', '$y = -(x - 2)^2 + 3$', '$y = -(x + 2)^2 + 3$', '$y = -4(x - 2)^2 + 3$'), '$y = -(x - 2)^2 + 3$', '$y = a(x - 2)^2 + 3$ y $-1 = 4a + 3$, así que $a = -1$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la ecuación de la parábola de vértice $(2, 3)$ que pasa por el punto $(0, -1)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Principiante', 'Si el discriminante de $y = ax^2 + bx + c$ es negativo, la parábola:',
         jsonb_build_array('No corta al eje $X$', 'Corta al eje $X$ en dos puntos', 'Toca al eje $X$ solo en su vértice', 'No corta al eje $Y$'), 'No corta al eje $X$', 'Si $\Delta < 0$, la ecuación $ax^2 + bx + c = 0$ no tiene soluciones reales: no hay ceros.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Si el discriminante de $y = ax^2 + bx + c$ es negativo, la parábola:');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Principiante', '¿Cuál es el eje de simetría de la parábola $y = x^2 - 4x + 3$?',
         jsonb_build_array('La recta $x = 2$', 'La recta $x = -2$', 'La recta $y = -1$', 'La recta $x = 3$'), 'La recta $x = 2$', 'El eje de simetría es $x = h$ con $h = -\frac{-4}{2} = 2$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es el eje de simetría de la parábola $y = x^2 - 4x + 3$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Principiante', '¿Cuál es el vértice de la parábola $y = x^2 - 4x + 3$?',
         jsonb_build_array('$(-2, 15)$', '$(2, -1)$', '$(2, 3)$', '$(1, 0)$'), '$(2, -1)$', '$h = 2$ y $k = 4 - 8 + 3 = -1$. También: $y = (x - 2)^2 - 1$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es el vértice de la parábola $y = x^2 - 4x + 3$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Principiante', '¿Cuáles son los ceros de la parábola $y = x^2 + 6x + 8$?',
         jsonb_build_array('$x = 2$ y $x = 4$', '$x = -2$ y $x = 4$', '$x = -2$ y $x = -4$', '$x = 8$'), '$x = -2$ y $x = -4$', '$x^2 + 6x + 8 = (x + 2)(x + 4) = 0$, así que $x = -2$ o $x = -4$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuáles son los ceros de la parábola $y = x^2 + 6x + 8$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Principiante', '¿Cuántos ceros reales tiene la parábola $y = x^2 + 2x + 3$?',
         jsonb_build_array('Uno', 'Dos', 'Tres', 'Ninguno'), 'Ninguno', '$\Delta = 4 - 12 = -8 < 0$. Además, el vértice $(-1, 2)$ está sobre el eje $X$ y la parábola se abre hacia arriba.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuántos ceros reales tiene la parábola $y = x^2 + 2x + 3$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Intermedio', '¿Cuál afirmación es correcta para la parábola $y = 3x^2 + 6x + 3$?',
         jsonb_build_array('Corta al eje $X$ en $x = 1$ y $x = -1$', 'No corta al eje $X$', 'Su vértice es $(1, 12)$', 'Toca al eje $X$ solo en su vértice, $(-1, 0)$'), 'Toca al eje $X$ solo en su vértice, $(-1, 0)$', '$y = 3(x + 1)^2$: $\Delta = 36 - 36 = 0$ y el único cero coincide con el vértice $(-1, 0)$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál afirmación es correcta para la parábola $y = 3x^2 + 6x + 3$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Intermedio', 'La trayectoria de un balón es $y = -\frac{1}{5}x^2 + 2x$ ($x$, $y$ en metros). ¿Cuál es su altura máxima?',
         jsonb_build_array('$5$ m', '$10$ m', '$15$ m', '$3{,}75$ m'), '$5$ m', '$h = -\frac{2}{2\cdot(-1/5)} = 5$ y $k = -\frac{25}{5} + 10 = 5$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'La trayectoria de un balón es $y = -\frac{1}{5}x^2 + 2x$ ($x$, $y$ en metros). ¿Cuál es su altura máxima?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Intermedio', '¿Cuáles son los ceros de $y = -2(x - 3)^2 + 2$?',
         jsonb_build_array('No tiene ceros reales', '$x = -4$ y $x = -2$', '$x = 2$ y $x = 4$', '$x = 3 \pm \sqrt{2}$'), '$x = 2$ y $x = 4$', '$-2(x - 3)^2 + 2 = 0 \Rightarrow (x - 3)^2 = 1 \Rightarrow x - 3 = \pm 1$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuáles son los ceros de $y = -2(x - 3)^2 + 2$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Intermedio', '¿Cuál es la parábola que corta al eje $X$ en $x = -1$ y $x = 3$, y pasa por $(1, -8)$?',
         jsonb_build_array('$y = (x + 1)(x - 3)$', '$y = 2(x + 1)(x - 3)$', '$y = -2(x + 1)(x - 3)$', '$y = 2(x - 1)(x + 3)$'), '$y = 2(x + 1)(x - 3)$', '$y = a(x + 1)(x - 3)$ y $-8 = a(2)(-2) = -4a$, así que $a = 2$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Cuál es la parábola que corta al eje $X$ en $x = -1$ y $x = 3$, y pasa por $(1, -8)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Avanzado', '¿Para qué valores de $k$ la parábola $y = x^2 + 4x + k$ corta al eje $X$ en dos puntos?',
         jsonb_build_array('$k > 4$', '$k = 4$', '$k < 4$', '$k < -4$'), '$k < 4$', 'Dos ceros si $\Delta = 16 - 4k > 0$, es decir, $k < 4$. Al aumentar $k$ la parábola sube.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Para qué valores de $k$ la parábola $y = x^2 + 4x + k$ corta al eje $X$ en dos puntos?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Avanzado', '¿Por qué la parábola $y = -2(x + 1)^2 - 3$ no tiene ceros reales?',
         jsonb_build_array('Porque el coeficiente $a$ es negativo', 'Porque su vértice $(1, 3)$ está sobre el eje $X$ y se abre hacia arriba', 'Sí tiene ceros: $x = -1$ y $x = -3$', 'Se abre hacia abajo y su vértice $(-1, -3)$ está bajo el eje $X$'), 'Se abre hacia abajo y su vértice $(-1, -3)$ está bajo el eje $X$', 'El punto más alto está a altura $-3$: ningún punto de la curva alcanza $y = 0$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿Por qué la parábola $y = -2(x + 1)^2 - 3$ no tiene ceros reales?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Avanzado', 'Un objeto lanzado hacia arriba sigue $y = 15 + 10t - 5t^2$ ($t$ en s, $y$ en m). ¿En qué instante llega al suelo?',
         jsonb_build_array('$t = -1$ s y $t = 3$ s', '$t = 3$ s', '$t = 1$ s', '$t = 2$ s'), '$t = 3$ s', '$5t^2 - 10t - 15 = 0 \Rightarrow t^2 - 2t - 3 = 0 \Rightarrow t = 3$ o $t = -1$; el tiempo no es negativo.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Un objeto lanzado hacia arriba sigue $y = 15 + 10t - 5t^2$ ($t$ en s, $y$ en m). ¿En qué instante llega al suelo?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Avanzado', '¿En qué puntos se cortan la recta $y = x + 1$ y la parábola $y = x^2 - 1$?',
         jsonb_build_array('$(2, 3)$ y $(-1, 0)$', '$(1, 2)$ y $(-2, -1)$', 'Solo en $(2, 3)$', '$(2, 0)$ y $(-1, 0)$'), '$(2, 3)$ y $(-1, 0)$', '$x^2 - 1 = x + 1 \Rightarrow x^2 - x - 2 = 0 \Rightarrow x = 2$ o $x = -1$; luego $y = x + 1$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = '¿En qué puntos se cortan la recta $y = x + 1$ y la parábola $y = x^2 - 1$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Avanzado', 'Un túnel tiene forma de arco parabólico de 8 m de ancho en el suelo y 6 m de altura máxima. ¿Qué altura tiene el arco a 1,5 m del centro? ¿Pasa por el centro un camión de 3 m de ancho y 4 m de alto?',
         jsonb_build_array('Cerca de $2{,}63$ m; el camión no pasa', '$6$ m; el camión pasa', 'Cerca de $5{,}16$ m; el camión pasa', 'Cerca de $0{,}84$ m; el camión no pasa'), 'Cerca de $5{,}16$ m; el camión pasa', 'Con origen en el centro: $y = ax^2 + 6$ y $0 = 16a + 6$, así que $a = -\frac{3}{8}$. En $x = 1{,}5$: $y \approx 5{,}16 > 4$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'Un túnel tiene forma de arco parabólico de 8 m de ancho en el suelo y 6 m de altura máxima. ¿Qué altura tiene el arco a 1,5 m del centro? ¿Pasa por el centro un camión de 3 m de ancho y 4 m de alto?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, (SELECT id FROM niv_banco.nodo WHERE mundo_id = 4 AND orden = 6), 'nodo', NULL, 'Avanzado', 'El ingreso de un comercio es $I = -\frac{1}{3}v^2 + 200v$ pesos, con $v$ el precio unitario. ¿A qué precio el ingreso es máximo y cuánto es ese ingreso?',
         jsonb_build_array('$v = \$300$ e $I = \$30.000$', '$v = \$600$ e $I = \$0$', '$v = \$300$ e $I = \$90.000$', '$v = \$150$ e $I = \$22.500$'), '$v = \$300$ e $I = \$30.000$', '$h = -\frac{200}{2\cdot(-1/3)} = 300$ y $I(300) = -30.000 + 60.000 = 30.000$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'nodo' AND enunciado = 'El ingreso de un comercio es $I = -\frac{1}{3}v^2 + 200v$ pesos, con $v$ el precio unitario. ¿A qué precio el ingreso es máximo y cuánto es ese ingreso?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, NULL, 'test', 1, 'Principiante', '¿Cuál es la pendiente de la recta $y = 5 - 2x$?',
         jsonb_build_array('$5$', '$-2$', '$2$', '$\frac{5}{2}$'), '$-2$', 'Reordenando, $y = -2x + 5$: la pendiente es el coeficiente de $x$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'test' AND enunciado = '¿Cuál es la pendiente de la recta $y = 5 - 2x$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, NULL, 'test', 1, 'Principiante', '¿Cuál es la distancia entre el origen y el punto $(6, 8)$?',
         jsonb_build_array('$14$', '$100$', '$\sqrt{14}$', '$10$'), '$10$', '$d = \sqrt{36 + 64} = \sqrt{100} = 10$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'test' AND enunciado = '¿Cuál es la distancia entre el origen y el punto $(6, 8)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, NULL, 'test', 1, 'Principiante', '¿Cuáles son el centro y el radio de $(x - 3)^2 + (y + 4)^2 = 25$?',
         jsonb_build_array('Centro $(3, -4)$ y radio $5$', 'Centro $(-3, 4)$ y radio $5$', 'Centro $(3, -4)$ y radio $25$', 'Centro $(-3, 4)$ y radio $25$'), 'Centro $(3, -4)$ y radio $5$', '$(x - h)^2 + (y - k)^2 = r^2$ con $h = 3$, $k = -4$ y $r = 5$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'test' AND enunciado = '¿Cuáles son el centro y el radio de $(x - 3)^2 + (y + 4)^2 = 25$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, NULL, 'test', 1, 'Intermedio', '¿Cuál es la recta que pasa por $(1, -1)$ y es paralela a $2x + y = 3$?',
         jsonb_build_array('$y = 2x - 3$', '$y = \frac{1}{2}x - \frac{3}{2}$', '$y = -2x - 1$', '$y = -2x + 1$'), '$y = -2x + 1$', 'La recta dada es $y = -2x + 3$ ($m = -2$). Entonces $y + 1 = -2(x - 1)$, o sea $y = -2x + 1$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'test' AND enunciado = '¿Cuál es la recta que pasa por $(1, -1)$ y es paralela a $2x + y = 3$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, NULL, 'test', 1, 'Intermedio', '¿Cuál es el vértice de la parábola $y = x^2 - 6x + 5$?',
         jsonb_build_array('$(-3, 32)$', '$(3, -4)$', '$(3, 4)$', '$(1, 0)$'), '$(3, -4)$', '$h = 3$ y $k = 9 - 18 + 5 = -4$. Los ceros son 1 y 5, y $\frac{1 + 5}{2} = 3$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'test' AND enunciado = '¿Cuál es el vértice de la parábola $y = x^2 - 6x + 5$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, NULL, 'test', 1, 'Intermedio', '¿Cuál es la ecuación de la circunferencia que tiene como diámetro el segmento de extremos $(-4, 6)$ y $(2, -2)$?',
         jsonb_build_array('$(x + 1)^2 + (y - 2)^2 = 100$', '$(x - 1)^2 + (y + 2)^2 = 25$', '$(x + 1)^2 + (y - 2)^2 = 25$', '$(x + 1)^2 + (y - 2)^2 = 5$'), '$(x + 1)^2 + (y - 2)^2 = 25$', 'Centro: punto medio $(-1, 2)$. Diámetro: $\sqrt{36 + 64} = 10$, radio $5$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'test' AND enunciado = '¿Cuál es la ecuación de la circunferencia que tiene como diámetro el segmento de extremos $(-4, 6)$ y $(2, -2)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, NULL, 'test', 1, 'Avanzado', '¿Cuántos puntos tienen en común las rectas $y = 3x + 2$ y $6x - 2y + 4 = 0$?',
         jsonb_build_array('Ninguno, porque son paralelas', 'Uno', 'Infinitos, porque son la misma recta', 'Dos'), 'Infinitos, porque son la misma recta', 'Despejando la segunda: $2y = 6x + 4$, o sea $y = 3x + 2$. Es la misma recta.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'test' AND enunciado = '¿Cuántos puntos tienen en común las rectas $y = 3x + 2$ y $6x - 2y + 4 = 0$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, NULL, 'test', 2, 'Intermedio', '¿Cuál es la parábola que corta al eje $X$ en $x = 2$ y $x = 6$, y pasa por $(4, -4)$?',
         jsonb_build_array('$y = (x - 2)(x - 6)$', '$y = -(x - 2)(x - 6)$', '$y = (x + 2)(x + 6)$', '$y = -4(x - 2)(x - 6)$'), '$y = (x - 2)(x - 6)$', '$y = a(x - 2)(x - 6)$ y $-4 = a(2)(-2)$, así que $a = 1$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'test' AND enunciado = '¿Cuál es la parábola que corta al eje $X$ en $x = 2$ y $x = 6$, y pasa por $(4, -4)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, NULL, 'test', 2, 'Avanzado', '¿Cuál es la parábola que corta al eje $Y$ en $(0, 5)$ y tiene vértice $(1, 3)$?',
         jsonb_build_array('$y = 2(x + 1)^2 + 3$', '$y = (x - 1)^2 + 3$', '$y = -2(x - 1)^2 + 5$', '$y = 2(x - 1)^2 + 3$'), '$y = 2(x - 1)^2 + 3$', '$y = a(x - 1)^2 + 3$ y $5 = a + 3$, así que $a = 2$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'test' AND enunciado = '¿Cuál es la parábola que corta al eje $Y$ en $(0, 5)$ y tiene vértice $(1, 3)$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, NULL, 'test', 2, 'Avanzado', '¿Cuál es la distancia del punto $(2, 1)$ a la recta $y = 2x + 2$?',
         jsonb_build_array('$5$', '$\sqrt{5}$', '$\frac{5}{3}$', '$\frac{1}{\sqrt{5}}$'), '$\sqrt{5}$', 'Forma general: $2x - y + 2 = 0$. $d = \frac{|4 - 1 + 2|}{\sqrt{5}} = \frac{5}{\sqrt{5}} = \sqrt{5}$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'test' AND enunciado = '¿Cuál es la distancia del punto $(2, 1)$ a la recta $y = 2x + 2$?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, NULL, 'test', 2, 'Avanzado', 'Un ciclista parte del reposo y su posición es $d = \frac{1}{5}t^2$ ($d$ en m, $t$ en s). ¿Cuánto tarda en recorrer 12 m? ¿Recorre la misma distancia en cada segundo?',
         jsonb_build_array('$60$ s; sí, recorre lo mismo cada segundo', '$2\sqrt{15} \approx 7{,}75$ s; no, cada segundo recorre más que el anterior', '$2\sqrt{15} \approx 7{,}75$ s; sí, recorre lo mismo cada segundo', '$2{,}4$ s; no, cada segundo recorre más'), '$2\sqrt{15} \approx 7{,}75$ s; no, cada segundo recorre más que el anterior', '$\frac{1}{5}t^2 = 12 \Rightarrow t^2 = 60 \Rightarrow t = \sqrt{60}$. Los $\Delta d$ crecen: $0{,}2$; $0{,}6$; $1$; ...', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'test' AND enunciado = 'Un ciclista parte del reposo y su posición es $d = \frac{1}{5}t^2$ ($d$ en m, $t$ en s). ¿Cuánto tarda en recorrer 12 m? ¿Recorre la misma distancia en cada segundo?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, NULL, 'test', 2, 'Avanzado', 'Un objeto sigue $y = 15 + 10t - 5t^2$ ($t$ en s, $y$ en m). ¿Cuándo alcanza su altura máxima y cuál es?',
         jsonb_build_array('En $t = 1$ s, a $15$ m', 'En $t = 2$ s, a $15$ m', 'En $t = 3$ s, a $0$ m', 'En $t = 1$ s, a $20$ m'), 'En $t = 1$ s, a $20$ m', '$h = -\frac{10}{2\cdot(-5)} = 1$ y $y(1) = 15 + 10 - 5 = 20$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'test' AND enunciado = 'Un objeto sigue $y = 15 + 10t - 5t^2$ ($t$ en s, $y$ en m). ¿Cuándo alcanza su altura máxima y cuál es?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, NULL, 'test', 2, 'Avanzado', '¿Para qué valor de $k$ la recta $y = x + k$ toca a la parábola $y = x^2$ en un solo punto?',
         jsonb_build_array('$k = \frac{1}{4}$', '$k = 0$', '$k = -\frac{1}{4}$', '$k = -1$'), '$k = -\frac{1}{4}$', '$x^2 - x - k = 0$ debe tener una sola solución: $\Delta = 1 + 4k = 0$, así que $k = -\frac{1}{4}$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'test' AND enunciado = '¿Para qué valor de $k$ la recta $y = x + k$ toca a la parábola $y = x^2$ en un solo punto?');
INSERT INTO niv_banco.pregunta (mundo_id, nodo_id, tipo, fase_test, dificultad, enunciado, alternativas, correcta, explicacion, creado_por)
  SELECT 4, NULL, 'test', 2, 'Avanzado', 'La recta $x + y = 4$ corta a la circunferencia $x^2 + y^2 = 10$ en dos puntos. ¿Cuál es la longitud de la cuerda entre ellos?',
         jsonb_build_array('$2\sqrt{2}$', '$\sqrt{10}$', '$2$', '$8$'), '$2\sqrt{2}$', '$x^2 + (4 - x)^2 = 10 \Rightarrow x^2 - 4x + 3 = 0$: puntos $(1, 3)$ y $(3, 1)$, a distancia $\sqrt{4 + 4} = 2\sqrt{2}$.', 'Pato'
  WHERE NOT EXISTS (SELECT 1 FROM niv_banco.pregunta WHERE mundo_id = 4 AND tipo = 'test' AND enunciado = 'La recta $x + y = 4$ corta a la circunferencia $x^2 + y^2 = 10$ en dos puntos. ¿Cuál es la longitud de la cuerda entre ellos?');

COMMIT;

-- Comprobación: debe dar Álgebra 75 nodo + 14 test, Geometría analítica 90 nodo + 14 test (activas).
SELECT m.titulo, p.tipo, count(*) AS preguntas
  FROM niv_banco.pregunta p JOIN niv_banco.mundo m ON m.id = p.mundo_id
 WHERE p.activa AND p.mundo_id IN (2, 4) AND p.creado_por IN ('Katy', 'Pato')
 GROUP BY m.titulo, p.tipo ORDER BY 1, 2;
