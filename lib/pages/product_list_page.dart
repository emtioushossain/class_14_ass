import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../widgets/add_edit_product_dialog.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  late Future<List<Product>> future;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  void loadProducts() {

    setState(() {
      future = ApiService.getProducts();
    });
  }

  void showMessage(msg, {color}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  void openDialog({Product? product}) async {
    final result = await showDialog(
      context: context,
      builder: (_) => AddEditProductDialog(product: product),
    );

    if (result == true) loadProducts();
  }

  Future<void> deleteProduct(Product p) async {
    await ApiService.deleteProduct(p.id!);
    showMessage("Deleted", color: Colors.red);
    loadProducts();
  }

  Widget buildProductCard(Product p) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image Section
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: (p.img.isNotEmpty)
                  ? Image.network(
                p.img,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                const Icon(Icons.broken_image, size: 50),
              )
                  : Container(
                color: Colors.grey[200],
                child: const Icon(Icons.image, size: 50),
              ),
            ),
          ),

          // Product Info
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              p.productName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              "৳ ${p.unitPrice}",
              style: const TextStyle(
                fontSize: 14,
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 5),

          // Buttons Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () => openDialog(product: p),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => deleteProduct(p),
              ),
            ],
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Products")),
      body: FutureBuilder<List<Product>>(
        future: future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snap.hasError) {
            return Center(child: Text("Error: ${snap.error}"));
          }

          final list = snap.data ?? [];

          if (list.isEmpty) {
            return const Center(child: Text("No Products Found"));
          }

          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: GridView.builder(
              itemCount: list.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,          // 2 columns
                crossAxisSpacing: 10,
                mainAxisSpacing: 12,
                childAspectRatio: 0.70,     // Card aspect ratio
              ),
              itemBuilder: (_, i) => buildProductCard(list[i]),
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => openDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
