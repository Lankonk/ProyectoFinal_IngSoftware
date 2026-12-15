# Costos

Todas las cantidades de dinero están en **pesos mexicanos (MXN)**. Horizonte: un costo inicial de desarrollo más
la operación anual.

## Resumen

| Concepto | Monto |
|---|---:|
| Desarrollo inicial (328 h × 133/h) | **43,624** |
| Operación en el año 1 (personal + servidores del ITAM) | **26,075** |
| **Total a 3 años** | **123,651** |
| Costo de operación por usuario al año (4,536 personas) | **≈ 5.90** |
| Costo por usuario al año, con el desarrollo repartido en 3 años | **≈ 9.10** |
| Inteligencia artificial | **0** |
| Licencias de software | **0** |

Casi todo es **costo imputado**. Es decir, horas de personal que el ITAM ya tiene en nómina y una fracción de servidores que
ya posee. El dinero nuevo que el ITAM tendría que gastar puede ser cercano a 0, sin tomar en cuenta el costo de desarrollo.

## Supuestos

| Supuesto | Valor |
|---|---|
| Sueldo de desarrollador junior | 15,712 / mes |
| Sueldo de administrador de sistemas (TI del ITAM) | 14,879 / mes |
| Sueldo de auxiliar administrativo (Servicios Escolares) | 11,280 / mes |
| Factor de costo para el empleador | × 1.35 (obligaciones de la ley) |
| Horas trabajadas al mes | 160 |
| **Tarifas por hora** (sueldo × 1.35 ÷ 160) | **Desarrollo 133, TI 126, administrativo 95** |
| Periodos con inscripción al año | 3 (Primavera, Verano y Otoño) |
| Servidor físico del ITAM | 200,000, amortizado en 5 años |
| Fracción del servidor que usa la app | 15 % |

## 1. Desarrollo inicial

Las horas son un **estimado de lo que le costaría a un equipo profesional** construir el prototipo y llevarlo a
producción, no las horas reales del equipo del curso.

| Etapa | Horas | Monto |
|---|---:|---:|
| Prototipo completo (análisis, base de datos, motor, interfaz, pruebas, DevOps y documentación) | 200 | 26,600 |
| Paso a producción en el ITAM (importador de la oferta, caché, réplica, despliegue, versión para celular, pruebas de carga y seguridad) | 128 | 17,024 |
| **Total** | **328** | **43,624** |

## 2. Infraestructura: servidores propios del ITAM

La app se aloja en el hardware que el ITAM ya tiene. Por consiguiente, existen costos por parte de mantenimiento, el hardware y la electricidad. Se imputa la fracción del
servidor que usa la app: 2 máquinas virtuales para la app (4 vCPU y 8 GB cada una) y 1 para PostgreSQL
(2 vCPU y 4 GB). Están dimensionadas para el pico de alrededor de 260 sesiones al mismo tiempo del
[estimado de usuarios](estimado-usuarios.md), con margen para más usuarios.

| Concepto | Año 1 |
|---|---:|
| Amortización del hardware | 6,250 |
| Energía y enfriamiento | 3,285 |
| Respaldos | 500 |
| **Total** | **10,035** |

Dominio, certificado TLS y licencias (Python, PostgreSQL, Streamlit, nginx, Docker y GitHub): **0**.

## 3. Operación anual

| Actividad | Horas al año | Tarifa | Año 1 |
|---|---:|---:|---:|
| Carga de oferta: exportar el archivo (Servicios Escolares), 2 h × 3 periodos | 6 | 95 | 570 |
| Carga de oferta: validar, cargar y precalcular (TI ITAM), 3 h × 3 periodos | 9 | 126 | 1,134 |
| Guardia el día de inscripción (TI ITAM), 6 h × 3 periodos | 18 | 126 | 2,268 |
| Administración del servidor (parches, monitoreo), 2 h × 12 meses | 24 | 126 | 3,024 |
| Mantenimiento de la app y de sus dependencias, 5 h × 12 meses | 60 | 133 | 7,980 |
| Actualizar planes de estudio | 8 | 133 | 1,064 |
| **Subtotal de personal** | **125** | | **16,040** |
| Servidores del ITAM (sección 2) | | | 10,035 |
| **Operación en el año 1** | | | **26,075** |

## 4. Inteligencia artificial

**Costo: 0.** La app no usa IA. El motor genera los horarios con un algoritmo determinista (backtracking) que no
consume APIs ni modelos.

## 5. Total a 3 años

| | Año 0 | Año 1 | Año 2 | Año 3 | **Total** |
|---|---:|---:|---:|---:|---:|
| Desarrollo inicial | 43,624 | | | | 43,624 |
| Operación | | 26,075 | 26,670 | 27,282 | 80,027 |
| **Total** | **43,624** | **26,075** | **26,670** | **27,282** | **123,651** |

Desde el año 2 se aplica una inflación de 3 % a personal, energía y respaldos.

### Costo por usuario

Se divide entre las **4,536 personas distintas al año** del escenario base del
[estimado de usuarios](estimado-usuarios.md):

- Operación: 26,676 en promedio al año ÷ 4,536 ≈ **5.90 por usuario al año**.
- Con el desarrollo: 123,651 ÷ 3 años ÷ 4,536 ≈ **9.10 por usuario al año**.
