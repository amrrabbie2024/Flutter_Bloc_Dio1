import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

// Import the generated APIs instead of DioHelper
import '../../../core/api/generated_apis.dart';

part 'events.dart';
part 'model.dart';
part 'states.dart';

class MoviesBloc extends Bloc<MoviesEvents, MoviesStates> {
  MoviesBloc() : super(MoviesStates()) {
    on<GetMoviesEvent>(_getMoviesData);
  }

  Future<void> _getMoviesData(GetMoviesEvent event, Emitter<MoviesStates> emit) async {
    emit(GetMoviesLoadingState());
    
    // Use the generated API instead of DioHelper
    final response = await ApiFactory.movies.discoverMovies(
      "2001486a0f63e9e4ef9c4da157ef37cd",
      page: event.page,
      sort_by: event.sortBy,
    );
    
    if (response.isSucess) {
      final model = MoviesData.fromJson(response.data);
      emit(GetMoviesSucessState(list: model.list));
    } else {
      print("Error: ${response.msg}");
      emit(GetMoviesFailedState(msg: response.msg));
    }
  }
}

// Enhanced events to support more parameters
abstract class MoviesEvents {}

class GetMoviesEvent extends MoviesEvents {
  final int? page;
  final String? sortBy;
  final int? year;
  final String? genre;
  
  GetMoviesEvent({
    this.page,
    this.sortBy,
    this.year,
    this.genre,
  });
}

// Example of how to use the new API methods
class SearchMoviesEvent extends MoviesEvents {
  final String query;
  final int? page;
  
  SearchMoviesEvent({
    required this.query,
    this.page,
  });
}

class GetMovieDetailsEvent extends MoviesEvents {
  final int movieId;
  
  GetMovieDetailsEvent({required this.movieId});
}

// Enhanced Bloc with multiple API methods
class EnhancedMoviesBloc extends Bloc<MoviesEvents, MoviesStates> {
  EnhancedMoviesBloc() : super(MoviesStates()) {
    on<GetMoviesEvent>(_getMoviesData);
    on<SearchMoviesEvent>(_searchMovies);
    on<GetMovieDetailsEvent>(_getMovieDetails);
  }

  Future<void> _getMoviesData(GetMoviesEvent event, Emitter<MoviesStates> emit) async {
    emit(GetMoviesLoadingState());
    
    final response = await ApiFactory.movies.discoverMovies(
      "2001486a0f63e9e4ef9c4da157ef37cd",
      page: event.page ?? 1,
      sort_by: event.sortBy ?? "popularity.desc",
      year: event.year,
      genre: event.genre,
    );
    
    if (response.isSucess) {
      final model = MoviesData.fromJson(response.data);
      emit(GetMoviesSucessState(list: model.list));
    } else {
      emit(GetMoviesFailedState(msg: response.msg));
    }
  }

  Future<void> _searchMovies(SearchMoviesEvent event, Emitter<MoviesStates> emit) async {
    emit(GetMoviesLoadingState());
    
    final response = await ApiFactory.movies.searchMovies(
      "2001486a0f63e9e4ef9c4da157ef37cd",
      event.query,
      page: event.page ?? 1,
    );
    
    if (response.isSucess) {
      final model = MoviesData.fromJson(response.data);
      emit(GetMoviesSucessState(list: model.list));
    } else {
      emit(GetMoviesFailedState(msg: response.msg));
    }
  }

  Future<void> _getMovieDetails(GetMovieDetailsEvent event, Emitter<MoviesStates> emit) async {
    emit(GetMoviesLoadingState());
    
    final response = await ApiFactory.movies.getMovieDetails(
      event.movieId,
      "2001486a0f63e9e4ef9c4da157ef37cd",
    );
    
    if (response.isSucess) {
      // Handle movie details response
      emit(GetMovieDetailsSuccessState(movie: response.data));
    } else {
      emit(GetMoviesFailedState(msg: response.msg));
    }
  }
}

// Additional state for movie details
class GetMovieDetailsSuccessState extends MoviesStates {
  final dynamic movie;
  
  GetMovieDetailsSuccessState({required this.movie});
}
