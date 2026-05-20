class Pizza {
  final int id;
  final String name;
  final String description;
  final double basePrice;
  final String? imageUrl;
  final int? categoryId;
  final String? categoryName;
  final List<Topping> toppings;

  const Pizza({
    required this.id,
    required this.name,
    required this.description,
    required this.basePrice,
    this.imageUrl,
    this.categoryId,
    this.categoryName,
    this.toppings = const [],
  });

  factory Pizza.fromJson(Map<String, dynamic> json) {
    return Pizza(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      basePrice: double.parse(json['base_price'].toString()),
      imageUrl: json['image_url'] as String?,
      categoryId: json['category_id'] as int?,
      categoryName: json['category_name'] as String?,
      toppings: (json['toppings'] as List<dynamic>?)
              ?.map((t) => Topping.fromJson(t as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'base_price': basePrice,
      'image_url': imageUrl,
      'category_id': categoryId,
    };
  }
}

class PizzaSize {
  final int id;
  final String name;
  final double price;

  const PizzaSize({
    required this.id,
    required this.name,
    required this.price,
  });

  factory PizzaSize.fromJson(Map<String, dynamic> json) {
    return PizzaSize(
      id: json['id'] as int,
      name: json['name'] as String,
      price: double.parse(json['price'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
    };
  }
}

class Crust {
  final int id;
  final String name;
  final double price;

  const Crust({
    required this.id,
    required this.name,
    required this.price,
  });

  factory Crust.fromJson(Map<String, dynamic> json) {
    return Crust(
      id: json['id'] as int,
      name: json['name'] as String,
      price: double.parse(json['price'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
    };
  }
}

class Topping {
  final int id;
  final String name;
  final double price;

  const Topping({
    required this.id,
    required this.name,
    required this.price,
  });

  factory Topping.fromJson(Map<String, dynamic> json) {
    return Topping(
      id: json['id'] as int,
      name: json['name'] as String,
      price: double.parse(json['price'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Topping &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          price == other.price;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ price.hashCode;
}

class OrderItem {
  final Pizza pizza;
  final String size;
  final List<Topping> extraToppings;
  final int quantity;
  final String crust;
  final double sizePrice;
  final double crustPrice;

  const OrderItem({
    required this.pizza,
    required this.size,
    required this.extraToppings,
    required this.quantity,
    required this.crust,
    required this.sizePrice,
    required this.crustPrice,
  });

  double get unitPrice {
    double base = pizza.basePrice;
    double toppingTotal =
        extraToppings.fold(0, (sum, t) => sum + t.price);
    return base + sizePrice + crustPrice + toppingTotal;
  }

  double get totalPrice => unitPrice * quantity;

  String get sizeLabel => size;
}