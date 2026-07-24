import 'package:best_flutter_ui_templates/models/api_models.dart';
import 'package:best_flutter_ui_templates/providers/auth_provider.dart';
import 'package:best_flutter_ui_templates/screens/addresses_screen.dart';
import 'package:best_flutter_ui_templates/screens/login_screen.dart';
import 'package:best_flutter_ui_templates/screens/order_detail_screen.dart';
import 'package:best_flutter_ui_templates/services/address_service.dart';
import 'package:best_flutter_ui_templates/widgets/app_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final AddressService _addressService = AddressService();
  List<AddressModel> _addresses = [];
  AddressModel? _selectedAddress;
  bool _checkingOut = false;
  bool _loadingAddresses = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      if (!auth.isLoggedIn) {
        final ok = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
        if (ok == true) {
          await auth.refreshCart();
          await _loadAddresses();
        }
      } else {
        await auth.refreshCart();
        await _loadAddresses();
      }
      if (mounted) setState(() {});
    });
  }

  Future<void> _loadAddresses() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) return;
    setState(() => _loadingAddresses = true);
    try {
      final addresses = await _addressService.fetchAddresses();
      if (!mounted) return;
      setState(() {
        _addresses = addresses;
        AddressModel? selected;
        for (final a in addresses) {
          if (a.isDefault) {
            selected = a;
            break;
          }
        }
        _selectedAddress = selected ?? (addresses.isNotEmpty ? addresses.first : null);
        _loadingAddresses = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingAddresses = false);
    }
  }

  Future<void> _checkout() async {
    final auth = context.read<AuthProvider>();
    if (_selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or add a shipping address')),
      );
      return;
    }

    setState(() => _checkingOut = true);
    final order = await auth.checkout(
      addressId: _selectedAddress!.id,
      shippingCost: 10,
      notes: 'Order from Flutter app',
    );
    if (!mounted) return;
    setState(() => _checkingOut = false);

    if (order == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? 'Checkout failed')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Order ${order.orderNumber} placed')),
    );
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OrderDetailScreen(orderId: order.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cart = auth.cart;

    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: !auth.isLoggedIn
          ? Center(
              child: FilledButton(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                  await auth.refreshCart();
                  await _loadAddresses();
                },
                child: const Text('Login to view cart'),
              ),
            )
          : cart == null || cart.items.isEmpty
              ? const Center(child: Text('Cart is empty'))
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: cart.items.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, index) {
                          final item = cart.items[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: SizedBox(
                              width: 56,
                              height: 56,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: AppNetworkImage(
                                  url: item.productImage,
                                  fallbackAsset: 'assets/hotel/hotel_1.png',
                                ),
                              ),
                            ),
                            title: Text(item.productName ?? 'Product'),
                            subtitle: Text(
                              [
                                if (item.nights != null)
                                  '${item.nights} night${item.nights! > 1 ? 's' : ''}'
                                      '${item.checkIn != null ? ' · ${item.checkIn} → ${item.checkOut}' : ''}',
                                'Rp ${item.price.toStringAsFixed(0)}'
                                    '${item.nights != null ? ' / night' : ''}'
                                    ' · Total Rp ${item.total.toStringAsFixed(0)}',
                              ].join('\n'),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: item.quantity <= 1
                                      ? null
                                      : () => auth.updateCartItem(
                                            itemId: item.id,
                                            quantity: item.quantity - 1,
                                          ),
                                ),
                                Text('${item.quantity}'),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: () => auth.updateCartItem(
                                    itemId: item.id,
                                    quantity: item.quantity + 1,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => auth.removeCartItem(item.id),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Shipping address',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const AddressesScreen(),
                                      ),
                                    );
                                    await _loadAddresses();
                                  },
                                  child: const Text('Manage'),
                                ),
                              ],
                            ),
                            if (_loadingAddresses)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: LinearProgressIndicator(),
                              )
                            else if (_addresses.isEmpty)
                              const Text(
                                'No address yet. Tap Manage to add one.',
                              )
                            else
                              DropdownButtonFormField<int>(
                                value: _selectedAddress?.id,
                                items: _addresses
                                    .map(
                                      (a) => DropdownMenuItem(
                                        value: a.id,
                                        child: Text(
                                          '${a.label ?? a.recipientName} — ${a.city}',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (id) {
                                  setState(() {
                                    _selectedAddress = _addresses
                                        .firstWhere((a) => a.id == id);
                                  });
                                },
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Subtotal'),
                                Text(
                                  'Rp ${cart.subtotal.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Shipping'),
                                Text('Rp 10'),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: _checkingOut ? null : _checkout,
                                child: _checkingOut
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Checkout'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
