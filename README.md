# Explorador Dragon Ball — Cliente Móvil Multi-Pantalla en Flutter

Aplicación móvil desarrollada en **Flutter** que consume de forma asíncrona la **Dragon Ball API** (`https://dragonball-api.com/api`) para explorar personajes, planetas y transformaciones del universo Dragon Ball, con gestión de estado global, búsqueda y filtros, persistencia local de favoritos y personalización visual.

---

## 1. Información General del Proyecto

* **Asignatura:** Desarrollo de Aplicaciones Móviles — Actividad Integradora 1
* **Autor:** Dennis Romero
* **Tecnologías principales:** Flutter, Dart, Material 3, Provider, HTTP, SharedPreferences
* **Repositorio:** `https://github.com/DRomero002/Actividad-Integradora-1-APP`

---

## 2. Arquitectura y Estructura del Proyecto

El código fuente sigue una arquitectura modular separada por responsabilidades dentro de `lib/`:

```text
lib/
├── main.dart                              # Punto de entrada, configuración de Provider y temas claro/oscuro (Material 3)
├── models/
│   ├── character_model.dart               # Modelo de datos para Personajes
│   ├── planet_model.dart                  # Modelo de datos para Planetas
│   ├── section.dart                       # Secciones de navegación y sus opciones de filtro
│   └── transformation_model.dart          # Modelo de datos para Transformaciones
├── providers/
│   └── dragon_ball_provider.dart          # Estado global: datos de cada sección, búsqueda, filtros, favoritos y preferencias
├── screens/
│   ├── home_screen.dart                   # Pantalla principal con buscador, filtros, barra inferior y cambio de vista
│   ├── entity_detail_screen.dart          # Pantalla de detalle común con transición Hero y descripción con fondo difuminado
│   └── favorites_screen.dart              # Favoritos de las 3 categorías en una sola pantalla
├── services/
│   └── dragon_ball_service.dart           # Cliente HTTP asíncrono con tiempo de espera y mensajes de error en español
├── utils/
│   └── text_utils.dart                    # Textos compartidos y traducción al español de razas y géneros
└── widgets/
    ├── entity_cards.dart                  # Tarjetas de personaje, planeta y transformación con navegación al detalle
    ├── entity_collection_view.dart        # Muestra los elementos en lista o en cuadrícula
    └── entity_pill_card.dart              # Tarjeta común en formato fila (lista) o celda (cuadrícula)
```

---

## 3. Funcionalidades Implementadas

* **Navegación Multi-Sección (`NavigationBar`):** La barra inferior da acceso a **Personajes** (`/characters`), **Planetas** (`/planets`) y **Transformaciones** (`/transformations`). Los **Favoritos** se abren desde el botón con corazón de la barra superior, que muestra cuántos hay guardados.
* **Búsqueda y Filtros:** Buscador con validación mediante `SnackBar` (campo vacío o menos de 2 caracteres) y filtros en forma de chips: raza en personajes, estado (activo o destruido) en planetas y Super Saiyajin en transformaciones. Personajes y planetas se filtran en la API; la API de transformaciones no admite filtros, así que esa lista se filtra en la app.
* **Cambio de Diseño:** Alternancia entre vista de **Lista** y **Cuadrícula** (2 columnas en móvil y más en pantallas anchas), recordando la preferencia del usuario.
* **Vista de Detalle Unificada:** Una sola pantalla de detalle para las tres categorías, con transiciones `Hero` separadas por pantalla de origen, fondo difuminado en la descripción y una ficha de datos adaptada a cada tipo.
* **Persistencia Local (`SharedPreferences`):** Se guardan los favoritos (una lista JSON por categoría), el tema activo (claro u oscuro) y el modo de vista seleccionado.
* **Manejo de Estados y Errores:** Indicador de carga (`CircularProgressIndicator`), mensaje cuando no hay resultados, botón de reintento y mensajes en español para errores de red y tiempos de espera (`TimeoutException`).

---

## 4. Instalación y Ejecución

### Requisitos previos
* Flutter SDK `>= 3.47` (incluye Dart `>= 3.14`), necesario para el paquete `material_ui`
* Emulador Android/iOS, dispositivo físico o navegador web (Chrome/Edge)

### Pasos para ejecutar
1. Clonar el repositorio:
   ```bash
   git clone https://github.com/DRomero002/Actividad-Integradora-1-APP.git
   cd Actividad-Integradora-1-APP
   ```
2. Instalar las dependencias:
   ```bash
   flutter pub get
   ```
3. Ejecutar la aplicación:
   ```bash
   flutter run
   ```
4. Ejecutar las pruebas (de widgets y de modelo):
   ```bash
   flutter test
   ```

---

## 5. Uso de Inteligencia Artificial como Guía de Desarrollo

Durante el desarrollo se utilizó **Claude** como asistente técnico de arquitectura y revisión de código, bajo un enfoque de validación crítica antes de integrar cada cambio:

* **Organización de la arquitectura:** Se empleó como guía para estructurar un único servicio (`DragonBallService`) y un proveedor centralizado (`DragonBallProvider`) que concentra los datos de cada sección, la búsqueda, los filtros y los favoritos.
* **Prevención de código duplicado:** Permitió unificar componentes reutilizables (como `EntityDetailScreen`, `EntityPillCard` y `EntityCollectionView`) en lugar de repetir pantallas y tarjetas para cada categoría.
* **Auditoría y corrección preventiva:** Durante la revisión técnica del proyecto se detectaron y corrigieron puntos clave antes del cierre:
  * Manejo explícito de tiempos de espera (`TimeoutException`) y mensajes de error claros en español.
  * Prevención de condiciones de carrera al cambiar rápidamente entre pestañas mientras una petición sigue en curso.
  * Valores por defecto al leer respuestas incompletas de la API, y bloques `try/catch` al leer los favoritos guardados para que un dato dañado no impida abrir la app.
  * Aislamiento de etiquetas `Hero` por pantalla para evitar colisiones visuales durante la navegación.

---

## 6. Control de Versiones

El historial del repositorio sigue la convención **Conventional Commits** (`feat:`, `refactor:`, `style:`, `test:`, `docs:`, `chore:`) con commits organizados por módulo funcional.
