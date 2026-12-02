import 'package:vendas_app/src/application/helpers/currency_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vendas_app/src/features/cart/cart_viewmodel.dart';
import 'package:vendas_app/src/features/product/product_viewmodel.dart';
import 'package:vendas_app/src/features/cart/widgets/cart_bottom_banner.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final productViewModel = context.watch<ProductViewModel>();
    final cartViewModel = context.read<CartViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Produtos'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            tooltip: 'Ordenar produtos',
            onPressed: () async {
              const choices = [
                'Nome: A a Z',
                'Nome: Z a A',
                'Preço: menor primeiro',
                'Preço: maior primeiro',
              ];
              final choice = await showDialog<int>(
                context: context,
                builder: (dialog) => SimpleDialog(
                  title: const Text('Ordenar produtos'),
                  children: [
                    for (var i = 0; i < choices.length; i++)
                      SimpleDialogOption(
                        onPressed: () => Navigator.pop(dialog, i),
                        child: Text(choices[i]),
                      ),
                  ],
                ),
              );
              if (choice == null) return;
              if (choice < 2) {
                productViewModel.sortByName(ascending: choice == 0);
              } else {
                productViewModel.sortByPrice(ascending: choice == 2);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.pushNamed(context, '/products/form'),
            tooltip: 'Adicionar Produto',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtros de Categoria (Chips horizontais)
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
              itemCount: productViewModel.categories.length,
              itemBuilder: (context, index) {
                final category = productViewModel.categories[index];
                final isSelected = productViewModel.currentCategory == category;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (_) {
                      productViewModel.filterByCategory(category);
                    },
                  ),
                );
              },
            ),
          ),
          // Lista de Produtos
          Expanded(
            child: productViewModel.products.isEmpty
                ? const Center(child: Text('Nenhum produto cadastrado.'))
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 240,
                      mainAxisExtent: 236,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    itemCount: productViewModel.products.length,
                    itemBuilder: (context, index) {
                      final product = productViewModel.products[index];
                      const fallback = Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          semanticLabel: 'Imagem indisponível',
                          size: 40,
                        ),
                      );
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: product.imageUrl.isEmpty
                                  ? fallback
                                  : Image.network(
                                      product.imageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, error, stack) => fallback,
                                    ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
                              child: Text(
                                product.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Text(CurrencyHelper.format(product.price)),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  tooltip: product.isFavorite ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                                  icon: Icon(
                                    product.isFavorite ? Icons.favorite : Icons.favorite_border,
                                  ),
                                  onPressed: () => productViewModel.toggleFavorite(product.id),
                                ),
                                IconButton(
                                  tooltip: 'Adicionar ao carrinho',
                                  icon: const Icon(Icons.add_shopping_cart),
                                  onPressed: () => cartViewModel.addToCart(product),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const CartBottomBanner(),
    );
  }
}
