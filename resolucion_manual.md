# Galletas de la abuela María — Resolución manual (v04)

Control difuso del horno con FuzzyCLIPS. Caso: **índice cromático = 6**.

## 1. Funciones de pertenencia

Gráficas en la carpeta [`graficas/`](graficas/):

- [`pertenencia_indice_cromatico.png`](graficas/pertenencia_indice_cromatico.png) — variable de entrada
- [`pertenencia_temperatura.png`](graficas/pertenencia_temperatura.png) — variable de salida
- [`temperatura_agregada.png`](graficas/temperatura_agregada.png) — conjunto agregado tras la inferencia

### Entrada — índice cromático ∈ [0, 10]

| Conjunto | Puntos (μ/x → (x, μ)) |
|---|---|
| un poco crudas | (0, 1), (4, 1), (6, 0.5), (7, 0) |
| medio hechas | (3, 0), (5, 1), (6, 1), (8, 0) |
| doraditas | (5, 0), (7, 1), (10, 1) |

### Salida — temperatura (°C) ∈ [150, 250]

| Conjunto | Puntos |
|---|---|
| baja | (150, 0), (160, 1), (180, 1), (190, 0) |
| media | (170, 0), (190, 1), (210, 1), (230, 0) |
| alta | (210, 0), (220, 1), (240, 1), (250, 0) |

## 2. Difusificación (índice = 6)

Grados de pertenencia:

- **μ_un_poco_crudas(6) = 0.5** (dado en el enunciado)
- **μ_medio_hechas(6) = 1.0** (meseta entre 5 y 6)
- **μ_doraditas(6) = 0.5** — interpolación lineal entre (5, 0) y (7, 1):

\[
\mu = \frac{6 - 5}{7 - 5} = 0{,}5
\]

## 3. Inferencia y agregación

Reglas y grado de activación (mínimo / producto con un solo antecedente = el propio μ):

| Regla | Antecedente | Consecuente | Activación α |
|---|---|---|---|
| R1 | un poco crudas | media | 0.5 |
| R2 | medio hechas | alta | 1.0 |
| R3 | doraditas | baja | 0.5 |

Recorte (clipping) de cada conjunto de salida a altura α y **agregación por unión (máximo)**:

- baja @ 0.5: sube de 150→155, meseta 0.5 hasta 185, baja hacia 190
- media @ 0.5: meseta 0.5 entre ≈180 y ≈220
- alta @ 1.0: trapezoides completo 210–220–240–250

Conjunto agregado resultante (por tramos):

| x (°C) | μ(x) |
|---|---|
| 150 | 0 |
| 155 | 0.5 |
| 215 | 0.5 |
| 220 | 1 |
| 240 | 1 |
| 250 | 0 |

(Entre 210 y 215 gana la meseta 0.5 de media; a partir de 215 gana la rampa de alta.)

## 4. Desdifusificación

### 4.1 Media de los máximos (MOM)

El máximo de μ en el agregado es **1.0**, alcanzado en el intervalo **[220, 240]**.

\[
T_{MOM} = \frac{220 + 240}{2} = 230\ \mathrm{°C}
\]

### 4.2 Centro de gravedad (COG / centroide)

\[
T_{COG} = \frac{\displaystyle\int_{150}^{250} x\,\mu(x)\,dx}{\displaystyle\int_{150}^{250} \mu(x)\,dx}
\]

Integrando por tramos el polígono anterior:

| Tramo | Área ∫μ dx | Momento ∫xμ dx |
|---|---|---|
| 150→155 (0→0.5) | 1.25 | 191.667 |
| 155→215 (0.5) | 30.00 | 5550.000 |
| 215→220 (0.5→1) | 3.75 | 816.667 |
| 220→240 (1) | 20.00 | 4600.000 |
| 240→250 (1→0) | 5.00 | 1216.667 |
| **Total** | **60.00** | **12375.000** |

\[
T_{COG} = \frac{12375}{60} = 206{,}25\ \mathrm{°C}
\]

## 5. Comparación con FuzzyCLIPS

Ejecución (`galletas_conocimiento.clp` + `galletas_hechos.clp`):

| Método | Manual | FuzzyCLIPS |
|---|---|---|
| Media de los máximos | **230.00 °C** | **230.0 °C** |
| Centro de gravedad | **≈ 206.25 °C** | **≈ 206.20 °C** |

La diferencia mínima en el centroide se debe a que el hecho de entrada se representa como un singleton `PI` estrecho (no un impulso ideal), lo que produce α ≈ 0.5025 en lugar de exactamente 0.5. Los resultados **coinciden** a efectos prácticos del ejercicio.

## 6. Cómo reproducir la ejecución

```text
(clear)
(load "galletas_conocimiento.clp")
(load "galletas_hechos.clp")
(reset)
(run)
```

Captura de consola:

![Captura de la ejecución en FuzzyCLIPS](captura_ejecucion.png)
