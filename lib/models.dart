class Pizza {
  final String name;
  final String description;
  final String emoji;
  final Map<String, double> sizePrices; // size -> base price

  const Pizza({
    required this.name,
    required this.description,
    required this.emoji,
    required this.sizePrices,
  });
}

class Topping {
  final String name;
  final String emoji;
  final double price;

  const Topping({
    required this.name,
    required this.emoji,
    required this.price,
  });
}

class OrderItem {
  final Pizza pizza;
  final String size;
  final List<Topping> extraToppings;
  final int quantity;
  final String crust;

  const OrderItem({
    required this.pizza,
    required this.size,
    required this.extraToppings,
    required this.quantity,
    required this.crust,
  });

  double get unitPrice {
    double base = pizza.sizePrices[size]!;
    double toppingTotal =
        extraToppings.fold(0, (sum, t) => sum + t.price);
    double crustExtra = crust == 'Stuffed Crust' ? 2.0 : 0.0;
    return base + toppingTotal + crustExtra;
  }

  double get totalPrice => unitPrice * quantity;

  String get sizeLabel => size;
}

// ── Static data ──────────────────────────────────────────────

const List<Pizza> kPizzas = [
  Pizza(
    name: 'Margherita',
    description: 'Tomato sauce, mozzarella, fresh basil',
    emoji: '🍕',
    sizePrices: {'Small': 7.99, 'Medium': 10.99, 'Large': 13.99},
  ),
  Pizza(
    name: 'Pepperoni',
    description: 'Tomato sauce, mozzarella, pepperoni slices',
    emoji: '🍕',
    sizePrices: {'Small': 8.99, 'Medium': 11.99, 'Large': 14.99},
  ),
  Pizza(
    name: 'BBQ Chicken',
    description: 'BBQ sauce, grilled chicken, red onion, cheddar',
    emoji: '🍕',
    sizePrices: {'Small': 9.99, 'Medium': 12.99, 'Large': 15.99},
  ),
  Pizza(
    name: 'Veggie Supreme',
    description: 'Tomato sauce, bell peppers, olives, mushrooms, onion',
    emoji: '🍕',
    sizePrices: {'Small': 8.49, 'Medium': 11.49, 'Large': 14.49},
  ),
  Pizza(
    name: 'Meat Lovers',
    description: 'Tomato sauce, beef, sausage, pepperoni, bacon',
    emoji: '🍕',
    sizePrices: {'Small': 10.99, 'Medium': 13.99, 'Large': 17.99},
  ),
  Pizza(
    name: 'Four Cheese',
    description: 'Mozzarella, cheddar, parmesan, gorgonzola',
    emoji: '🍕',
    sizePrices: {'Small': 9.49, 'Medium': 12.49, 'Large': 15.49},
  ),
];

const List<Topping> kToppings = [
  Topping(name: 'Extra Cheese', emoji: '🧀', price: 1.50),
  Topping(name: 'Mushrooms', emoji: '🍄', price: 1.00),
  Topping(name: 'Jalapeños', emoji: '🌶️', price: 1.00),
  Topping(name: 'Black Olives', emoji: '🫒', price: 1.00),
  Topping(name: 'Bacon Bits', emoji: '🥓', price: 1.50),
  Topping(name: 'Pineapple', emoji: '🍍', price: 1.00),
  Topping(name: 'Sun-dried Tomatoes', emoji: '🍅', price: 1.25),
  Topping(name: 'Spinach', emoji: '🥬', price: 1.00),
];

const List<String> kSizes = ['Small', 'Medium', 'Large'];
const List<String> kCrusts = ['Classic', 'Thin Crust', 'Stuffed Crust'];