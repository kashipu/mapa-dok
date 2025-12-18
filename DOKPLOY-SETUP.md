# 🚀 Guía Rápida: Despliegue en Dokploy

Esta guía te ayudará a desplegar WordPress en Dokploy usando el mismo repositorio para **DEV** y **PROD**.

---

## 📋 Pre-requisitos

1. Cuenta en Dokploy
2. Repositorio Git conectado
3. Dominios configurados:
   - `dev.tudominio.com` (apuntando a Dokploy)
   - `tudominio.com` (apuntando a Dokploy)

---

## 🔧 PASO 1: Crear Proyecto DEV en Dokploy

### 1.1 Configuración Básica
- **Project Name:** `wordpress-dev`
- **Repository:** (tu repositorio Git)
- **Branch:** `develop` ⬅️ IMPORTANTE
- **Deploy Type:** Docker Compose
- **Compose File:** `docker-compose.yml`

### 1.2 Environment Variables (DEV)

Ve a la sección **Environment** y agrega estas variables:

```bash
ENV_NAME=DEVELOPMENT
DB_ROOT_PASSWORD=<genera_password_aleatorio_seguro>
DB_NAME=wordpress_dev
DB_USER=wp_user_dev
DB_PASSWORD=<genera_password_aleatorio_seguro>
WP_HOME=https://dev.tudominio.com
WP_SITEURL=https://dev.tudominio.com
WP_DEBUG=true
WP_DEBUG_LOG=true
WP_DEBUG_DISPLAY=false
```

**⚠️ IMPORTANTE:**
- Reemplaza `<genera_password_aleatorio_seguro>` con contraseñas fuertes generadas aleatoriamente
- `WP_HOME` y `WP_SITEURL` deben coincidir EXACTAMENTE con tu dominio DEV
- NO incluyas `LOCAL_PORT` (Dokploy maneja puertos automáticamente)

### 1.3 Domain Configuration
- **Domain:** `dev.tudominio.com`
- **SSL:** Activado (Let's Encrypt automático)

### 1.4 Deploy
Clic en **Deploy** y espera ~30-60 segundos para que MariaDB inicie.

---

## 🔧 PASO 2: Crear Proyecto PROD en Dokploy

### 2.1 Configuración Básica
- **Project Name:** `wordpress-prod`
- **Repository:** (mismo repositorio Git)
- **Branch:** `main` ⬅️ IMPORTANTE
- **Deploy Type:** Docker Compose
- **Compose File:** `docker-compose.yml`

### 2.2 Environment Variables (PROD)

```bash
ENV_NAME=PRODUCTION
DB_ROOT_PASSWORD=<genera_password_diferente_ultra_seguro>
DB_NAME=wordpress_prod
DB_USER=wp_user_prod
DB_PASSWORD=<genera_password_diferente_ultra_seguro>
WP_HOME=https://tudominio.com
WP_SITEURL=https://tudominio.com
WP_DEBUG=false
WP_DEBUG_LOG=false
WP_DEBUG_DISPLAY=false
```

**⚠️ CRÍTICO:**
- Usa contraseñas **DIFERENTES** a las de DEV
- `WP_HOME` y `WP_SITEURL` con tu dominio de producción
- Debug **SIEMPRE** en `false` en producción

### 2.3 Domain Configuration
- **Domain:** `tudominio.com`
- **SSL:** Activado (Let's Encrypt automático)

### 2.4 Deploy
Clic en **Deploy** y espera ~30-60 segundos.

---

## ✅ PASO 3: Verificar Deployments

### En DEV (https://dev.tudominio.com):
1. Abre el dominio en el navegador
2. Deberías ver el instalador de WordPress
3. Completa la instalación:
   - **Título del sitio:** WordPress DEV
   - **Usuario admin:** (tu usuario)
   - **Contraseña:** (contraseña fuerte)
   - **Email:** tu@email.com

### En PROD (https://tudominio.com):
1. Abre el dominio en el navegador
2. Completa la instalación de WordPress
3. **NO copies la base de datos de DEV a PROD todavía**

---

## 📊 PASO 4: Flujo de Trabajo

### Desarrollo Local → DEV
```bash
# En tu máquina local
git checkout develop

# Hacer cambios en themes/plugins
# ... editar wp-content/ ...

# Commit y push
git add wp-content/
git commit -m "feat: nuevo feature"
git push origin develop
```
**→ Dokploy auto-deploya en DEV**

### Promoción DEV → PROD
```bash
# Verificar en https://dev.tudominio.com que todo funciona

# Merge a main
git checkout main
git merge develop
git push origin main
```
**→ Dokploy auto-deploya en PROD**

---

## 🔍 Troubleshooting

### ❌ Error: "Error establishing database connection"

**Problema:** WordPress inicia antes que MariaDB.

**Solución:**
1. Espera 30-60 segundos adicionales
2. Verifica en Dokploy logs que MariaDB muestra: `ready for connections`
3. Si persiste, verifica las variables de entorno (nombres de usuario/contraseñas)

### ❌ Error 500 en el sitio

**Problema:** `WP_HOME` o `WP_SITEURL` incorrectos.

**Solución:**
1. Ve a Environment Variables en Dokploy
2. Verifica que `WP_HOME` y `WP_SITEURL` coincidan EXACTAMENTE con el dominio
3. NO incluyas barra final (/) en las URLs
4. Redeploy el proyecto

### ❌ Cambios en themes no se reflejan

**Problema:** Cache de volúmenes Docker.

**Solución:**
1. En Dokploy, ve a la sección de volúmenes
2. Limpia el volumen `wp-content`
3. Redeploy

---

## 🔐 Seguridad

### Checklist de Seguridad

- [ ] Contraseñas diferentes entre DEV y PROD
- [ ] Debug desactivado en PROD (`WP_DEBUG=false`)
- [ ] SSL activado en ambos ambientes
- [ ] Contraseñas guardadas en gestor seguro (1Password, Bitwarden)
- [ ] Backups configurados en Dokploy
- [ ] No hay archivos `.env` con credenciales en el repositorio

---

## 📝 Resumen de Ramas y Variables

| Ambiente | Rama Git | Dokploy Project | Domain | Debug |
|----------|----------|----------------|--------|-------|
| DEV | `develop` | `wordpress-dev` | `dev.tudominio.com` | `true` |
| PROD | `main` | `wordpress-prod` | `tudominio.com` | `false` |

**Variables que DEBEN ser diferentes:**
- `DB_ROOT_PASSWORD`
- `DB_PASSWORD`
- `DB_NAME`
- `DB_USER`
- `WP_HOME`
- `WP_SITEURL`

**Variables que deben ser iguales:**
- Ninguna (cada ambiente es independiente)

---

## 🆘 Recursos Adicionales

- [README.md](README.md) - Documentación completa del proyecto
- [Dokploy Docs](https://dokploy.com/docs)
- [WordPress Docker](https://hub.docker.com/_/wordpress)

---

**Última actualización:** 2025-12-18
