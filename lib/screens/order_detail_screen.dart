import 'package:best_flutter_ui_templates/models/api_models.dart';
import 'package:best_flutter_ui_templates/services/order_service.dart';
import 'package:best_flutter_ui_templates/widgets/app_network_image.dart';
import 'package:flutter/material.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final int orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final OrderService _orderService = OrderService();
  OrderModel? _order;
  bool _loading = true;
  bool _cancelling = false;
  bool _paying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final order = await _orderService.fetchOrder(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = order;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _pay() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Bayar sekarang?'),
        content: Text(
          'Simulasi pembayaran untuk order ${_order?.orderNumber ?? ''}. Status akan menjadi Paid.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Bayar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _paying = true);
    try {
      final order = await _orderService.payOrder(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = order;
        _paying = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pembayaran berhasil · status Paid')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _paying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _cancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel order?'),
        content: const Text('Only pending orders can be cancelled.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _cancelling = true);
    try {
      final order = await _orderService.cancelOrder(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = order;
        _cancelling = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order cancelled')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _cancelling = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;

    return Scaffold(
      appBar: AppBar(title: const Text('Order detail')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : order == null
                  ? const Center(child: Text('Order not found'))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(
                          order.orderNumber,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('Status: ${order.statusLabel ?? order.status}'),
                        if (order.createdAt != null)
                          Text('Created: ${order.createdAt}'),
                        const Divider(height: 32),
                        const Text(
                          'Items',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...order.items.map(
                          (item) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: SizedBox(
                              width: 48,
                              height: 48,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: AppNetworkImage(
                                  url: item.productImage,
                                  fallbackAsset: 'assets/hotel/hotel_1.png',
                                ),
                              ),
                            ),
                            title: Text(item.productName),
                            subtitle: Text(
                              [
                                if (item.nights != null)
                                  '${item.nights} night${item.nights! > 1 ? 's' : ''}',
                                if (item.checkIn != null && item.checkOut != null)
                                  '${item.checkIn} → ${item.checkOut}',
                                'Qty ${item.quantity} · Rp ${item.price.toStringAsFixed(0)}',
                              ].where((e) => e.isNotEmpty).join('\n'),
                            ),
                            trailing: Text(
                              'Rp ${item.total.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const Divider(height: 32),
                        if (order.shippingAddress != null) ...[
                          const Text(
                            'Shipping address',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            [
                              order.shippingAddress!['recipient_name'],
                              order.shippingAddress!['phone'],
                              order.shippingAddress!['address_line'],
                              order.shippingAddress!['city'],
                              order.shippingAddress!['country'],
                            ]
                                .where((e) => e != null && '$e'.isNotEmpty)
                                .join('\n'),
                          ),
                          const Divider(height: 32),
                        ],
                        _row('Subtotal', order.subtotal ?? 0),
                        _row('Shipping', order.shippingCost ?? 0),
                        _row('Total', order.total, bold: true),
                        if (order.notes != null && order.notes!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text('Notes: ${order.notes}'),
                        ],
                        if (order.canPay) ...[
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: _paying ? null : _pay,
                            child: _paying
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Text('Bayar sekarang'),
                          ),
                        ],
                        if (order.canCancel) ...[
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: _cancelling ? null : _cancel,
                            child: _cancelling
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Text('Cancel Order'),
                          ),
                        ],
                      ],
                    ),
    );
  }

  Widget _row(String label, double value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            'Rp ${value.toStringAsFixed(0)}',
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
