# Estimado de personas usándola por mes

## Resumen

| | Conservador | **Base** | Optimista |
|---|---:|---:|---:|
| Usuarios en el mes de inscripción de Primavera u Otoño | 2,576 | **3,726** | 4,337 |
| Usuarios en el mes de inscripción de Verano | 700 | **1,013** | 1,179 |
| Usuarios en el mes previo a una inscripción | 140 – 515 | **203 – 745** | 236 – 867 |
| Usuarios en los demás meses | 0 | **0** | 0 |
| Promedio mensual a lo largo del año | 585 | **847** | 985 |
| Personas distintas en el año | 3,136 | **4,536** | 5,280 |
| Sesiones simultáneas en la hora pico (con margen × 2) | 180 | **261** | 304 |

El uso es **estacional**: la app solo sirve cuando hay una oferta de horarios nueva, así que todo se concentra
alrededor de cada inscripción y no se usa durante la parte intermedia del semestre. El promedio mensual esconde eso; para dimensionar la infraestructura se usa el pico.

## Contexto de uso

- Herramienta oficial del ITAM, solo para alumnos de **licenciatura** y sin inicio de sesión.
- No sustituye a la inscripción: el estudiante arma sus horarios en los días previos y llega al sorteo ya sabiendo cómo
  acomodar sus materias.
- La inscripción dura un día, a menos que se tenga horario preferencial o se entre a lista de espera, en ventanas de 10 minutos ordenadas por promedio. El pico de uso son las horas
  previas a que abran las ventanas.
- Reemplaza a la herramienta actual, que no genera combinaciones automáticamente.

## Supuestos

| Supuesto | Valor |
|---|---|
| Alumnos de licenciatura | 4,000 / **4,500** / 4,962 |
| Se inscriben en un periodo ordinario | 92 % |
| Adopción entre los que se inscriben | 70 % / **90 %** / 95 % |
| Toman cursos de Verano | 25 % |
| Meses de inscripción | Enero (Primavera), junio (Verano) y agosto (Otoño) |
| Uso en el mes previo a una inscripción | 20 % de los usuarios de esa inscripción, los que planean en cuanto se publica la oferta |
| Uso en los demás meses | 0: no hay horarios nuevos que planear |
| Generación nueva al año | 25 % de la matrícula: 20 % entra en Primavera y 80 % en Otoño, cuando llegan los recién egresados de preparatoria |
| Usuarios del mes que están en la hora pico | 14 % (70 % vuelve el día de la inscripción o la noche anterior × 20 % en la hora pico) |
| Duración de una sesión | 15 min |

Escenarios: **conservador** = 4,000 alumnos y 70 % de adopción; **base** = 4,500 y 90 %; **optimista** = 4,962 y
95 %.

## Usuarios por mes

| Mes | Qué pasa | Conservador | **Base** | Optimista |
|---|---|---:|---:|---:|
| Ene | Inscripción de Primavera | 2,576 | **3,726** | 4,337 |
| Feb – Abr | Sin inscripción | 0 | **0** | 0 |
| May | Mes previo a Verano | 140 | **203** | 236 |
| Jun | Inscripción de Verano | 700 | **1,013** | 1,179 |
| Jul | Mes previo a Otoño | 515 | **745** | 867 |
| Ago | Inscripción de Otoño | 2,576 | **3,726** | 4,337 |
| Sep – Nov | Sin inscripción | 0 | **0** | 0 |
| Dic | Mes previo a Primavera | 515 | **745** | 867 |
| **Suma del año** | | 7,022 | **10,158** | 11,823 |
| **Promedio mensual** | | 585 | **847** | 985 |

Cálculo del escenario base:

- Mes de Primavera u Otoño: 4,500 × 92 % × 90 % = 3,726.
- Mes de Verano: 4,500 × 25 % × 90 % = 1,013.
- Mes previo: 20 % de la inscripción que sigue (3,726 × 20 % = 745).

La suma del año cuenta a una misma persona en cada mes que la usa. Las **personas distintas en el año** son más que
los usuarios de un mes, porque en Otoño entra la mayor parte de la generación nueva. Los que entran en Primavera ya
están en la matrícula de enero, así que solo se suma la parte de Otoño:
3,726 + 4,500 × 25 % × 80 % × 90 % = **4,536**.

## Pico: las horas antes de la inscripción

| | Conservador | **Base** | Optimista |
|---|---:|---:|---:|
| Usuarios en la hora pico (14 % del mes) | 361 | **522** | 607 |
| Sesiones simultáneas (hora pico × 15 min ÷ 60) | 90 | **130** | 152 |
| **Sesiones simultáneas con margen (× 2)** | **180** | **261** | **304** |

Este pico es el dato que pasa a [costos.md](costos.md) para dimensionar los servidores.

## Si hay menos alumnos

Todo escala de forma lineal: por cada 1,000 alumnos de licenciatura, el escenario base da unos **830 usuarios** en
un mes de Primavera u Otoño y unas **58 sesiones simultáneas** con margen.
