import 'package:herlife/core/stages.dart';

/// Content for the Wellness tab. Edit this file to add routines or recipes.
/// No calories, no weight talk.
///
/// `stages` empty means the item suits every stage.
/// `pcosOnly` / `pcos` items only show for users whose PCOS/PCOD answer is Yes.

class MoveRoutine {
  final String title;
  final String tag;
  final String blurb;
  final String query; // what to search on YouTube
  final Set<String> stages;
  final bool pcosOnly;

  const MoveRoutine(
    this.title,
    this.tag,
    this.blurb,
    this.query, {
    this.stages = const {},
    this.pcosOnly = false,
  });
}

class Recipe {
  final String name;
  final String why;
  final String time;
  final String ingredients;
  final String how;
  final Set<String> diets; // diets this suits
  final Set<String> allergens; // allergens it contains
  final Set<String> stages; // empty = every stage
  final bool pcos; // only for users with PCOS/PCOD

  const Recipe({
    required this.name,
    required this.why,
    required this.time,
    required this.ingredients,
    required this.how,
    required this.diets,
    this.allergens = const {},
    this.stages = const {},
    this.pcos = false,
  });
}

class WellnessData {
  // ---------- Stage groups (built from the one stage list) ----------
  static const _adol = LifeStages.adolescence;
  static const _mens = LifeStages.menstruation;
  static const _preg = LifeStages.pregnancy;
  static const _post = LifeStages.postpartum;
  static const _peri = LifeStages.perimenopause;
  static const _meno = LifeStages.menopause;

  static const _cycling = {_adol, _mens};
  static const _midlife = {_peri, _meno};

  // ---------- Move ----------

  /// Order the filter chips appear in. Only tags that have routines show.
  static const moveTagOrder = [
    'Cramps',
    'PCOS',
    'Gentle',
    'Back pain',
    'Core',
    'Pelvic floor',
    'Posture',
    'Strength',
    'Balance',
    'Cardio',
    'Joints',
    'Hot flashes',
    'Mood',
    'Sleep',
  ];

  static const routines = <MoveRoutine>[
    // Adolescence + Menstruation
    MoveRoutine('Cramp relief stretches', 'Cramps',
        'Slow stretches that can ease period cramps.',
        'gentle yoga for period cramps beginners 10 minutes',
        stages: _cycling),
    MoveRoutine('Child pose and hip openers', 'Cramps',
        'Soft poses for lower back and tummy comfort.',
        'yoga for menstrual cramps child pose hip opener',
        stages: _cycling),
    MoveRoutine('Posture reset', 'Posture',
        'Ease a stiff neck and shoulders from study, work and phone time.',
        'posture exercises neck shoulders 7 minutes',
        stages: _cycling),
    MoveRoutine('Beginner strength', 'Strength',
        'Squats, lunges and planks with no equipment.',
        'beginner bodyweight strength workout for teens no equipment',
        stages: {_adol}),
    MoveRoutine('Strength for beginners', 'Strength',
        'Simple strength moves at home, no equipment needed.',
        'beginner strength workout for women at home no equipment',
        stages: {_mens}),
    MoveRoutine('Dance break', 'Mood', 'Fun movement to lift your mood.',
        'easy dance workout fun 10 minutes',
        stages: _cycling),
    MoveRoutine('Stress relief yoga', 'Mood',
        'Slow yoga to calm a busy mind.',
        'yoga for stress and anxiety for beginners',
        stages: {_adol, _mens, _peri, _meno}),

    // PCOS / PCOD
    MoveRoutine('Yoga for PCOS', 'PCOS',
        'A gentle yoga flow many people with PCOS or PCOD enjoy.',
        'yoga for PCOS beginners',
        stages: {_adol, _mens, _peri}, pcosOnly: true),
    MoveRoutine('Strength for PCOS', 'PCOS',
        'Building muscle is good for steady energy and mood.',
        'strength training for PCOS beginners',
        stages: {_adol, _mens, _peri}, pcosOnly: true),
    MoveRoutine('Low-impact cardio', 'PCOS',
        'Easy on the joints and easy to keep up.',
        'low impact cardio for PCOS beginners',
        stages: {_adol, _mens, _peri}, pcosOnly: true),

    // Pregnancy (always check with your doctor first)
    MoveRoutine('Prenatal yoga', 'Gentle',
        'A slow, safe flow for beginners.',
        'prenatal yoga for beginners',
        stages: {_preg}),
    MoveRoutine('Easy walking routine', 'Gentle',
        'Indoor walking you can do at your own pace.',
        'indoor walking workout during pregnancy',
        stages: {_preg}),
    MoveRoutine('Pelvic floor in pregnancy', 'Pelvic floor',
        'Gentle exercises to support your body before birth.',
        'pelvic floor exercises during pregnancy',
        stages: {_preg}),
    MoveRoutine('Back pain relief', 'Back pain',
        'Soft stretches for an aching lower back.',
        'pregnancy back pain relief stretches',
        stages: {_preg}),
    MoveRoutine('Bedtime stretches', 'Sleep',
        'Ease tight muscles so rest comes easier.',
        'bedtime stretches during pregnancy',
        stages: {_preg}),

    // Postpartum (ask your doctor when to start, esp. after a C-section)
    MoveRoutine('Breathing and core reconnection', 'Core',
        'A gentle first step, starting with your breath.',
        'postpartum diaphragmatic breathing core reconnection',
        stages: {_post}),
    MoveRoutine('Postpartum pelvic floor', 'Pelvic floor',
        'Gentle exercises to rebuild support.',
        'postpartum pelvic floor exercises beginners',
        stages: {_post}),
    MoveRoutine('Gentle walk and mobility', 'Gentle',
        'Slow movement at your own pace.',
        'gentle postpartum walking workout',
        stages: {_post}),
    MoveRoutine('Feeding posture relief', 'Posture',
        'Stretches for neck and shoulders after long feeds.',
        'stretches for breastfeeding neck shoulder pain',
        stages: {_post}),
    MoveRoutine('Tired mum stretch', 'Sleep',
        'A few minutes of stretching when you can.',
        'gentle stretches for tired new mums',
        stages: {_post}),

    // Perimenopause + Menopause
    MoveRoutine('Strength for strong bones', 'Strength',
        'Simple resistance moves that support bones and muscles.',
        'strength training for women over 45 bone health beginners',
        stages: _midlife),
    MoveRoutine('Balance practice', 'Balance',
        'Short balance work to stay steady on your feet.',
        'balance exercises for women over 50',
        stages: _midlife),
    MoveRoutine('Low-impact cardio', 'Cardio',
        'Get your heart rate up with no jumping.',
        'low impact cardio for women over 45 no jumping',
        stages: _midlife),
    MoveRoutine('Joint-friendly yoga', 'Joints',
        'Gentle yoga for stiff or sore joints.',
        'gentle yoga for joint pain women over 50',
        stages: _midlife),
    MoveRoutine('Cool-down stretch', 'Hot flashes',
        'Slow, cooling stretches for when you feel overheated.',
        'cooling restorative yoga hot flashes',
        stages: _midlife),
    MoveRoutine('Pelvic floor basics', 'Pelvic floor',
        'Gentle exercises to support bladder control.',
        'pelvic floor exercises for women over 40',
        stages: _midlife),

    // Shared by many stages
    MoveRoutine('Bedtime stretch', 'Sleep',
        'Wind down your body so you sleep better.',
        'bedtime stretching routine for better sleep beginners',
        stages: {_adol, _mens, _peri, _meno}),
  ];

  /// Routines that suit this stage (and PCOS answer).
  static List<MoveRoutine> routinesFor(String? stage, bool hasPcos) {
    return routines.where((r) {
      final stageOk = stage == null || r.stages.isEmpty || r.stages.contains(stage);
      final pcosOk = !r.pcosOnly || hasPcos;
      return stageOk && pcosOk;
    }).toList();
  }

  /// A short safety line shown at the top of Move, only where it matters.
  static String? moveNote(String? stage) {
    switch (stage) {
      case LifeStages.pregnancy:
        return 'Check with your doctor before starting. Stop and call them if you feel pain, bleeding or dizziness.';
      case LifeStages.postpartum:
        return 'Ask your doctor when to start, especially after a C-section. Go slowly.';
      default:
        return null;
    }
  }

  // ---------- Eat ----------

  static const diets = ['Vegetarian', 'Eggetarian', 'Non-vegetarian', 'Vegan', 'Jain'];
  static const allergens = ['Nuts or peanuts', 'Dairy', 'Gluten (wheat)', 'Soy', 'Egg', 'Sesame'];

  static const _v = {'Vegetarian', 'Eggetarian', 'Non-vegetarian'};

  static const recipes = <Recipe>[
    // ---- Every stage ----
    Recipe(
      name: 'Ragi dosa with coconut chutney',
      why: 'Ragi is rich in calcium, good for strong bones.',
      time: '20 min',
      ingredients: 'Ragi flour, rice flour, curd or water, salt, coconut, green chilli.',
      how: 'Mix batter with water, rest 10 minutes, spread on a hot pan, serve with chutney.',
      diets: {..._v, 'Vegan'},
    ),
    Recipe(
      name: 'Chana chaat with lemon',
      why: 'Chickpeas give iron and protein.',
      time: '10 min',
      ingredients: 'Boiled chickpeas, tomato, cucumber, lemon, chaat masala.',
      how: 'Mix everything and squeeze lemon on top. Lemon helps your body absorb iron.',
      diets: {..._v, 'Vegan', 'Jain'},
    ),
    Recipe(
      name: 'Moong dal khichdi with vegetables',
      why: 'A light meal with iron and protein.',
      time: '30 min',
      ingredients: 'Rice, moong dal, carrot, peas, turmeric, salt.',
      how: 'Pressure cook everything with water until soft.',
      diets: {..._v, 'Vegan'},
    ),
    Recipe(
      name: 'Palak paneer with roti',
      why: 'Spinach has iron and paneer has calcium.',
      time: '30 min',
      ingredients: 'Spinach, paneer, tomato, spices, whole wheat roti.',
      how: 'Blend cooked spinach, simmer with spices, add paneer cubes.',
      diets: _v,
      allergens: {'Dairy', 'Gluten (wheat)'},
    ),
    Recipe(
      name: 'Egg bhurji with multigrain toast',
      why: 'Eggs give protein and iron.',
      time: '10 min',
      ingredients: 'Eggs, onion, tomato, turmeric, multigrain bread.',
      how: 'Scramble eggs with chopped vegetables and cook them fully. Serve with toast.',
      diets: {'Eggetarian', 'Non-vegetarian'},
      allergens: {'Egg', 'Gluten (wheat)'},
    ),
    Recipe(
      name: 'Chicken and vegetable curry',
      why: 'Chicken gives protein and iron.',
      time: '40 min',
      ingredients: 'Chicken, onion, tomato, mixed vegetables, spices, roti or rice.',
      how: 'Cook the chicken with spices and vegetables until fully cooked through.',
      diets: {'Non-vegetarian'},
    ),
    Recipe(
      name: 'Sesame and jaggery laddoo',
      why: 'Sesame has calcium and jaggery has a little iron.',
      time: '15 min',
      ingredients: 'Roasted sesame seeds, jaggery, a little cardamom.',
      how: 'Melt jaggery, mix in sesame, shape into small balls while warm.',
      diets: {..._v, 'Vegan', 'Jain'},
      allergens: {'Sesame'},
    ),
    Recipe(
      name: 'Curd with fruit and seeds',
      why: 'Curd gives calcium and gut-friendly bacteria.',
      time: '5 min',
      ingredients: 'Curd, chopped fruit, pumpkin or sunflower seeds.',
      how: 'Mix and enjoy as a snack or breakfast.',
      diets: {..._v, 'Jain'},
      allergens: {'Dairy'},
    ),
    Recipe(
      name: 'Rajma rice',
      why: 'Kidney beans give iron and protein.',
      time: '45 min',
      ingredients: 'Rajma, rice, onion, tomato, spices.',
      how: 'Soak rajma overnight, pressure cook, simmer in masala, serve with rice.',
      diets: {..._v, 'Vegan'},
    ),
    Recipe(
      name: 'Roasted makhana',
      why: 'A light crunchy snack with some calcium.',
      time: '8 min',
      ingredients: 'Makhana (fox nuts), a little oil or ghee, salt, pepper.',
      how: 'Roast on a low flame until crisp, then season.',
      diets: {..._v, 'Vegan', 'Jain'},
    ),
    Recipe(
      name: 'Soya chunk pulao',
      why: 'Soya gives protein and iron.',
      time: '30 min',
      ingredients: 'Rice, soya chunks, peas, carrot, spices.',
      how: 'Soak soya chunks, then cook with rice and vegetables.',
      diets: {..._v, 'Vegan'},
      allergens: {'Soy'},
    ),

    // ---- Pregnancy ----
    Recipe(
      name: 'Vegetable upma with lemon',
      why: 'Light and easy on the stomach, often welcome when you feel queasy.',
      time: '15 min',
      ingredients: 'Rava, carrot, peas, curry leaves, mustard seeds, lemon, salt.',
      how: 'Roast rava, cook vegetables with tempering, add hot water and rava, stir until fluffy, finish with lemon.',
      diets: {..._v, 'Vegan'},
      allergens: {'Gluten (wheat)'},
      stages: {LifeStages.pregnancy},
    ),
    Recipe(
      name: 'Palak dal with rice',
      why: 'Spinach and lentils give folate, iron and protein.',
      time: '30 min',
      ingredients: 'Toor or moong dal, spinach, garlic, cumin, turmeric, rice.',
      how: 'Pressure cook dal, stir in cooked spinach and a simple tempering, serve with rice.',
      diets: {..._v, 'Vegan'},
      stages: {LifeStages.pregnancy},
    ),
    Recipe(
      name: 'Ragi porridge with milk',
      why: 'A warm bowl with calcium for you and your baby.',
      time: '10 min',
      ingredients: 'Ragi flour, milk, a little jaggery, cardamom.',
      how: 'Whisk ragi into water, cook until thick, add warm milk and sweeten lightly.',
      diets: _v,
      allergens: {'Dairy'},
      stages: {LifeStages.pregnancy, LifeStages.postpartum},
    ),

    // ---- Postpartum ----
    Recipe(
      name: 'Dalia khichdi with vegetables',
      why: 'Warm, filling and easy to eat with one hand.',
      time: '25 min',
      ingredients: 'Broken wheat (dalia), moong dal, carrot, peas, ghee, cumin, turmeric.',
      how: 'Pressure cook everything with water until soft and porridge-like.',
      diets: {..._v, 'Vegan'},
      allergens: {'Gluten (wheat)'},
      stages: {LifeStages.postpartum},
    ),
    Recipe(
      name: 'Banana oats smoothie',
      why: 'A quick one-hand drink for busy feeding days.',
      time: '5 min',
      ingredients: 'Ripe banana, rolled oats, milk or curd, a few dates.',
      how: 'Blend everything until smooth and drink it chilled or at room temperature.',
      diets: _v,
      allergens: {'Dairy'},
      stages: {LifeStages.postpartum},
    ),
    Recipe(
      name: 'Moong dal soup',
      why: 'Gentle protein and fluids, easy to sip between feeds.',
      time: '20 min',
      ingredients: 'Yellow moong dal, ginger, cumin, turmeric, salt, a squeeze of lemon.',
      how: 'Cook dal until very soft, blend lightly, season and serve warm.',
      diets: {..._v, 'Vegan', 'Jain'},
      stages: {LifeStages.postpartum},
    ),

    // ---- Perimenopause + Menopause ----
    Recipe(
      name: 'Tofu or soya bhurji',
      why: 'Good protein, and calcium if the tofu is set with calcium.',
      time: '15 min',
      ingredients: 'Crumbled tofu or soya granules, onion, tomato, turmeric, spices.',
      how: 'Saute onion and tomato with spices, add the tofu and cook for a few minutes.',
      diets: {..._v, 'Vegan'},
      allergens: {'Soy'},
      stages: {LifeStages.perimenopause, LifeStages.menopause},
    ),
    Recipe(
      name: 'Ragi roti with sabzi',
      why: 'Calcium for your bones in a familiar meal.',
      time: '25 min',
      ingredients: 'Ragi flour, a little wheat flour, any seasonal sabzi.',
      how: 'Knead with warm water, roll thin, cook on a hot tawa, serve with sabzi.',
      diets: {..._v, 'Vegan'},
      allergens: {'Gluten (wheat)'},
      stages: {LifeStages.perimenopause, LifeStages.menopause},
    ),
    Recipe(
      name: 'Til and flaxseed chutney powder',
      why: 'Seeds with fibre and calcium to sprinkle on meals.',
      time: '10 min',
      ingredients: 'Roasted sesame seeds, roasted flaxseeds, dry red chilli, salt.',
      how: 'Dry roast the seeds separately, cool, and grind coarsely with salt and chilli.',
      diets: {..._v, 'Vegan', 'Jain'},
      allergens: {'Sesame'},
      stages: {LifeStages.perimenopause, LifeStages.menopause},
    ),

    // ---- PCOS / PCOD ----
    Recipe(
      name: 'Besan chilla with vegetables',
      why: 'Protein and fibre help keep your energy steady between meals.',
      time: '15 min',
      ingredients: 'Besan, grated vegetables, ajwain, turmeric, salt.',
      how: 'Make a thin batter, mix in vegetables, spread on a pan and cook both sides.',
      diets: {..._v, 'Vegan'},
      stages: {LifeStages.adolescence, LifeStages.menstruation, LifeStages.perimenopause},
      pcos: true,
    ),
    Recipe(
      name: 'Sprouted moong salad',
      why: 'Fibre and plant protein in a fresh, quick bowl.',
      time: '10 min',
      ingredients: 'Sprouted moong, cucumber, tomato, lemon, chaat masala.',
      how: 'Steam the sprouts lightly if you like, toss with vegetables and lemon.',
      diets: {..._v, 'Vegan', 'Jain'},
      stages: {LifeStages.adolescence, LifeStages.menstruation, LifeStages.perimenopause},
      pcos: true,
    ),
    Recipe(
      name: 'Bajra khichdi with vegetables',
      why: 'Millets digest slowly, which helps energy last longer.',
      time: '30 min',
      ingredients: 'Bajra, moong dal, mixed vegetables, cumin, turmeric.',
      how: 'Soak bajra, then pressure cook with dal and vegetables until soft.',
      diets: {..._v, 'Vegan'},
      stages: {LifeStages.adolescence, LifeStages.menstruation, LifeStages.perimenopause},
      pcos: true,
    ),
  ];

  /// Recipes that suit [diet], this [stage] and PCOS answer, and contain
  /// none of [avoid].
  static List<Recipe> filter(
    String? diet,
    Set<String> avoid, {
    String? stage,
    bool hasPcos = false,
  }) {
    return recipes.where((r) {
      final dietOk = diet == null || r.diets.contains(diet);
      final safe = r.allergens.intersection(avoid).isEmpty;
      final stageOk = stage == null || r.stages.isEmpty || r.stages.contains(stage);
      final pcosOk = !r.pcos || hasPcos;
      return dietOk && safe && stageOk && pcosOk;
    }).toList();
  }
}