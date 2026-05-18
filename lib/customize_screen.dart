import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models.dart';
import 'api_service.dart';

class CustomizeScreen extends StatefulWidget {
  final Pizza pizza;
  const CustomizeScreen({super.key, required this.pizza});

  @override
  State<CustomizeScreen> createState() => _CustomizeScreenState();
}

class _CustomizeScreenState extends State<CustomizeScreen> {
  String? _selectedSizeName;
  double _selectedSizePrice = 0;
  String? _selectedCrustName;
  double _selectedCrustPrice = 0;
  final Set<Topping> _selectedToppings = {};
  int _quantity = 1;

  late Future<List<PizzaSize>> _sizesFuture;
  late Future<List<Crust>> _crustsFuture;
  late Future<List<Topping>> _toppingsFuture;

  static const Color _red = Color(0xFFD62828);
  static const Color _cream = Color(0xFFFFF8F0);
  static const Color _dark = Color(0xFF1A0A00);
  static const Color _gold = Color(0xFFE8A020);

  @override
  void initState() {
    super.initState();
    _sizesFuture = ApiService.fetchSizes();
    _crustsFuture = ApiService.fetchCrusts();
    _toppingsFuture = ApiService.fetchToppings();
  }

  double get _unitPrice {
    double base = widget.pizza.basePrice;
    double toppings =
        _selectedToppings.fold(0.0, (sum, t) => sum + t.price);
    return base + _selectedSizePrice + _selectedCrustPrice + toppings;
  }

  double get _totalPrice => _unitPrice * _quantity;

  void _addToOrder() {
    if (_selectedSizeName == null || _selectedCrustName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select size and crust',
            style: GoogleFonts.lato(fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.grey[700],
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final item = OrderItem(
      pizza: widget.pizza,
      size: _selectedSizeName!,
      extraToppings: _selectedToppings.toList(),
      quantity: _quantity,
      crust: _selectedCrustName!,
      sizePrice: _selectedSizePrice,
      crustPrice: _selectedCrustPrice,
    );
    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _red,
        foregroundColor: Colors.white,
        title: Text(
          widget.pizza.name,
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pizza emoji hero 
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                height: 200,
                color: const Color(0xFFFFF0E6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🍕', style: TextStyle(fontSize: 80)),
                    const SizedBox(height: 8),
                    Text(
                      widget.pizza.description,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.lato(
                        fontSize: 13,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 28),

            // ── Size ──────────────────────────────────────
            _sectionLabel('Choose Size'),
            const SizedBox(height: 12),
            FutureBuilder<List<PizzaSize>>(
              future: _sizesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(_red),
                      ),
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error loading sizes',
                      style: GoogleFonts.lato(color: Colors.red),
                    ),
                  );
                }

                final sizes = snapshot.data ?? [];
                // Set default to first size
                if (_selectedSizeName == null && sizes.isNotEmpty) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    setState(() {
                      _selectedSizeName = sizes[0].name;
                      _selectedSizePrice = sizes[0].price;
                    });
                  });
                }

                return Row(
                  children: sizes.map((size) {
                    final selected = _selectedSizeName == size.name;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _selectedSizeName = size.name;
                          _selectedSizePrice = size.price;
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 8),
                          padding:
                              const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: selected ? _red : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected
                                  ? _red
                                  : Colors.grey[300]!,
                              width: 1.5,
                            ),
                            boxShadow: selected
                                ? [
                                    BoxShadow(
                                      color:
                                          _red.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset:
                                          const Offset(0, 3),
                                    )
                                  ]
                                : [],
                          ),
                          child: Column(
                            children: [
                              Text(
                                size.name,
                                style: GoogleFonts.lato(
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? Colors.white
                                      : _dark,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '+\$${size.price.toStringAsFixed(2)}',
                                style: GoogleFonts.lato(
                                  fontSize: 11,
                                  color: selected
                                      ? Colors.white70
                                      : Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 28),

            // ── Crust ─────────────────────────────────────
            _sectionLabel('Choose Crust'),
            const SizedBox(height: 12),
            FutureBuilder<List<Crust>>(
              future: _crustsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(_red),
                      ),
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error loading crusts',
                      style: GoogleFonts.lato(color: Colors.red),
                    ),
                  );
                }

                final crusts = snapshot.data ?? [];
                // Sort crusts in specific order: Classic, Thin Crust, Stuffed
                crusts.sort((a, b) {
                  const order = ['Classic', 'Thin Crust', 'Stuffed'];
                  return order.indexOf(a.name).compareTo(order.indexOf(b.name));
                });
                // Set default to first crust
                if (_selectedCrustName == null && crusts.isNotEmpty) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    setState(() {
                      _selectedCrustName = crusts[0].name;
                      _selectedCrustPrice = crusts[0].price;
                    });
                  });
                }

                return Column(
                  children: crusts.map((crust) {
                    final selected = _selectedCrustName == crust.name;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _selectedCrustName = crust.name;
                        _selectedCrustPrice = crust.price;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: selected
                              ? _red.withOpacity(0.08)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? _red
                                : Colors.grey[300]!,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration:
                                  const Duration(milliseconds: 200),
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: selected
                                        ? _red
                                        : Colors.grey,
                                    width: 2),
                                color: selected
                                    ? _red
                                    : Colors.transparent,
                              ),
                              child: selected
                                  ? const Icon(Icons.check,
                                      size: 12,
                                      color: Colors.white)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              crust.price > 0
                                  ? '${crust.name}  (+\$${crust.price.toStringAsFixed(2)})'
                                  : crust.name,
                              style: GoogleFonts.lato(
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: selected ? _red : _dark,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 28),

            // ── Extra Toppings ────────────────────────────
            _sectionLabel('Extra Toppings  (optional)'),
            const SizedBox(height: 12),
            FutureBuilder<List<Topping>>(
              future: _toppingsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(_red),
                      ),
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error loading toppings',
                      style: GoogleFonts.lato(color: Colors.red),
                    ),
                  );
                }

                final toppings = snapshot.data ?? [];

                // Map topping names to emojis
                final toppingEmojis = {
                  'Pepperoni': '🍕',
                  'Mushrooms': '🍄',
                  'Onions': '🧅',
                  'Bell Peppers': '🫑',
                  'Olives': '🫒',
                  'Sausage': '🌭',
                  'Bacon': '🥓',
                  'Chicken': '🍗',
                  'Shrimp': '🦐',
                  'Anchovies': '🐟',
                  'Cheese': '🧀',
                  'Garlic': '🧄',
                  'Basil': '🌿',
                  'Tomato': '🍅',
                };

                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: toppings.map((topping) {
                    final selected = _selectedToppings.contains(topping);
                    final emoji = toppingEmojis[topping.name] ?? '✨';

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (selected) {
                            _selectedToppings.remove(topping);
                          } else {
                            _selectedToppings.add(topping);
                          }
                        });
                      },
                      child: AnimatedContainer(
                        duration:
                            const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? _red : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? _red
                                : Colors.grey[300]!,
                            width: 1.5,
                          ),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: _red.withOpacity(0.25),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : [],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(emoji, style: const TextStyle(fontSize: 16)),
                            const SizedBox(width: 6),
                            Text(
                              '${topping.name}  +\$${topping.price.toStringAsFixed(2)}',
                              style: GoogleFonts.lato(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? Colors.white
                                    : _dark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 28),

            // ── Quantity ──────────────────────────────────
            _sectionLabel('Quantity'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _qtyButton(Icons.remove, () {
                    if (_quantity > 1) setState(() => _quantity--);
                  }),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      '$_quantity',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: _dark,
                      ),
                    ),
                  ),
                  _qtyButton(Icons.add, () {
                    if (_quantity < 10) setState(() => _quantity++);
                  }),
                ],
              ),
            ),
          ],
        ),
      ),

      // ── Bottom Bar ───────────────────────────────────────
      bottomNavigationBar: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total',
                  style: GoogleFonts.lato(
                      fontSize: 12, color: Colors.grey[500]),
                ),
                Text(
                  '\$${_totalPrice.toStringAsFixed(2)}',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: _red,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: ElevatedButton(
                onPressed: _addToOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
                child: Text(
                  'Add to Order',
                  style: GoogleFonts.lato(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.playfairDisplay(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1A0A00),
      ),
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFFD62828).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child:
            Icon(icon, color: const Color(0xFFD62828), size: 20),
      ),
    );
  }
}