import 'package:flutter/material.dart';
import 'package:culina_app/data/test_recepti.dart';
import 'package:culina_app/models/meal.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class NewMealScreen extends StatefulWidget {
  const NewMealScreen({super.key});

  @override
  State<NewMealScreen> createState() => _NewMealScreenState();
}

class _NewMealScreenState extends State<NewMealScreen> {
  //final _formKey = GlobalKey<FormState>(); //da bi kasnije proverila sve forme

  //ovo dodajem zbog steppera
  int _currentStep = 0;

  //IMPORT IZ GALERIJE
  final _picker = ImagePicker();
  File? _selectedImage;

  final _basicKey = GlobalKey<FormState>();
  final _nutritionKey = GlobalKey<FormState>();
  final _tagsKey = GlobalKey<FormState>();
  final _recipeKey = GlobalKey<FormState>();

  final _titleController =
      TextEditingController(); //drzi tekst koji je korisnik uneo, za sve na dole
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();

  // dropdown vrednosti
  final Set<String> _selectedCategoryIds = {availableCategories.first.id};
  Complexity _selectedComplexity = Complexity.jednostavno;
  Affordability _selectedAffordability = Affordability.pristupacno;

  bool _bezGlutenaJe = false;
  bool _bezLaktozeJe = false;
  bool _posnoJe = false;
  bool _vegetarijanskiJe = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  int _parseInt(String v) => int.tryParse(v.trim()) ?? 0;

  List<String> _linesToList(String text) {
    //zbog steps i zbog ingredients
    return text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  void _saveMeal() {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Izaberite sliku.')));
      return;
    }

    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    final duration = _parseInt(_durationController.text);
    final calories = _parseInt(_caloriesController.text);
    final protein = _parseInt(_proteinController.text);
    final carbs = _parseInt(_carbsController.text);
    final fat = _parseInt(_fatController.text);

    final ingredients = _linesToList(_ingredientsController.text);
    final steps = _linesToList(_stepsController.text);

    final newId = DateTime.now().millisecondsSinceEpoch.toString();

    final meal = Meal(
      id: newId,
      categories: _selectedCategoryIds.toList(),
      title: title,
      description: description,

      //lokalna putanja slike
      imageUrl: _selectedImage!.path,

      duration: duration,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      ingredients: ingredients,
      steps: steps,
      complexity: _selectedComplexity,
      affordability: _selectedAffordability,
      bezGlutena: _bezGlutenaJe,
      bezLaktoze: _bezLaktozeJe,
      posno: _posnoJe,
      vegetarijanski: _vegetarijanskiJe,
    );

    Navigator.of(context).pop(meal);
  }

  Future<void> _pickCategories() async {
    final chosen = Set<String>.from(_selectedCategoryIds);

    final result = await showDialog<Set<String>>(
      //kad mi se zatvori ovaj popup za biranje kategorija treba da se to upise u result
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Izaberite kategoriju'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,

              children: [
                for (final c in availableCategories)
                  CheckboxListTile(
                    value: chosen.contains(c.id),
                    title: Text(c.title),
                    activeColor: const Color(0xFF283618),
                    onChanged: (checked) {
                      if (checked == true) {
                        chosen.add(c.id);
                      } else {
                        if (chosen.length > 1) {
                          chosen.remove(c.id);
                        }
                      }
                      // da se odmah osveži UI u dialogu
                      (ctx as Element).markNeedsBuild();
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(null),
              child: const Text('Poništi'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(chosen),
              child: const Text('Sačuvaj'),
            ),
          ],
        );
      },
    );

    if (result == null) return;

    setState(() {
      _selectedCategoryIds
        ..clear()
        ..addAll(result);
    });
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _basicKey.currentState?.validate() ?? false;
      case 1:
        return _nutritionKey.currentState?.validate() ?? false;
      case 2:
        return _tagsKey.currentState?.validate() ?? false;
      case 3:
        return _recipeKey.currentState?.validate() ?? false;
      default:
        return false;
    }
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1200,
    );

    if (picked == null) return;

    setState(() {
      _selectedImage = File(picked.path);
    });
  }

  @override
  Widget build(BuildContext context) {
    //final textColor = const Color(0xFF4A3428);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textCol = isDark ? Colors.white : Colors.black87;
    final borderCol = isDark ? Colors.white24 : Colors.black26;

    return Scaffold(
      appBar: AppBar(title: const Text('Dodajte novi obrok')),
      body: Stepper(
        currentStep: _currentStep,
        type: StepperType.vertical,

        connectorColor: WidgetStateProperty.all(
          isDark ? Colors.white24 : const Color(0xFF283618),
        ),

        onStepTapped: (i) => setState(() => _currentStep = i),

        onStepCancel: //dugme nazad treba uvek sem u 1.
            _currentStep ==
                0 
            ? null
            : () => setState(() => _currentStep--),

        onStepContinue: () {
          final ok = _validateCurrentStep();
          if (!ok) return;

          if (_currentStep < 3) {
            setState(() => _currentStep++);
          } else {
            _saveMeal();
          }
        },

        controlsBuilder: (ctx, details) {
          final isLast = _currentStep == 3;
          return Row(
            children: [
              ElevatedButton(
                onPressed: details.onStepContinue,
                child: Text(isLast ? 'Sačuvaj' : 'Sledeće'),
              ),
              const SizedBox(width: 12),
              TextButton(
                onPressed: details.onStepCancel,
                child: const Text('Nazad'),
              ),
            ],
          );
        },

        steps: [
          Step(
            title: Text(
              'Osnovne informacije',
              style: TextStyle(color: textCol),
            ),
            isActive: _currentStep >= 0,
            content: Form(
              key: _basicKey,
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          border: Border.all(color: borderCol),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: _selectedImage == null
                            ? Text(
                                'Nema slike',
                                style: TextStyle(
                                  color: textCol.withValues(alpha: 0.7),
                                ),
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _selectedImage!,
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                ),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Izaberite sliku'),
                        ),
                      ),
                    ],
                  ),

                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Naziv'),
                    maxLength: 50,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Unesite naziv obroka.';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'Kratak opis'),
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.trim().length < 10) {
                        return 'Napišite 1-2 kratke rečenice.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _pickCategories,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Kategorije',
                        border: OutlineInputBorder(),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _selectedCategoryIds
                                  .map(
                                    (id) => availableCategories
                                        .firstWhere((c) => c.id == id)
                                        .title,
                                  )
                                  .join(', '),
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: textCol),
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          Step(
            title: Text(
              'Nutritivne vrednosti',
              style: TextStyle(color: textCol),
            ),
            isActive: _currentStep >= 1,
            content: Form(
              key: _nutritionKey,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _durationController,
                          decoration: const InputDecoration(
                            labelText: 'Vreme (min)',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final n = int.tryParse((value ?? '').trim());
                            if (n == null || n <= 0)
                              return 'Unesite vreme potrebno za pripremu jela.';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _caloriesController,
                          decoration: const InputDecoration(
                            labelText: 'Kalorije',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final n = int.tryParse((value ?? '').trim());
                            if (n == null || n <= 0) return 'Unesite kalorije.';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _proteinController,
                          decoration: const InputDecoration(
                            labelText: 'Proteini (g)',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final n = int.tryParse((value ?? '').trim());
                            if (n == null || n < 0) return 'Unesite broj.';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _carbsController,
                          decoration: const InputDecoration(
                            labelText: 'Ugljeni hidrati (g)',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final n = int.tryParse((value ?? '').trim());
                            if (n == null || n < 0) return 'Unesite broj.';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _fatController,
                    decoration: const InputDecoration(labelText: 'Masti (g)'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final n = int.tryParse((value ?? '').trim());
                      if (n == null || n < 0) return 'Unesite broj.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          Step(
            title: Text('Tagovi', style: TextStyle(color: textCol)),
            isActive: _currentStep >= 2,
            content: Form(
              key: _tagsKey,
              child: Column(
                children: [
                  DropdownButtonFormField<Complexity>(
                    initialValue: _selectedComplexity,
                    decoration: const InputDecoration(
                      labelText: 'Kompleksnost',
                    ),
                    items: Complexity.values
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              c.name[0].toUpperCase() + c.name.substring(1),
                              style: TextStyle(color: textCol),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _selectedComplexity = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Affordability>(
                    initialValue: _selectedAffordability,
                    decoration: const InputDecoration(
                      labelText: 'Pristupačnost',
                    ),
                    items: Affordability.values
                        .map(
                          (a) => DropdownMenuItem(
                            value: a,
                            child: Text(
                              a.name[0].toUpperCase() + a.name.substring(1),
                              style: TextStyle(color: textCol),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _selectedAffordability = value);
                    },
                  ),
                  const SizedBox(height: 12),

                  // može i dalje ExpansionTile ovde
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text('Alergeni', style: TextStyle(color: textCol)),
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _bezGlutenaJe,
                        onChanged: (v) => setState(() => _bezGlutenaJe = v),
                        title: const Text('Bez glutena'),
                        activeThumbColor: const Color(0xFF283618),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _bezLaktozeJe,
                        onChanged: (v) => setState(() => _bezLaktozeJe = v),
                        title: const Text('Bez laktoze'),
                        activeThumbColor: const Color(0xFF283618),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _vegetarijanskiJe,
                        onChanged: (v) => setState(() => _vegetarijanskiJe = v),
                        title: const Text('Vegetarijanski obrok'),
                        activeThumbColor: const Color(0xFF283618),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _posnoJe,
                        onChanged: (v) => setState(() => _posnoJe = v),
                        title: const Text('Posni obrok'),
                        activeThumbColor: const Color(0xFF283618),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          Step(
            title: Text('Recept', style: TextStyle(color: textCol)),
            isActive: _currentStep >= 3,
            content: Form(
              key: _recipeKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _ingredientsController,
                    decoration: const InputDecoration(
                      labelText: 'Sastojci (jedan po liniji)',
                      alignLabelWithHint: true,
                    ),
                    maxLines: 6,
                    validator: (value) {
                      final list = _linesToList(value ?? '');
                      if (list.length < 2) return 'Unesite makar 2 sastojka.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _stepsController,
                    decoration: const InputDecoration(
                      labelText: 'Koraci (jedan po liniji)',
                      alignLabelWithHint: true,
                    ),
                    maxLines: 8,
                    validator: (value) {
                      final list = _linesToList(value ?? '');
                      if (list.length < 2) return 'Unesite makar 2 koraka.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
