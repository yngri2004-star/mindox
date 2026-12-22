# Arquitectura Multijugador de MINDOX (Nakama + PostgreSQL)

## 1. Componentes del Servidor
- **PostgreSQL (`mindox_postgres`)**: Base de datos relacional persistente. Almacena cuentas de usuario (contraseñas cifradas con bcrypt por Nakama), perfiles, estadísticas, amigos, historial de partidas y colecciones de almacenamiento.
- **Nakama (`mindox_nakama`)**: Servidor multijugador en tiempo real. Gestiona autenticación, salas/partidas en tiempo real (WebSockets), emparejamiento, amigos y validación de estado.

## 2. Puertos locales de desarrollo
- `7350`: API HTTP / WebSocket para clientes Godot (Windows y Android en red local).
- `7351`: Consola de administración web de Nakama (`http://127.0.0.1:7351`, usuario por defecto en desarrollo: `admin`, contraseña: `password`).
- `7349`: gRPC interno.
- `5432`: PostgreSQL.

## 3. Reglas de Seguridad
- **Nunca** almacenar contraseñas en texto plano: Nakama gestiona el registro y login mediante correo/contraseña o ID de dispositivo usando hash seguro y tokens JWT de sesión.
- **Nunca** incluir claves privadas de servidor, contraseñas de PostgreSQL ni la clave de consola dentro de scripts de Godot. El cliente Godot solo conoce la clave pública de socket (`defaultkey` en desarrollo local, que debe cambiarse por una clave de entorno en producción).
- Las puntuaciones y resultados finales se validarán del lado del servidor antes de persistirse en el almacenamiento de Nakama/PostgreSQL.
