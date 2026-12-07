# Reserva de aulas de estudio para conservatorios

Aplicación web para consultar y reservar aulas de estudio en un conservatorio de música, con control de acceso por rol (alumnado, profesorado y administración). Toma como referencia el Conservatorio Superior de Música de Castelló.

> **Estado:** análisis, diseño y planificación terminados. Implementación en curso (Proyecto Intermodular, 2.º de DAW · IES El Caminàs).

## El problema

En la mayoría de conservatorios no existe ningún sistema de reserva de aulas de estudio. Para encontrar una libre hay que recorrer el edificio puerta a puerta, sin saber si habrá alguna disponible. Se pierde tiempo de estudio, dos personas pueden coincidir en la misma aula y las aulas de clase que quedan libres se desaprovechan porque nadie sabe que se pueden usar.

## Qué hace

- Consultar la disponibilidad de las aulas por fecha y hora
- Reservar en franjas de 15 minutos, con cualquier hora de inicio
- Cancelar una reserva o liberar la parte sobrante si se termina antes
- Bloquear aulas por clase o mantenimiento, de forma puntual o recurrente; las reservas afectadas se cancelan y se avisa a sus usuarios
- Gestionar aulas y usuarios (solo administración)

**Reglas de reserva:** duración máxima de 2 horas, antelación máxima de 7 días, sin solapamientos y nunca sobre un aula bloqueada.

## Tecnologías

| Capa | Tecnología |
|---|---|
| Frontend | Angular 22 + TypeScript, pensado primero para móvil |
| Backend | Symfony 7.4 LTS (PHP 8.5) con API REST |
| Base de datos | PostgreSQL 18 |
| Despliegue | Docker en un VPS (servidor web Nginx, API y base de datos en contenedores), HTTPS con Let's Encrypt |

## Arquitectura

![Diagrama de componentes](docs/img/05-componentes.png)

## Decisión técnica: reservas sin solapamientos

Dos personas pueden intentar reservar la misma aula a la misma hora a la vez. Comprobarlo solo en el código del servidor deja una ventana en la que las dos peticiones pasan la comprobación. Por eso es la propia base de datos la que lo impide, con una **restricción de exclusión** de PostgreSQL sobre el aula y el rango de tiempo de cada reserva.

```sql
CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE reserva_poc (
  id      serial PRIMARY KEY,
  aula_id int NOT NULL,
  periodo tstzrange NOT NULL,
  EXCLUDE USING gist (aula_id WITH =, periodo WITH &&)
);
```

Una prueba de concepto confirma que PostgreSQL rechaza la reserva solapada (error `23P01`):

![Reserva solapada rechazada](docs/img/06-poc-solapamiento-rechazado.png)

Como los rangos son semiabiertos (incluyen el inicio y excluyen el fin), una reserva que empieza justo cuando termina otra sí se acepta:

![Reserva contigua aceptada](docs/img/07-poc-reserva-contigua.png)

## Diseño de la interfaz

![Wireframes: inicio de sesión, disponibilidad y reserva](docs/img/09-wireframes-1.png)

![Wireframes: mis reservas y administración](docs/img/10-wireframes-2.png)

La guía de estilos sigue la web del conservatorio para que resulte familiar al alumnado. Los estados («Libre», «Ocupada», «Bloqueada») nunca se indican solo con color, y los contrastes cumplen WCAG 2.2 AA.

## Modelado

- [Diagrama de casos de uso](docs/img/01-casos-de-uso.png)
- [Diagrama de clases conceptual](docs/img/02-clases-conceptual.png)
- [Diagrama de secuencia: reservar un aula](docs/img/03-secuencia-reserva.png)
- [Diagrama de actividades: proceso de reserva](docs/img/04-actividades-reserva.png)
- [Diagrama entidad-relación](docs/img/08-entidad-relacion.png)

## Planificación

La carga estimada es de 254 horas, repartidas en 13 tareas con sus dependencias, y está acompañada de un análisis de 10 riesgos (seguridad, protección de datos, plazos y alojamiento) con su prevención y su respuesta.

![Diagrama de Gantt](docs/img/11-gantt.png)

## Hoja de ruta

- [x] **Análisis:** situación actual, requisitos y diagramas UML
- [x] **Diseño:** elección del stack, prueba de concepto, UX/UI y modelo de datos
- [x] **Planificación:** riesgos, tareas, alojamiento, presupuesto y requisitos legales
- [ ] **Desarrollo:** base de datos, API en Symfony y frontend en Angular, empezando por la reserva de extremo a extremo
- [ ] **Pruebas:** reglas de reserva, roles, accesibilidad y uso en móvil
- [ ] **Despliegue:** Docker en VPS con HTTPS y documentación de la API

## Autor

Josep Barrué Vicent · [LinkedIn](https://www.linkedin.com/in/josep-barrue-vicent)
