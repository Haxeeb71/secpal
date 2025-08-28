# SecPal

SecPal is a modern Flutter application designed to help users manage and monitor security operations efficiently.  
Built with adaptive Material Design and Provider state management, SecPal is scalable and ready for further extension.

## Features

- **State Management:**  
  Uses the Provider package for efficient and scalable state management.

- **Custom Theming:**  
  Clean, modern UI with a custom light theme.

- **Home Dashboard:**  
  The main entry point is a Home Screen, designed for easy navigation and future expansion.

- **Extensible Architecture:**  
  Easily add new features by extending the `SecurityProvider` and adding new screens.

## Getting Started

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install)
- Any Flutter-compatible IDE (VS Code, Android Studio, etc.)

### Installation

1. **Clone the repository:**
    ```sh
    git clone https://github.com/haxeeb71/secpal.git
    cd secpal
    ```

2. **Install dependencies:**
    ```sh
    flutter pub get
    ```

3. **Run the app:**
    ```sh
    flutter run
    ```

## Project Structure

```
lib/
├── main.dart
├── screens/
│   └── home_screen.dart
├── providers/
│   └── security_provider.dart
├── utils/
│   └── theme.dart
```

- **screens/**: UI screens and navigation
- **providers/**: State management using Provider
- **utils/**: App-wide utilities and theming

## Contributing

Contributions are welcome! Please open issues and submit pull requests for new features, bug fixes, or improvements.

## License

This project is licensed under the MIT License.

---

**SecPal** – A foundation for your security management solutions.
