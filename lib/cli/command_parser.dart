import 'package:args/args.dart';

class CommandParser {
  late final ArgParser _parser;
  
  CommandParser() {
    _parser = ArgParser()
      ..addFlag(
        'help',
        abbr: 'h',
        help: 'Show usage information',
        negatable: false,
      )
      ..addOption(
        'config',
        abbr: 'c',
        help: 'Path to the API configuration file',
        defaultsTo: 'api_config.yaml',
      )
      ..addOption(
        'output',
        abbr: 'o',
        help: 'Output file path for generated API classes',
        defaultsTo: 'lib/core/api/generated_apis.dart',
      )
      ..addFlag(
        'verbose',
        abbr: 'v',
        help: 'Enable verbose output',
        negatable: false,
      )
      ..addFlag(
        'dry-run',
        help: 'Show what would be generated without writing files',
        negatable: false,
      )
      ..addOption(
        'base-url',
        help: 'Override base URL for all APIs',
      )
      ..addMultiOption(
        'include',
        help: 'Include only specific API groups (can be used multiple times)',
      )
      ..addMultiOption(
        'exclude',
        help: 'Exclude specific API groups (can be used multiple times)',
      );
  }
  
  ArgResults parse(List<String> arguments) {
    return _parser.parse(arguments);
  }
  
  String get usage {
    return '''
API Code Generator

Generates consolidated API classes from configuration files.

Usage: dart run bin/api_generator.dart [options]

${_parser.usage}

Examples:
  # Generate APIs from default config
  dart run bin/api_generator.dart
  
  # Use custom config and output path
  dart run bin/api_generator.dart -c my_apis.yaml -o lib/api/all_apis.dart
  
  # Generate only specific API groups
  dart run bin/api_generator.dart --include auth --include movies
  
  # Dry run to see what would be generated
  dart run bin/api_generator.dart --dry-run
  
  # Verbose output for debugging
  dart run bin/api_generator.dart -v
''';
  }
}
