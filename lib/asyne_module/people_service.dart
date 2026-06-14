import '../api_key.dart';
import 'the_people_model.dart';
import 'package:flutter/foundation.dart';
import 'people_detail_model.dart';
import 'package:http/http.dart' as http;

class PeopleService {

  final _baseUrl = "https://api.themoviedb.org/3/person";

  Future<ThePeopleModel> read() async{
    try{
      if (apikey == 'YOUR_TMDB_API_KEY') {
        throw Exception('TMDB API key is missing. Replace YOUR_TMDB_API_KEY in api_key.dart.');
      }
      final url = "$_baseUrl/popular?api_key=$apikey";
      http.Response res = await http.get(Uri.parse(url));
      if(res.statusCode == 200){
        return compute(thePeopleModelFromJson, res.body);
      }
      else{
        throw Exception("Error statuscode: ${res.statusCode}, body: ${res.body}");
      }
    }catch(e){
      throw Exception("Error:${e.toString()}");
    }
  }

  Future<PeopleDetailModel> get(String peopleId) async{

    try{
      if (apikey == 'YOUR_TMDB_API_KEY') {
        throw Exception('TMDB API key is missing. Replace YOUR_TMDB_API_KEY in api_key.dart.');
      }
      final url = "$_baseUrl/$peopleId?api_key=$apikey";
      http.Response res = await http.get(Uri.parse(url));
      if(res.statusCode == 200){
        return compute(peopleDetailModelFromJson, res.body);
      }
      else{
        throw Exception("Error statuscode: ${res.statusCode}, body: ${res.body}");
      }
    }catch(e){
      throw Exception("Error:${e.toString()}");
    }
  }
}
