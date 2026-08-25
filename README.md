# Spatial Counter 2026

A futuristic, feature-rich counter application built with Flutter, embracing a "Spatial 2026" aesthetic. This project combines advanced animations, holographic UI components, and intuitive gesture-based interactions to redefine the simple task of counting.

## 🚀 Vision
Spatial Counter 2026 is designed to feel like an interface from the near future. It prioritizes depth, translucency (glassmorphism), and kinetic energy to provide a highly tactile and visual experience.

## ✨ Core Features
- **Holographic Tuning**: Adjust step values using a vertical energy beam slider with real-time visual feedback and haptic response.
- **Gravity Gestures**: Perform quick math operations (multiplication/division) by swiping the counter value up or down, simulating physical momentum.
- **Math Orbiter**: A radial menu system that orbits the action button, allowing for complex arithmetic operations on the fly.
- **Glassmorphic UI**: High-fidelity frosted glass panels with dynamic blur and aura intensity settings.
- **Persistence & History**: Fully persistent state management with a detailed activity log of all counter transformations.

## 🛠 Tech Stack
- **Framework**: [Flutter](https://flutter.dev) (Dart)
- **State Management**: [Riverpod](https://riverpod.dev) (AsyncNotifier for seamless async data handling)
- **Animations**: [Flutter Animate](https://pub.dev/packages/flutter_animate) (High-performance declarative animations)
- **Architecture**: Feature-Driven Clean Architecture for scalability and maintainability.

## 📂 Project Structure
The project follows a modular, feature-based organization to ensure clear separation of concerns:

```text
lib/
├── core/
│   ├── theme/          # App-wide Material 3 spatial theme definitions
│   └── widgets/        # Shared adaptive UI components (e.g., AdaptiveScaffold)
├── features/
│   ├── counter/        # The primary feature module
│   │   ├── data/       # Repositories and local storage implementation
│   │   ├── domain/     # Entities and business logic models
│   │   └── presentation/
│   │       ├── providers/  # Riverpod notifiers (State Management)
│   │       ├── screens/    # Main screen containers
│   │       └── widgets/    # Specialized holographic and spatial widgets
│   └── splash/         # Initial loading and branding experience
└── main.dart           # Application entry point and provider initialization
```

---
*Built for the spatial computing era.*
