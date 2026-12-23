# División de Tareas del Equipo — MINDOX

Este documento divide el trabajo entre **Integrante A** (tú) e **Integrante B** (tu compañero) para avanzar en paralelo **sin pisarse las mismas escenas `.tscn` ni scripts `.gd`**.

---

## Reglas de Git y coordinación

1. **Nunca trabajen directamente sobre `main`.** Cada uno crea una rama propia por tarea:
   - Integrante A: `feat/hub-visual`, `fix/mochila-ajuste`, `feat/animales-blender`, etc.
   - Integrante B: `feat/minijuegos-coop`, `fix/ui-pausa-android`, `feat/nakama-sync`, etc.
2. **Propiedad de archivos:** antes de editar un archivo que pertenezca al área del otro integrante, avisen por chat para evitar conflictos de merge (especialmente en archivos `.tscn` y `.tres`).
3. **Respeten `.gitignore`:** no suban `.godot/`, `backups/`, `*.bak`, `*.blend1`, `*.apk`, `*.log` ni credenciales de Nakama.
4. **Prueba mínima antes de hacer merge:** abrir la escena modificada en Godot 4.8, pulsar **F5**, verificar **0 errores** en la pestaña de Depuración y que funcione el botón **`☰`**.

---

## Integrante A — Arte 3D, Personajes, Hub y Personalización

### Archivos principales bajo su responsabilidad
- `assets/characters/`, `assets/clothing/`, `assets/backpacks/`, `assets/accessories/`, `assets/thumbnails/`
- `assets/environments/hub_world/`, `assets/environments/celestial_world/`, `assets/environments/main_menu_world/`
- `scenes/environments/nexus_arena.tscn` y `scripts/game/nexus_arena.gd`
- `scenes/menus/customize_menu.tscn` y `scripts/ui/customize_menu.gd`
- `scenes/customization/catalog_item_card.tscn` y `scripts/customization/catalog_item_card.gd`
- `scripts/customization/character_appearance.gd` y `scripts/customization/character_preview_stage.gd`
- `scenes/player/player.tscn` y `scripts/player/player.gd`

### Tareas por hacer
- [ ] **Pulir MINDOX HUB (`nexus_arena.tscn` + `hub_plaza_decor.glb`):**
  - Revisar en juego que ningún árbol, farola o cristal estorbe la cámara al iniciar ni frente a los 8 portales.
  - Ajustar altura/escala de los letreros `Label3D` y cristales flotantes sobre los portales.
  - Agregar más detalle orgánico en la isla (arbustos, rocas con musgo, cascada lateral).
- [ ] **Personajes 3D en Blender 5.3:**
  - Mejorar calidad visual de `human_male`, `human_female` y `fox_adventurer` (proporciones, rostro, manos, pelaje).
  - Preparar nuevas especies humanizadas (ej. lobo explorador, gato viajero, conejo aventurero) con esqueletos compatibles y las 6 animaciones (`idle`, `walk`, `run`, `jump`, `fall`, `celebrate`).
- [ ] **Ajuste de prendas, calzado y mochilas:**
  - Regenerar miniaturas 3D reales en `assets/thumbnails/` cuando se modifique cualquier modelo o textura.
  - Confirmar compatibilidad de accesorios entre especies (especialmente gafas, sombreros y mochilas).
- [ ] **Mundos explorables:**
  - Aplicar la estética «Islas Celestiales» a `scenes/worlds/bosque_eldoria.tscn` y `scenes/worlds/islas_celestiales.tscn`.

### Correcciones pendientes (Integrante A)
- [ ] Verificar en `customize_menu.tscn` que **ninguna tarjeta** recorte miniaturas ni desborde texto en resoluciones Android horizontales (16:9 y 20:9).
- [ ] Revisar que los pies del personaje apoyen **sin flotar ni hundirse** en los 4 puentes y en la plaza central de `nexus_arena.tscn`.
- [ ] Confirmar que las mochilas queden pegadas a la espalda en todas las especies (humanos y zorro) durante `idle`, `walk`, `run` y `jump`.
- [ ] Corregir cualquier `StandardMaterial3D` duplicado o texturas demasiado grandes en `assets/` para mantener fluidez en Android.

---

## Integrante B — Minijuegos, HUD, Multijugador, Tienda y Android

### Archivos principales bajo su responsabilidad
- `scenes/minigames/` y `scripts/minigames/` (los 8 minijuegos)
- `scenes/ui/game_hud.tscn` y `scripts/ui/game_hud.gd`
- `scenes/ui/touch_controls.tscn`, `scripts/ui/touch_controls.gd`, `scripts/ui/virtual_joystick.gd`
- `scenes/menus/` (`main_menu`, `auth_menu`, `mode_select_menu`, `profile_menu`, `settings_menu`, `team_select_menu`) **excepto** `customize_menu`
- `scenes/lobby/lobby_menu.tscn` y `scripts/ui/lobby_menu.gd`
- `scripts/multiplayer/nakama_manager.gd`, `scripts/multiplayer/remote_players_spawner.gd` y `scenes/player/remote_player.tscn`
- `scripts/systems/mission_manager.gd`, `scripts/systems/audio_manager.gd`, `scripts/systems/game_state.gd`
- `scripts/shop/shop_catalog.gd`, `scripts/professions/profession_catalog.gd`
- `export_presets.cfg`

### Tareas por hacer
- [x] **Completar y equilibrar los 5 minijuegos nuevos:**
  - `sky_tiles`: agregar contador visible de ronda y pantalla/mensaje de victoria o récord antes de volver al Hub.
  - `crystal_dash`: añadir temporizador, obstáculos/plataformas móviles y recompensas claras.
  - `rune_arena`: verificar que la secuencia de símbolos sea clara en pantalla y en el mundo 3D.
  - `bridge_rescue`: conectar habilidades de profesiones (ej. Constructor activa puentes más rápido, Recolector carga más materiales).
  - `orb_target`: mejorar feedback visual/sonoro al acertar orbes en orden.
- [x] **Pulir los 3 minijuegos clásicos (`neon_race`, `mind_test`, `core_hack`):**
  - Revisar que todos recompensen monedas en `GameState` y puntaje en `MissionManager`, y tengan portal de regreso al Hub.
- [ ] **Multijugador con Nakama:**
  - [x] Sincronizar de forma compacta los datos de apariencia (`species`, ropa, colores, mochila, accesorios, profesión) hacia `remote_player.tscn` sin enviar modelos 3D por red.
  - [ ] Probar entrada/salida de sala desde `lobby_menu.tscn` con 2 clientes simultáneos.
- [ ] **Menú de pausa `☰` y controles táctiles Android:**
  - Probar en móvil real o emulador el menú `☰` (`Reanudar`, `Volver a jugar`, `Salir a la Arena`, `Menú Principal`, `Sonido` y sliders).
  - [x] Asegurar que `touch_controls.tscn` se oculte automáticamente cuando `PauseOverlay` está abierto.
- [ ] **Exportación Android:**
  - Configurar y documentar la exportación APK de prueba (`export_presets.cfg`), verificando FPS y tamaño de build.

### Correcciones pendientes (Integrante B)
- [x] Verificar que **ningún minijuego** use métodos inexistentes de `MissionManager` o `GameState` (revisar especialmente al completar rondas y al perder).
- [x] Confirmar que `AudioManager` y los sliders del menú `☰` guarden el volumen correctamente y no se reinicien al cambiar de escena.
- [x] Comprobar que al cambiar de escena desde un minijuego (`Volver a jugar` / `Salir a la Arena` / `Menú Principal`) `get_tree().paused` **siempre vuelva a `false`**.
- [x] Revisar que los mensajes de `Misión:` en `game_hud.tscn` no se corten en pantallas anchas o pequeñas de Android.
- [ ] Corregir la fuga de recursos menor reportada al cerrar (`2 ObjectDB instances were leaked at exit` / `1 resources still in use at exit`).

---

## Tareas compartidas (revisar juntos)

- [ ] Probar flujo completo en Android: **Menú Principal → Personalizar → MINDOX HUB → Minijuego → Pausa `☰` → Volver a Arena**.
- [ ] Revisar compatibilidad de archivos antiguos de guardado en `GameState` cuando se agreguen nuevas especies/accesorios.
- [ ] Actualizar `README.md` y este archivo `EQUIPO_TAREAS.md` al cerrar cada bloque de trabajo.
- [ ] Validar licencias y atribuciones de cualquier asset externo nuevo antes de hacer merge a `main`.

---

## Checklist rápido antes de abrir Pull Request

- [ ] Trabajé en una rama propia y no modifiqué archivos del otro integrante sin avisar.
- [ ] No incluí archivos ignorados (`.godot/`, `*.bak`, `*.blend1`, `backups/`, `*.log`, credenciales).
- [ ] Probé mi escena en Godot 4.8 con **0 errores** en consola.
- [ ] Describí en el PR qué cambié, qué escena probar y si afecta a guardado o multijugador.
