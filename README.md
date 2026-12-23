# MINDOX — Realms of Adventure

Videojuego 3D de aventura, exploración, personalización y minijuegos cooperativos/competitivos desarrollado en **Godot 4.8** (`Mobile` renderer) con modelos 3D hechos en **Blender 5.3** y soporte multijugador con **Nakama**.

---

## Requisitos

- **Godot Engine 4.8** (stable)
- **Blender 5.3** (opcional, para editar modelos 3D `.glb` / `.blend`)
- **Docker / Nakama Server** (opcional, solo para pruebas multijugador; ver [`documentation/multiplayer_nakama.md`](documentation/multiplayer_nakama.md))
- **Android Build Template / SDK** (para exportar APK/AAB)

---

## Cómo ejecutar el proyecto

1. Clona el repositorio.
2. Abre **Godot 4.8** → **Importar** → selecciona `project.godot`.
3. Espera a que termine la importación de recursos (`.godot/` se genera localmente y está en `.gitignore`).
4. Pulsa **F5** para iniciar desde `res://scenes/menus/main_menu.tscn`.

> **Resolución base:** `1280×720` (`canvas_items`, `expand`), diseñado para PC y **Android horizontal**.

---

## Estructura del proyecto

```text
mindox/
├── addons/                  # Complemento Nakama
├── assets/
│   ├── accessories/         # Accesorios 3D
│   ├── animations/          # Animaciones
│   ├── audio/               # Música (bgm_adventure.wav) y SFX
│   ├── backpacks/           # Mochilas 3D
│   ├── characters/          # Personajes 3D (humanos y animales humanizados)
│   ├── clothing/            # Ropa y calzado
│   ├── effects/             # Efectos visuales
│   ├── environments/        # Islas celestiales, mundo del menú y Hub
│   ├── materials/           # Materiales reutilizables (.tres)
│   ├── models/              # Modelos varios
│   ├── professions/         # Recursos de profesiones
│   ├── shaders/             # Shaders (cielo aurora, agua turquesa, etc.)
│   ├── textures/            # Texturas
│   ├── thumbnails/          # Miniaturas 3D reales del catálogo
│   └── ui/                  # Piezas ornamentales de UI («Islas Celestiales»)
├── documentation/           # Notas técnicas (Nakama y plan de transformación)
├── networking/              # Scripts de red locales (server excluido en Git)
├── scenes/
│   ├── customization/       # catalog_item_card.tscn, character_preview_stage.tscn
│   ├── environments/        # nexus_arena.tscn (MINDOX HUB)
│   ├── lobby/               # lobby_menu.tscn
│   ├── main/                # test_playground.tscn
│   ├── menus/               # main_menu, auth, customize, mode_select, profile, settings, team_select
│   ├── minigames/           # 8 minijuegos (ver tabla abajo)
│   ├── player/              # player.tscn, remote_player.tscn
│   ├── ui/                  # game_hud.tscn (incluye pausa ☰), touch_controls.tscn
│   └── worlds/              # bosque_eldoria.tscn, islas_celestiales.tscn
├── scripts/                 # Código GDScript espejo de scenes/
└── ui/                      # Tema global (mindox_theme.tres)
```

---

## Autoloads (Singletons)

Definidos en `project.godot`:

| Nombre | Script | Función |
| :--- | :--- | :--- |
| `Nakama` | `addons/com.heroiclabs.nakama/Nakama.gd` | SDK base de Nakama |
| `GameState` | `scripts/systems/game_state.gd` | Monedas, guardado local, volumen, sensibilidad |
| `AudioManager` | `scripts/systems/audio_manager.gd` | Música de fondo y efectos SFX globales |
| `MissionManager` | `scripts/systems/mission_manager.gd` | Misiones, modos y puntaje de sesión |
| `NakamaManager` | `scripts/multiplayer/nakama_manager.gd` | Sesión, salas y sincronización de jugadores |

---

## Escenas principales y minijuegos

- **MINDOX HUB (Arena Central):** `res://scenes/environments/nexus_arena.tscn` — isla celestial flotante con plaza central, foso turquesa, 4 puentes, 4 terminales de cristal y 8 portales.
- **Mundos explorables:**
  - `res://scenes/worlds/bosque_eldoria.tscn`
  - `res://scenes/worlds/islas_celestiales.tscn`
- **Minijuegos conectados desde los portales del Hub:**

| Minijuego | Escena |
| :--- | :--- |
| Carrera Fantástica | `res://scenes/minigames/neon_race/neon_race.tscn` |
| Prueba Mental | `res://scenes/minigames/mind_test/mind_test.tscn` |
| Circuitos Antiguos | `res://scenes/minigames/core_hack/core_hack.tscn` |
| Baldosas Celestiales | `res://scenes/minigames/sky_tiles/sky_tiles.tscn` |
| Caza de Cristales | `res://scenes/minigames/crystal_dash/crystal_dash.tscn` |
| Losas de Runas 3D | `res://scenes/minigames/rune_arena/rune_arena.tscn` |
| Constructor de Puentes | `res://scenes/minigames/bridge_rescue/bridge_rescue.tscn` |
| Orbes Mágicos | `res://scenes/minigames/orb_target/orb_target.tscn` |

---

## HUD y menú de pausa (`☰`)

El HUD compartido (`scenes/ui/game_hud.tscn` + `scripts/ui/game_hud.gd`) incluye en la esquina superior derecha el botón **`☰`** con:
- **Pausa real** del árbol de escenas (`process_mode = 3`).
- **Reanudar**, **Volver a jugar** (reinicia la escena), **Salir a la Arena** (`nexus_arena.tscn`) y **Menú Principal**.
- **Silenciar/Activar sonido** y sliders en tiempo real de **Música** y **Efectos**.

---

## Trabajo en equipo

Consulta [`EQUIPO_TAREAS.md`](EQUIPO_TAREAS.md) para la división de módulos, tareas pendientes, correcciones asignadas a cada integrante y reglas de Git para evitar conflictos.
