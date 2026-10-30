# Documentación: Próximo Compromiso en el Calendario (CU-C1)

**Tareas asociadas:** TASK-53, TASK-54, TASK-55, TASK-56, TASK-57  
**Caso de Uso:** CU-C1  
**Módulo:** Calendario (`lib/ui/calendar/`)

---

## 1. Estructura de Datos (TASK-53)
Un compromiso (`Commitment`) representa una clase, examen o actividad dentro del calendario académico del estudiante.

### Modelo `Commitment`
* `id` (`String`): Identificador único del compromiso.
* `title` (`String`): Nombre de la asignatura o actividad (ej. "Estructura de Datos").
* `dateTime` (`DateTime`): Fecha y hora exacta de inicio del compromiso.
* `location` (`String`): Aula o ubicación física/virtual (ej. "Aula 1.2 - Aulario de la ETSIIT").
* `courseId` (`String`): Identificador del curso al que pertenece el compromiso (ej. "GII_1", "GII_2").

---

## 2. Asociación entre Usuario y Calendario
Cada usuario tiene asignado un plan de estudios o curso en su perfil (`user.courseId`). 
La consulta del calendario filtra los compromisos comparando `commitment.courseId == user.courseId`, garantizando que un alumno de 1º de Grado en Ingeniería Informática solo visualice sus compromisos y no los de 2º.

---

## 3. Regla de Selección del Próximo Compromiso (TASK-54)
Dada la lista de compromisos asociados al calendario del usuario:
1. Se realiza un filtrado reteniendo únicamente los compromisos donde `dateTime.isAfter(now)`.
2. Se ordenan los compromisos filtrados en orden cronológico ascendente (`a.dateTime.compareTo(b.dateTime)`).
3. **Resultado:**
   * Si la lista resultante no está vacía, se devuelve el primer elemento (el compromiso más cercano en el tiempo futuro).
   * Si la lista está vacía (o todos los compromisos son pasados), se devuelve `null`, activando el estado informativo de "Sin próximos compromisos" en la vista.

---

## 4. Consulta por semana y mes
El calendario permite consultar las lecciones del curso del usuario para una fecha seleccionada:
* La consulta semanal considera de lunes a domingo, incluidos ambos días, para que también aparezcan posibles eventos personales durante el fin de semana.
* La consulta mensual considera desde el primer hasta el último día del mes, incluidos.
* Los resultados se ordenan cronológicamente y las fechas de los límites se comparan como días completos.
* Las series con `lastLessonDate` generan una lección semanal desde `dateTime` hasta `lastLessonDate`, incluida. Sin `lastLessonDate`, el compromiso ocurre una sola vez.

Los datos de demostración usan fechas fijas para el semestre septiembre de 2026–enero de 2027: Fundamentos de Programación (lunes), Álgebra Lineal (miércoles), Estructura de Datos (martes) y Sistemas Operativos (viernes). Son horarios ilustrativos, no el horario oficial de la universidad.

## 5. Vistas del calendario y navegación
Los usuarios registrados acceden desde «Ver mi calendario». La pantalla permite alternar entre semana y mes, avanzar o retroceder en el periodo y muestra siempre las fechas consultadas. En la vista semanal se listan los siete días; en la mensual se puede seleccionar un día para consultar sus compromisos. El selector de curso se mantiene como mecanismo provisional: el perfil aún no almacena un `courseId` estructurado.

## 6. Horarios de Ejemplo Preparados
Se han definido compromisos de prueba para dos cursos distintos de la ETSIIT:
* **Curso 1º GII (`GII_1`):** Fundamentos de Programación, Álgebra, Estructura de Computadores.
* **Curso 2º GII (`GII_2`):** Estructura de Datos, Algorítmica, Sistemas Operativos.

---

## 7. Limitaciones Conocidas
1. **Persistencia:** Los datos de prueba se cargan desde un repositorio en memoria (`CalendarRepository`).
2. **Recurrencia:** El modelo de demostración cubre series semanales sencillas; no contempla excepciones, festivos ni cambios puntuales de horario.
