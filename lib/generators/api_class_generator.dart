import '../models/api_config.dart';

class ApiClassGenerator {
  String generateApiClass(ApiDefinition api) {
    final className = '${_capitalize(api.name)}Api';
    final buffer = StringBuffer();
    
    // Class documentation
    if (api.description != null) {
      buffer.writeln('/// ${api.description}');
    }
    buffer.writeln('class $className extends BaseApi {');
    
    // Constructor
    buffer.writeln('  $className() : super(baseUrl: "${api.baseUrl}");');
    buffer.writeln();
    
    // Generate methods for each endpoint
    for (final endpoint in api.endpoints) {
      buffer.writeln(_generateMethod(endpoint, api));
      buffer.writeln();
    }
    
    buffer.writeln('}');
    
    return buffer.toString();
  }
  
  String _generateMethod(ApiEndpoint endpoint, ApiDefinition api) {
    final buffer = StringBuffer();
    final methodName = _camelCase(endpoint.name);
    
    // Method documentation
    if (endpoint.description != null) {
      buffer.writeln('  /// ${endpoint.description}');
    }
    
    // Method signature
    buffer.write('  Future<CustomResponse> $methodName(');
    
    // Parameters
    final requiredParams = endpoint.parameters.where((p) => p.required).toList();
    final optionalParams = endpoint.parameters.where((p) => !p.required).toList();
    
    // Required parameters
    for (int i = 0; i < requiredParams.length; i++) {
      final param = requiredParams[i];
      buffer.write('${_dartType(param.type)} ${param.name}');
      if (i < requiredParams.length - 1 || optionalParams.isNotEmpty) {
        buffer.write(', ');
      }
    }
    
    // Optional parameters
    if (optionalParams.isNotEmpty) {
      buffer.write('{');
      for (int i = 0; i < optionalParams.length; i++) {
        final param = optionalParams[i];
        buffer.write('${_dartType(param.type)}? ${param.name}');
        if (i < optionalParams.length - 1) {
          buffer.write(', ');
        }
      }
      buffer.write('}');
    }
    
    buffer.writeln(') async {');
    
    // Method body
    final path = _processPath(endpoint.path, endpoint.parameters);
    
    // Build query parameters
    if (endpoint.parameters.where((p) => p.location == 'query').isNotEmpty) {
      buffer.writeln('    final queryParams = <String, dynamic>{};');
      for (final param in endpoint.parameters.where((p) => p.location == 'query')) {
        if (param.required) {
          buffer.writeln('    queryParams["${param.name}"] = ${param.name};');
        } else {
          buffer.writeln('    if (${param.name} != null) queryParams["${param.name}"] = ${param.name};');
        }
      }
    }
    
    // Build request body
    final bodyParams = endpoint.parameters.where((p) => p.location == 'body').toList();
    if (bodyParams.isNotEmpty) {
      buffer.writeln('    final requestBody = <String, dynamic>{};');
      for (final param in bodyParams) {
        if (param.required) {
          buffer.writeln('    requestBody["${param.name}"] = ${param.name};');
        } else {
          buffer.writeln('    if (${param.name} != null) requestBody["${param.name}"] = ${param.name};');
        }
      }
    }
    
    // Build headers
    if (api.headers.isNotEmpty || endpoint.headers.isNotEmpty) {
      buffer.writeln('    final headers = <String, String>{');
      api.headers.forEach((key, value) {
        buffer.writeln('      "$key": "$value",');
      });
      endpoint.headers.forEach((key, value) {
        buffer.writeln('      "$key": "$value",');
      });
      buffer.writeln('    };');
    }
    
    // Make the request
    final method = endpoint.method.toLowerCase();
    buffer.write('    return await ');
    
    if (method == 'get') {
      buffer.write('get("$path"');
      if (endpoint.parameters.where((p) => p.location == 'query').isNotEmpty) {
        buffer.write(', data: queryParams');
      }
    } else if (method == 'post') {
      buffer.write('send("$path"');
      if (bodyParams.isNotEmpty) {
        buffer.write(', data: requestBody');
      }
    } else {
      // For other methods, use a generic approach
      buffer.write('request("$method", "$path"');
      if (bodyParams.isNotEmpty) {
        buffer.write(', data: requestBody');
      } else if (endpoint.parameters.where((p) => p.location == 'query').isNotEmpty) {
        buffer.write(', queryParameters: queryParams');
      }
    }
    
    buffer.writeln(');');
    buffer.writeln('  }');
    
    return buffer.toString();
  }
  
  String _processPath(String path, List<ApiParameter> parameters) {
    var processedPath = path;
    
    // Replace path parameters
    for (final param in parameters.where((p) => p.location == 'path')) {
      processedPath = processedPath.replaceAll('{${param.name}}', '\${${param.name}}');
    }
    
    return processedPath;
  }
  
  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
  
  String _camelCase(String text) {
    final words = text.split(RegExp(r'[_\s-]+'));
    if (words.isEmpty) return text;
    
    final result = words.first.toLowerCase();
    final capitalizedWords = words.skip(1).map((word) => _capitalize(word.toLowerCase()));
    
    return result + capitalizedWords.join('');
  }
  
  String _dartType(String type) {
    switch (type.toLowerCase()) {
      case 'string':
        return 'String';
      case 'int':
      case 'integer':
        return 'int';
      case 'double':
      case 'number':
        return 'double';
      case 'bool':
      case 'boolean':
        return 'bool';
      case 'list':
      case 'array':
        return 'List<dynamic>';
      case 'map':
      case 'object':
        return 'Map<String, dynamic>';
      default:
        return 'dynamic';
    }
  }
}
