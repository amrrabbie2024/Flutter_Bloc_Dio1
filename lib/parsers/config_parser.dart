import 'dart:io';
import 'package:yaml/yaml.dart';
import '../models/api_config.dart';

class ConfigParser {
  Future<ApiConfig> parseFile(String filePath) async {
    final file = File(filePath);
    final content = await file.readAsString();
    
    if (filePath.endsWith('.yaml') || filePath.endsWith('.yml')) {
      return parseYaml(content);
    } else if (filePath.endsWith('.json')) {
      return parseJson(content);
    } else {
      throw Exception('Unsupported config file format. Use .yaml, .yml, or .json');
    }
  }
  
  ApiConfig parseYaml(String yamlContent) {
    final yamlMap = loadYaml(yamlContent) as YamlMap;
    final map = _yamlToMap(yamlMap);
    return ApiConfig.fromMap(map);
  }
  
  ApiConfig parseJson(String jsonContent) {
    // For JSON parsing, you would use dart:convert
    throw UnimplementedError('JSON parsing not implemented yet');
  }
  
  Map<String, dynamic> _yamlToMap(YamlMap yamlMap) {
    final map = <String, dynamic>{};
    
    for (final entry in yamlMap.entries) {
      final key = entry.key.toString();
      final value = entry.value;
      
      if (value is YamlMap) {
        map[key] = _yamlToMap(value);
      } else if (value is YamlList) {
        map[key] = _yamlListToList(value);
      } else {
        map[key] = value;
      }
    }
    
    return map;
  }
  
  List<dynamic> _yamlListToList(YamlList yamlList) {
    final list = <dynamic>[];
    
    for (final item in yamlList) {
      if (item is YamlMap) {
        list.add(_yamlToMap(item));
      } else if (item is YamlList) {
        list.add(_yamlListToList(item));
      } else {
        list.add(item);
      }
    }
    
    return list;
  }
}
