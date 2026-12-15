# Prácticas de DevOps

En este documento se describen las prácticas de DevOps que utilizamos durante el desarrollo del generador de horarios y algunas que implementaríamos si la aplicación llegara a utilizarse en el ITAM.

El objetivo es mantener el proyecto organizado, facilitar el trabajo en equipo y asegurarnos de que los cambios no afecten el funcionamiento de la aplicación.

---

## 1. Prácticas utilizadas en el prototipo

### 1.1 Control de versiones

Utilizamos GitHub para llevar un control de los cambios y facilitar el trabajo entre los integrantes del equipo.

- Cada integrante trabaja en su propia rama, en lugar de modificar directamente `main`.
- Las ramas tienen nombres relacionados con el cambio que se está realizando, por ejemplo: `ui-seleccion` o `motor-generador`.
- Antes de integrar un cambio, se crea un Pull Request para que otro integrante pueda revisarlo.
- Procuramos que los commits sean pequeños y tengan mensajes claros para facilitar el seguimiento de los cambios.

Esto nos permite trabajar en distintas partes del proyecto sin interferir constantemente con el trabajo de los demás.

La revisión de los Pull Requests también nos ayudó a mejorar la aplicación. Por ejemplo, al revisar el PR de la pantalla de selección, un integrante pidió que los avisos de prerrequisitos solo aparecieran cuando el alumno no va a tiempo con su plan de estudios, y el cambio se hizo antes de integrarlo a `main`.

### 1.2 Integración continua (CI)

Utilizamos GitHub Actions para ejecutar automáticamente las pruebas cada vez que se crea o actualiza un Pull Request, así como cuando se realizan cambios en `main`. La configuración se encuentra en el archivo [`.github/workflows/pruebas.yml`](../.github/workflows/pruebas.yml).

El proceso comprueba que la base de datos pueda levantarse correctamente y que las pruebas del proyecto se ejecuten sin errores.

Si alguna prueba falla, GitHub nos avisa antes de integrar los cambios. De esta manera, podemos corregir problemas sin afectar la versión principal de la aplicación.

### 1.3 Pruebas automatizadas

Contamos con diferentes pruebas para comprobar que las partes principales del proyecto funcionen correctamente.

- **Pruebas del motor:** comprueban que la generación de horarios funcione, que no existan traslapes y que los filtros den los resultados esperados.
- **Pruebas de la interfaz:** revisan la lógica de selección de materias y la presentación de resultados.
- **Pruebas de integración:** comprueban que la aplicación pueda comunicarse correctamente con la base de datos y completar el proceso de generación de horarios.

Las pruebas que necesitan una base de datos pueden omitirse al trabajar localmente si esta no está disponible. Sin embargo, GitHub Actions se encarga de ejecutarlas automáticamente.

### 1.4 Entorno de desarrollo con Docker

Utilizamos Docker para que todos los integrantes puedan trabajar con la misma configuración de la base de datos.

Con `docker compose up -d` se puede levantar Postgres con el esquema y los datos necesarios para desarrollar y probar la aplicación.

Además, las dependencias de Python están definidas en archivos de requisitos, lo que ayuda a mantener un entorno de desarrollo similar entre los integrantes.

### 1.5 Variables de entorno

Los datos necesarios para conectarse a la base de datos se configuran mediante variables de entorno, en lugar de escribirlos directamente en el código.

Cada integrante tiene su propio archivo `.env`, tomando como referencia `.env.example`. Este archivo no se sube a GitHub para evitar compartir contraseñas u otra información privada.

---

## 2. Prácticas que implementaríamos en producción

Si la aplicación llegara a utilizarse en el ITAM, sería necesario ampliar algunas de las prácticas actuales. Sobre todo, habría que considerar que la mayor cantidad de usuarios se concentraría durante el periodo de inscripciones.

### 2.1 Entrega continua (CD)

Implementaríamos un proceso para que las nuevas versiones de la aplicación puedan publicarse de manera más sencilla y segura.

- Cada cambio aprobado se prepararía para su despliegue.
- Antes de llegar a producción, la nueva versión pasaría por un ambiente de pruebas (staging).
- La publicación en producción requeriría una aprobación del equipo.
- Durante las inscripciones evitaríamos actualizar la aplicación, salvo que fuera necesario corregir algún problema importante.
- Si una actualización causara errores, podríamos regresar a la versión anterior.

### 2.2 Infraestructura

La aplicación seguiría funcionando como un monolito, pero contaríamos con una infraestructura preparada para recibir más usuarios durante las inscripciones.

- Utilizaríamos varias instancias de la aplicación para repartir las solicitudes y evitar que una sola tenga que atender a todos los usuarios.
- La cantidad de instancias podría aumentar durante las inscripciones y reducirse cuando termine ese periodo.
- La base de datos estaría alojada en un servicio administrado en la nube, con respaldos automáticos para evitar perder información.
- Implementaríamos una caché para reutilizar horarios que ya fueron generados, evitando realizar los mismos cálculos varias veces.

### 2.3 Base de datos

En el prototipo utilizamos scripts SQL para crear la estructura de la base de datos. Sin embargo, en producción necesitaríamos una forma más segura de realizar cambios sin perder la información existente.

Para esto utilizaríamos migraciones con Alembic, que permitirían registrar y aplicar cambios en la estructura de la base de datos. Antes de implementarlos en producción, los probaríamos en el ambiente de staging.

### 2.4 Seguridad

También sería importante reforzar la seguridad de la aplicación, especialmente porque estaría disponible para los alumnos del ITAM.

- Las contraseñas y credenciales se guardarían en servicios diseñados para proteger este tipo de información, en lugar de incluirlas en el código.
- El acceso se realizaría mediante la cuenta institucional del ITAM.
- Utilizaríamos Dependabot para recibir avisos sobre posibles vulnerabilidades en las dependencias del proyecto.
- Mantendríamos protegida la rama `main`, de manera que ningún cambio pueda integrarse sin una revisión y sin pasar las pruebas correspondientes.

### 2.5 Monitoreo y alertas

Una vez que la aplicación estuviera en uso, sería importante poder detectar problemas rápidamente, sin depender de que los alumnos los reporten.

Para ello:

- Registraríamos los errores de la aplicación y de la base de datos para poder revisarlos cuando sea necesario.
- Daríamos seguimiento al rendimiento de la aplicación, incluyendo sus tiempos de respuesta y el consumo de recursos.
- Configuraríamos alertas para avisar al equipo si la aplicación deja de responder, presenta demasiados errores o tiene problemas con la base de datos.
- Tendríamos una página de estado donde los alumnos pudieran consultar si existe algún problema con el servicio.
