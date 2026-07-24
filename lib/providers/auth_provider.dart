import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../models/api_models.dart';
import '../screens/login_screen.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    AuthService? authService,
    CartService? cartService,
  })  : _authService = authService ?? AuthService(),
        _cartService = cartService ?? CartService();

  final AuthService _authService;
  final CartService _cartService;

  UserModel? user;
  CartModel? cart;
  bool isLoading = false;
  String? error;

  bool get isLoggedIn => ApiClient.instance.isLoggedIn && user != null;

  int get cartCount => cart?.itemsCount ?? 0;

  Future<void> bootstrap() async {
    await ApiClient.instance.init();
    if (!ApiClient.instance.isLoggedIn) {
      return;
    }
    try {
      user = await _authService.me();
      await refreshCart();
    } catch (_) {
      await ApiClient.instance.setToken(null);
      user = null;
      cart = null;
    }
    notifyListeners();
  }

  /// Returns true if logged in after this call (already was, or user logged in).
  Future<bool> requireLogin(BuildContext context) async {
    if (isLoggedIn) return true;
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
    return ok == true && isLoggedIn;
  }

  Future<bool> login(String email, String password) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _authService.login(email: email, password: password);
      user = result.user;
      await refreshCart();
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _authService.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      user = result.user;
      await refreshCart();
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    user = null;
    cart = null;
    notifyListeners();
  }

  Future<bool> updateProfile({
    required String name,
    String? phone,
  }) async {
    error = null;
    try {
      user = await _authService.updateProfile(name: name, phone: phone);
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    error = null;
    try {
      await _authService.changePassword(
        currentPassword: currentPassword,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshCart() async {
    if (!ApiClient.instance.isLoggedIn) {
      cart = null;
      return;
    }
    try {
      cart = await _cartService.fetchCart();
      notifyListeners();
    } catch (_) {
      // ignore cart errors when logged out/expired
    }
  }

  Future<bool> addToCart(
    int productId, {
    int quantity = 1,
    DateTime? checkIn,
    DateTime? checkOut,
  }) async {
    if (!ApiClient.instance.isLoggedIn) {
      error = 'Please login first';
      notifyListeners();
      return false;
    }
    try {
      cart = await _cartService.addItem(
        productId: productId,
        quantity: quantity,
        checkIn: checkIn,
        checkOut: checkOut,
      );
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateCartItem({required int itemId, required int quantity}) async {
    try {
      cart = await _cartService.updateItem(itemId: itemId, quantity: quantity);
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeCartItem(int itemId) async {
    try {
      cart = await _cartService.removeItem(itemId);
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> clearCart() async {
    try {
      await _cartService.clear();
      await refreshCart();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<OrderModel?> checkout({
    int? addressId,
    Map<String, dynamic>? shippingAddress,
    double shippingCost = 10,
    String? notes,
  }) async {
    try {
      final order = await _cartService.checkout(
        addressId: addressId,
        shippingAddress: shippingAddress,
        shippingCost: shippingCost,
        notes: notes,
      );
      await refreshCart();
      return order;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return null;
    }
  }
}
