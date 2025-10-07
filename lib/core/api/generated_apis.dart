// GENERATED CODE - DO NOT MODIFY BY HAND
// Generated on: 2025-10-07T11:00:22.676597
//
// This file contains all API classes consolidated into a single file.
// To regenerate this file, run: dart run bin/api_generator.dart

import 'package:dio/dio.dart';

/// Base class for all API clients
abstract class BaseApi {
  late final Dio _dio;
  final String baseUrl;

  BaseApi({required this.baseUrl}) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: Duration(milliseconds: 30000),
      receiveTimeout: Duration(milliseconds: 30000),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
    ));
    _setupLogging();
  }

  void _setupLogging() {
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => print(obj),
    ));
  }

  Future<CustomResponse> get(String path, {Map<String, dynamic>? data}) async {
    try {
      final response = await _dio.get(path, queryParameters: data);
      return CustomResponse(
        isSucess: true,
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (ex) {
      return CustomResponse(
        isSucess: false,
        data: ex.response?.data,
        statusCode: ex.response?.statusCode,
        msg: ex.response?.data?["message"] ?? ex.message ?? "Unknown error",
      );
    }
  }

  Future<CustomResponse> send(String path, {Map<String, dynamic>? data}) async {
    try {
      final response = await _dio.post(path, data: data);
      return CustomResponse(
        isSucess: true,
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (ex) {
      return CustomResponse(
        isSucess: false,
        data: ex.response?.data,
        statusCode: ex.response?.statusCode,
        msg: ex.response?.data?["message"] ?? ex.message ?? "Unknown error",
      );
    }
  }

  Future<CustomResponse> request(
    String method,
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.request(
        path,
        options: Options(method: method),
        data: data,
        queryParameters: queryParameters,
      );
      return CustomResponse(
        isSucess: true,
        data: response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (ex) {
      return CustomResponse(
        isSucess: false,
        data: ex.response?.data,
        statusCode: ex.response?.statusCode,
        msg: ex.response?.data?["message"] ?? ex.message ?? "Unknown error",
      );
    }
  }
}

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

/// API client for The Movie Database (TMDb)
class MoviesApi extends BaseApi {
  MoviesApi() : super(baseUrl: "https://api.themoviedb.org/3/");

  /// Discover movies with various filters
  Future<CustomResponse> discoverMovies(String api_key,
      {int? page, String? sort_by, int? year, String? genre}) async {
    final queryParams = <String, dynamic>{};
    queryParams["api_key"] = api_key;
    if (page != null) queryParams["page"] = page;
    if (sort_by != null) queryParams["sort_by"] = sort_by;
    if (year != null) queryParams["year"] = year;
    if (genre != null) queryParams["genre"] = genre;
    final headers = <String, String>{
      "Authorization": "Bearer YOUR_TMDB_API_KEY",
    };
    return await get("discover/movie", data: queryParams);
  }

  /// Get detailed information about a specific movie
  Future<CustomResponse> getMovieDetails(int movie_id, String api_key) async {
    final queryParams = <String, dynamic>{};
    queryParams["api_key"] = api_key;
    final headers = <String, String>{
      "Authorization": "Bearer YOUR_TMDB_API_KEY",
    };
    return await get("movie/${movie_id}", data: queryParams);
  }

  /// Search for movies by title
  Future<CustomResponse> searchMovies(String api_key, String query,
      {int? page}) async {
    final queryParams = <String, dynamic>{};
    queryParams["api_key"] = api_key;
    queryParams["query"] = query;
    if (page != null) queryParams["page"] = page;
    final headers = <String, String>{
      "Authorization": "Bearer YOUR_TMDB_API_KEY",
    };
    return await get("search/movie", data: queryParams);
  }
}

/// Authentication API for user login and registration
class AuthApi extends BaseApi {
  AuthApi() : super(baseUrl: "https://thimar.amr.aait-d.com/api/");

  /// User login endpoint
  Future<CustomResponse> login(String email, String password,
      {String? device_token}) async {
    final requestBody = <String, dynamic>{};
    requestBody["email"] = email;
    requestBody["password"] = password;
    if (device_token != null) requestBody["device_token"] = device_token;
    return await send("login", data: requestBody);
  }

  /// User registration endpoint
  Future<CustomResponse> register(String name, String email, String password,
      String password_confirmation, String phone) async {
    final requestBody = <String, dynamic>{};
    requestBody["name"] = name;
    requestBody["email"] = email;
    requestBody["password"] = password;
    requestBody["password_confirmation"] = password_confirmation;
    requestBody["phone"] = phone;
    return await send("register", data: requestBody);
  }

  /// User logout endpoint
  Future<CustomResponse> logout() async {
    return await send("logout");
  }
}

/// API for managing cities and locations
class CitiesApi extends BaseApi {
  CitiesApi() : super(baseUrl: "https://thimar.amr.aait-d.com/api/");

  /// Get list of cities for a specific country
  Future<CustomResponse> getCities(int country_id) async {
    return await get("cities/${country_id}");
  }
}

/// API for product categories
class CategoriesApi extends BaseApi {
  CategoriesApi() : super(baseUrl: "https://thimar.amr.aait-d.com/api/");

  /// Get all product categories
  Future<CustomResponse> getCategories() async {
    return await get("categories");
  }
}

/// API for home page sliders
class SlidersApi extends BaseApi {
  SlidersApi() : super(baseUrl: "https://thimar.amr.aait-d.com/api/");

  /// Get all home page sliders
  Future<CustomResponse> getSliders() async {
    return await get("sliders");
  }
}

/// News API for fetching latest news
class NewsApi extends BaseApi {
  NewsApi() : super(baseUrl: "https://newsapi.org/v2/");

  /// Get top headlines from news sources
  Future<CustomResponse> getTopHeadlines(String apiKey,
      {String? country,
      String? category,
      String? sources,
      int? page,
      int? pageSize}) async {
    final queryParams = <String, dynamic>{};
    queryParams["apiKey"] = apiKey;
    if (country != null) queryParams["country"] = country;
    if (category != null) queryParams["category"] = category;
    if (sources != null) queryParams["sources"] = sources;
    if (page != null) queryParams["page"] = page;
    if (pageSize != null) queryParams["pageSize"] = pageSize;
    final headers = <String, String>{
      "X-API-Key": "YOUR_NEWS_API_KEY",
    };
    return await get("top-headlines", data: queryParams);
  }
}

/// Factory class for easy access to all API clients
class ApiFactory {
  static final movies = MoviesApi();
  static final auth = AuthApi();
  static final cities = CitiesApi();
  static final categories = CategoriesApi();
  static final sliders = SlidersApi();
  static final news = NewsApi();
}
