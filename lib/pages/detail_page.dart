import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../models/museum.dart';
import '../data/favorite_data.dart';
import '../data/auth_helper.dart';

class DetailPage extends StatefulWidget {
  final Museum museum;

  const DetailPage({super.key, required this.museum});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {

  bool isFavorite() {
    return favoriteList.contains(widget.museum);
  }

  void toggleFavorite() async {
    setState(() {
      if (favoriteList.contains(widget.museum)) {
        favoriteList.remove(widget.museum);
      } else {
        favoriteList.add(widget.museum);
      }
    });
    final email = await AuthHelper.getLoggedInEmail();
    if (email != null) {
      final favNames = favoriteList.map((m) => m.name).cast<String>().toList();
      await AuthHelper.saveFavorites(email, favNames);
    }
  }

  Widget _buildGalleryImage(String imagePath) {
    final isNetwork = imagePath.startsWith('http://') || imagePath.startsWith('https://');
    if (isNetwork) {
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        headers: kIsWeb
            ? null
            : const {
                "User-Agent":
                    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36 MuseJakApp/1.0",
              },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
              strokeWidth: 2,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4E342E)),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint("GALLERY_IMAGE_ERROR: $error");
          return Container(
            color: Colors.grey.shade200,
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.broken_image, color: Colors.grey, size: 36),
                SizedBox(height: 4),
                Text(
                  "Gagal memuat gambar",
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      );
    } else {
      return Image.asset(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey.shade200,
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.broken_image, color: Colors.grey, size: 36),
                SizedBox(height: 4),
                Text(
                  "Asset tidak ditemukan",
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      );
    }
  }

  void _openGalleryLightbox(int initialIndex) {
    final PageController pageController = PageController(initialPage: initialIndex);
    
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        int currentIndex = initialIndex;
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.zero,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // 🖤 Dark Background Dismissible
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      color: Colors.black.withOpacity(0.9),
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),

                  // 🖼️ PageView for Images
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: PageView.builder(
                      itemCount: widget.museum.gallery.length,
                      controller: pageController,
                      onPageChanged: (index) {
                        setStateDialog(() {
                          currentIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        final imgPath = widget.museum.gallery[index];
                        return InteractiveViewer(
                          clipBehavior: Clip.none,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Hero(
                                  tag: 'gallery_hero_${widget.museum.name}_$index',
                                  child: _buildGalleryImage(imgPath),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // ❌ Close Button
                  Positioned(
                    top: 50,
                    right: 20,
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),

                  // 🏷️ Page Indicator Label
                  Positioned(
                    bottom: 50,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "${currentIndex + 1} / ${widget.museum.gallery.length}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  // ◀️ Left Nav Arrow
                  if (currentIndex > 0)
                    Positioned(
                      left: 20,
                      child: CircleAvatar(
                        backgroundColor: Colors.black54,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                          onPressed: () {
                            pageController.previousPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          },
                        ),
                      ),
                    ),

                  // ▶️ Right Nav Arrow
                  if (currentIndex < widget.museum.gallery.length - 1)
                    Positioned(
                      right: 20,
                      child: CircleAvatar(
                        backgroundColor: Colors.black54,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
                          onPressed: () {
                            pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final museum = widget.museum;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 🔥 HEADER IMAGE
            Stack(
              children: [
                Image.asset(
                  museum.image,
                  height: 340,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),

                Container(
                  height: 340,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.black54, Colors.transparent],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),

                // 🔙 BACK
                Positioned(
                  top: 50,
                  left: 16,
                  child: _circleButton(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.pop(context),
                  ),
                ),

                // ❤️ + SHARE
                Positioned(
                  top: 50,
                  right: 16,
                  child: Row(
                    children: [
                      _circleButton(icon: Icons.share),

                      const SizedBox(width: 8),

                      _circleButton(
                        icon: isFavorite()
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: isFavorite() ? Colors.red : Colors.white,
                        onTap: toggleFavorite,
                      ),
                    ],
                  ),
                ),

                // 🏷️ TITLE
                Positioned(
                  bottom: 20,
                  left: 16,
                  right: 16,
                  child: Text(
                    museum.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 📊 INFO BOX (lebih clean)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF2C201C)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _infoItem(Icons.location_on, "Lokasi", museum.address),
                    _infoItem(Icons.access_time, "Jam Buka", museum.openTime),
                    _infoItem(Icons.attach_money, "Tiket", museum.ticketPrice),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 📄 DESKRIPSI
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    "Tentang Museum",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFFD4AF37)
                          : const Color(0xFF361F1A),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    museum.description,
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white70
                          : Colors.black87,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 🖼️ GALERI
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    "Galeri Eksibisi",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFFD4AF37)
                          : const Color(0xFF361F1A),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    height: 140,
                    child: museum.gallery.isEmpty
                        ? const Center(child: Text("Belum ada foto galeri"))
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: museum.gallery.length,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () => _openGalleryLightbox(index),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 12),
                                  width: 180,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: Colors.black12, width: 0.5),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Hero(
                                      tag: 'gallery_hero_${museum.name}_$index',
                                      child: _buildGalleryImage(museum.gallery[index]),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),

    );
  }

  // 🔘 BUTTON BULAT
  Widget _circleButton({
    required IconData icon,
    Color color = Colors.white,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        backgroundColor: Colors.black26,
        child: Icon(icon, color: color),
      ),
    );
  }

  // 📊 INFO ITEM
    Widget _infoItem(IconData icon, String title, String value) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF3C2F2B)
                : const Color(0xFFF0EDE5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFFD4AF37)
                : const Color(0xFF4E342E),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : const Color(0xFF361F1A),
          ),
        ),
      ],
    );
  }
}