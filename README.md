# Flutter Thimar

A Flutter project with Bloc pattern, Dio HTTP client, and an integrated API code generator.

## Features

- 🏗️ **Bloc Pattern**: State management using flutter_bloc
- 🌐 **HTTP Client**: Dio for API requests with custom response handling
- 🔧 **API Code Generator**: CLI tool to generate consolidated API classes
- 🎨 **UI Components**: Custom widgets and animations
- 🗺️ **Maps Integration**: Google Maps support
- 🔔 **Push Notifications**: Firebase messaging integration
- 🎬 **Media Support**: Video and audio player capabilities

## API Code Generator

This project includes a powerful CLI tool that generates type-safe API classes from YAML configuration files and consolidates them into a single file.

### Quick Start

1. **Configure your APIs** in `api_config.yaml`
2. **Generate API classes**:
   ```bash
   dart run bin/api_generator.dart
   ```
3. **Use generated APIs** in your Bloc files:
   ```dart
   import 'core/api/generated_apis.dart';
   
   // Use the factory pattern for easy access
   final response = await ApiFactory.movies.discoverMovies("your_api_key");
   ```

### Benefits

- ✅ **Type Safety**: Generated methods with proper parameter types
- 📝 **Documentation**: Auto-generated method documentation
- 🔄 **Consistency**: All APIs follow the same patterns
- 🚀 **Productivity**: Faster development with code completion
- 🛠️ **Maintainability**: Single source of truth for API definitions

### CLI Options

```bash
# Generate with default settings
dart run bin/api_generator.dart

# Preview generated code without writing files
dart run bin/api_generator.dart --dry-run

# Generate only specific API groups
dart run bin/api_generator.dart --include auth --include movies

# Use custom configuration file
dart run bin/api_generator.dart -c my_apis.yaml -o lib/api/all_apis.dart

# Verbose output for debugging
dart run bin/api_generator.dart -v
```

For detailed documentation, see [API Generator Guide](docs/api_generator_guide.md).

## Project Structure

```
lib/
├── core/
│   ├── api/
│   │   └── generated_apis.dart    # Generated API classes
│   ├── design/                    # UI components and themes
│   └── logic/                     # Business logic helpers
├── features/                      # Feature-based organization
│   ├── auth/                      # Authentication features
│   ├── movies/                    # Movie-related features
│   └── main/                      # Main app features
├── views/                         # UI screens and widgets
└── main.dart                      # App entry point

bin/
└── api_generator.dart             # CLI tool entry point

docs/
└── api_generator_guide.md         # Detailed documentation

api_config.yaml                    # API configuration file
```

## Getting Started

### Prerequisites

- Flutter SDK (>=3.2.3)
- Dart SDK
- Android Studio / VS Code

### Installation

1. **Clone the repository**
2. **Install dependencies**:
   ```bash
   flutter pub get
   ```
3. **Configure API keys** in `api_config.yaml`
4. **Generate API classes**:
   ```bash
   dart run bin/api_generator.dart
   ```
5. **Run the app**:
   ```bash
   flutter run
   ```

## API Configuration

The project uses a YAML-based configuration system for defining APIs. Example:

```yaml
global:
  enable_logging: true
  timeout: 30000
  default_headers:
    Content-Type: "application/json"

apis:
  - name: movies
    description: "The Movie Database API"
    base_url: "https://api.themoviedb.org/3/"
    endpoints:
      - name: discover_movies
        method: GET
        path: "discover/movie"
        parameters:
          - name: api_key
            type: string
            location: query
            required: true
```

## Usage Examples

### Using Generated APIs in Bloc

```dart
class MoviesBloc extends Cubit<MoviesStates> {
  MoviesBloc() : super(MoviesLoadingState());

  void loadMovies() async {
    emit(MoviesLoadingState());
    
    final response = await ApiFactory.movies.discoverMovies(
      "your_api_key",
      page: 1,
      sort_by: "popularity.desc",
    );
    
    if (response.isSucess) {
      emit(MoviesSuccessState(data: response.data));
    } else {
      emit(MoviesFailedState(msg: response.msg));
    }
  }
}
```

### Authentication Example

```dart
class AuthBloc extends Cubit<AuthStates> {
  void login(String email, String password) async {
    emit(AuthLoadingState());
    
    final response = await ApiFactory.auth.login(email, password);
    
    if (response.isSucess) {
      emit(AuthSuccessState(user: response.data));
    } else {
      emit(AuthFailedState(msg: response.msg));
    }
  }
}
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Update API configuration if needed
5. Regenerate API classes: `dart run bin/api_generator.dart`
6. Test your changes
7. Submit a pull request

## Dependencies

### Main Dependencies
- `flutter_bloc`: State management
- `dio`: HTTP client
- `shared_preferences`: Local storage
- `google_maps_flutter`: Maps integration
- `firebase_messaging`: Push notifications

### Development Dependencies
- `args`: CLI argument parsing
- `yaml`: Configuration file parsing
- `dart_style`: Code formatting
- `path`: File path utilities

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Bloc Library](https://bloclibrary.dev/)
- [Dio HTTP Client](https://pub.dev/packages/dio)
- [API Generator Guide](docs/api_generator_guide.md)
