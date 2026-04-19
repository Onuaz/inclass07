import 'package:flutter/material.dart';
import 'database_helper.dart';

final dbHelper = DatabaseHelper();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dbHelper.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SQFlite Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final idController = TextEditingController();

  List<Map<String, dynamic>> data = [];

  void refresh() async {
    data = await dbHelper.queryAllRows();
    setState(() {});
  }

  void insert() async {
    Map<String, dynamic> row = {
      DatabaseHelper.columnName: nameController.text,
      DatabaseHelper.columnAge: int.tryParse(ageController.text) ?? 0,
    };

    await dbHelper.insert(row);
    refresh();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Inserted record")),
    );
  }

  void query() async {
    final allRows = await dbHelper.queryAllRows();
    setState(() {
      data = allRows;
    });
  }

  void queryById() async {
    int id = int.tryParse(idController.text) ?? 0;

    final result = await dbHelper.queryById(id);

    setState(() {
      data = result;
    });
  }

  void update() async {
    Map<String, dynamic> row = {
      DatabaseHelper.columnId: int.tryParse(idController.text) ?? 0,
      DatabaseHelper.columnName: nameController.text,
      DatabaseHelper.columnAge: int.tryParse(ageController.text) ?? 0,
    };

    await dbHelper.update(row);
    refresh();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Updated record")),
    );
  }

  void delete() async {
    int id = int.tryParse(idController.text) ?? 0;

    await dbHelper.delete(id);
    refresh();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Deleted record")),
    );
  }

  void deleteAll() async {
    await dbHelper.deleteAll();
    refresh();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("All records deleted")),
    );
  }

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("SQLite CRUD App")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // INPUTS
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: ageController,
              decoration: const InputDecoration(labelText: "Age"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: idController,
              decoration: const InputDecoration(labelText: "ID"),
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 10),

            // BUTTONS
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton(onPressed: insert, child: const Text("Insert")),
                ElevatedButton(onPressed: query, child: const Text("Query")),
                ElevatedButton(onPressed: queryById, child: const Text("Query ID")),
                ElevatedButton(onPressed: update, child: const Text("Update")),
                ElevatedButton(onPressed: delete, child: const Text("Delete")),
                ElevatedButton(onPressed: deleteAll, child: const Text("Delete All")),
              ],
            ),

            const Divider(),

            const Text(
              "Results",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            Expanded(
              child: data.isEmpty
                  ? const Center(child: Text("No data found"))
                  : ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final item = data[index];

                        return Card(
                          child: ListTile(
                            leading: Text("${item['_id']}"),
                            title: Text(item['name']),
                            subtitle: Text("Age: ${item['age']}"),
                          ),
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