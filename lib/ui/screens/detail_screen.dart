import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sqlite/models/meals.response.dart';
import 'package:flutter_sqlite/services/local/local.service.dart';
import 'package:flutter_sqlite/services/remote/remote_service.dart';

class DetailScreen extends StatefulWidget {
  final String id;
  final VoidCallback? reloadData;
  const DetailScreen({super.key, required this.id, this.reloadData});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {

  bool isLoading = false;
  Meals? detailMeal;
  bool isFavorited = false;

  @override
  void initState() {
    super.initState();
    getDetailMeal();
  }

  void getDetailMeal() async {
    try {
      setState(() {
        isLoading = true;
      });
      isFavorited = await LocalService().isFavorited(widget.id);

      if (isFavorited) {
        detailMeal = await LocalService().getFavoriteMeal(widget.id);
      } else {
        final meal = await RemoteService().fetchMealsById(widget.id);
        detailMeal = meal.meals?.first;
      }
    } catch (e) {
      debugPrint('Error fetching meal details: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) => {
        if (widget.reloadData != null) {
          widget.reloadData!(),
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(detailMeal?.strMeal ?? "Detail Meal"),
          actions: [
            IconButton(
              onPressed: () async {
                if (isFavorited) {
                  await LocalService().deleteMeal(widget.id);
                } else {
                  await LocalService().insertMeal(detailMeal!);
                }
                setState(() {
                  isFavorited = !isFavorited;
                });
              },
              icon: Icon(isFavorited ? Icons.favorite : Icons.favorite_border)
            )
          ],
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : detailMeal == null
                ? const Center(child: Text('No details available'))
                : SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InteractiveViewer(
                    panEnabled: false,
                    child: Center(
                      child: Hero(
                        tag: detailMeal?.idMeal ?? "no id",
                        child: Material(
                          child: CachedNetworkImage(
                            imageUrl: detailMeal?.strMealThumb ?? "",
                          ),
                        ),
                      ),
                    ),
                  ),
                SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detailMeal?.strMeal ?? "",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('Instruction'),
                      SizedBox(height: 6),
                      Text('${detailMeal?.strInstructions}'),
                    ],
                  ),
                ),
              ],
            ),
          )
      ),
    );
  }
}