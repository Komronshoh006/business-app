import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/operation.dart';
import '../models/product.dart';
import 'products_page.dart';

class AddOperationPage extends StatefulWidget {
  final bool isIncome;

  const AddOperationPage({required this.isIncome, super.key});

  @override
  _AddOperationPageState createState() => _AddOperationPageState();
}

class _AddOperationPageState extends State<AddOperationPage> {
  Product? selectedProduct;
  final quantityController = TextEditingController(text: "1");
  double total = 0.0;

  void updateTotal() {
    if (selectedProduct == null) {
      setState(() {
        total = 0.0;
      });
      return;
    }
    final qty = double.tryParse(quantityController.text);
    setState(() {
      total = (qty != null && qty > 0) ? selectedProduct!.price * qty : 0.0;
    });
  }

  void saveOperation() {
    if (selectedProduct == null || quantityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Выберите товар и введите количество")),
      );
      return;
    }

    final qty = double.tryParse(quantityController.text);
    if (qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Введите корректное количество")),
      );
      return;
    }

    final box = Hive.box<Operation>('operations');

    final operation = Operation(
      type: widget.isIncome ? 'sale' : 'expense',
      amount: selectedProduct!.price * qty,
      description: "${selectedProduct!.name} × $qty",
      date: DateTime.now(),
    );

    box.add(operation);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.isIncome 
            ? "Продажа добавлена: ${operation.amount} сомони"
            : "Расход добавлен: ${operation.amount} сомони",
        ),
        backgroundColor: widget.isIncome ? Colors.green : Colors.red,
      ),
    );
    
    Navigator.pop(context);
  }

  @override
  void initState() {
    super.initState();
    quantityController.addListener(updateTotal);
  }

  @override
  void dispose() {
    quantityController.removeListener(updateTotal);
    quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isIncome ? "Добавить продажу" : "Добавить расход"),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Product>('products').listenable(),
        builder: (context, Box<Product> productsBox, _) {
          final products = productsBox.values
              .where((p) => p.isIncome == widget.isIncome)
              .toList();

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
                    "Сначала добавьте товары",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.isIncome
                        ? "Товары для продажи отсутствуют"
                        : "Товары для расходов отсутствуют",
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductsPage(),
                        ),
                      );
                    },
                    child: const Text("Добавить товары"),
                  ),
                ],
              ),);
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Список товаров
                Expanded(
                  child: ListView.builder(
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        color: selectedProduct?.key == product.key
                            ? (widget.isIncome
                                ? Colors.green[50]
                                : Colors.red[50])
                            : Colors.white,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: widget.isIncome
                                ? Colors.green[100]
                                : Colors.red[100],
                            child: Icon(
                              widget.isIncome
                                  ? Icons.shopping_cart
                                  : Icons.money_off,
                              color:
                                  widget.isIncome ? Colors.green : Colors.red,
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
                          trailing: selectedProduct?.key == product.key
                              ? const Icon(Icons.check_circle,
                                  color: Colors.green)
                              : null,
                          onTap: () {
                            setState(() {
                              selectedProduct = product;
                              updateTotal();
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),

                // Форма ввода
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: quantityController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "Количество",
                          prefixIcon: const Icon(Icons.numbers),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Итого:",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "$total сомони",style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: widget.isIncome
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: saveOperation,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: widget.isIncome
                                ? Colors.green
                                : Colors.red,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            widget.isIncome
                                ? "ДОБАВИТЬ ПРОДАЖУ"
                                : "ДОБАВИТЬ РАСХОД",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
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
        },
      ),
    );
  }
}