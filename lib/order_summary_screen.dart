import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models.dart';

class OrderSummaryScreen extends StatefulWidget {
  final List<OrderItem> cart;
  final VoidCallback onClearOrder;

  const OrderSummaryScreen({
    super.key,
    required this.cart,
    required this.onClearOrder,
  });

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  static const Color _red = Color(0xFFD62828);
  static const Color _cream = Color(0xFFFFF8F0);
  static const Color _dark = Color(0xFF1A0A00);
  static const Color _gold = Color(0xFFE8A020);

  bool _orderPlaced = false;

  late final List<OrderItem> _items;

  @override
  void initState() {
    super.initState();
    _items = List.of(widget.cart);
  }

  // ✅ ONLY TOTAL (no subtotal, no tax)
  double get _total =>
      _items.fold(0, (sum, item) => sum + item.totalPrice);

  void _deleteItem(int index) {
    final removed = _items[index];
    setState(() => _items.removeAt(index));
    widget.cart.remove(removed);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${removed.pizza.name} removed from order',
          style: GoogleFonts.lato(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.grey[800],
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  void _placeOrder() {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Add at least one pizza before placing an order!',
            style: GoogleFonts.lato(fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.grey[700],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }
    setState(() => _orderPlaced = true);
  }

  void _newOrder() {
    widget.onClearOrder();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_orderPlaced) return _buildConfirmation();

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _red,
        foregroundColor: Colors.white,
        title: Text(
          'Your Order (${_items.length} item${_items.length == 1 ? '' : 's'})',
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        actions: [
          if (_items.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(
                      'Clear Order?',
                      style: GoogleFonts.playfairDisplay(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    content: Text(
                      'This will remove all items from your order.',
                      style: GoogleFonts.lato(),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _newOrder();
                        },
                        child: Text(
                          'Clear',
                          style: TextStyle(color: _red),
                        ),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(
                Icons.delete_sweep,
                color: Colors.white70,
                size: 18,
              ),
              label: Text(
                'Clear All',
                style: GoogleFonts.lato(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(width: 4),
        ],
      ),

      body: _items.isEmpty
          ? _buildEmptyState()
          : Column(
              children: [
                // ── Order Items ──────────────────────────────
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _items.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      return _OrderItemCard(
                        item: _items[index],
                        onDelete: () => _deleteItem(index),
                      );
                    },
                  ),
                ),

                // ── PRICE SUMMARY (ONLY TOTAL) ─────────────────
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 16,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _priceRow(
                        'Total',
                        '\$${_total.toStringAsFixed(2)}',
                        true,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _placeOrder,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 18,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 2,
                          ),
                          child: Text(
                            '🍕 Place Order • \$${_total.toStringAsFixed(2)}',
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
              ],
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🛒', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'Your order is empty',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: _dark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Go back and add some pizzas!',
            style: GoogleFonts.lato(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: _red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.arrow_back),
            label: Text(
              'Back to Menu',
              style: GoogleFonts.lato(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String value, bool isBold) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isBold
              ? GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _dark,
                )
              : GoogleFonts.lato(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
        ),
        Text(
          value,
          style: isBold
              ? GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _red,
                )
              : GoogleFonts.lato(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _dark,
                ),
        ),
      ],
    );
  }

  // ── Confirmation Screen ────────────────────────────────────
  Widget _buildConfirmation() {
    return Scaffold(
      backgroundColor: _cream,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🍕', style: TextStyle(fontSize: 80)),
              const SizedBox(height: 28),
              Text(
                'Order Placed!',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: _dark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Thank you for your order.\nYour pizza will be ready soon! 🎉',
                textAlign: TextAlign.center,
                style: GoogleFonts.lato(
                  fontSize: 16,
                  color: Colors.grey[600],
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _newOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Start a New Order',
                    style: GoogleFonts.lato(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Order Item Card ────────────────────────────────────────────

class _OrderItemCard extends StatelessWidget {
  final OrderItem item;
  final VoidCallback onDelete;

  const _OrderItemCard({
    required this.item,
    required this.onDelete,
  });

  static const Color _red = Color(0xFFD62828);
  static const Color _dark = Color(0xFF1A0A00);

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: UniqueKey(),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: _red,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          title: Text(
            item.pizza.name,
            style: GoogleFonts.playfairDisplay(
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            '${item.size} • ${item.crust} • x${item.quantity}',
            style: GoogleFonts.lato(fontSize: 12),
          ),
          trailing: Text(
            '\$${item.totalPrice.toStringAsFixed(2)}',
            style: GoogleFonts.playfairDisplay(
              fontWeight: FontWeight.w700,
              color: _red,
            ),
          ),
        ),
      ),
    );
  }
}