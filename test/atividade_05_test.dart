import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vendas_app/src/dependencies.dart';
import 'package:vendas_app/src/features/order/order_detail_page.dart';
import 'package:vendas_app/src/features/cart/cart_viewmodel.dart';
import 'package:vendas_app/src/features/product/product_list_page.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'package:vendas_app/src/application/helpers/currency_helper.dart';

void main() {
  testWidgets('Catálogo, favoritos, ordenação e pedido com três unidades', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: appProviders,
        child: MaterialApp(home: const ProductListPage(), routes: {'/orders/detail': (_) => const OrderDetailPage()}),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.broken_image_outlined), findsWidgets);
    expect(find.byTooltip('Adicionar aos favoritos'), findsWidgets);
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.favorite).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.sort));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preço: menor primeiro'));
    await tester.pumpAndSettle();
    final add = find.byIcon(Icons.add_shopping_cart);
    await tester.tap(add.first);
    await tester.pumpAndSettle();
    await tester.tap(add.first);
    await tester.tap(add.at(1));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(ProductListPage));
    final cart = context.read<CartViewModel>();
    expect(cart.items.first.product.name, 'Mouse Sem Fio');
    expect(cart.items.first.quantity, 2);
    cart.selectClient(ClientModel(name: 'Cliente de demonstração', email: 'demo@example.com', phone: '0000'));
    final order = await cart.checkout();
    if (!context.mounted) return;
    Navigator.pushNamed(context, '/orders/detail', arguments: order);
    await tester.pumpAndSettle();
    expect(find.byType(DataTable), findsOneWidget);
    expect(find.text(CurrencyHelper.format(500)), findsOneWidget);
    expect(find.text(CurrencyHelper.format(950)), findsOneWidget);
  });
}
