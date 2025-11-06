import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: kIsWeb ? DefaultFirebaseOptions.web : DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Math Formula Reference',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const FormulaReferencePage(),
    );
  }
}

class FormulaReferencePage extends StatefulWidget {
  const FormulaReferencePage({super.key});

  @override
  _FormulaReferencePageState createState() => _FormulaReferencePageState();
}

class _FormulaReferencePageState extends State<FormulaReferencePage> {
  final TextEditingController _controller = TextEditingController();
  String _result = '';
  bool _isLoading = false;

  Future<void> _searchFormula() async {
    setState(() {
      _isLoading = true;
      _result = '';
    });

    String formulaName = _controller.text.trim();
    if (formulaName.isEmpty) {
      setState(() {
        _result = 'Please enter a formula name.';
        _isLoading = false;
      });
      return;
    }

    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('formulas')
          .where('name', isEqualTo: formulaName)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        var doc = querySnapshot.docs.first;
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        String name = data['name'] ?? 'Unknown';

        if (data.containsKey('formula')) {
          // New format
          String formula = data['formula'] ?? 'N/A';
          String description = data['description'] ?? 'N/A';
          String category = data['category'] ?? 'N/A';

          String display = 'Name: $name\nFormula: $formula\nDescription: $description\nCategory: $category';

          setState(() {
            _result = display;
            _isLoading = false;
          });
        } else if (data.containsKey('quantity')) {
          // Old format
          int references = data['quantity'];
          double complexity = data['price'];

          String display = 'Name: $name\nReferences: $references\nComplexity: ${complexity.toStringAsFixed(2)}';
          if (references < 5) {
            display += '\nLow References!';
          }

          setState(() {
            _result = display;
            _isLoading = false;
          });
        } else {
          setState(() {
            _result = 'Unknown document format\nDocument data: $data';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _result = 'Formula not found';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _result = 'Error: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Math Formula Reference'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Search for a formula',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _searchFormula,
              child: _isLoading ? const CircularProgressIndicator() : const Text('Find Formula'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  _result,
                  style: TextStyle(
                    color: _result.contains('Low References!') ? Colors.red : Colors.black,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
