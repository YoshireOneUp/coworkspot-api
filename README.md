# CoWorkSpot API — Evaluación Unidad III

API REST desarrollada con **Next.js (App Router)**, **TypeORM** y el driver **oracledb** (modo thin) conectada a **Oracle Autonomous Database** mediante túnel **WireGuard VPN** y **Wallet (mTLS)**.

- **Materia:** Bases de Datos en la Nube (LITIID001-C3)
- **Universidad:** Universidad Tecnológica de Querétaro (UTEQ)

- Integrantes:
-- Carrillo Basaldua Justin Rafael
-- Cabrera Morales David Alejandro
-- Pacheco Andrade Yosafat

---

## Arquitectura del Proyecto

    coworkspot-api/
    ├── sql/                                # Scripts DDL y DML de Oracle (Unidad I y II)
    ├── src/
    │   ├── app/
    │   │   └── api/
    │   │       ├── test-db/                # Endpoint de verificación de conexión Oracle
    │   │       ├── usuarios/               # CRUD completo (GET, GET/:id, POST, PUT/:id, DELETE/:id)
    │   │       ├── sedes/                  # CRUD completo
    │   │       ├── espacios/               # CRUD completo
    │   │       ├── membresias/             # CRUD completo
    │   │       ├── reservaciones/          # CRUD completo
    │   │       └── reportes/               # 5 endpoints con consultas INNER JOIN
    │   │           ├── reservaciones/
    │   │           ├── espacios/
    │   │           ├── usuarios/
    │   │           ├── sedes/
    │   │           └── suscripciones/
    │   ├── entities/                       # Entidades TypeORM mapeadas a tablas Oracle
    │   ├── services/                       # Lógica de negocio y consultas INNER JOIN
    │   ├── mappers/                        # Transformación Entidad -> DTO de respuesta
    │   ├── lib/
    │   │   └── database.ts                 # Configuración de DataSource (TypeORM + Wallet)
    │   └── tests/
    │       └── reportes.service.test.ts    # Suite de pruebas automatizadas con Vitest
    ├── .env.example                        # Plantilla de variables de entorno
    ├── .gitignore                          # Excluye .env*, wallet/ y node_modules/
    ├── package.json
    ├── tsconfig.json
    └── vitest.config.ts

---

## Requisitos Previos

1. **Node.js** v20 o superior.
2. **Cliente WireGuard** configurado con el túnel VPN de la asignatura.
3. **Wallet de Oracle Autonomous Database** descomprimida localmente (nunca incluida en el repositorio).

---

## Instalación y Configuración

### 1. Clonar el repositorio e instalar dependencias
```bash
git clone https://github.com/YoshireOneUp/coworkspot-api
cd coworkspot-api
npm install
```

### 2. Activar la VPN
Abre **WireGuard** y activa el túnel correspondiente a la instancia de Oracle Cloud Infrastructure antes de iniciar el servidor.

### 3. Configurar la Wallet de Oracle
Crea una carpeta `wallet/` en la raíz del proyecto y coloca dentro los archivos descomprimidos de tu wallet (`cwallet.sso`, `ewallet.p12`, `tnsnames.ora`, `sqlnet.ora`, etc.).

### 4. Configurar variables de entorno
Copia el archivo `.env.example` a `.env.local` y completa tus credenciales:

```bash
cp .env.example .env.local
```

Contenido de referencia (`.env.local`):
```env
DB_USER=ADMIN
DB_PASSWORD=TU_PASSWORD_ORACLE
DB_CONNECT_STRING=vphatdmz1l313h8c_high
TNS_ADMIN=./wallet
DB_WALLET_LOCATION=./wallet
DB_WALLET_PASSWORD=TU_PASSWORD_WALLET
PORT=3000
```

> **Nota:** `synchronize` está configurado estrictamente en `false` en `src/lib/database.ts` para preservar el esquema existente en Oracle.

---

## Ejecución y Pruebas

### Iniciar servidor en modo desarrollo
```bash
npm run dev
```
La API estará disponible en `http://localhost:3000`.

### Ejecutar pruebas automatizadas (Vitest)
```bash
npm test
```
Ejecuta las 10 pruebas unitarias (5 casos de éxito y 5 casos de error) sobre los servicios con consultas `INNER JOIN`.

---

## Endpoints Disponibles

### Verificación de Conexión
| Método | Ruta | Descripción |
| :--- | :--- | :--- |
| `GET` | `/api/test-db` | Verifica la conexión activa con Oracle Autonomous Database. |

### Operaciones CRUD (5 Tablas)
Cada uno de los siguientes recursos implementa los 5 métodos HTTP (`GET` lista, `GET /:id`, `POST`, `PUT /:id`, `DELETE /:id`):
- `/api/usuarios` y `/api/usuarios/[id]`
- `/api/sedes` y `/api/sedes/[id]`
- `/api/espacios` y `/api/espacios/[id]`
- `/api/membresias` y `/api/membresias/[id]`
- `/api/reservaciones` y `/api/reservaciones/[id]`

### Consultas Relacionales (`INNER JOIN` + Mappers)
| Método | Ruta | Tablas Combinadas |
| :--- | :--- | :--- |
| `GET` | `/api/reportes/reservaciones` | `RESERVACIONES`, `USUARIOS`, `ESPACIOS`, `SEDES`, `ESTADOS_RESERVACION` |
| `GET` | `/api/reportes/espacios` | `ESPACIOS`, `SEDES`, `TIPOS_ESPACIO` |
| `GET` | `/api/reportes/usuarios` | `USUARIOS`, `TIPOS_USUARIO` |
| `GET` | `/api/reportes/sedes` | `SEDES`, `DIRECCIONES` |
| `GET` | `/api/reportes/suscripciones` | `SUSCRIPCIONES`, `USUARIOS`, `MEMBRESIAS` |