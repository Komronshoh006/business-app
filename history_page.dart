import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/operation.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("История операций"),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Operation>('operations').listenable(),
        builder: (context, Box<Operation> box, _) {
          final operations = box.values.toList()
            ..sort((a, b) => b.date.compareTo(a.date));

          if (operations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 60,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "История пуста",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Добавьте первую операцию",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Расчет статистики
          double totalIncome = 0;
          double totalExpense = 0;

          for (var op in operations) {
            if (op.type == 'sale') {
              totalIncome += op.amount;
            } else {
              totalExpense += op.amount;
            }
          }

          return Column(
            children: [
              // Статистика
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.deepPurple[50],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildHistoryStat("Доход", totalIncome, Colors.green),
                    _buildHistoryStat("Расход", totalExpense, Colors.red),
                    _buildHistoryStat(
                        "Баланс", totalIncome - totalExpense, Colors.blue),
                  ],
                ),
              ),

              // Список операций
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: operations.length,
                  itemBuilder: (context, index) {
                    final op = operations[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: op.type == 'sale'
                              ? Colors.green[100]
                              : Colors.red[100],
                          child: Icon(
                            op.type == 'sale'
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            color:
                                op.type == 'sale' ? Colors.green : Colors.red,
                          ),
                        ),
                        title: Text(
                          op.description,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        subtitle: Text(
                          "${op.date.day}.${op.date.month}.${op.date.year} ${op.date.hour}:${op.date.minute.toString().padLeft(2, '0')}",
                          style: const TextStyle(color: Colors.grey),
                        ),
                        trailing: Text(
                          "${op.amount.toStringAsFixed(2)} сомони",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:op.type == 'sale' ? Colors.green : Colors.red,
                            fontSize: 16,
                          ),
                        ),
                        onLongPress: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Удалить операцию?"),
                              content: Text(
                                  "Операция: ${op.description}\nСумма: ${op.amount} сомони"),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("Отмена"),
                                ),
                                TextButton(
                                  onPressed: () {
                                    op.delete();
                                    Navigator.pop(context);
                                  },
                                  child: const Text(
                                    "Удалить",
                                    style: TextStyle(color: Colors.red),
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
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHistoryStat(String title, double amount, Color color) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "${amount.toStringAsFixed(2)}",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          "сомони",
          style: TextStyle(
            fontSize: 10,
            color: color.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}