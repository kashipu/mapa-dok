# WordPress Dokploy Multi-Ambiente

WordPress desplegado en Dokploy con múltiples ambientes (dev, staging, prod).

## Ambientes

- **Dev**: http://localhost:8000 (local)
- **Staging**: [URL Dokploy staging]
- **Producción**: [URL Dokploy producción]

## Setup Local

1. Clona el repo
2. Copia `.env.example` a `.env` y configura
3. Ejecuta: `docker-compose -f docker-compose.local.yml up -d`
4. Accede a http://localhost:8000

## Workflow

- `dev` branch → Desarrollo local
- `staging` branch → Pruebas
- `main` branch → Producción

## Migraciones de DB

(Documentación pendiente)
```

**3. Verifica tu estructura:**
```
E:\code\mapaalonso-dokploy\
├── wp-content/
├── docker-compose.local.yml
├── wp-config.php
├── .env
├── .env.example
├── .gitignore
└── README.md