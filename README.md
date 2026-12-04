<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="icon.svg">
  <img src="icon.svg" width="150" alt="Escape Room 2D">
</picture>

# 🩸 Escape Room 2D

## *Sinfonía de Sangre y Nieve*

**Una aventura gótica de acertijos, llaves ocultas y nieve eterna.**

[![Godot 4.7](https://img.shields.io/badge/Godot-4.7-478CBF?style=for-the-badge&logo=godotengine&logoColor=white)](https://godotengine.org/)
[![GDScript](https://img.shields.io/badge/GDScript-355570?style=for-the-badge&logo=godotengine&logoColor=white)](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_basics.html)
[![PC](https://img.shields.io/badge/Plataforma-PC-8E44AD?style=for-the-badge)](#-ejecucion)

</div>

> *Las puertas se cierran tras ti.  
> Cada susurro es una pista. Cada segundo cuenta.*

---

## 🌌 La historia

La mansión ha despertado.

Recorre sus cuatro escenarios, encuentra objetos perdidos, descifra códigos antiguos y combina fragmentos misteriosos antes de que el temporizador llegue a cero. Solo la llave final podrá liberarte de la **Sinfonía de Sangre y Nieve**.

---

## 🖤 Características

<table>
  <tr>
    <td width="50%">

### 🗝️ Colecciona

Busca piezas ocultas, llaves y fragmentos repartidos por cada escenario.

### 🧩 Combina

Las recetas correctas se unen automáticamente dentro del inventario.

### ⏱️ Sobrevive

Cada nivel posee su propio reloj y su propio límite de tiempo.

</td>
<td width="50%">

### 🎧 Escucha

Activa el Modo Concentración para revelar pistas imposibles de ver.

### ❄️ Resiste

La nieve afecta el movimiento y convierte cada paso en un desafío.

### 🔐 Descifra

Resuelve acertijos, introduce códigos y abre las puertas de la mansión.

</td>
  </tr>
</table>

---

## 🗺️ Expedición por la mansión

| | Nivel | Escenario | Desafío | Tiempo |
|:-:|:-:|---|---|:-:|
| 🩸 | **I** | Gran Vestíbulo Vampírico | Reunir las mitades de la llave | `3:00` |
| 🌨️ | **II** | Jardín Nevado — Día | Ordenar las flores congeladas | `3:30` |
| 🎹 | **III** | Galería Carmesí | Resolver el acorde musical | `4:00` |
| 🌙 | **IV** | Jardín Nevado — Noche | Forjar la llave de escape | `4:30` |

---

## 🎮 Controles

<div align="center">

| Acción | Control |
|:---|:---:|
| Mover al explorador | `W` `A` `S` `D` · Flechas |
| Interactuar o examinar | `E` · `Espacio` |
| Modo Concentración | `Q` |
| Leer objetivos | Botón **Objetivos** |
| Introducir una clave | Panel numérico |

</div>

---

## 🚀 Ejecución

### Requisitos

- <a href="https://godotengine.org/download/">Godot Engine 4.7</a> o una versión compatible
- Git, si vas a clonar el proyecto

### Obtener el proyecto

```bash
git clone <URL-DEL-REPOSITORIO>
cd juego-2d
```

Luego:

1. Abre **Godot Engine**.
2. Selecciona **Importar**.
3. Busca el archivo `project.godot`.
4. Pulsa **Ejecutar proyecto** con `F5` o `F6`.
5. En el menú principal, selecciona **Jugar**.

<details>
<summary><strong>📦 Exportar una versión jugable para Windows</strong></summary>

1. Abre el proyecto en Godot.
2. Ve a **Proyecto → Exportar**.
3. Instala la plantilla de exportación de Windows.
4. Añade un preset de exportación.
5. Selecciona el archivo de salida y haz clic en **Exportar proyecto**.

</details>

---

## 🧭 Guía rápida

```mermaid
flowchart LR
  A[📜 Leer misión] --> B[🔍 Explorar]
  B --> C[🎧 Revelar pistas]
  C --> D[🗝️ Obtener objetos]
  D --> E[🧩 Combinar piezas]
  E --> F[🔐 Abrir la salida]
  F --> G{¿Quedan niveles?}
  G -->|Sí| B
  G -->|No| H[🏆 ¡Escapar!]
```

1. Lee el pergamino para conocer tus objetivos.
2. Revisa cofres, señales, retratos y documentos.
3. Usa auriculares cerca de pistas ocultas.
4. Recoge llaves y objetos necesarios.
5. Resuelve las secuencias y combina las piezas.
6. Lleva la llave correcta a la puerta.
7. Introduce el código para avanzar.

---

## 🧱 Arquitectura del proyecto

```text
juego-2d
│
├── 📄 project.godot
├── 🖼️ icon.svg
│
├── 📂 scenes
│   ├── menu_principal.tscn
│   ├── pantalla_final.tscn
│   ├── entidades/
│   ├── niveles/
│   └── ui/
│
└── 📂 scripts
    ├── autoload/
    ├── entidades/
    ├── niveles/
    └── ui/
```

| Archivo / Sistema | Responsabilidad |
|---|---|
| `GameManager` | Inventario, tiempo, combinaciones y transiciones |
| `Jugador` | Movimiento, nieve, interacción y auriculares |
| `ControladorNivel` | Secuencias, objetivos y recompensas |
| `PuertaSalida` | Validación de llaves y códigos |
| `HUD` | Nivel, reloj, mensajes e inventario |
| `PergaminoObjetivo` | Objetivos de cada escenario |

---

## 🛠️ Crear un nuevo nivel

<details>
<summary><strong>Ver pasos de desarrollo</strong></summary>

1. Duplica una escena existente dentro de `scenes/niveles/`.
2. Cambia el `numero_nivel` y la introducción del controlador.
3. Configura objetos, pistas, secuencias y puertas.
4. Define una llave y un código de salida.
5. Añade la escena a `ESCENAS_NIVELES` en `game_manager.gd`.
6. Ejecuta el proyecto y prueba el recorrido completo.

</details>

---

## 🤝 Contribuir

Las contribuciones son bienvenidas.

```bash
# 1. Crea tu rama
git switch -c feature/nueva-mecanica

# 2. Realiza y prueba tus cambios

# 3. Guarda los cambios
git add .
git commit -m "Agrega nueva mecánica"

# 4. Envía tu rama
git push origin feature/nueva-mecanica
```

---

<div align="center">

### 🩸 La mansión espera tu respuesta.

**Godot Engine · GDScript · 2D**

<sub>Hecho con misterio, sangre y mucha nieve.</sub>

</div>
