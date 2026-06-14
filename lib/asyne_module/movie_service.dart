import '../api_key.dart';
import 'the_movie_model.dart';
import 'package:flutter/foundation.dart';
import 'movie_detail_model.dart';
import 'package:http/http.dart' as http;

class MovieService {

  final _baseUrl = "https://api.themoviedb.org/3/movie";

  Future<TheMovieModel> read() async{
    try{
      if (apikey == 'YOUR_TMDB_API_KEY') {
        throw Exception('TMDB API key is missing. Replace YOUR_TMDB_API_KEY in api_key.dart.');
      }
      final url = "$_baseUrl/now_playing?api_key=$apikey";
      http.Response res = await http.get(Uri.parse(url));
      if(res.statusCode == 200){
        return compute(theMovieModelFromJson, res.body);
      }
      else{
        throw Exception("Error statuscode: ${res.statusCode}, body: ${res.body}");
      }
    }catch(e){
      throw Exception("Error:${e.toString()}");
    }
  }

  Future<MovieDetailModel> get(String movieId) async{

    try{
      if (apikey == 'YOUR_TMDB_API_KEY') {
        throw Exception('TMDB API key is missing. Replace YOUR_TMDB_API_KEY in api_key.dart.');
      }
      final url = "$_baseUrl/$movieId?api_key=$apikey";
      http.Response res = await http.get(Uri.parse(url));
      if(res.statusCode == 200){
        return compute(movieDetailModelFromJson, res.body);
      }
      else{
        throw Exception("Error statuscode: ${res.statusCode}, body: ${res.body}");
      }
    }catch(e){
      throw Exception("Error:${e.toString()}");
    }
  }
}
