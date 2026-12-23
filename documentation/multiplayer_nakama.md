# Arquitectura Multijugador de MINDOX (Nakama + PostgreSQL)

## 1. Componentes del Servidor
- **PostgreSQL (`mindox_postgres`)**: Base de datos relacional persistente. Almacena cuentas de usuario (contraseñas cifradas con bcrypt por Nakama), perfiles, estadísticas, amigos e historial.
- **Nakama (`mindox_nakama`)**: Servidor multijugador en tiempo real. Gestiona autenticación, salas/partidas (WebSockets), emparejamiento, sincronización de apariencia (`OP_PLAYER_APPEARANCE`), **propuestas de minijuegos (`OP_MINIGAME_VOTE`)** y **chat en tiempo real efímero (`OP_CHAT_MESSAGE`)**.
- **Caddy (`mindox_caddy`, producción)**: Proxy inverso HTTPS/WSS automático con certificado Let's Encrypt gratis.

## 2. Puertos locales de desarrollo (`docker-compose.yml`)
- `7350`: API HTTP / WebSocket para clientes Godot (Windows y Android en red local).
- `7351`: Consola de administración web de Nakama (`http://127.0.0.1:7351`).
- `7349`: gRPC interno.
- `5433` (host) → `5432` (contenedor): PostgreSQL.

## 3. Chat en tiempo real efímero (0 bytes en BD)
- Los mensajes se envían como paquetes de sala (`OP_CHAT_MESSAGE := 7`) por WebSocket.
- **No se guardan en PostgreSQL ni en disco.** Cada cliente conserva en RAM únicamente los últimos 30 mensajes (`MAX_CHAT_HISTORY := 30`), con límite de 140 caracteres y cooldown de `0.8 s`.
- Al salir de la sala (`leave_room`), desconectarse o cerrar el juego, el chat se borra por completo.

## 4. Despliegue GRATIS 24/7 — Oracle Cloud Always Free (Opción B)
1. **Crear VM gratuita:** En Oracle Cloud → *Compute → Instances → Create Instance*, elige imagen **Ubuntu 24.04**, shape **VM.Standard.A1.Flex (ARM, Always Free)** (ej. 1–2 OCPU, 6–12 GB RAM).
2. **Abrir puertos en Oracle (Security List / Ingress Rules) y en Ubuntu (`ufw`):**
   - `TCP 80` y `TCP 443` (HTTPS/WSS con Caddy).
   - **No** abras `7351` (consola admin) ni `5432` (Postgres) a Internet.
3. **Dominio gratis:** Crea un subdominio en [DuckDNS](https://www.duckdns.org) (ej. `mindox-juego.duckdns.org`) apuntando a la IP pública de la VM.
4. **Instalar Docker y subir la carpeta `networking/`:**
   ```bash
   curl -fsSL https://get.docker.com | sh
   sudo usermod -aG docker $USER
   # Sube networking/docker-compose.prod.yml y networking/Caddyfile a ~/mindox-net/
   cd ~/mindox-net
   ```
5. **Crear archivo `.env` (NO subirlo a Git):**
   ```env
   MINDOX_DOMAIN=mindox-juego.duckdns.org
   POSTGRES_PASSWORD=cambia_esta_clave_segura
   NAKAMA_SERVER_KEY=cambia_esta_socket_key
   NAKAMA_CONSOLE_USER=admin
   NAKAMA_CONSOLE_PASS=cambia_esta_clave_admin
   ```
6. **Levantar el servidor 24/7:**
   ```bash
   docker compose -f docker-compose.prod.yml up -d
   ```
7. **Conectar desde Godot:**
   - En la pantalla de login (`Servidor:`), escribe `https://mindox-juego.duckdns.org`.
   - Cambia `DEFAULT_SERVER_KEY` en `scripts/multiplayer/nakama_manager.gd` para que coincida con tu `NAKAMA_SERVER_KEY`.

## 5. Reglas de Seguridad
- **Nunca** almacenar contraseñas en texto plano ni subir `.env` a Git.
- **Nunca** incluir contraseñas de PostgreSQL ni la clave de consola admin en scripts de Godot.
- Para pruebas locales rápidas sin VM sigue estando disponible `networking/start_nakama.ps1` + `networking/start_tunnel.ps1`.
