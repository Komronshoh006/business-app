import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/product.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  _ProductsPageState createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  bool isIncome = true;

  void addProduct() {
    final name = nameController.text.trim();
    final price = double.tryParse(priceController.text);

    // ИСПРАВЛЕНО: добавлены операторы ||
    if (name.isEmpty || price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Введите корректные данные")),
      );
      return;
    }

    final box = Hive.box<Product>('products');
    // ИСПРАВЛЕНО: добавлен ! после price
    box.add(Product(name: name, price: price!, isIncome: isIncome));

    nameController.clear();
    priceController.clear();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Товар '$name' добавлен"),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Управление товарами"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Форма добавления
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      "Добавить новый товар",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: "Название товара",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.label),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Цена (сомони)",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text("Тип: ", style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 12),
                        ChoiceChip(
                          label: const Text("Продажа"),
                          selected: isIncome,
                          selectedColor: Colors.green,
                          onSelected: (selected) {
                            setState(() {
                              isIncome = true;
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text("Расход"),
                          selected: !isIncome,
                          selectedColor: Colors.red,
                          onSelected: (selected) {
                            setState(() {
                              isIncome = false;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,height: 50,
                      child: ElevatedButton.icon(
                        onPressed: addProduct,
                        icon: const Icon(Icons.add),
                        label: const Text("ДОБАВИТЬ ТОВАР"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Список товаров
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: Hive.box<Product>('products').listenable(),
                builder: (context, Box<Product> box, _) {
                  final products = box.values.toList();

                  if (products.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_2,
                            size: 60,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            "Товары отсутствуют",
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Добавьте первый товар",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                    ));
                    }

                  return ListView.builder(
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return Dismissible(
                        key: Key(product.key.toString()),
                        background: Container(color: Colors.red),
                        confirmDismiss: (direction) async {
                          return await showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Удалить товар?"),
                              content: Text(
                                  "Товар: ${product.name}\nЦена: ${product.price} сомони"),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(false),
                                  child: const Text("Отмена"),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(true),
                                  child: const Text(
                                    "Удалить",
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        onDismissed: (direction) {
                          product.delete();
                        },
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: product.isIncome
                                  ? Colors.green[100]
                                  : Colors.red[100],
                              child: Icon(
                                product.isIncome
                                    ? Icons.shopping_cart: Icons.money_off,
                                color: product.isIncome
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                            title: Text(
                              product.name,
                              style: const TextStyle(fontWeight: FontWeight.w500),
                            ),
                            subtitle: Text(
                              "${product.price} сомони",
                              style: const TextStyle(fontSize: 14),
                            ),
                            trailing: Text(
                              product.isIncome ? "Продажа" : "Расход",
                              style: TextStyle(
                                color: product.isIncome
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}