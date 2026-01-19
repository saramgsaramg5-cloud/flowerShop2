import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'cart_preview_bar.dart';

class ScaffoldWithCart extends StatelessWidget {
  final Widget child;

  const ScaffoldWithCart({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Only show cart bar on pages where it makes sense (handled by usage, usually Global)
    // But we might want to hide it if we are ON the cart page.
    final String location = GoRouterState.of(context).uri.toString();
    final bool shouldHideCartBar =
        location == '/cart' || location == '/product-details';

    return Scaffold(
      body: Stack(
        children: [
          child,
          if (!shouldHideCartBar)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(child: CartPreviewBar()),
            ),
        ],
      ),
    );
  }
}
