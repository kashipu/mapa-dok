# WordPress Multi-Ambiente con Docker y Dokploy

Infraestructura estandarizada para WordPress con soporte para 3 ambientes: **Local** (Docker Desktop/WSL2), **Dev** (Dokploy) y **Prod** (Dokploy).

---

## 📋 ARQUITECTURA

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│   LOCAL (WSL2)  │     │  DEV (Dokploy)  │     │ PROD (Dokploy)  │
├─────────────────┤     ├─────────────────┤     ├─────────────────┤
│ .env (activo)   │     │ Variables env   │     │ Variables env   │
│ .env.dev (ref)  │     │ desde Dokploy   │     │ desde Dokploy   │
│ .env.prod (ref) │     │ UI              │     │ UI              │
└─────────────────┘     └─────────────────┘     └─────────────────┘
         ↓                       ↓                       ↓
    docker-compose.yml (ÚNICO archivo para todos los ambientes)
```

**Principios clave:**
- ✅ Un solo `docker-compose.yml` agnóstico al ambiente
- ✅ Variables de entorno controlan el comportamiento
- ✅ Health checks previenen errores de timing
- ✅ WP_HOME/WP_SITEURL dinámicos evitan errores 500

---

## 🚀 INICIO RÁPIDO

### 1️⃣ CONFIGURACIÓN INICIAL (Primera vez)

```powershell
# 1. Clonar el repositorio
git clone <tu-repo> mapaalonso-dokploy
cd mapaalonso-dokploy

# 2. Crear archivo .env local (copia desde template)
.\switch-env.ps1 local

# 3. Editar .env y ajustar:
#    - DB_ROOT_PASSWORD (elige una contraseña segura)
#    - DB_PASSWORD (elige una contraseña segura)
#    - WP_HOME y WP_SITEURL (http://localhost:8080 para local)

# 4. Levantar los servicios
docker-compose up -d

# 5. Instalar WordPress
# Abre http://localhost:8080 y completa el asistente
```

### 2️⃣ CAMBIAR ENTRE AMBIENTES (Local)

```powershell
# Cambiar a configuración DEV
.\switch-env.ps1 dev
docker-compose down
docker-compose up -d

# Cambiar a configuración PROD
.\switch-env.ps1 prod
docker-compose down
docker-compose up -d

# Volver a configuración LOCAL
.\switch-env.ps1 local
docker-compose down
docker-compose up -d
```

---

## 🔧 DEPLOYMENT EN DOKPLOY

### PASO 1: PREPARAR VARIABLES EN DOKPLOY

En la UI de Dokploy, ve a **Environment Variables** del proyecto y configura:

**Para DEV (rama `develop`):**
```bash
ENV_NAME=DEVELOPMENT
DB_ROOT_PASSWORD=<genera_password_seguro_random>
DB_NAME=wordpress_dev
DB_USER=wp_user_dev
DB_PASSWORD=<genera_password_seguro_random>
WP_HOME=https://dev.tudominio.com
WP_SITEURL=https://dev.tudominio.com
WP_DEBUG=true
WP_DEBUG_LOG=true
WP_DEBUG_DISPLAY=false
```

**Para PROD (rama `main`):**
```bash
ENV_NAME=PRODUCTION
DB_ROOT_PASSWORD=<genera_password_ultra_seguro_random>
DB_NAME=wordpress_prod
DB_USER=wp_user_prod
DB_PASSWORD=<genera_password_ultra_seguro_random>
WP_HOME=https://tudominio.com
WP_SITEURL=https://tudominio.com
WP_DEBUG=false
WP_DEBUG_LOG=false
WP_DEBUG_DISPLAY=false
```

**⚠️ IMPORTANTE:**
- NO incluyas `LOCAL_PORT` en Dokploy (Dokploy maneja los puertos automáticamente)
- Usa contraseñas DIFERENTES entre DEV y PROD
- `WP_HOME` y `WP_SITEURL` deben coincidir EXACTAMENTE con tu dominio (sin barra final)
- Guarda las contraseñas en un gestor seguro (1Password, Bitwarden, etc.)

### PASO 2: CONFIGURAR PROYECTOS EN DOKPLOY

**Crea DOS proyectos separados en Dokploy:**

#### Proyecto 1: WordPress DEV
1. **Name:** `wordpress-dev`
2. **Repository:** Tu repositorio Git
3. **Branch:** `develop` ⬅️ IMPORTANTE
4. **Deploy Type:** Docker Compose
5. **Compose File Path:** `docker-compose.yml`
6. **Environment Variables:** Usa las del bloque DEV de arriba
7. **Domain:** `dev.tudominio.com`

#### Proyecto 2: WordPress PROD
1. **Name:** `wordpress-prod`
2. **Repository:** El mismo repositorio Git
3. **Branch:** `main` ⬅️ IMPORTANTE
4. **Deploy Type:** Docker Compose
5. **Compose File Path:** `docker-compose.yml`
6. **Environment Variables:** Usa las del bloque PROD de arriba
7. **Domain:** `tudominio.com`

**🎯 Flujo resultante:**
- Push a `develop` → Auto-deploy en DEV
- Merge de `develop` a `main` → Auto-deploy en PROD

### PASO 3: VERIFICAR DEPLOYMENT

```bash
# En Dokploy, verifica los logs:
# - Debe aparecer "WordPress is ready" después del health check de MariaDB
# - NO debe aparecer "Error establishing a database connection"

# Accede a tu dominio y completa el setup de WordPress
```

---

## 📁 ESTRUCTURA DE ARCHIVOS

```
mapaalonso-dokploy/
├── docker-compose.yml       # Config Docker para TODOS los ambientes (VERSIONADO)
├── .env.template            # Plantilla base sin credenciales (VERSIONADO)
├── .env.dev.example         # Ejemplo variables DEV (VERSIONADO)
├── .env.prod.example        # Ejemplo variables PROD (VERSIONADO)
├── .env                     # Activo solo en local (GIT-IGNORED)
├── .env.dev                 # Solo en local (GIT-IGNORED)
├── .env.prod                # Solo en local (GIT-IGNORED)
├── switch-env.ps1           # Script cambiar ambientes local (VERSIONADO)
├── .gitignore               # Protege archivos sensibles (VERSIONADO)
├── README.md                # Documentación completa (VERSIONADO)
└── wp-content/              # Contenido personalizado (VERSIONADO)
    ├── themes/              # Tus themes custom
    ├── plugins/             # Tus plugins custom
    └── uploads/             # Media (opcional según estrategia)
```

**⚠️ QUÉ SE VERSIONA Y QUÉ NO:**

✅ **SÍ versionas (git add):**
- `docker-compose.yml` (único archivo, funciona en todos lados)
- `.env.template`, `.env.dev.example`, `.env.prod.example` (sin credenciales reales)
- `wp-content/` (themes/plugins personalizados)
- `.gitignore`, `README.md`, `switch-env.ps1`

❌ **NO versionas (git-ignored):**
- `.env`, `.env.dev`, `.env.prod` (contienen contraseñas reales)
- `db_data/` (datos de MariaDB locales)
- `wp-content/uploads/` (opcional, depende de tu estrategia de media)

---

## 🔍 TROUBLESHOOTING

### ❌ "Error establishing a database connection"

**Causa:** WordPress inicia antes que MariaDB esté lista.

**Solución:**
```yaml
# Verifica en docker-compose.yml:
depends_on:
  db:
    condition: service_healthy  # ← Debe estar presente
```

### ❌ Error 500 en Dokploy

**Causa:** WP_HOME/WP_SITEURL apuntan a URL incorrecta.

**Solución:**
1. Verifica las variables de entorno en Dokploy
2. Asegúrate que `WP_HOME` y `WP_SITEURL` coincidan con tu dominio
3. Redeploy

### ❌ Cambios en wp-content no se reflejan

**Causa:** Volumen Docker cache.

**Solución:**
```powershell
docker-compose down -v
docker-compose up -d
```

### ❌ Logs de debug no aparecen

**Causa:** `WP_DEBUG_LOG=false`

**Solución:**
```powershell
# En .env local:
WP_DEBUG=true
WP_DEBUG_LOG=true

# Reinicia:
docker-compose down && docker-compose up -d

# Revisa logs:
cat wp-content/debug.log
```

---

## 🔐 SEGURIDAD

1. **Contraseñas:** Usa contraseñas diferentes para cada ambiente
2. **Debug:** NUNCA actives debug en producción
3. **Backups:** Configura backups automáticos en Dokploy
4. **SSL:** Dokploy maneja SSL automáticamente (Let's Encrypt)

---

## 📊 FLUJO DE TRABAJO GIT + DOKPLOY

### 1️⃣ Desarrollo Local

```bash
# Trabajar en rama develop
git checkout develop
.\switch-env.ps1 dev  # Opcional: para probar con config DEV localmente

# Hacer cambios en themes/plugins
# ... editar archivos en wp-content/ ...

# Commit (NUNCA incluyas archivos .env con credenciales)
git add wp-content/themes/mi-theme/
git add wp-content/plugins/mi-plugin/
git commit -m "feat: agregar nuevo theme personalizado"
git push origin develop
```

**🚀 Dokploy detecta el push y auto-deploya en DEV**

### 2️⃣ Promoción a Producción

```bash
# Verificar que DEV funciona correctamente
# Abrir https://dev.tudominio.com y probar

# Hacer merge a main
git checkout main
git merge develop
git push origin main
```

**🚀 Dokploy detecta el push y auto-deploya en PROD**

### 3️⃣ Esquema Visual

```
┌──────────────┐    git push     ┌────────────────┐
│ Rama develop │ ──────────────> │ Dokploy DEV    │
│ (tu código)  │                 │ (develop)      │
└──────────────┘                 │ dev.domain.com │
       │                         └────────────────┘
       │ git merge
       ▼
┌──────────────┐    git push     ┌────────────────┐
│  Rama main   │ ──────────────> │ Dokploy PROD   │
│ (código OK)  │                 │ (main)         │
└──────────────┘                 │ domain.com     │
                                 └────────────────┘
```

---

## 🆘 COMANDOS ÚTILES

```powershell
# Ver logs en tiempo real
docker-compose logs -f wordpress

# Ver solo logs de DB
docker-compose logs -f db

# Reiniciar solo WordPress
docker-compose restart wordpress

# Limpiar TODO (⚠️ PIERDE DATOS)
docker-compose down -v
rm -rf db_data/
docker-compose up -d

# Entrar al contenedor de WordPress
docker-compose exec wordpress bash

# Entrar a MariaDB CLI
docker-compose exec db mysql -u root -p
```

---

## 📝 NOTAS IMPORTANTES

1. **Timing de inicio:** MariaDB tarda ~30s en estar lista (health check configurado)
2. **Persistencia:** `db_data/` se mantiene entre reinicios (git-ignored)
3. **wp-content:** Se monta como volumen (cambios instantáneos)
4. **Variables case-sensitive:** `WORDPRESS_DB_HOST` ≠ `wordpress_db_host`
5. **Host de DB:** Siempre debe ser `db` (nombre del servicio Docker)

---

## 📚 RECURSOS

- [Docker Compose Docs](https://docs.docker.com/compose/)
- [WordPress Docker Image](https://hub.docker.com/_/wordpress)
- [MariaDB Docker Image](https://hub.docker.com/_/mariadb)
- [Dokploy Docs](https://dokploy.com/docs)

---

**Creado por:** Ingeniero de Plataforma
**Fecha:** 2025-12-18
**Versión:** 1.0.0
