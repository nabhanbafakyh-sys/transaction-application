import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/transaction_model.dart';
import 'add_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Transactionmodel>("transactionBox");
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: Text("Home", style: TextStyle(color: Colors.white)),
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box<Transactionmodel> box, _) {
          final items = box.values.toList().reversed.toList();
          double income = items
              .where((e) => e.type == "Income")
              .fold(0, (sum, item) => sum + item.amount);
          double expense = items
              .where((e) => e.type == "Expense")
              .fold(0, (sum, item) => sum + item.amount);
          double balance = income - expense;
          final recent = items.take(5).toList();
          return Column(
            children: [
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: summaryBox(balance, income, expense),
              ),
              SizedBox(height: 25),
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(left: 20),
                  child: Text(
                    "Recent Transactions",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              SizedBox(height: 10),
              Expanded(
                child: recent.isEmpty
                    ? Center(child: Text("No Transactions"))
                    : ListView.builder(
                        itemCount: recent.length,
                        itemBuilder: (context, index) {
                          final data = recent[index];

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
                                      fontSize: 17,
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
                                          builder: (_) =>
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
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget summaryBox(double balance, double income, double expense) {
    return Container(
      width: 395,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.deepPurple,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Balance", style: TextStyle(color: Colors.white, fontSize: 18)),
          Text(
            "₹${balance.toStringAsFixed(2)}",
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Income: ₹${income.toStringAsFixed(2)}",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              Text(
                "Expense: ₹${expense.toStringAsFixed(2)}",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
