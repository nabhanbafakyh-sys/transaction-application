import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../model/transaction_model.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  String selectedFilter = "All";

  bool isToday(DateTime date) {
    final now = DateTime.now();
    return now.year == date.year &&
        now.month == date.month &&
        now.day == date.day;
  }

  bool isWeekly(DateTime date) {
    final now = DateTime.now();
    return now.difference(date).inDays < 7;
  }

  bool isMonthly(DateTime date) {
    final now = DateTime.now();
    return now.year == date.year && now.month == date.month;
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Transactionmodel>('transactionBox');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Statistics", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
      ),

      body: Column(
        children: [
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              filterButton("Today"),
              filterButton("Weekly"),
              filterButton("Monthly"),
              filterButton("All"),
            ],
          ),

          SizedBox(height: 20),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (context, Box<Transactionmodel> box, _) {
                double income = 0;
                double expense = 0;

                List<Transactionmodel> items = box.values.toList();
                items = items.where((t) {
                  switch (selectedFilter) {
                    case "Today":
                      return isToday(t.date);
                    case "Weekly":
                      return isWeekly(t.date);
                    case "Monthly":
                      return isMonthly(t.date);
                    default:
                      return true;
                  }
                }).toList();
                for (var t in items) {
                  if (t.type == "Income") {
                    income += t.amount;
                  } else {
                    expense += t.amount;
                  }
                }

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 300,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 5,
                          centerSpaceRadius: 100,
                          sections: [
                            PieChartSectionData(
                              value: income,
                              title: "Income",
                              color: Colors.green,
                              radius: 50,
                            ),
                            PieChartSectionData(
                              value: expense,
                              title: "Expense",
                              color: Colors.red,
                              radius: 50,
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        legendBox(Colors.green, "Income"),
                        SizedBox(width: 20),
                        legendBox(Colors.red, "Expense"),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget filterButton(String text) {
    final bool selected = selectedFilter == text;
    return GestureDetector(
      onTap: () {
        setState(() => selectedFilter = text);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.deepPurple : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget legendBox(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: 6),
        Text(text, style: TextStyle(fontSize: 16)),
      ],
    );
  }
}
