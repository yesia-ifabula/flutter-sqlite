import 'package:flutter/material.dart';
import 'package:flutter_sqlite/services/local/local.service.dart';
import 'package:flutter_sqlite/ui/screens/detail_screen.dart';
import 'package:flutter_sqlite/ui/widgets/item_meal_widget.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> with SingleTickerProviderStateMixin{
  late TabController _tabController;
  int selectedTabIndex = 0; // Menyimpan indeks tab yang dipilih
  List<String> categories = ['Seafood', 'Dessert', 'Lamb', 'Pasta', 'Vegan'];
  String get currentCategory => categories[selectedTabIndex];
  late Future<List<List>> futureFavorites;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() {
      setState(() {
        selectedTabIndex = _tabController.index;
      });
    });
    futureFavorites = loadFavorites();
  }

  Future<List<List>> loadFavorites() async {
    List<List> results = [];
    for (var cat in categories) {
      final list = await LocalService().getListFavoriteMeals(cat);
      results.add(list);
    }
    return results;
  }

  // Fungsi callback untuk memicu reload data
  void reloadData() {
    setState(() {
      futureFavorites = loadFavorites(); // Memuat ulang data
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$currentCategory Favorite'),
        bottom: TabBar(
          controller: _tabController,
          indicatorSize: TabBarIndicatorSize.tab,
          tabs: [
            Tab(text: 'Seafood'),
            Tab(text: 'Dessert'),
            Tab(text: 'Lamb'),
            Tab(text: 'Pasta'),
            Tab(text: 'Vegan'),
          ],
        ),
      ),
      body: FutureBuilder(
        future: futureFavorites,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            final allFavorites = snapshot.data ?? [];
            return TabBarView(
              controller: _tabController,
              children: categories.asMap().entries.map((entry) {
                final index = entry.key;
                final category = entry.value;
                final meals = allFavorites[index];

                if (meals.isEmpty) {
                  return Center(child: Text('No favorite meals in this category.'));
                }

                return ListView.builder(
                  itemCount: meals.length,
                  itemBuilder: (context, index) {
                    final meal = meals[index];
                    return GestureDetector(
                      child: ItemMealWidgets(meal: meal),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailScreen(
                              id: meal.idMeal ?? "",
                              reloadData: reloadData,
                              ),
                          ),
                        );
                        setState(() {
                          futureFavorites = loadFavorites(); // Reload data
                        });
                      },
                    );
                  },
                );
              }).toList(),
            );
          }
        },
      ),
    );
  }
}
