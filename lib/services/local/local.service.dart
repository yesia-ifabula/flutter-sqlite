import 'package:flutter_sqlite/models/meals.response.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class LocalService {

  Future<Database> get  database async {
    return await initDatabase();
  }

  Future<Database> initDatabase() async {
    final path = join(await getDatabasesPath(), 'meals.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE $tableName (
            ${MealFields.idMeal} TEXT NOT NULL PRIMARY KEY,
            ${MealFields.strMeal} TEXT NOT NULL,
            ${MealFields.strInstructions} TEXT NOT NULL,
            ${MealFields.strCategory} TEXT NOT NULL,
            ${MealFields.strMealThumb} TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future insertMeal(Meals meal) async {
    final db = await database;
    await db.insert(
      tableName,
      meal.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future deleteMeal(String idMeal) async {
    final db = await database;
    await db.delete(
      tableName,
      where: '${MealFields.idMeal} = ?',
      whereArgs: [idMeal],
    );
  }

  Future<List<Meals>> getListFavoriteMeals(String category) async {
    final db = await database;
    final listMeal  = await db.query(
      tableName,
      where: '${MealFields.strCategory} = ?',
      whereArgs: [category],
    );
    return listMeal.map((meal) => Meals.fromJson(meal)).toList();
  }

  Future<Meals?> getFavoriteMeal(String id) async {
    final db = await database;
    final result = await db.query(
      tableName,
      where: '${MealFields.idMeal} = ?',
      whereArgs: [id],
    );
    
    return Meals.fromJson(result.first);
  }

  Future<bool> isFavorited(String id) async {
    final db = await database;
    final result = await db.query(
      tableName,
      where: '${MealFields.idMeal} = ?',
      whereArgs: [id],
    );

    return result.isNotEmpty;
  }
}