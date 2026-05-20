import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../api_service.dart';
import '../../models.dart';

class AdminPizzasScreen extends StatefulWidget {
  const AdminPizzasScreen({super.key});

  @override
  State<AdminPizzasScreen> createState() => _AdminPizzasScreenState();
}

class _AdminPizzasScreenState extends State<AdminPizzasScreen> {
  late Future<List<Pizza>> _pizzasFuture;

  static const Color _red = Color(0xFFD62828);
  static const Color _cream = Color(0xFFFFF8F0);
  static const Color _dark = Color(0xFF1A0A00);

  @override
  void initState() {
    super.initState();
    _pizzasFuture = ApiService.fetchPizzas();
  }

  void _refreshPizzas() {
    setState(() {
      _pizzasFuture = ApiService.fetchPizzas();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: Text(
          'Manage Pizzas',
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        backgroundColor: _red,
        elevation: 0,
      ),
      body: FutureBuilder<List<Pizza>>(
        future: _pizzasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(_red),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Loading pizzas...',
                    style: GoogleFonts.lato(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: _red),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading pizzas',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.lato(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _refreshPizzas,
                    style: ElevatedButton.styleFrom(backgroundColor: _red),
                    child: Text(
                      'Retry',
                      style: GoogleFonts.lato(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final pizzas = snapshot.data ?? [];
          if (pizzas.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.local_pizza, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'No pizzas yet',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Create First Pizza'),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminPizzaFormScreen(),
                        ),
                      );
                      _refreshPizzas();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: _red),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pizzas.length,
            itemBuilder: (context, index) {
              final pizza = pizzas[index];
              return _PizzaListItem(
                pizza: pizza,
                onEdit: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AdminPizzaFormScreen(pizza: pizza),
                    ),
                  );
                  _refreshPizzas();
                },
                onDelete: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Pizza?'),
                      content: Text(
                        'Are you sure you want to delete ${pizza.name}?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete', style: TextStyle(color: _red)),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    try {
                      await ApiService.deletePizza(pizza.id);
                      _refreshPizzas();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${pizza.name} deleted'),
                          backgroundColor: _red,
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _red,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminPizzaFormScreen(),
            ),
          );
          _refreshPizzas();
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _PizzaListItem extends StatelessWidget {
  final Pizza pizza;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PizzaListItem({
    required this.pizza,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0E6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text('🍕', style: TextStyle(fontSize: 32)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pizza.name,
                  style: GoogleFonts.playfairDisplay(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${pizza.basePrice.toStringAsFixed(2)}',
                  style: GoogleFonts.lato(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: const Color(0xFFD62828),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.blue),
            onPressed: onEdit,
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class AdminPizzaFormScreen extends StatefulWidget {
  final Pizza? pizza;

  const AdminPizzaFormScreen({this.pizza, super.key});

  @override
  State<AdminPizzaFormScreen> createState() => _AdminPizzaFormScreenState();
}

class _AdminPizzaFormScreenState extends State<AdminPizzaFormScreen> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _imageUrlController;

  bool _isLoading = false;

  static const Color _red = Color(0xFFD62828);
  static const Color _cream = Color(0xFFFFF8F0);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.pizza?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.pizza?.description ?? '');
    _priceController = TextEditingController(
        text: widget.pizza?.basePrice.toString() ?? '');
    _imageUrlController =
        TextEditingController(text: widget.pizza?.imageUrl ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _savePizza() async {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name and price are required'),
          backgroundColor: _red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (widget.pizza != null) {
        // Update existing pizza
        await ApiService.updatePizza(
          id: widget.pizza!.id,
          name: _nameController.text,
          description: _descriptionController.text,
          basePrice: double.parse(_priceController.text),
          imageUrl: _imageUrlController.text.isEmpty ? null : _imageUrlController.text,
        );
      } else {
        // Create new pizza
        await ApiService.createPizza(
          name: _nameController.text,
          description: _descriptionController.text,
          basePrice: double.parse(_priceController.text),
          imageUrl: _imageUrlController.text.isEmpty ? null : _imageUrlController.text,
        );
      }

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.pizza != null ? 'Pizza updated!' : 'Pizza created!',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: Text(
          widget.pizza != null ? 'Edit Pizza' : 'Create Pizza',
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        backgroundColor: _red,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _FormField(
              label: 'Pizza Name *',
              controller: _nameController,
              hint: 'e.g., Margherita',
            ),
            const SizedBox(height: 16),
            _FormField(
              label: 'Description',
              controller: _descriptionController,
              hint: 'e.g., Fresh tomato, mozzarella, basil',
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            _FormField(
              label: 'Base Price *',
              controller: _priceController,
              hint: 'e.g., 10.50',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            _FormField(
              label: 'Image URL',
              controller: _imageUrlController,
              hint: 'https://...',
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _savePizza,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _red,
                  disabledBackgroundColor: Colors.grey,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        widget.pizza != null ? 'Update Pizza' : 'Create Pizza',
                        style: GoogleFonts.lato(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType keyboardType;

  const _FormField({
    required this.label,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.lato(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: const Color(0xFF1A0A00),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
      ],
    );
  }
}