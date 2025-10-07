class ApiConfig {
  final GlobalConfig globalConfig;
  final List<ApiDefinition> apis;
  
  ApiConfig({
    required this.globalConfig,
    required this.apis,
  });
  
  factory ApiConfig.fromMap(Map<String, dynamic> map) {
    return ApiConfig(
      globalConfig: GlobalConfig.fromMap(map['global'] ?? {}),
      apis: (map['apis'] as List<dynamic>)
          .map((api) => ApiDefinition.fromMap(api as Map<String, dynamic>))
          .toList(),
    );
  }
}

class GlobalConfig {
  final String? defaultBaseUrl;
  final Map<String, String> defaultHeaders;
  final int? timeout;
  final bool enableLogging;
  final String? authType;
  final Map<String, dynamic> authConfig;
  
  GlobalConfig({
    this.defaultBaseUrl,
    this.defaultHeaders = const {},
    this.timeout,
    this.enableLogging = true,
    this.authType,
    this.authConfig = const {},
  });
  
  factory GlobalConfig.fromMap(Map<String, dynamic> map) {
    return GlobalConfig(
      defaultBaseUrl: map['default_base_url'] as String?,
      defaultHeaders: Map<String, String>.from(map['default_headers'] ?? {}),
      timeout: map['timeout'] as int?,
      enableLogging: map['enable_logging'] as bool? ?? true,
      authType: map['auth_type'] as String?,
      authConfig: Map<String, dynamic>.from(map['auth_config'] ?? {}),
    );
  }
}

class ApiDefinition {
  String name;
  String baseUrl;
  Map<String, String> headers;
  List<ApiEndpoint> endpoints;
  String? description;
  
  ApiDefinition({
    required this.name,
    required this.baseUrl,
    this.headers = const {},
    required this.endpoints,
    this.description,
  });
  
  factory ApiDefinition.fromMap(Map<String, dynamic> map) {
    return ApiDefinition(
      name: map['name'] as String,
      baseUrl: map['base_url'] as String,
      headers: Map<String, String>.from(map['headers'] ?? {}),
      endpoints: (map['endpoints'] as List<dynamic>)
          .map((endpoint) => ApiEndpoint.fromMap(endpoint as Map<String, dynamic>))
          .toList(),
      description: map['description'] as String?,
    );
  }
}

class ApiEndpoint {
  final String name;
  final String method;
  final String path;
  final Map<String, String> headers;
  final List<ApiParameter> parameters;
  final ApiResponse? response;
  final String? description;
  final bool requiresAuth;
  
  ApiEndpoint({
    required this.name,
    required this.method,
    required this.path,
    this.headers = const {},
    this.parameters = const [],
    this.response,
    this.description,
    this.requiresAuth = false,
  });
  
  factory ApiEndpoint.fromMap(Map<String, dynamic> map) {
    return ApiEndpoint(
      name: map['name'] as String,
      method: (map['method'] as String).toUpperCase(),
      path: map['path'] as String,
      headers: Map<String, String>.from(map['headers'] ?? {}),
      parameters: (map['parameters'] as List<dynamic>? ?? [])
          .map((param) => ApiParameter.fromMap(param as Map<String, dynamic>))
          .toList(),
      response: map['response'] != null 
          ? ApiResponse.fromMap(map['response'] as Map<String, dynamic>)
          : null,
      description: map['description'] as String?,
      requiresAuth: map['requires_auth'] as bool? ?? false,
    );
  }
}

class ApiParameter {
  final String name;
  final String type;
  final bool required;
  final String location; // 'query', 'body', 'path', 'header'
  final String? description;
  final dynamic defaultValue;
  
  ApiParameter({
    required this.name,
    required this.type,
    this.required = true,
    this.location = 'query',
    this.description,
    this.defaultValue,
  });
  
  factory ApiParameter.fromMap(Map<String, dynamic> map) {
    return ApiParameter(
      name: map['name'] as String,
      type: map['type'] as String,
      required: map['required'] as bool? ?? true,
      location: map['location'] as String? ?? 'query',
      description: map['description'] as String?,
      defaultValue: map['default_value'],
    );
  }
}

class ApiResponse {
  final String type;
  final String? description;
  final Map<String, dynamic>? schema;
  
  ApiResponse({
    required this.type,
    this.description,
    this.schema,
  });
  
  factory ApiResponse.fromMap(Map<String, dynamic> map) {
    return ApiResponse(
      type: map['type'] as String,
      description: map['description'] as String?,
      schema: map['schema'] as Map<String, dynamic>?,
    );
  }
}
