import 'package:flutter/material.dart';
import 'package:flutter_sqlite/services/remote/remote_service.dart';
import 'package:flutter_sqlite/ui/screens/detail_screen.dart';
import 'package:flutter_sqlite/ui/screens/favorite_screen.dart';
import 'package:flutter_sqlite/ui/widgets/item_meal_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  int currentIndex = 0;
  List<String> categories = ['Seafood', 'Dessert', 'Lamb', 'Pasta', 'Vegan'];
  String get currentCategory => categories[currentIndex];

  @override
  void initState(){
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Recipe ' + currentCategory),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favorites'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FavoriteScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: Center(
        child: Center(
          child: FutureBuilder(
            future: RemoteService().fetchMealsCategory(currentCategory),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return CircularProgressIndicator();
              } else if (snapshot.hasError) {
                return Column(
                  children: [
                    Text('Error: ${snapshot.error}'),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          RemoteService().fetchMealsCategory(currentCategory);
                        });
                      },
                      child: Text('Retry'))
                  ],
                );
              } else {
                final listMeal = snapshot.data?.meals ?? [];
                return ListView.builder(
                  itemCount: listMeal.length,
                  itemBuilder: (context, index) {
                    final meal = listMeal[index];
                    return GestureDetector(
                      child: ItemMealWidgets(meal: meal),
                      onTap: () {
                        // Handle item tap
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailScreen(id: meal.idMeal ?? ""),
                          ),
                        );  
                      },
                    );
                  },
                );
              }
            },
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // Menambahkan properti ini untuk mendukung lebih dari 3 item
        selectedItemColor: Colors.blue, // Menambahkan warna untuk item yang dipilih
        unselectedItemColor: Colors.grey, // Menambahkan warna untuk item yang tidak dipilih
        currentIndex: currentIndex, // Menambahkan properti ini untuk mencocokkan item yang dipilih dengan indeks saat ini
        onTap: (value) => {
          if (value >= 0 && value < categories.length) {
            setState(() {
              currentIndex = value;
            })
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.set_meal),
            label: 'Seafood',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.cake),
            label: 'Desserts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lunch_dining),
            label: 'Lamb',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_pizza),
            label: 'Pasta',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.eco),
            label: 'Vegan',
          )
        ],
      ),
    );
  }
}