import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/operation.dart';
import '../models/product.dart';

class AddOperationPage extends StatefulWidget {
  final bool isIncome;

  const AddOperationPage({required this.isIncome, super.key});

  @override
  _AddOperationPageState createState() => _AddOperationPageState();
}

class _AddOperationPageState extends State<AddOperationPage> {
  Product? selectedProduct;
  final quantityController = TextEditingController();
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
    // ИСПРАВЛЕНО: было "  " стало "||"
    if (selectedProduct == null || quantityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Выберите товар и введите количество")),
      );
      return;
    }

    final qty = double.tryParse(quantityController.text);
    // ИСПРАВЛЕНО: было "  " стало "||"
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
    final productsBox = Hive.box<Product>('products');
    final products = productsBox.values
        .where((p) => p.isIncome == widget.isIncome)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isIncome ? "Добавить продажу" : "Добавить расход"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButton<Product>(
              isExpanded: true,
              hint: const Text("Выберите товар"),
              value: selectedProduct,
              items: products.map((p) {
                return DropdownMenuItem(
                  value: p,
                  child: Text("${p.name} — ${p.price} сомони"),
                );
              }).toList(),
              onChanged: (p) {
                setState(() {
                  selectedProduct = p;
                  updateTotal();
                });
              },
            ),
            const SizedBox(height: 20),
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Количество",
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Сумма: $total сомони",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: saveOperation,
              child: const Text("Сохранить"),
            ),
          ],
        ),
      ),
    );
  }
}