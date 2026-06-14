import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'product_model.dart';

class ProductService {


  Future< List<ProductModel>> search( String title) async{

    if(title.isEmpty){
      return [];
    }
    
    try{
      final url = "https://api.escuelajs.co/api/v1/products/?title=$title";
      http.Response res = await http.get(Uri.parse(url));
      if(res.statusCode == 200){
        return productModelFromJson(res.body);
      }
      else{
        throw Exception("Error statuscode: ${res.toString()}");
      }
    }catch(e){
      throw Exception("Error:${e.toString()}");
    }
  }
  
  Future< List<ProductModel>> readApi() async{
    try{
      final url = "https://api.escuelajs.co/api/v1/products";
      http.Response res = await http.get(Uri.parse(url));
      if(res.statusCode == 200){
        return productModelFromJson(res.body);
      }
      else{
        throw Exception("Error statuscode: ${res.toString()}");
      }
    }catch(e){
      throw Exception("Error:${e.toString()}");
    }
  }

}
