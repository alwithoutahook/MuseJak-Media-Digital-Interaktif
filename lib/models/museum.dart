class Museum {
  final String name;
  final String location; 
  final String address;  
  final String description;
  final String image;
  final String category;
  final double lat;
  final double lng;
  final String openTime;
  final String ticketPrice;
  final double rating;
  final List<String> gallery;

  Museum({
    required this.name,
    required this.location,
    required this.address,
    required this.description,
    required this.image,
    required this.category,
    required this.lat,
    required this.lng,
    required this.openTime,
    required this.ticketPrice,
    required this.rating,
    required this.gallery,
  });
}