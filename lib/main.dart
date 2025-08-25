import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'cardiatenis.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

Color cork = const Color.fromARGB(255, 75, 105, 161);
Color colork = cork;

Map<dynamic, dynamic> removedItem = {};

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Map<dynamic, dynamic>> tenisList = [];

  @override
  void initState() {
    super.initState();
    loadJsonData();
  }

  void loadJsonData() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/tenis_data.json');
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final jsonData = json.decode(jsonString);
        if (jsonData is List) {
          setState(() {
            tenisList = List<Map<dynamic, dynamic>>.from(jsonData);
          });
        } else if (jsonData is Map) {
          setState(() {
            tenisList = [jsonData];
          });
        }
      }
    } catch (e) {
      // ignore: avoid_print
      print('Erro ao carregar o arquivo JSON: $e');
    }
  }

  void showInputDialog(BuildContext context) {
    String nome = '';
    String km = '';
    String cor = colorToHex(cork);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Adicionar Tênis'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextField(
                    decoration: const InputDecoration(labelText: 'Nome'),
                    onChanged: (value) {
                      nome = value;
                    },
                  ),
                  TextField(
                    decoration: const InputDecoration(
                        labelText: 'Km', hintText: "00.00"),
                    onChanged: (value) {
                      km = value;
                    },
                  ),
                  GestureDetector(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(5, 20, 0, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const Text(
                            "Cor  ",
                            style: TextStyle(color: Colors.blue),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: colork,
                              shape: BoxShape.circle,
                            ),
                            height: 20,
                            width: 20,
                          ),
                        ],
                      ),
                    ),
                    onTap: () async {
                      await pickColor(context);

                      setState(() {
                        colork = cork;
                      });
                    },
                  )
                ],
              );
            },
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('add'),
              onPressed: () {
                setState(() {
                  loadJsonData();

                  // Criar o objeto JSON
                  cor = colorToHex(cork);
                  Map<dynamic, dynamic> jsonData = {
                    'nome': nome,
                    'km': km,
                    'cor': cor,
                    'id': const Uuid().v4(),
                  };

                  // Converter para JSON
                  //String jsonString = json.encode(jsonData);

                  // Salvar no arquivo
                  saveToJsonFile(jsonData);
                  Navigator.of(context).pop();
                  loadJsonData();
                });
              },
            ),
          ],
        );
      },
    );
  }

  saveToJsonFile(Map<dynamic, dynamic> newItem) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/tenis_data.json');

    if (!(await directory.exists())) {
      await directory.create(recursive: true);
    }

    List<Map<dynamic, dynamic>> existingData = [];

    if (await file.exists()) {
      final jsonString = await file.readAsString();
      existingData = List<Map<dynamic, dynamic>>.from(json.decode(jsonString));
    }

    existingData.add(newItem);
    final jsonData = json.encode(existingData);
    await file.writeAsString(jsonData);
    loadJsonData();
  }

  Future<void> removeItemFromJson(String itemId) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/tenis_data.json');

    if (await file.exists()) {
      final jsonString = await file.readAsString();
      final jsonData = json.decode(jsonString);

      if (jsonData is List) {
        final List<Map<String, dynamic>> existingData =
            List<Map<String, dynamic>>.from(jsonData);

        existingData.removeWhere(
            (item) => item['id'] == itemId); // Remove o item com base no id

        final updatedJsonData = json.encode(existingData);
        await file.writeAsString(updatedJsonData); // Atualiza o arquivo JSON
      }
    }
  }

  void saveTenisListToJson() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/tenis_data.json');

    if (!(await directory.exists())) {
      await directory.create(recursive: true);
    }

    List<Map<String, dynamic>> jsonData = [];

    for (var item in tenisList) {
      Map<String, dynamic> data = {
        'id': item['id'],
        'nome': item['nome'],
        'km': item['km'],
        'cor': item['cor'],
      };
      jsonData.add(data);
    }

    final jsonString = json.encode(jsonData);
    await file.writeAsString(jsonString);
  }

  pickColor(BuildContext context) => showDialog(
      context: context,
      builder: (context) => AlertDialog(
            title: const Text("escolha a cor"),
            content: SingleChildScrollView(
                child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ColorPicker(
                  onColorChanged: (Color color) {
                    setState(() {
                      cork = color;
                      colork = cork;
                    });
                  },
                  pickerColor: cork,
                  enableAlpha: false,
                ),
                TextButton(
                    child: const Text(
                      "escolher",
                      style: TextStyle(fontSize: 20),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      setState(() {
                        cork;
                      });
                    }),
              ],
            )),
          ));

  showUpdateKmDialog(BuildContext context, int index) async {
    TextEditingController kmController = TextEditingController();

    String itemName = tenisList[index]['nome'];
    String currentKm = tenisList[index]['km'];
    String corzinha = tenisList[index]['cor'];

    kmController.text = "";

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: colorFromHex(corzinha),
                  shape: BoxShape.circle,
                ),
                height: 20,
                width: 20,
              ),
              Text("  $itemName"),
            ],
          ),
          content: TextField(
            controller: kmController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: 'add Km'),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Atualizar'),
              onPressed: () {
                String newKm = kmController.text;
                double parsedKm = double.tryParse(newKm) ?? 0;

                setState(() {
                  double currentKmValue = double.tryParse(currentKm) ?? 0;
                  double updatedKmValue = currentKmValue + parsedKm;
                  tenisList[index]['km'] = updatedKmValue.toString();

                  saveTenisListToJson();
                });

                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void updateKmValue(int index, String newKm) {
    setState(() {
      // Atualize o valor de "km" do item na lista com base no índice fornecido
      tenisList[index]['km'] = newKm;
      // Salve a lista atualizada no arquivo JSON
      saveTenisListToJson();
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return await showExitConfirmationDialog(context);
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.black26,
          title: Text("Tênis 👟",
              style: GoogleFonts.openSans(
                  textStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold))),
        ),
        backgroundColor: const Color(0x88383838),
        body: Center(
          child: ListView.builder(
            itemCount: tenisList.length,
            itemBuilder: (context, index) {
              final tenis = tenisList[index];
              return Dismissible(
                key: Key(tenis['id']),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16.0),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) async {
                  setState(() {
                    removedItem = tenis;
                    removeItemFromJson(tenis['id']);
                    tenisList.removeAt(index);
                  });

                  // ignore: use_build_context_synchronously

                  ScaffoldMessenger.of(context).removeCurrentSnackBar();
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: const Color.fromARGB(255, 128, 21, 53),
                      content: const Text("tênis removido"),
                      duration: const Duration(seconds: 2),
                      action: SnackBarAction(
                        label: 'Desfazer',
                        onPressed: () {
                          setState(() {
                            if (removedItem != {}) {
                              tenisList.insert(index, removedItem);
                              saveTenisListToJson();
                            }

                            removedItem = {};
                          });
                        },
                      ),
                    ),
                  );
                },
                child: CardTenis(
                    nome: tenis['nome'],
                    km: tenis['km'],
                    cor: tenis['cor'],
                    onclick: () {
                      showUpdateKmDialog(context, index);
                    }),
              );
            },
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color.fromARGB(255, 83, 83, 83),
          onPressed: () {
            showInputDialog(context);
            loadJsonData();
          },
          tooltip: 'add tênis',
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

Future<bool> showExitConfirmationDialog(BuildContext context) async {
  return await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('sair?'),
        content: const Text('Deseja realmente sair? 😔'),
        actions: <Widget>[
          TextButton(
            child: const Text('Não 😀'),
            onPressed: () {
              Navigator.of(context).pop(false);
            },
          ),
          TextButton(
            child: const Text('Sair 😡'),
            onPressed: () {
              Navigator.of(context).pop(true);
            },
          ),
        ],
      );
    },
  );
}
