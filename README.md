# 🏟️ Reserva de Canchas Deportivas – App Flutter

Aplicación móvil para la búsqueda y reserva de canchas deportivas, construida en **Flutter** siguiendo el patrón de arquitectura **MVVM**, consumiendo una API REST propia.

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)

> Backend del proyecto: [backend-canchas](https://github.com/davidcepeda1/backend-canchas) (FastAPI + PostgreSQL, desplegado en Render)

## 📱 Descripción

App móvil desarrollada como proyecto académico (Tarea 2.1 – Caso 2) que permite a los usuarios consultar disponibilidad, reservar y administrar canchas deportivas. El frontend está completamente desacoplado del backend, comunicándose vía llamadas HTTP a la API REST.

## 📸 Capturas de pantalla

<!-- Agrega aquí 3-4 screenshots o un GIF corto navegando la app — esto es lo que más aumenta el impacto visual del repo -->

| Splash Screen              | Disponibilidad              | Reserva                         |
| -------------------------- | --------------------------- | ------------------------------- |
| ![](docs/SplashScreen.png) | ![](docs/DetalleCancha.png) | ![](docs/FormularioReserva.png) |

## ✨ Características

<!-- Ajusta a las funcionalidades reales -->

- Inicio de sesión y registro de usuarios
- Consulta de disponibilidad de canchas por fecha y horario
- Creación y gestión de reservas propias
- Interfaz adaptada a dispositivos móviles Android

## 🏗️ Arquitectura: MVVM

El proyecto separa responsabilidades en tres capas:

- **Model**: entidades de datos y lógica de acceso a la API
- **View**: widgets de Flutter, solo responsables de la interfaz
- **ViewModel**: gestiona el estado y la lógica de presentación, haciendo de puente entre View y Model

Esta separación facilita testear la lógica de negocio de forma independiente de la interfaz.

## 🚀 Instalación y ejecución local

```bash
# Clonar el repositorio
git clone https://github.com/davidcepeda1/AppCanchasDeportivas.git
cd AppCanchasDeportivas

# Instalar dependencias
flutter pub get

# Configurar la URL del backend
# En lib/config/api_config.dart (o donde corresponda):
# const String baseUrl = 'https://tu-backend-en-render.com';

# Ejecutar en un emulador o dispositivo conectado
flutter run
```

Probado en dispositivo físico Android (Xiaomi Redmi Note 10) vía ADB.

## 🏗️ Stack técnico

| Capa              | Tecnología                                   |
| ----------------- | -------------------------------------------- |
| Framework         | Flutter                                      |
| Lenguaje          | Dart                                         |
| Arquitectura      | MVVM                                         |
| Consumo de API    | HTTP / Dio _(ajusta si usaste otro paquete)_ |
| Backend consumido | FastAPI + PostgreSQL (Render)                |

## 📁 Estructura del proyecto

```
AppCanchasDeportivas/
├── lib/
│   ├── models/
│   ├── views/
│   ├── viewmodels/
│   ├── services/
│   └── main.dart
├── pubspec.yaml
└── README.md
```

## 👤 Autor

**David Cepeda** – Estudiante de Ingeniería de Software, Universidad de las Fuerzas Armadas ESPE
[GitHub](https://github.com/davidcepeda1)
