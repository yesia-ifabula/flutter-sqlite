class MealsResponse {
  List<Meals>? meals;

  MealsResponse({this.meals});

  MealsResponse.fromJson(Map<String, dynamic> json) {
    if (json['meals'] != null) {
      meals = <Meals>[];
      json['meals'].forEach((v) {
        meals!.add(Meals.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (meals != null) {
      data['meals'] = meals!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Meals {
  String? strMeal;
  String? strMealThumb;
  String? idMeal;
  String? strCategory;
  String? strInstructions;

  Meals({this.strMeal, this.strMealThumb, this.idMeal, this.strCategory, this.strInstructions});

  Meals.fromJson(Map<String, dynamic> json) {
    strMeal = json['strMeal'];
    strMealThumb = json['strMealThumb'];
    idMeal = json['idMeal'];
    strCategory = json['strCategory'];
    strInstructions = json['strInstructions'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['strMeal'] = strMeal;
    data['strMealThumb'] = strMealThumb;
    data['idMeal'] = idMeal;
    data['strCategory'] = strCategory;
    data['strInstructions'] = strInstructions;
    return data;
  }
}

const String tableName = "favoriteMeal";

class MealFields {
  static const String idMeal = "idMeal";
  static const String strMeal = "strMeal";
  static const String strInstructions = "strInstructions";
  static const String strCategory = "strCategory";
  static const String strMealThumb = "strMealThumb";
}