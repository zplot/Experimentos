# Experimentos

Proyecto de aprendizaje con **Swift + Vapor + Leaf + Tailwind**, que usa la librería de álgebra [algebra-package](https://github.com/zplot/algebra-package) y está desplegado en **Railway**.

🌐 **En producción:** <https://experimentos-production.up.railway.app>

## Tecnologías

| Pieza | Para qué se usa |
|---|---|
| [Vapor 4](https://vapor.codes) | Framework web en Swift: servidor HTTP, rutas y controladores. |
| [Leaf](https://docs.vapor.codes/leaf/overview/) | Motor de plantillas para generar el HTML en el servidor. |
| [Tailwind CSS v4](https://tailwindcss.com) | Estilos de las páginas, cargado desde CDN (`@tailwindcss/browser@4`). |
| [algebra-package](https://github.com/zplot/algebra-package) | Estructuras algebraicas propias (grupos, anillos, cuerpos, polinomios…). |
| [Railway](https://railway.com) | Despliegue en la nube a partir del `Dockerfile`. |

## Rutas

| Ruta | Descripción |
|---|---|
| [`/`](https://experimentos-production.up.railway.app/) | Página de inicio (plantilla `index.leaf`). |
| [`/hello`](https://experimentos-production.up.railway.app/hello) | Devuelve el texto `Hello, world!`. |
| [`/exp1`](https://experimentos-production.up.railway.app/exp1) | **Experimento 1:** aritmética en ℤₙ. |

### Experimento 1 · Aritmética en ℤₙ

Un formulario pide el módulo `n` y dos enteros `a` y `b`. Al pulsar **Calcular**, el servidor usa `Zn` de `algebra-package` para calcular `a + b` y `a · b` en ℤₙ y muestra los resultados. El botón **Limpiar** vacía el formulario.

- `GET /exp1` muestra el formulario vacío y `POST /exp1` calcula los resultados.
- Se exige `1 ≤ n ≤ 10⁹`: así `Zn(n)` no falla con `n ≤ 0` y `a · b` no desborda `Int`.
- Código: [`Exp1Controller.swift`](Sources/Experimentos/Exp1Controller.swift) y [`exp1.leaf`](Resources/Views/exp1.leaf).

## Estructura

```
Sources/Experimentos/
├── entrypoint.swift       # Punto de entrada de la app
├── configure.swift        # Configuración: Leaf y puerto (variable PORT)
├── routes.swift           # Registro de rutas
└── Exp1Controller.swift   # Experimento 1 (ℤₙ)
Resources/Views/
├── index.leaf
└── exp1.leaf
Dockerfile                 # Imagen usada por Railway
```

## Desarrollo local

```bash
swift build   # compilar
swift run     # arrancar el servidor en http://127.0.0.1:8080
swift test    # tests
```

**Desde Xcode:** en *Edit Scheme… → Run → Options* marca *Use custom working directory* y elige la carpeta del proyecto. Si no, Leaf no encuentra las plantillas (`No template found for index`).

## Despliegue en Railway

- El servicio de Railway está conectado a este repositorio de GitHub: **cada `git push` a `master` vuelve a desplegar la app**.
- Railway construye la imagen con el `Dockerfile`:
  - No usa caché de BuildKit (`--mount=type=cache`), porque Railway exige ids con el formato `s/<service-id>-…`.
  - El `CMD` no fija el puerto.
- La app escucha en el puerto indicado por la variable de entorno `PORT` (la define Railway). En local, si no existe, usa el 8080.
