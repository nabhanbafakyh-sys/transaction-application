import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/transaction_model.dart';

class AddScreen extends StatefulWidget {
  final Transactionmodel? editData;
  final VoidCallback? onSaved;

  const AddScreen({super.key, this.editData, this.onSaved});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final titleController = TextEditingController();
  final amountController = TextEditingController();

  String type = "Income";
  String category = "General";
  Box<Transactionmodel>? transactionBox;

  @override
  void initState() {
    super.initState();
    _openUserBox();
    if (widget.editData != null) {
      titleController.text = widget.editData!.title;
      amountController.text = widget.editData!.amount.toString();
      type = widget.editData!.type;
      category = widget.editData!.category;
    }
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
    if (transactionBox == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Add Transaction',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.deepPurple,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Title",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: amountController,
              decoration: const InputDecoration(
                labelText: "Amount",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 20),

            DropdownButtonFormField(
              decoration: InputDecoration(border: OutlineInputBorder()),
              initialValue: type,
              items: [
                "Income",
                "Expense",
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (value) => setState(() => type = value!),
            ),

            const SizedBox(height: 20),

            DropdownButtonFormField(
              decoration: InputDecoration(border: OutlineInputBorder()),
              initialValue: category,
              items: [
                "General",
                "Food",
                "Shopping",
                "Bills",
                "Travel",
                "Other",
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (value) => setState(() => category = value!),
            ),

            const SizedBox(height: 50),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                minimumSize: const Size(double.infinity, 55),
              ),
              onPressed: () {
                final title = titleController.text.trim();
                final amount =
                    double.tryParse(amountController.text.trim()) ?? 0;

                if (title.isEmpty || amount == 0) return;

                if (widget.editData == null) {
                  transactionBox!.add(
                    Transactionmodel(
                      title: title,
                      amount: amount,
                      category: category,
                      type: type,
                      date: DateTime.now(),
                    ),
                  );
                } else {
                  widget.editData!
                    ..title = title
                    ..amount = amount
                    ..category = category
                    ..type = type
                    ..save();
                }
                if (widget.onSaved != null) widget.onSaved!();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Saved Successfully")),
                );

                titleController.clear();
                amountController.clear();
              },
              child: const Text("Save", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
