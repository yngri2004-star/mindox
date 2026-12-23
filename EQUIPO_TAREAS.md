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
- [x] **Pulir MINDOX HUB (`nexus_arena.tscn` + `hub_plaza_decor.glb`):**
  - Revisar en juego que ningún árbol, farola o cristal estorbe la cámara al iniciar ni frente a los 8 portales (corredor sur despejado + límite circular `r = 21.8` + colisiones AABB en 7 troncos, 8 farolas y 18 cristales).
  - Ajustar altura/escala de los letreros `Label3D` y cristales flotantes sobre los portales.
  - Agregar más detalle orgánico en la isla (arbustos, rocas con musgo, cascada lateral animada).
- [~] **Personajes 3D en Blender 5.3:**
  - [ ] Mejorar calidad visual final de `human_male`, `human_female` y `fox_adventurer` (proporciones, rostro, manos, pelaje).
  - [x] Crear nuevas especies humanizadas (`wolf_explorer`, `cat_traveler`, `rabbit_adventurer`) con esqueleto compatible (`FoxRig`), las 6 animaciones (`idle`, `walk`, `run`, `jump`, `fall`, `celebrate`) y miniaturas 3D reales en pose `idle`.
- [x] **Ajuste de prendas, calzado y mochilas:**
  - [x] Miniaturas 3D reales de las 3 especies nuevas en `assets/thumbnails/animals/`.
  - [x] Compatibilidad de accesorios entre humanos y animales (`fox`, `wolf`, `cat`, `rabbit`) en `character_appearance.gd`.
- [x] **Mundos explorables:**
  - [x] Estética «Islas Celestiales» y shader `waterfall_turquoise.gdshader` aplicados a `scenes/worlds/bosque_eldoria.tscn` y `scenes/worlds/islas_celestiales.tscn`.

### Correcciones pendientes (Integrante A)
- [x] Verificar en `customize_menu.tscn` / `catalog_item_card.gd` que las tarjetas no recorten miniaturas ni desborden texto (`clip_text`, ellipsis y `STRETCH_KEEP_ASPECT_CENTERED`).
- [x] Revisar que los pies del personaje apoyen en los 4 puentes y en la plaza central de `nexus_arena.tscn` y que no pueda salirse de la isla circular ni traspasar objetos.
- [ ] Confirmar visualmente en F5 que las mochilas queden pegadas a la espalda en todas las especies (humanos y 4 animales) durante `idle`, `walk`, `run` y `jump`.
- [x] Reutilizar instancias de `StandardMaterial3D` mediante caché en `character_appearance.gd` para fluidez en Android.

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
  - [x] `sky_tiles`: ronda y cuenta regresiva en vivo, dificultad progresiva, SFX y banner de reinicio.
  - [x] `crystal_dash`: contador de cristales, temporizador en vivo, bono `RECOLECTOR` y SFX.
  - [x] `rune_arena`: símbolos 3D + HUD, dificultad progresiva (mezcla + encogimiento), estrella de bono, sync Nakama y panel `¡CAÍSTE!` con reintentar.
  - [x] `bridge_rescue`: bonus real de profesiones (`CONSTRUCTOR`/`RECOLECTOR`) y SFX.
  - [x] `orb_target`: combo, pulso visual, bono de ciclo completo y temporizador en vivo.
- [x] **Pulir los 3 minijuegos clásicos (`neon_race`, `mind_test`, `core_hack`):**
  - Revisar que todos recompensen monedas en `GameState` y puntaje en `MissionManager`, y tengan portal de regreso al Hub.
- [~] **Multijugador con Nakama:**
  - [x] Sincronización compacta de apariencia (`OP_PLAYER_APPEARANCE` + `OP_PLAYER_META`) hacia `remote_player.tscn` sin enviar modelos 3D por red (incluye `human_male`, `human_female`, `fox`, `wolf`, `cat`, `rabbit`).
  - [ ] Probar entrada/salida de sala desde `lobby_menu.tscn` con 2 clientes simultáneos.
- [x] **Menú de pausa `☰` y controles táctiles Android:**
  - [x] Menú `☰` implementado en `game_hud.tscn` / `game_hud.gd` (`Reanudar`, `Volver a jugar`, `Salir a la Arena`, `Menú Principal`, `Sonido` y sliders).
  - [x] `touch_controls.tscn` se oculta automáticamente cuando `PauseOverlay` está abierto (sin activarse en PC).
- [ ] **Exportación Android:**
  - Configurar y documentar la exportación APK de prueba (`export_presets.cfg`), verificando FPS y tamaño de build.

### Correcciones pendientes (Integrante B)
- [x] Verificar que **ningún minijuego** use métodos inexistentes de `MissionManager` o `GameState`.
- [x] Confirmar que `AudioManager` y los sliders del menú `☰` usen `GameState.apply_audio_settings()` + `/root/AudioManager` y guarden en `GameState.save_data()`.
- [x] Comprobar que al cambiar de escena desde un minijuego (`Volver a jugar` / `Salir a la Arena` / `Menú Principal`) `get_tree().paused` **siempre vuelva a `false`**.
- [x] Mensajes de `Misión:` y `Objetivo:` en `game_hud.tscn` con `autowrap_mode = 2` (pendiente validar visualmente en dispositivo Android real).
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
