import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';
import '../services/auth_service.dart';
import 'add_product_page.dart';
import 'login_page.dart';
import 'submit_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<ProductModel>> _productFuture;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _productFuture = ProductService.getProducts();
    });
  }

  void _handleLogout() async {
    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color cream = Color(0xFFF5EFE6);
    const Color lightCream = Color(0xFFFFFBF7);
    const Color darkBrown = Color(0xFF5C4033);
    const Color softBrown = Color(0xFFD8C4B6);

    return Scaffold(
      backgroundColor: cream,

      appBar: AppBar(
        title: const Text(
          'Ceramics Product Catalog',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: darkBrown,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: cream,

        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: darkBrown),
            onPressed: _refreshData,
          ),

          IconButton(
            icon: const Icon(Icons.send_rounded, color: darkBrown),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SubmitPage(),
                ),
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.logout, color: darkBrown),
            onPressed: _handleLogout,
          ),
        ],
      ),

      body: FutureBuilder<List<ProductModel>>(
        future: _productFuture,
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Terjadi kesalahan: ${snapshot.error}',
              ),
            );
          }

          final products = snapshot.data!;

          if (products.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada produk di sini',
                style: TextStyle(
                  fontSize: 16,
                  color: darkBrown,
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _refreshData();
            },

            child: GridView.builder(
              padding: const EdgeInsets.all(16),

              itemCount: products.length,

              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.60,
              ),

              itemBuilder: (context, index) {

                final product = products[index];

                return Container(
                  padding: const EdgeInsets.all(14),

                  decoration: BoxDecoration(
                    color: lightCream,

                    borderRadius: BorderRadius.circular(22),

                    border: Border.all(
                      color: softBrown,
                      width: 1.2,
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.brown.withOpacity(0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        product.name,

                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,

                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: darkBrown,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Price',

                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.brown.shade300,
                        ),
                      ),

                      const SizedBox(height: 2),

                      Text(
                        'Rp ${product.price}',

                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: darkBrown,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Expanded(
                        child: Text(
                          product.description,

                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,

                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: Colors.brown.shade500,
                          ),
                        ),
                      ),

                      Align(
                      alignment: Alignment.bottomRight,
                      child: IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                        onPressed: () async {

                          bool success =
                              await ProductService.deleteProduct(product.id!);

                          if (success) {

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Produk berhasil dihapus'),
                              ),
                            );

                            _refreshData();

                          } else {

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Gagal menghapus produk'),
                              ),
                            );

                          }
                        },
                      ),
                    ),
                  ],
                ),
                );
              },
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: darkBrown,

        onPressed: () async {

          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddProductPage(),
            ),
          );

          if (result == true) {
            _refreshData();
          }
        },

        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }
}