--Previos
select * from countries;
select * from dishes;
SET search_path TO christmas;

-- 1. Muestra el name y el continent de los países del hemisferio Southern (sur), donde la
-- Navidad cae en verano. Ordénalos alfabéticamente

select name, continent from countries where hemisphere = 'Southern' order by name;

-- 2. Muestra el name y la christmas_date de los países que no celebran la Navidad el 25
-- de diciembre de 2026
select name, christmas_date from countries where christmas_date <> '2026-12-25';

-- 3.Busca todos los platos cuyo nombre contenga pan, en mayúsculas o minúsculas.
-- Muestra dish_name, category y description, ordenados por nombre.
select dish_name, category, description from dishes where dish_name ilike 'pan%';

-- 4. Para las tradiciones que duran más de un día (end_date no es NULL), muestra
-- tradition_name, start_date, end_date y una columna days con cuánto duran,
-- contando el primer y el último día. Muestra solo las 5 más largas.
select tradition_name, start_date, end_date, 
(end_date - start_date) + 1 AS days
from traditions
where end_date is not null ORDER BY days desc LIMIT 5;

-- 5. Cuenta cuántos platos hay en cada category (columna n_dishes). Muestra solo las
-- categorías con al menos 10 platos, de más a menos.
select category, count(*) as n_dishes from dishes 
group by category having COUNT(*) >= 10 ORDER BY n_dishes DESC;

-- 6. Muestra el name de cada país y cuántos platos tiene (n_dishes), solo los que tienen 5 o
-- más. Primero los que más tienen; si empatan, en orden alfabético.
select c.name, count(*) as n_dishes from dishes d 
join countries c on c.country_id = d.country_id
group by c.name having COUNT(*) >= 5 order by n_dishes desc, c.name

-- 7. ¿Qué portadores de regalos llegan en 2027? Muestra el país (country), bringer_name
-- y arrival_date, ordenados por país.
select c.name as country, gb.bringer_name as gifter, gb.arrival_date  
from gift_bringers gb join countries c on c.country_id = gb.country_id
where gb.arrival_date >= DATE '2027-01-01' order by c.name

-- 8. ¿Qué países no tienen ningún portador de regalos en la base de datos? Muestra solo su name.
select c.name 
from countries c left join gift_bringers as gb on gb.country_id = c.country_id
where gb.bringer_id is null;
-- 9. Para cada país, busca el festivo que cae en su propia christmas_date. Muestra name,
-- holiday_date, el día de la semana (weekday) y una columna status: 'Day off' si
-- day_off es verdadero y 'Working day' si no. Primero los días laborables y después por nombre
select c.name, h.holiday_date, to_char(h.holiday_date, 'FMDAY') as weekday,
case when h.day_off then 'Day off' else 'Working day' end as status
from countries c join holidays h on c.country_id = h.country_id

-- 10. Algunos saludos se importaron con la codificación equivocada: WesoÅ‚ych ÅšwiÄ…t
-- debería ser Wesołych Świąt.

-- a) Encuentra las filas rotas: contienen Ã, Ä, Å o Â. Muestra language, el saludo roto y
-- una versión arreglada (fixed).
select language, greeting as broken_text,
convert_from(convert_to(greeting, 'WIN1252'), 'UTF8') as fixed_text
from greetings where greeting like '%Ã%' or greeting like '%Ä%' 
or greeting like '%Å%' or greeting like '%Â%';


-- b) Repáralas para siempre con UPDATE.
update greetings set greeting = convert_from(convert_to(greeting, 'WIN1252'), 'UTF8')
where greeting like '%Ã%' or greeting like '%Ä%' or greeting 
like '%Å%' or greeting like '%Â%';


-- c) Compara LENGTH (caracteres) y OCTET_LENGTH (bytes) de todos los saludos.
select language, greeting, length(greeting) as characters, octet_length(greeting) as bytes
from greetings order by bytes desc limit 5;
-- ¿Cuáles ocupan más bytes?
-- Armenian (the longest)