enum Complexity { jednostavno, srednje, izazovno }

enum Affordability { pristupacno, skuplje, luksuzno }

class Meal {
  const Meal({
    required this.id,
    required this.categories,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.ingredients,
    required this.steps,
    required this.duration,
    required this.complexity,
    required this.affordability,
    required this.bezGlutena,
    required this.bezLaktoze,
    required this.posno,
    required this.vegetarijanski,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  final String id;
  final List<String> categories;
  final String title;
  final String imageUrl;
  final List<String> ingredients;
  final List<String> steps;
  final int duration;
  final Complexity complexity;
  final Affordability affordability;
  final bool bezGlutena;
  final bool bezLaktoze;
  final bool posno;
  final bool vegetarijanski;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String description;
    Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categories': categories,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'ingredients': ingredients,
      'steps': steps,
      'duration': duration,
      'complexity': complexity.name,
      'affordability': affordability.name,
      'bezGlutena': bezGlutena,
      'bezLaktoze': bezLaktoze,
      'posno': posno,
      'vegetarijanski': vegetarijanski,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
    };
  }

  static Meal fromJson(Map<String, dynamic> json) {
    Complexity parseComplexity(String? value) {
      return Complexity.values.firstWhere(
        (e) => e.name == value,
        orElse: () => Complexity.jednostavno,
      );
    }

    Affordability parseAffordability(String? value) {
      return Affordability.values.firstWhere(
        (e) => e.name == value,
        orElse: () => Affordability.pristupacno,
      );
    }

    return Meal(
      id: (json['id'] ?? '') as String,
      categories: List<String>.from((json['categories'] ?? []) as List),
      title: (json['title'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      imageUrl: (json['imageUrl'] ?? '') as String,
      ingredients: List<String>.from((json['ingredients'] ?? []) as List),
      steps: List<String>.from((json['steps'] ?? []) as List),
      duration: (json['duration'] ?? 0) as int,
      complexity: parseComplexity(json['complexity'] as String?),
      affordability: parseAffordability(json['affordability'] as String?),
      bezGlutena: (json['bezGlutena'] ?? false) as bool,
      bezLaktoze: (json['bezLaktoze'] ?? false) as bool,
      posno: (json['posno'] ?? false) as bool,
      vegetarijanski: (json['vegetarijanski'] ?? false) as bool,
      calories: (json['calories'] ?? 0) as int,
      protein: (json['protein'] ?? 0) as int,
      carbs: (json['carbs'] ?? 0) as int,
      fat: (json['fat'] ?? 0) as int,
    );
  }
}
