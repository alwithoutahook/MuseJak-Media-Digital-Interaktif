import 'package:flutter/material.dart';
import '../data/museum_data.dart';
import 'detail_page.dart';
import '../data/favorite_data.dart';
import '../main.dart';

class HomePage extends StatefulWidget {
  final VoidCallback? onNavigateToNearby;
  const HomePage({super.key, this.onNavigateToNearby});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  Set favorites = {};
  String selectedCategory = "Semua";
  int visibleCount = 4;
  int currentIndex = 0;
  bool isFavorite(museum) {
    return favoriteList.contains(museum);
  }

  void toggleFavorite(museum) {
    setState(() {
      if (favoriteList.contains(museum)) {
        favoriteList.remove(museum);
      } else {
        favoriteList.add(museum);
      }
    });
  }
  
  // 🔍 FILTER
  List filteredMuseum() {
    List list = museumList;

    // Filter by Category
    if (selectedCategory != "Semua") {
      list = list.where((m) => m.category == selectedCategory).toList();
    }

    // Filter by Search Query
    if (_searchController.text.isNotEmpty) {
      list = list
          .where((m) => m.name
              .toLowerCase()
              .contains(_searchController.text.toLowerCase()))
          .toList();
    }

    return list.take(visibleCount).toList();
  }

  // 🔢 TOTAL DATA
  int totalData() {
    if (selectedCategory == "Semua") {
      return museumList.length;
    } else {
      return museumList
          .where((m) => m.category == selectedCategory)
          .length;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🔝 APPBAR
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Theme.of(context).brightness == Brightness.dark
                ? Icons.light_mode
                : Icons.dark_mode,
          ),
          onPressed: () {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            MyApp.setDarkMode(context, !isDark);
          },
        ),
        title: const Text(
          "MuseJak",
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(Icons.museum, color: Theme.of(context).primaryColor),
          )
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 🔥 HERO
            Text(
              "Jelajahi Warisan Jakarta",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : const Color(0xFF361F1A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Temukan cerita di balik setiap sudut museum.",
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            // 🔍 SEARCH
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() {}),
              decoration: InputDecoration(
                hintText: "Cari museum...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF2C201C)
                    : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 🧩 FILTER
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip("Semua"),
                  _chip("Sejarah"),
                  _chip("Seni"),
                  _chip("Edukasi"),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🏛️ LIST (lebih clean daripada grid 1 kolom)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredMuseum().length,
              itemBuilder: (context, index) {
                final museum = filteredMuseum()[index];

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailPage(museum: museum),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFD4AF37), width: 0.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        )
                      ],
                    ),
                    child: Row(
                      children: [

                        // 🖼️ IMAGE
                        // 🖼️ IMAGE
                        ClipRRect(
                          borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(16)),
                          child: museum.image.startsWith('http')
                              ? Image.network(
                                  museum.image,
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                )
                              : Image.asset(
                                  museum.image,
                                  width: 120,
                                  height: 120,                                                                        
                                  fit: BoxFit.cover,
                                ),
                                
                        ),

                        // 📄 CONTENT
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [

                                Text(
                                  museum.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Row(
                                  children: [
                                    const Icon(Icons.location_on,
                                        size: 14,
                                        color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text(
                                      museum.location,
                                      style: const TextStyle(
                                          color: Colors.grey),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  museum.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: Colors.grey),
                                ),

                                const SizedBox(height: 8),

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [

                                    // ⭐ RATING
                                    Row(
                                      children: [
                                        const Icon(Icons.star,
                                            size: 14,
                                            color: Colors.amber),
                                        const SizedBox(width: 4),
                                        Text(museum.rating.toStringAsFixed(1)),
                                      ],
                                    ),

                                    // ➡️ BUTTON MINI
                                    const Icon(Icons.arrow_forward_ios,
                                        size: 14,
                                        color: Colors.grey),
                                  ],
                                )
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // 🔥 LOAD MORE
            if (visibleCount < totalData())
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      visibleCount += 4;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4E342E),
                  ),
                  child: const Text(
                    "Load More",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),

      // 🗺️ FAB
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFD4AF37),
        onPressed: widget.onNavigateToNearby,
        child: const Icon(Icons.map),
      ),

      // 🔻 NAVBAR (HOME ACTIVE)
      bottomNavigationBar: null,
    );
  }

  // 🔘 CHIP
  Widget _chip(String text) {
    final isActive = selectedCategory == text;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(text),
        selected: isActive,
        selectedColor: const Color(0xFF4E342E),
        labelStyle: TextStyle(
          color: isActive 
              ? Colors.white 
              : (Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black),
        ),
        onSelected: (_) {
          setState(() {
            selectedCategory = text;
            visibleCount = 4;
          });
        },
      ),
    );
  }
}