# API Code Generator Guide

This guide explains how to use the API Code Generator CLI tool to generate consolidated API classes for your Flutter project.

## Overview

The API Code Generator is a command-line tool that:
- Reads API configurations from YAML files
- Generates type-safe Dart API classes
- Consolidates all API classes into a single file
- Maintains compatibility with the existing Bloc pattern
- Provides a factory pattern for easy API access

## Installation

The tool is already included in your project. Make sure you have the required dependencies:

```yaml
dev_dependencies:
  args: ^2.4.2
  yaml: ^3.1.2
  path: ^1.8.3
  dart_style: ^2.3.4
```

## Quick Start

1. **Create or modify the API configuration file** (`api_config.yaml`)
2. **Run the generator**:
   ```bash
   dart run bin/api_generator.dart
   ```
3. **Use the generated APIs** in your Bloc files

## Configuration File Format

The configuration file uses YAML format with the following structure:

```yaml
global:
  enable_logging: true
  timeout: 30000
  default_headers:
    Content-Type: "application/json"
    Accept: "application/json"

apis:
  - name: movies
    description: "API client for The Movie Database"
    base_url: "https://api.themoviedb.org/3/"
    headers:
      Authorization: "Bearer YOUR_API_KEY"
    endpoints:
      - name: discover_movies
        description: "Discover movies with filters"
        method: GET
        path: "discover/movie"
        parameters:
          - name: api_key
            type: string
            location: query
            required: true
            description: "Your API key"
```

### Global Configuration

| Field | Type | Description |
|-------|------|-------------|
| `enable_logging` | boolean | Enable Dio request/response logging |
| `timeout` | integer | Request timeout in milliseconds |
| `default_headers` | map | Default headers for all requests |
| `auth_type` | string | Authentication type (future feature) |

### API Definition

| Field | Type | Description |
|-------|------|-------------|
| `name` | string | API name (used for class naming) |
| `description` | string | API description (optional) |
| `base_url` | string | Base URL for all endpoints |
| `headers` | map | Default headers for this API |
| `endpoints` | array | List of API endpoints |

### Endpoint Definition

| Field | Type | Description |
|-------|------|-------------|
| `name` | string | Method name in generated class |
| `description` | string | Method description (optional) |
| `method` | string | HTTP method (GET, POST, PUT, DELETE, etc.) |
| `path` | string | Endpoint path (supports path parameters) |
| `parameters` | array | List of parameters |
| `requires_auth` | boolean | Whether endpoint requires authentication |

### Parameter Definition

| Field | Type | Description |
|-------|------|-------------|
| `name` | string | Parameter name |
| `type` | string | Parameter type (string, int, double, bool, etc.) |
| `location` | string | Parameter location (query, body, path, header) |
| `required` | boolean | Whether parameter is required |
| `description` | string | Parameter description (optional) |
| `default_value` | any | Default value (optional) |

## Command Line Options

```bash
dart run bin/api_generator.dart [options]
```

### Options

| Option | Short | Description | Default |
|--------|-------|-------------|---------|
| `--help` | `-h` | Show usage information | - |
| `--config` | `-c` | Path to configuration file | `api_config.yaml` |
| `--output` | `-o` | Output file path | `lib/core/api/generated_apis.dart` |
| `--verbose` | `-v` | Enable verbose output | false |
| `--dry-run` | - | Show generated code without writing | false |
| `--base-url` | - | Override base URL for all APIs | - |
| `--include` | - | Include only specific API groups | - |
| `--exclude` | - | Exclude specific API groups | - |

### Examples

```bash
# Generate with default settings
dart run bin/api_generator.dart

# Use custom config and output
dart run bin/api_generator.dart -c my_apis.yaml -o lib/api/all_apis.dart

# Generate only specific APIs
dart run bin/api_generator.dart --include auth --include movies

# Dry run to preview generated code
dart run bin/api_generator.dart --dry-run

# Verbose output for debugging
dart run bin/api_generator.dart -v
```

## Generated Code Structure

The generated file contains:

1. **File Header**: Generation timestamp and instructions
2. **Imports**: Required Dart/Flutter imports
3. **BaseApi Class**: Abstract base class with common HTTP methods
4. **CustomResponse Class**: Response wrapper compatible with existing code
5. **API Classes**: Generated API classes extending BaseApi
6. **ApiFactory Class**: Factory for easy access to all APIs

### Example Generated Code

```dart
/// API client for The Movie Database (TMDb)
class MoviesApi extends BaseApi {
  MoviesApi() : super(baseUrl: "https://api.themoviedb.org/3/");

  /// Discover movies with various filters
  Future<CustomResponse> discoverMovies(String api_key,
      {int? page, String? sort_by, int? year, String? genre}) async {
    final queryParams = <String, dynamic>{};
    queryParams["api_key"] = api_key;
    if (page != null) queryParams["page"] = page;
    // ... more parameters
    return await get("discover/movie", data: queryParams);
  }
}

/// Factory class for easy access to all API clients
class ApiFactory {
  static final movies = MoviesApi();
  static final auth = AuthApi();
  // ... more APIs
}
```

## Usage in Bloc Files

Replace direct DioHelper calls with generated API classes:

### Before (using DioHelper)
```dart
class MoviesBloc extends Cubit<MoviesStates> {
  MoviesBloc() : super(MoviesLoadingState());

  void getData() async {
    final response = await DioHelper.get("discover/movie", data: {
      "api_key": "2001486a0f63e9e4ef9c4da157ef37cd",
    });
    
    if (response.isSucess) {
      emit(MoviesSuccessState(data: response.data));
    } else {
      emit(MoviesFailedState(msg: response.msg));
    }
  }
}
```

### After (using generated APIs)
```dart
import '../core/api/generated_apis.dart';

class MoviesBloc extends Cubit<MoviesStates> {
  MoviesBloc() : super(MoviesLoadingState());

  void getData() async {
    final response = await ApiFactory.movies.discoverMovies(
      "2001486a0f63e9e4ef9c4da157ef37cd",
    );
    
    if (response.isSucess) {
      emit(MoviesSuccessState(data: response.data));
    } else {
      emit(MoviesFailedState(msg: response.msg));
    }
  }
}
```

## Benefits

1. **Type Safety**: Generated methods have proper parameter types
2. **Code Completion**: IDEs provide better autocomplete support
3. **Documentation**: Generated methods include documentation
4. **Consistency**: All APIs follow the same patterns
5. **Maintainability**: Single source of truth for API definitions
6. **Flexibility**: Easy to add, modify, or remove APIs

## Best Practices

1. **Keep configuration organized**: Group related endpoints in the same API
2. **Use descriptive names**: Choose clear names for APIs and methods
3. **Document everything**: Add descriptions to APIs, endpoints, and parameters
4. **Version control**: Commit both configuration and generated files
5. **Regenerate after changes**: Always regenerate after modifying configuration
6. **Test generated code**: Verify generated APIs work as expected

## Troubleshooting

### Common Issues

1. **Configuration parsing errors**: Check YAML syntax and indentation
2. **Import errors**: Ensure generated file path is correct
3. **Type errors**: Verify parameter types in configuration
4. **Missing methods**: Check if endpoints are properly defined

### Debug Tips

1. Use `--dry-run` to preview generated code
2. Use `--verbose` for detailed generation logs
3. Check configuration file syntax with a YAML validator
4. Verify base URLs and endpoint paths are correct

## Advanced Features

### Path Parameters

Use curly braces in paths for dynamic parameters:

```yaml
endpoints:
  - name: get_movie_details
    path: "movie/{movie_id}"
    parameters:
      - name: movie_id
        type: int
        location: path
        required: true
```

### Custom Headers

Add API-specific or endpoint-specific headers:

```yaml
apis:
  - name: auth
    headers:
      Authorization: "Bearer TOKEN"
    endpoints:
      - name: get_profile
        headers:
          X-Custom-Header: "value"
```

### Multiple Base URLs

Different APIs can have different base URLs:

```yaml
apis:
  - name: movies
    base_url: "https://api.themoviedb.org/3/"
  - name: news
    base_url: "https://newsapi.org/v2/"
```

## Migration Guide

To migrate from DioHelper to generated APIs:

1. **Analyze existing API calls** in your Bloc files
2. **Create configuration** for all APIs
3. **Generate API classes** using the CLI tool
4. **Update imports** in Bloc files
5. **Replace DioHelper calls** with generated API methods
6. **Test thoroughly** to ensure compatibility
7. **Remove old DioHelper** once migration is complete

This approach ensures a smooth transition while maintaining all existing functionality.
