import 'package:dart_style/dart_style.dart';
import '../models/api_config.dart';

class FileConsolidator {
  final DartFormatter _formatter = DartFormatter();
  
  String consolidate(List<String> apiClasses, GlobalConfig globalConfig) {
    final buffer = StringBuffer();
    
    // File header
    buffer.writeln(_generateFileHeader());
    
    // Imports
    buffer.writeln(_generateImports());
    
    // Base API class
    buffer.writeln(_generateBaseApiClass(globalConfig));
    
    // Custom Response class (if not already defined)
    buffer.writeln(_generateCustomResponseClass());
    
    // Generated API classes
    for (final apiClass in apiClasses) {
      buffer.writeln(apiClass);
    }
    
    // API Factory class for easy access
    buffer.writeln(_generateApiFactory(apiClasses));
    
    try {
      return _formatter.format(buffer.toString());
    } catch (e) {
      // If formatting fails, return unformatted code
      print('Warning: Could not format generated code: $e');
      return buffer.toString();
    }
  }
  
  String _generateFileHeader() {
    final now = DateTime.now();
    return '''
// GENERATED CODE - DO NOT MODIFY BY HAND
// Generated on: ${now.toIso8601String()}
// 
// This file contains all API classes consolidated into a single file.
// To regenerate this file, run: dart run bin/api_generator.dart

''';
  }
  
  String _generateImports() {
    return '''
import 'package:dio/dio.dart';

''';
  }
  
  String _generateBaseApiClass(GlobalConfig globalConfig) {
    final buffer = StringBuffer();
    
    buffer.writeln('/// Base class for all API clients');
    buffer.writeln('abstract class BaseApi {');
    buffer.writeln('  late final Dio _dio;');
    buffer.writeln('  final String baseUrl;');
    buffer.writeln();
    
    // Constructor
    buffer.writeln('  BaseApi({required this.baseUrl}) {');
    buffer.writeln('    _dio = Dio(BaseOptions(');
    buffer.writeln('      baseUrl: baseUrl,');
    
    if (globalConfig.timeout != null) {
      buffer.writeln('      connectTimeout: Duration(milliseconds: ${globalConfig.timeout}),');
      buffer.writeln('      receiveTimeout: Duration(milliseconds: ${globalConfig.timeout}),');
    }
    
    if (globalConfig.defaultHeaders.isNotEmpty) {
      buffer.writeln('      headers: {');
      globalConfig.defaultHeaders.forEach((key, value) {
        buffer.writeln('        "$key": "$value",');
      });
      buffer.writeln('      },');
    }
    
    buffer.writeln('    ));');
    
    if (globalConfig.enableLogging) {
      buffer.writeln('    _setupLogging();');
    }
    
    buffer.writeln('  }');
    buffer.writeln();
    
    // Logging setup
    if (globalConfig.enableLogging) {
      buffer.writeln('  void _setupLogging() {');
      buffer.writeln('    _dio.interceptors.add(LogInterceptor(');
      buffer.writeln('      requestBody: true,');
      buffer.writeln('      responseBody: true,');
      buffer.writeln('      logPrint: (obj) => print(obj),');
      buffer.writeln('    ));');
      buffer.writeln('  }');
      buffer.writeln();
    }
    
    // GET method
    buffer.writeln('  Future<CustomResponse> get(String path, {Map<String, dynamic>? data}) async {');
    buffer.writeln('    try {');
    buffer.writeln('      final response = await _dio.get(path, queryParameters: data);');
    buffer.writeln('      return CustomResponse(');
    buffer.writeln('        isSucess: true,');
    buffer.writeln('        data: response.data,');
    buffer.writeln('        statusCode: response.statusCode,');
    buffer.writeln('      );');
    buffer.writeln('    } on DioException catch (ex) {');
    buffer.writeln('      return CustomResponse(');
    buffer.writeln('        isSucess: false,');
    buffer.writeln('        data: ex.response?.data,');
    buffer.writeln('        statusCode: ex.response?.statusCode,');
    buffer.writeln('        msg: ex.response?.data?["message"] ?? ex.message ?? "Unknown error",');
    buffer.writeln('      );');
    buffer.writeln('    }');
    buffer.writeln('  }');
    buffer.writeln();
    
    // POST method
    buffer.writeln('  Future<CustomResponse> send(String path, {Map<String, dynamic>? data}) async {');
    buffer.writeln('    try {');
    buffer.writeln('      final response = await _dio.post(path, data: data);');
    buffer.writeln('      return CustomResponse(');
    buffer.writeln('        isSucess: true,');
    buffer.writeln('        data: response.data,');
    buffer.writeln('        statusCode: response.statusCode,');
    buffer.writeln('      );');
    buffer.writeln('    } on DioException catch (ex) {');
    buffer.writeln('      return CustomResponse(');
    buffer.writeln('        isSucess: false,');
    buffer.writeln('        data: ex.response?.data,');
    buffer.writeln('        statusCode: ex.response?.statusCode,');
    buffer.writeln('        msg: ex.response?.data?["message"] ?? ex.message ?? "Unknown error",');
    buffer.writeln('      );');
    buffer.writeln('    }');
    buffer.writeln('  }');
    buffer.writeln();
    
    // Generic request method
    buffer.writeln('  Future<CustomResponse> request(String method, String path, {');
    buffer.writeln('    Map<String, dynamic>? data,');
    buffer.writeln('    Map<String, dynamic>? queryParameters,');
    buffer.writeln('  }) async {');
    buffer.writeln('    try {');
    buffer.writeln('      final response = await _dio.request(');
    buffer.writeln('        path,');
    buffer.writeln('        options: Options(method: method),');
    buffer.writeln('        data: data,');
    buffer.writeln('        queryParameters: queryParameters,');
    buffer.writeln('      );');
    buffer.writeln('      return CustomResponse(');
    buffer.writeln('        isSucess: true,');
    buffer.writeln('        data: response.data,');
    buffer.writeln('        statusCode: response.statusCode,');
    buffer.writeln('      );');
    buffer.writeln('    } on DioException catch (ex) {');
    buffer.writeln('      return CustomResponse(');
    buffer.writeln('        isSucess: false,');
    buffer.writeln('        data: ex.response?.data,');
    buffer.writeln('        statusCode: ex.response?.statusCode,');
    buffer.writeln('        msg: ex.response?.data?["message"] ?? ex.message ?? "Unknown error",');
    buffer.writeln('      );');
    buffer.writeln('    }');
    buffer.writeln('  }');
    buffer.writeln('}');
    buffer.writeln();
    
    return buffer.toString();
  }
  
  String _generateCustomResponseClass() {
    return '''
/// Custom response wrapper for API calls
class CustomResponse {
  final String msg;
  final int? statusCode;
  final bool isSucess;
  final dynamic data;

  CustomResponse({
    this.msg = "",
    this.statusCode,
    required this.isSucess,
    this.data,
  });
}

''';
  }
  
  String _generateApiFactory(List<String> apiClasses) {
    final buffer = StringBuffer();
    
    buffer.writeln('/// Factory class for easy access to all API clients');
    buffer.writeln('class ApiFactory {');
    
    // Extract class names from generated classes
    final classNames = <String>[];
    for (final apiClass in apiClasses) {
      final match = RegExp(r'class (\w+Api)').firstMatch(apiClass);
      if (match != null) {
        classNames.add(match.group(1)!);
      }
    }
    
    // Generate static instances
    for (final className in classNames) {
      final instanceName = _camelCase(className.replaceAll('Api', ''));
      buffer.writeln('  static final $instanceName = $className();');
    }
    
    buffer.writeln('}');
    
    return buffer.toString();
  }
  
  String _camelCase(String text) {
    if (text.isEmpty) return text;
    return text[0].toLowerCase() + text.substring(1);
  }
}
