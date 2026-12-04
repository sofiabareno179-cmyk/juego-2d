<div align="center">

<img src="icon.svg" width="130" alt="Escape Room 2D">

# 🩸 Escape Room 2D
### *Sinfonía de Sangre y Nieve*

**Una aventura gótica de acertijos, llaves ocultas y nieve eterna.**

[![Godot 4.7](https://img.shields.io/badge/Godot-4.7-478CBF?style=for-the-badge&logo=godotengine&logoColor=white)](https://godotengine.org/)
[![GDScript](https://img.shields.io/badge/GDScript-355570?style=for-the-badge&logo=godotengine&logoColor=white)](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_basics.html)
[![Plataforma](https://img.shields.io/badge/Plataforma-PC-8E44AD?style=for-the-badge)](#-ejecución)

*Cuatro escenarios. Un misterio. ¿Lograrás escapar antes de que se agote el tiempo?*

</div>

---

> **🌌 La mansión ha despertado.**  
> Las puertas se cierran tras de ti. Cada susurro es una pista y cada segundo cuenta.

Explora sus cuatro escenarios, encuentra objetos perdidos, descifra códigos antiguos y combina fragmentos misteriosos. Solo la llave final podrá liberarte de la **Sinfonía de Sangre y Nieve**.

## 🖤 Una aventura llena de misterio

| 🗝️ **Colecciona** | 🧩 **Combina** | ⏱️ **Sobrevive** |
|:---|:---|:---|
| Busca piezas ocultas, llaves y fragmentos repartidos por cada escenario. | Las recetas correctas se unen automáticamente dentro del inventario. | Cada nivel tiene su propio reloj y límite de tiempo. |
| 🎧 **Escucha** | ❄️ **Resiste** | 🔐 **Descifra** |
| Activa el Modo Concentración para revelar pistas imposibles de ver. | La nieve afecta el movimiento y convierte cada paso en un desafío. | Resuelve acertijos, introduce códigos y abre las puertas de la mansión. |

## 🗺️ Expedición por la mansión

|  | Nivel | Escenario | Desafío | Tiempo |
|:---:|:---:|:---|:---|:---:|
| 🩸 | **I** | Gran Vestíbulo Vampírico | Reunir las mitades de la llave | `3:00` |
| 🌨️ | **II** | Jardín Nevado — Día | Ordenar las flores congeladas | `3:30` |
| 🎹 | **III** | Galería Carmesí | Resolver el acorde musical | `4:00` |
| 🌙 | **IV** | Jardín Nevado — Noche | Forjar la llave de escape | `4:30` |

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

## 🚀 Empieza a jugar

### Requisitos

- [Godot Engine 4.7](https://godotengine.org/download/) o una versión compatible
- Git, si vas a clonar el proyecto

### Instalación

```bash
git clone <URL-DEL-REPOSITORIO>
cd juego-2d
```

Abre Godot, selecciona **Importar** y busca `project.godot`. Cuando termine la importación, ejecuta el proyecto con `F5` o `F6` y selecciona **Jugar** en el menú principal.

## 🧭 Tu misión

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
6. Lleva la llave correcta a la puerta e introduce el código para avanzar.

## 🧱 Dentro del proyecto

```text
juego-2d
├── project.godot
├── icon.svg
├── scenes/
│   ├── menu_principal.tscn
│   ├── pantalla_final.tscn
│   ├── entidades/
│   ├── niveles/
│   └── ui/
└── scripts/
    ├── autoload/
    ├── entidades/
    ├── niveles/
    └── ui/
```

| Sistema | Qué hace |
|:---|:---|
| `GameManager` | Gestiona inventario, tiempo, combinaciones y transiciones. |
| `Jugador` | Controla movimiento, nieve, interacción y auriculares. |
| `ControladorNivel` | Administra secuencias, objetivos y recompensas. |
| `PuertaSalida` | Valida llaves y códigos. |
| `HUD` | Muestra nivel, reloj, mensajes e inventario. |
| `PergaminoObjetivo` | Presenta los objetivos de cada escenario. |

---

<div align="center">

### 🩸 La mansión espera tu respuesta.

**Godot Engine · GDScript · 2D**

<sub>Hecho con misterio, sangre y mucha nieve.</sub>

</div>
