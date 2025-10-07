import 'dart:io';
import 'package:args/args.dart';
import 'package:path/path.dart' as path;
import '../models/api_config.dart';
import '../parsers/config_parser.dart';
import '../generators/api_class_generator.dart';
import '../consolidators/file_consolidator.dart';

class ApiGeneratorCli {
  bool _verbose = false;
  
  Future<void> run(ArgResults results) async {
    _verbose = results['verbose'] as bool;
    
    final configPath = results['config'] as String;
    final outputPath = results['output'] as String;
    final isDryRun = results['dry-run'] as bool;
    final baseUrlOverride = results['base-url'] as String?;
    final includeGroups = results['include'] as List<String>;
    final excludeGroups = results['exclude'] as List<String>;
    
    _log('Starting API code generation...');
    _log('Config file: $configPath');
    _log('Output file: $outputPath');
    
    // Check if config file exists
    final configFile = File(configPath);
    if (!configFile.existsSync()) {
      throw Exception('Configuration file not found: $configPath');
    }
    
    // Parse configuration
    _log('Parsing configuration...');
    final parser = ConfigParser();
    final config = await parser.parseFile(configPath);
    
    // Apply filters
    var filteredApis = config.apis;
    if (includeGroups.isNotEmpty) {
      filteredApis = filteredApis.where((api) => includeGroups.contains(api.name)).toList();
      _log('Including only: ${includeGroups.join(', ')}');
    }
    if (excludeGroups.isNotEmpty) {
      filteredApis = filteredApis.where((api) => !excludeGroups.contains(api.name)).toList();
      _log('Excluding: ${excludeGroups.join(', ')}');
    }
    
    if (filteredApis.isEmpty) {
      throw Exception('No APIs to generate after applying filters');
    }
    
    // Apply base URL override
    if (baseUrlOverride != null) {
      _log('Overriding base URL: $baseUrlOverride');
      for (final api in filteredApis) {
        api.baseUrl = baseUrlOverride;
      }
    }
    
    // Generate API classes
    _log('Generating API classes...');
    final generator = ApiClassGenerator();
    final generatedClasses = <String>[];
    
    for (final api in filteredApis) {
      _log('  Generating ${api.name}Api...');
      final classCode = generator.generateApiClass(api);
      generatedClasses.add(classCode);
    }
    
    // Consolidate into single file
    _log('Consolidating classes into single file...');
    final consolidator = FileConsolidator();
    final consolidatedCode = consolidator.consolidate(
      generatedClasses,
      config.globalConfig,
    );
    
    if (isDryRun) {
      print('\n--- Generated Code (Dry Run) ---');
      print(consolidatedCode);
      print('\n--- End Generated Code ---');
      _log('Dry run completed. No files were written.');
      return;
    }
    
    // Ensure output directory exists
    final outputFile = File(outputPath);
    final outputDir = Directory(path.dirname(outputPath));
    if (!outputDir.existsSync()) {
      outputDir.createSync(recursive: true);
      _log('Created output directory: ${outputDir.path}');
    }
    
    // Write consolidated file
    await outputFile.writeAsString(consolidatedCode);
    _log('Generated API classes written to: $outputPath');
    
    // Summary
    print('\n✅ API generation completed successfully!');
    print('📁 Output: $outputPath');
    print('🔧 Generated ${filteredApis.length} API classes');
    print('📊 Total methods: ${filteredApis.fold(0, (sum, api) => sum + api.endpoints.length)}');
  }
  
  void _log(String message) {
    if (_verbose) {
      print('[INFO] $message');
    }
  }
}
