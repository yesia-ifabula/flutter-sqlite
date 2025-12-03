import 'dart:convert';

import 'package:flutter_sqlite/models/meals.response.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class RemoteService {
  static const String baseUrl = "https://www.themealdb.com/api/json/v1/1";
  
  Future<MealsResponse> fetchMealsCategory(String category) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/filter.php?c=$category'));
      if (response.statusCode == 200) {
        return MealsResponse.fromJson(jsonDecode(response.body));
      } else {
        debugPrint('Error: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to load meals');
      }
    } catch (e) {
      throw 'Failed to load meals';
    }
  }

  Future<MealsResponse> fetchMealsById(String id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/lookup.php?i=$id'));
      if (response.statusCode == 200) {
        return MealsResponse.fromJson(jsonDecode(response.body));
      } else {
        throw 'Failed to load meals';
      }
    } catch (e) {
      throw 'Failed to load meals';
    }
  }
}