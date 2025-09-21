# Animated Gaussian Tree 🌳

A beautiful Flutter application that visualizes binary search trees with Gaussian distribution effects, smooth animations, and interactive node manipulation.

![Flutter](https://img.shields.io/badge/Flutter-3.8.1-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.8.1-blue?logo=dart)
![License](https://img.shields.io/badge/License-MIT-green)

## ✨ Features

- **Gaussian Visualization**: Nodes emit beautiful Gaussian fields that interact with each other
- **Smooth Animations**: Physics-based animations with spring/damping effects
- **Interactive Nodes**: Drag and manipulate tree nodes in real-time
- **Custom Input**: Build trees from custom integer values
- **Random Generation**: Generate random binary search trees
- **Responsive Design**: Works on mobile, desktop, and web platforms
- **Dark Theme**: Elegant dark UI with Material Design

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (version 3.8.1 or higher)
- Dart SDK (version 3.8.1 or higher)
- A supported IDE (Android Studio, VS Code, or IntelliJ)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/gaussian_tree.git
   cd gaussian_tree
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   # For web
   flutter run -d chrome
   
   # For Android
   flutter run -d android
   
   # For iOS
   flutter run -d ios
   
   # For desktop (macOS/Linux/Windows)
   flutter run -d macos
   ```

## 🎮 How to Use

### Building Custom Trees

1. Click the "Add Values" button in the app bar
2. Enter integer values separated by commas (e.g., `50, 30, 70, 20, 40, 60, 80`)
3. Click "Build Tree" to create your custom binary search tree
4. Values will be inserted following BST rules (left < parent < right)

### Interactive Features

- **Drag Nodes**: Click and drag any node to reposition it
- **Random Tree**: Click "Random" to generate a random tree
- **Reset**: Click "Reset Sample" to return to the default sample tree
- **Animation**: Nodes gently oscillate with Gaussian wave patterns

### Sample Trees

The app includes several built-in sample trees:
- Default sample: `[50, 30, 70, 20, 40, 60, 80, 10, 45, 55, 90]`
- Random trees with 7-15 unique values

## 🏗️ Technical Architecture

### Project Structure

```
lib/
├── main.dart              # Main application entry point
├── animated_gaussian_tree.dart # Core implementation
```

### Key Components

- **`AnimatedGaussianTreePage`**: Main stateful widget managing UI and interactions
- **`GaussianTreeRenderObject`**: Custom render object handling painting and physics
- **`TreeNode`**: Data structure representing BST nodes with animation properties
- **Gaussian Field System**: Mathematical visualization of node influence areas

### Physics System

- **Spring Physics**: Nodes return to equilibrium positions with spring forces
- **Damping**: Velocity-based damping prevents oscillation runaway
- **Gaussian Fields**: Nodes emit radial gradient fields that blend together
- **Wave Animations**: Connections between nodes have sinusoidal wave patterns

## 🛠️ Building for Different Platforms

### Web Deployment

```bash
flutter build web
# Output: build/web/
```

### Android APK

```bash
flutter build apk
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### iOS App Bundle

```bash
flutter build ipa
# Output: build/ios/ipa/
```

### Desktop Applications

```bash
# macOS
flutter build macos

# Windows
flutter build windows

# Linux
flutter build linux
```

## 🔧 Development

### Running Tests

```bash
flutter test
```

### Code Analysis

```bash
flutter analyze
```

### Formatting Code

```bash
flutter format lib/
```

## 📱 Supported Platforms

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ macOS
- ✅ Windows
- ✅ Linux

## 🎨 Customization

### Modifying Colors

Edit the `_palette` list in the `TreeNode` class to change node colors:

```dart
static final _palette = [
  const Color.fromARGB(180, 255, 100, 100),  // Red
  const Color.fromARGB(180, 100, 255, 100),  // Green
  const Color.fromARGB(180, 100, 100, 255),  // Blue
  // Add more colors as needed
];
```

### Adjusting Animation Parameters

Modify physics constants in the `updatePhysics` method:

```dart
const spring = 0.15;    // Spring stiffness
const damping = 0.85;   // Velocity damping
const freq = 0.05;      // Oscillation frequency
```

## 🤝 Contributing

We welcome contributions! Please feel free to submit issues and pull requests.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines

- Follow Dart style guidelines
- Write tests for new features
- Update documentation for changes
- Ensure cross-platform compatibility
