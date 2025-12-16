import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/transaction_model.dart';
import 'add_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String selectedFilter = "All";
  Box<Transactionmodel>? transactionBox;

  @override
  void initState() {
    super.initState();
    _openUserBox();
  }

  Future<void> _openUserBox() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String user = prefs.getString("currentUser")!;

    final box = Hive.box<Transactionmodel>('transactionBox_$user');

    setState(() {
      transactionBox = box;
    });
  }

  bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool isWeekly(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date).inDays;
    return diff < 7;
  }

  bool isMonthly(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month;
  }

  @override
  Widget build(BuildContext context) {
    if (transactionBox == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("History", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                filterButton("Today"),
                filterButton("Weekly"),
                filterButton("Monthly"),
                filterButton("All"),
              ],
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: transactionBox!.listenable(),
              builder: (context, Box<Transactionmodel> box, _) {
                List<Transactionmodel> items = box.values
                    .toList()
                    .reversed
                    .toList();
                items = items.where((item) {
                  switch (selectedFilter) {
                    case "Today":
                      return isToday(item.date);
                    case "Weekly":
                      return isWeekly(item.date);
                    case "Monthly":
                      return isMonthly(item.date);
                    default:
                      return true;
                  }
                }).toList();
                return items.isEmpty
                    ? Center(child: Text("No History Found"))
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final data = items[index];
                          return Card(
                            color: Colors.white,
                            margin: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: ListTile(
                              title: Text(data.title),
                              subtitle: Text(
                                "${data.category} • ${data.date.toString().substring(0, 10)}",
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "₹${data.amount}",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: data.type == "Income"
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              AddScreen(editData: data),
                                        ),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete, color: Colors.red),
                                    onPressed: () {
                                      data.delete();
                                    },
                                  ),
                                ],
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
    );
  }

  Widget filterButton(String text) {
    final bool isSelected = selectedFilter == text;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = text;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepPurple : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
