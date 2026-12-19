import '../../core/utils/localized_text.dart';
import '../models/cook.dart';
import '../models/dish.dart';
import '../models/earnings.dart';
import '../models/order.dart';
import '../models/review.dart';
import 'mock_images.dart';

/// Id of the signed-in buyer in the mock data.
const String kMeBuyerId = 'me';

/// Id of the signed-in person when they act as a cook.
const String kMeCookId = 'cook_me';

class _Tpl {
  const _Tpl({
    required this.key,
    required this.category,
    required this.title,
    required this.desc,
    required this.ingredients,
    required this.photos,
    required this.price,
    required this.prep,
    required this.portions,
    this.tags = const <DietaryTag>{},
  });

  final String key;
  final DishCategory category;
  final LocalizedText title;
  final LocalizedText desc;
  final LocalizedText ingredients;
  final List<String> photos;
  final int price;
  final int prep;
  final int portions;
  final Set<DietaryTag> tags;
}

/// Dish templates. Each cook picks several of them (see [_cookMenus]).
final Map<String, _Tpl> _templates = <String, _Tpl>{
  for (final _Tpl t in <_Tpl>[
    _Tpl(
      key: 'tajine_lamb_prune',
      category: DishCategory.tajine,
      title: const LocalizedText(
        'Lamb & prune tajine',
        'Tajine d’agneau aux pruneaux',
        'طاجين اللحم بالبرقوق',
      ),
      desc: const LocalizedText(
        'Slow-cooked lamb in a sweet-savory sauce with caramelized prunes, almonds and sesame.',
        'Agneau mijoté dans une sauce douce-salée, pruneaux caramélisés, amandes et sésame.',
        'لحم غنمي مطيّب على مهل فصلصة حلوة ومالحة، بالبرقوق المكرمل والكاوكاو والجنجلان.',
      ),
      ingredients: const LocalizedText(
        'Lamb, prunes, onions, honey, cinnamon, ginger, saffron, almonds, sesame',
        'Agneau, pruneaux, oignons, miel, cannelle, gingembre, safran, amandes, sésame',
        'لحم الغنمي، البرقوق، البصلة، العسل، القرفة، سكينجبير، الزعفران، اللوز، الجنجلان',
      ),
      photos: <String>[MockImages.tajine, MockImages.plate],
      price: 70,
      prep: 60,
      portions: 2,
      tags: <DietaryTag>{DietaryTag.nuts},
    ),
    _Tpl(
      key: 'tajine_chicken_olive',
      category: DishCategory.tajine,
      title: const LocalizedText(
        'Chicken, olive & preserved lemon tajine',
        'Tajine de poulet, olives et citron confit',
        'طاجين الدجاج بالزيتون والحامض المصيّر',
      ),
      desc: const LocalizedText(
        'Tender chicken, green olives and homemade preserved lemon in a golden saffron sauce.',
        'Poulet fondant, olives vertes et citron confit maison dans une sauce safranée.',
        'دجاج طري، زيتون أخضر وحامض مصيّر ديال الدار فصلصة بالزعفران.',
      ),
      ingredients: const LocalizedText(
        'Chicken, green olives, preserved lemon, onions, garlic, saffron, parsley, coriander',
        'Poulet, olives vertes, citron confit, oignons, ail, safran, persil, coriandre',
        'الدجاج، الزيتون الأخضر، الحامض المصيّر، البصلة، الثوم، الزعفران، المعدنوس، الكسبر',
      ),
      photos: <String>[MockImages.plate, MockImages.tajine],
      price: 55,
      prep: 50,
      portions: 2,
    ),
    _Tpl(
      key: 'tajine_kefta_eggs',
      category: DishCategory.tajine,
      title: const LocalizedText(
        'Kefta & egg tajine',
        'Tajine de kefta aux œufs',
        'طاجين الكفتة بالبيض',
      ),
      desc: const LocalizedText(
        'Spiced meatballs simmered in tomato sauce, finished with soft-cooked eggs.',
        'Boulettes épicées mijotées en sauce tomate, terminées avec des œufs coulants.',
        'كفتة متبلة مطيّبة فصلصة الطوماطيش، مكملة بالبيض المسلوق على خفيف.',
      ),
      ingredients: const LocalizedText(
        'Minced beef, eggs, tomatoes, onions, cumin, paprika, parsley',
        'Bœuf haché, œufs, tomates, oignons, cumin, paprika, persil',
        'اللحم المفروم، البيض، الطماطم، البصلة، الكمون، الفلفلة الحمرا، المعدنوس',
      ),
      photos: <String>[MockImages.skewers, MockImages.tajine],
      price: 48,
      prep: 40,
      portions: 2,
      tags: <DietaryTag>{DietaryTag.eggs, DietaryTag.spicy},
    ),
    _Tpl(
      key: 'tajine_veg',
      category: DishCategory.tajine,
      title: const LocalizedText(
        'Vegetable tajine',
        'Tajine de légumes',
        'طاجين الخضر',
      ),
      desc: const LocalizedText(
        'Seasonal vegetables slowly steamed with olive oil, ginger and fresh herbs.',
        'Légumes de saison cuits doucement à la vapeur, huile d’olive, gingembre et herbes fraîches.',
        'خضر الموسم مطيّبة على مهل بزيت الزيتون وسكينجبير والعشوب الطرية.',
      ),
      ingredients: const LocalizedText(
        'Carrots, potatoes, zucchini, peas, tomatoes, olive oil, ginger, coriander',
        'Carottes, pommes de terre, courgettes, petits pois, tomates, huile d’olive, gingembre, coriandre',
        'الجزر، البطاطا، القرعة، الجلبانة، الطماطم، زيت الزيتون، سكينجبير، الكسبر',
      ),
      photos: <String>[MockImages.saladBowl, MockImages.rice],
      price: 38,
      prep: 45,
      portions: 2,
      tags: <DietaryTag>{DietaryTag.vegan, DietaryTag.vegetarian},
    ),
    _Tpl(
      key: 'couscous_7veg',
      category: DishCategory.couscous,
      title: const LocalizedText(
        'Friday seven-vegetable couscous',
        'Couscous du vendredi aux sept légumes',
        'كسكس سبع خضاري ديال الجمعة',
      ),
      desc: const LocalizedText(
        'Hand-rolled couscous steamed three times, with tender meat, chickpeas and seven vegetables.',
        'Couscous roulé à la main et cuit trois fois à la vapeur, viande fondante, pois chiches et sept légumes.',
        'كسكس مفتول بالليد ومطيّب 3 مرات على البخار، مع اللحم الطري والحمص وسبع خضاري.',
      ),
      ingredients: const LocalizedText(
        'Couscous, beef, chickpeas, carrots, turnips, zucchini, pumpkin, cabbage, onions, smen',
        'Couscous, bœuf, pois chiches, carottes, navets, courgettes, potiron, chou, oignons, smen',
        'الكسكس، اللحم البقري، الحمص، الجزر، النافت، القرعة، القرع الأحمر، الكرنب، البصلة، السمن',
      ),
      photos: <String>[MockImages.couscous, MockImages.table],
      price: 60,
      prep: 90,
      portions: 3,
      tags: <DietaryTag>{DietaryTag.gluten},
    ),
    _Tpl(
      key: 'couscous_tfaya',
      category: DishCategory.couscous,
      title: const LocalizedText(
        'Couscous tfaya',
        'Couscous tfaya',
        'كسكس بالتفاية',
      ),
      desc: const LocalizedText(
        'Fluffy couscous crowned with caramelized onions, raisins and cinnamon.',
        'Couscous aérien couronné d’oignons caramélisés, raisins secs et cannelle.',
        'كسكس خفيف فوقو التفاية بالبصلة المكرمّلة والزبيب والقرفة.',
      ),
      ingredients: const LocalizedText(
        'Couscous, chicken, onions, raisins, chickpeas, cinnamon, honey, butter',
        'Couscous, poulet, oignons, raisins secs, pois chiches, cannelle, miel, beurre',
        'الكسكس، الدجاج، البصلة، الزبيب، الحمص، القرفة، العسل، الزبدة',
      ),
      photos: <String>[MockImages.rice, MockImages.couscous],
      price: 52,
      prep: 75,
      portions: 3,
      tags: <DietaryTag>{DietaryTag.gluten, DietaryTag.dairy},
    ),
    _Tpl(
      key: 'pastilla_chicken',
      category: DishCategory.pastries,
      title: const LocalizedText(
        'Chicken pastilla',
        'Pastilla au poulet',
        'بسطيلة بالدجاج',
      ),
      desc: const LocalizedText(
        'Crisp warqa layers filled with spiced chicken and almonds, dusted with cinnamon and sugar.',
        'Feuilles de warqa croustillantes garnies de poulet épicé et d’amandes, saupoudrées de cannelle et de sucre.',
        'ورقة مقرمشة معمّرة بالدجاج المتبّل واللوز، مرشوشة بالقرفة والسكر.',
      ),
      ingredients: const LocalizedText(
        'Warqa pastry, chicken, almonds, eggs, onions, saffron, cinnamon, sugar',
        'Pâte warqa, poulet, amandes, œufs, oignons, safran, cannelle, sucre',
        'الورقة، الدجاج، اللوز، البيض، البصلة، الزعفران، القرفة، السكر',
      ),
      photos: <String>[MockImages.pastilla, MockImages.table],
      price: 75,
      prep: 90,
      portions: 4,
      tags: <DietaryTag>{DietaryTag.nuts, DietaryTag.eggs, DietaryTag.gluten},
    ),
    _Tpl(
      key: 'harira',
      category: DishCategory.soups,
      title: const LocalizedText(
        'Harira',
        'Harira maison',
        'حريرة',
      ),
      desc: const LocalizedText(
        'The classic tomato, lentil and chickpea soup, thickened the traditional way and served with dates.',
        'La soupe classique à la tomate, aux lentilles et aux pois chiches, épaissie à l’ancienne et servie avec des dattes.',
        'الحريرة الكلاسيكية بالطماطم والعدس والحمص، معقودة على الطريقة القديمة ومعاها التمر.',
      ),
      ingredients: const LocalizedText(
        'Tomatoes, lentils, chickpeas, vermicelli, celery, coriander, parsley, ginger, lemon',
        'Tomates, lentilles, pois chiches, vermicelle, céleri, coriandre, persil, gingembre, citron',
        'الطماطم، العدس، الحمص، الشعرية، الكرافس، الكسبر، المعدنوس، سكينجبير، الحامض',
      ),
      photos: <String>[MockImages.soup, MockImages.plate],
      price: 28,
      prep: 35,
      portions: 2,
      tags: <DietaryTag>{DietaryTag.gluten},
    ),
    _Tpl(
      key: 'bissara',
      category: DishCategory.soups,
      title: const LocalizedText(
        'Bissara',
        'Bissara',
        'بصارة',
      ),
      desc: const LocalizedText(
        'Silky fava bean soup with olive oil, cumin and a hint of garlic. Winter comfort in a bowl.',
        'Soupe veloutée de fèves à l’huile d’olive, cumin et une pointe d’ail. Le réconfort de l’hiver.',
        'شربة الفول الناعمة بزيت الزيتون والكمون وشوية ديال الثوم. دفء الشتا فطبسيل.',
      ),
      ingredients: const LocalizedText(
        'Dried fava beans, garlic, olive oil, cumin, paprika',
        'Fèves sèches, ail, huile d’olive, cumin, paprika',
        'الفول اليابس، الثوم، زيت الزيتون، الكمون، الفلفلة الحمرا',
      ),
      photos: <String>[MockImages.soup, MockImages.saladBowl],
      price: 18,
      prep: 25,
      portions: 1,
      tags: <DietaryTag>{DietaryTag.vegan, DietaryTag.vegetarian},
    ),
    _Tpl(
      key: 'msemen',
      category: DishCategory.pastries,
      title: const LocalizedText(
        'Msemen (6 pieces)',
        'Msemen (6 pièces)',
        'مسمن (6 قطع)',
      ),
      desc: const LocalizedText(
        'Flaky square flatbreads folded by hand and griddled until golden. Perfect with honey or cheese.',
        'Crêpes feuilletées carrées pliées à la main et dorées à la plaque. Parfaites avec du miel ou du fromage.',
        'مسمن مورّق ومطوي بالليد ومحمّر على الطاجين. بالعسل ولا الجبن كيجي بنين.',
      ),
      ingredients: const LocalizedText(
        'Flour, semolina, butter, oil, salt, water',
        'Farine, semoule, beurre, huile, sel, eau',
        'الفارينة، السميدة، الزبدة، الزيت، الملحة، الما',
      ),
      photos: <String>[MockImages.pancakes, MockImages.toast],
      price: 24,
      prep: 30,
      portions: 3,
      tags: <DietaryTag>{DietaryTag.vegetarian, DietaryTag.gluten, DietaryTag.dairy},
    ),
    _Tpl(
      key: 'baghrir',
      category: DishCategory.pastries,
      title: const LocalizedText(
        'Baghrir (8 pieces)',
        'Baghrir (8 pièces)',
        'بغرير (8 قطع)',
      ),
      desc: const LocalizedText(
        'Thousand-hole semolina pancakes, soft and spongy. Served with butter and honey.',
        'Crêpes mille trous à la semoule, moelleuses et spongieuses. Servies avec beurre et miel.',
        'بغرير بألف ثقب من السميدة، طري ومنفوخ. كيتقدم بالزبدة والعسل.',
      ),
      ingredients: const LocalizedText(
        'Semolina, flour, yeast, baking powder, milk, honey, butter',
        'Semoule, farine, levure, levure chimique, lait, miel, beurre',
        'السميدة، الفارينة، الخميرة، الليفور، الحليب، العسل، الزبدة',
      ),
      photos: <String>[MockImages.pancakes, MockImages.dessert],
      price: 26,
      prep: 35,
      portions: 3,
      tags: <DietaryTag>{DietaryTag.vegetarian, DietaryTag.gluten, DietaryTag.dairy},
    ),
    _Tpl(
      key: 'rfissa',
      category: DishCategory.ready,
      title: const LocalizedText(
        'Rfissa',
        'Rfissa',
        'الرفيسة',
      ),
      desc: const LocalizedText(
        'Shredded msemen soaked in a fenugreek and lentil broth, topped with free-range chicken.',
        'Msemen émietté imbibé d’un bouillon de fenugrec et de lentilles, garni de poulet fermier.',
        'مسمن مقطّع فمرقة الحلبة والعدس، وفوقو الدجاج البلدي.',
      ),
      ingredients: const LocalizedText(
        'Free-range chicken, msemen, lentils, fenugreek, onions, ras el hanout, smen',
        'Poulet fermier, msemen, lentilles, fenugrec, oignons, ras el hanout, smen',
        'الدجاج البلدي، المسمن، العدس، الحلبة، البصلة، راس الحانوت، السمن',
      ),
      photos: <String>[MockImages.plate, MockImages.couscous],
      price: 65,
      prep: 80,
      portions: 3,
      tags: <DietaryTag>{DietaryTag.gluten, DietaryTag.dairy},
    ),
    _Tpl(
      key: 'chebakia',
      category: DishCategory.sweets,
      title: const LocalizedText(
        'Chebakia (500 g)',
        'Chebakia (500 g)',
        'الشباكية (500 غ)',
      ),
      desc: const LocalizedText(
        'Flower-shaped sesame cookies fried and dipped in honey and orange blossom water.',
        'Biscuits au sésame en forme de fleur, frits puis trempés dans le miel et l’eau de fleur d’oranger.',
        'شباكية على شكل وردة بالجنجلان، مقلية ومغمّسة فالعسل وماء الزهر.',
      ),
      ingredients: const LocalizedText(
        'Flour, sesame, honey, orange blossom water, anise, cinnamon, saffron',
        'Farine, sésame, miel, eau de fleur d’oranger, anis, cannelle, safran',
        'الفارينة، الجنجلان، العسل، ماء الزهر، النافع، القرفة، الزعفران',
      ),
      photos: <String>[MockImages.dessert, MockImages.table],
      price: 70,
      prep: 20,
      portions: 8,
      tags: <DietaryTag>{DietaryTag.vegetarian, DietaryTag.gluten},
    ),
    _Tpl(
      key: 'sellou',
      category: DishCategory.sweets,
      title: const LocalizedText(
        'Sellou jar',
        'Pot de sellou',
        'السلو (برطمان)',
      ),
      desc: const LocalizedText(
        'Toasted flour, almonds and sesame ground with honey and spices. Pure Ramadan energy.',
        'Farine grillée, amandes et sésame moulus avec du miel et des épices. L’énergie du Ramadan.',
        'فارينة محمّصة مع اللوز والجنجلان مطحونين بالعسل والتوابل. طاقة رمضان.',
      ),
      ingredients: const LocalizedText(
        'Toasted flour, almonds, sesame, honey, butter, anise, cinnamon',
        'Farine grillée, amandes, sésame, miel, beurre, anis, cannelle',
        'الفارينة المحمّصة، اللوز، الجنجلان، العسل، الزبدة، النافع، القرفة',
      ),
      photos: <String>[MockImages.dessert, MockImages.pancakes],
      price: 85,
      prep: 15,
      portions: 10,
      tags: <DietaryTag>{DietaryTag.nuts, DietaryTag.gluten, DietaryTag.dairy},
    ),
    _Tpl(
      key: 'mhancha',
      category: DishCategory.sweets,
      title: const LocalizedText(
        'M’hancha (almond snake pastry)',
        'M’hancha aux amandes',
        'المحنشة باللوز',
      ),
      desc: const LocalizedText(
        'Coiled warqa pastry filled with almond paste and scented with orange blossom.',
        'Pâte warqa enroulée en serpent, garnie de pâte d’amande parfumée à la fleur d’oranger.',
        'ورقة ملفوفة بحال الحنش ومعمّرة بعجينة اللوز ومعطّرة بماء الزهر.',
      ),
      ingredients: const LocalizedText(
        'Warqa pastry, almonds, sugar, butter, eggs, orange blossom water, cinnamon',
        'Pâte warqa, amandes, sucre, beurre, œufs, eau de fleur d’oranger, cannelle',
        'الورقة، اللوز، السكر، الزبدة، البيض، ماء الزهر، القرفة',
      ),
      photos: <String>[MockImages.dessert, MockImages.table],
      price: 90,
      prep: 25,
      portions: 6,
      tags: <DietaryTag>{DietaryTag.nuts, DietaryTag.gluten, DietaryTag.dairy, DietaryTag.eggs},
    ),
    _Tpl(
      key: 'rghaif',
      category: DishCategory.pastries,
      title: const LocalizedText(
        'Rghaif (4 pieces)',
        'Rghaïf (4 pièces)',
        'رغايف (4 قطع)',
      ),
      desc: const LocalizedText(
        'Thin layered flatbreads, crisp outside and soft inside. Best with mint tea.',
        'Galettes feuilletées fines, croustillantes dehors et moelleuses dedans. Idéales avec un thé à la menthe.',
        'رغايف رقاق ومورّقين، مقرمشين من برا وطريين من داخل. مع أتاي بالنعناع بنين.',
      ),
      ingredients: const LocalizedText(
        'Flour, semolina, butter, oil, salt',
        'Farine, semoule, beurre, huile, sel',
        'الفارينة، السميدة، الزبدة، الزيت، الملحة',
      ),
      photos: <String>[MockImages.toast, MockImages.pancakes],
      price: 22,
      prep: 30,
      portions: 2,
      tags: <DietaryTag>{DietaryTag.vegetarian, DietaryTag.gluten, DietaryTag.dairy},
    ),
    _Tpl(
      key: 'avocado_juice',
      category: DishCategory.drinks,
      title: const LocalizedText(
        'Avocado & almond layered juice',
        'Jus d’avocat aux amandes',
        'عصير الأفوكا باللوز',
      ),
      desc: const LocalizedText(
        'Thick Moroccan-style avocado and milk blend with dates, topped with crushed almonds.',
        'Mélange épais d’avocat et de lait à la marocaine, avec des dattes et des amandes concassées.',
        'عصير الأفوكا والحليب كثيف على الطريقة المغربية، بالتمر ومزين باللوز المطحون.',
      ),
      ingredients: const LocalizedText(
        'Avocado, milk, dates, almonds, sugar',
        'Avocat, lait, dattes, amandes, sucre',
        'الأفوكا، الحليب، التمر، اللوز، السكر',
      ),
      photos: <String>[MockImages.drink, MockImages.dessert],
      price: 22,
      prep: 10,
      portions: 1,
      tags: <DietaryTag>{DietaryTag.vegetarian, DietaryTag.nuts, DietaryTag.dairy},
    ),
    _Tpl(
      key: 'mint_lemonade',
      category: DishCategory.drinks,
      title: const LocalizedText(
        'Fresh mint lemonade (1 L)',
        'Citronnade à la menthe (1 L)',
        'ليموناضة بالنعناع (1 ل)',
      ),
      desc: const LocalizedText(
        'Pressed lemons, fresh mint and just enough sugar. Served ice-cold in a bottle.',
        'Citrons pressés, menthe fraîche et juste assez de sucre. Servie bien glacée en bouteille.',
        'حامض معصور ونعناع طري وسكر على قد القد. باردة فقنينة.',
      ),
      ingredients: const LocalizedText(
        'Lemons, fresh mint, sugar, water',
        'Citrons, menthe fraîche, sucre, eau',
        'الحامض، النعناع الطري، السكر، الما',
      ),
      photos: <String>[MockImages.drink, MockImages.saladBowl],
      price: 18,
      prep: 10,
      portions: 2,
      tags: <DietaryTag>{DietaryTag.vegan, DietaryTag.vegetarian},
    ),
    _Tpl(
      key: 'sandwich_kefta',
      category: DishCategory.ready,
      title: const LocalizedText(
        'Kefta sandwich',
        'Sandwich kefta',
        'ساندويتش الكفتة',
      ),
      desc: const LocalizedText(
        'Grilled kefta in warm bread with tomato, onion and a spicy house sauce.',
        'Kefta grillée dans un pain chaud avec tomate, oignon et sauce maison pimentée.',
        'كفتة مشوية فخبز سخون بالطماطم والبصلة وصلصة الدار الحارة.',
      ),
      ingredients: const LocalizedText(
        'Minced beef, bread, tomato, onion, parsley, harissa, cumin',
        'Bœuf haché, pain, tomate, oignon, persil, harissa, cumin',
        'اللحم المفروم، الخبز، الطماطم، البصلة، المعدنوس، الهريسة، الكمون',
      ),
      photos: <String>[MockImages.skewers, MockImages.plate],
      price: 25,
      prep: 20,
      portions: 1,
      tags: <DietaryTag>{DietaryTag.gluten, DietaryTag.spicy},
    ),
    _Tpl(
      key: 'zaalouk_salads',
      category: DishCategory.ready,
      title: const LocalizedText(
        'Zaalouk & taktouka salads',
        'Salades zaalouk et taktouka',
        'زعلوك وطقطوقة',
      ),
      desc: const LocalizedText(
        'Two classic cooked salads: smoky eggplant zaalouk and roasted pepper taktouka.',
        'Deux salades cuites classiques : zaalouk d’aubergine fumé et taktouka de poivrons grillés.',
        'سلطتين مطيّبين كلاسيكيين: زعلوك بالباذنجال مدخّن وطقطوقة بالفلفلة المشوية.',
      ),
      ingredients: const LocalizedText(
        'Eggplant, tomatoes, peppers, garlic, olive oil, cumin, paprika, coriander',
        'Aubergines, tomates, poivrons, ail, huile d’olive, cumin, paprika, coriandre',
        'الباذنجال، الطماطم، الفلفلة، الثوم، زيت الزيتون، الكمون، الفلفلة الحمرا، الكسبر',
      ),
      photos: <String>[MockImages.salad, MockImages.saladBowl],
      price: 30,
      prep: 25,
      portions: 2,
      tags: <DietaryTag>{DietaryTag.vegan, DietaryTag.vegetarian},
    ),
  ])
    t.key: t,
};

/// Which templates each of the twelve cooks prepares (40 dishes in total).
const Map<String, List<String>> _cookMenus = <String, List<String>>{
  'c01': <String>['tajine_lamb_prune', 'couscous_7veg', 'harira', 'chebakia'],
  'c02': <String>['pastilla_chicken', 'tajine_chicken_olive', 'msemen'],
  'c03': <String>['couscous_tfaya', 'rfissa', 'baghrir'],
  'c04': <String>['harira', 'bissara', 'mint_lemonade', 'msemen'],
  'c05': <String>['tajine_kefta_eggs', 'sandwich_kefta', 'zaalouk_salads'],
  'c06': <String>['chebakia', 'sellou', 'mhancha', 'avocado_juice'],
  'c07': <String>['couscous_7veg', 'tajine_veg', 'bissara'],
  'c08': <String>['rghaif', 'msemen', 'baghrir', 'mint_lemonade'],
  'c09': <String>['tajine_lamb_prune', 'rfissa', 'harira'],
  'c10': <String>['mhancha', 'chebakia', 'sellou'],
  'c11': <String>['sandwich_kefta', 'tajine_kefta_eggs', 'avocado_juice'],
  'c12': <String>['couscous_tfaya', 'pastilla_chicken', 'zaalouk_salads'],
};

// Rating, review count, quantity left, available today, new this week.
const List<List<Object>> _dishStats = <List<Object>>[
  <Object>[4.9, 148, 6, true, false],
  <Object>[4.8, 203, 4, true, false],
  <Object>[4.7, 96, 12, true, false],
  <Object>[4.9, 171, 0, false, false],
  <Object>[4.9, 88, 5, true, false],
  <Object>[4.6, 64, 8, true, true],
  <Object>[4.8, 120, 10, true, false],
  <Object>[4.5, 41, 7, true, true],
  <Object>[4.7, 77, 9, true, false],
  <Object>[4.9, 59, 3, true, false],
  <Object>[4.6, 38, 14, false, false],
  <Object>[4.8, 134, 6, true, false],
  <Object>[4.9, 102, 5, true, true],
  <Object>[4.7, 55, 11, true, false],
  <Object>[4.8, 90, 4, true, false],
  <Object>[4.6, 29, 10, false, true],
  <Object>[4.8, 66, 8, true, false],
  <Object>[4.9, 187, 2, true, false],
  <Object>[4.5, 33, 13, true, false],
  <Object>[4.7, 71, 7, true, true],
];

Dish _makeDish(String id, String cookId, _Tpl t, List<Object> s, int index) {
  final int priceShift = (index % 4) * 2 - 2;
  return Dish(
    id: id,
    cookId: cookId,
    title: t.title,
    description: t.desc,
    ingredients: t.ingredients,
    photos: t.photos,
    price: t.price + priceShift,
    portions: t.portions,
    category: t.category,
    tags: t.tags,
    availableToday: s[3] as bool,
    quantityLeft: s[2] as int,
    prepMinutes: t.prep,
    ratingAvg: s[0] as double,
    ratingCount: s[1] as int,
    isNew: s[4] as bool,
  );
}

/// The 40 marketplace dishes.
List<Dish> buildMockDishes() {
  final List<Dish> dishes = <Dish>[];
  int n = 0;
  _cookMenus.forEach((String cookId, List<String> keys) {
    for (final String key in keys) {
      n++;
      dishes.add(
        _makeDish(
          'd${n.toString().padLeft(2, '0')}',
          cookId,
          _templates[key]!,
          _dishStats[n % _dishStats.length],
          n,
        ),
      );
    }
  });
  return dishes;
}

/// Dishes owned by the signed-in cook in the studio.
List<Dish> buildMockStudioDishes() {
  final List<(String, int)> picks = <(String, int)>[
    ('harira', 0),
    ('msemen', 2),
    ('baghrir', 5),
    ('chebakia', 8),
  ];
  final List<Dish> out = <Dish>[];
  for (int i = 0; i < picks.length; i++) {
    final _Tpl t = _templates[picks[i].$1]!;
    final List<Object> s = _dishStats[picks[i].$2];
    out.add(
      _makeDish('m${i + 1}', kMeCookId, t, s, i).copyWith(
        isNew: false,
        availableToday: i != 3,
        quantityLeft: i == 3 ? 0 : 8 - i,
      ),
    );
  }
  return out;
}

const LocalizedText _bioFamily = LocalizedText(
  'Recipes passed down from my grandmother, cooked slowly in small batches the way we do at home.',
  'Des recettes transmises par ma grand-mère, mijotées doucement en petites quantités, comme à la maison.',
  'وصفات ورثتها على جدّتي، كنطيبها على مهل وبكميات صغيرة بحال فالدار.',
);
const LocalizedText _bioBaker = LocalizedText(
  'I bake every morning before sunrise. Msemen, baghrir and everything that goes with a glass of mint tea.',
  'Je cuisine chaque matin avant le lever du soleil : msemen, baghrir et tout ce qui accompagne un thé à la menthe.',
  'كنطيّب كل صباح قبل الشمس: المسمن، البغرير وكلشي لي كيمشي مع أتاي بالنعناع.',
);
const LocalizedText _bioSweets = LocalizedText(
  'Wedding-grade sweets made with real almonds, honey and patience. Ask me for a custom tray.',
  'Des douceurs dignes d’un mariage, faites avec de vraies amandes, du miel et de la patience. Demandez un plateau sur mesure.',
  'حلويات بحال ديال العرس، بالكاوكاو الحر والعسل والصبر. طلب مني بلاطو على ذوقك.',
);
const LocalizedText _bioLunch = LocalizedText(
  'Hearty weekday lunches for busy neighbors. Fresh every day, generous portions, fair prices.',
  'Des déjeuners copieux pour les voisins pressés. Frais chaque jour, portions généreuses, prix justes.',
  'غدا مشبّع لجيراني المقاودين. طري كل نهار، حصص كبيرة وثمن معقول.',
);
const LocalizedText _bioFeast = LocalizedText(
  'Friday couscous, rfissa for new mothers, pastilla for guests: the dishes of our big family tables.',
  'Couscous du vendredi, rfissa pour les jeunes mamans, pastilla pour les invités : les plats de nos grandes tablées.',
  'كسكس الجمعة، رفيسة للنفساء، بسطيلة للضيوف: ماكلة الموايد الكبار ديالنا.',
);
const LocalizedText _bioStreet = LocalizedText(
  'Moroccan street-food favorites made at home with clean hands and good ingredients.',
  'Les classiques de la street-food marocaine, faits maison avec soin et de bons ingrédients.',
  'ماكلة الزنقة المغربية المفضلة، مطيّبة فالدار بنظافة ومواد مزيانة.',
);

const LocalizedText _hoodMaarif = LocalizedText('Maarif', 'Maârif', 'المعاريف');
const LocalizedText _hoodGauthier =
    LocalizedText('Gauthier', 'Gauthier', 'غوتيي');
const LocalizedText _hoodBourgogne =
    LocalizedText('Bourgogne', 'Bourgogne', 'بورݣون');
const LocalizedText _hoodAinDiab =
    LocalizedText('Ain Diab', 'Aïn Diab', 'عين الذئاب');
const LocalizedText _hoodCalifornie =
    LocalizedText('Californie', 'Californie', 'كاليفورني');
const LocalizedText _hoodOulfa = LocalizedText('Oulfa', 'Oulfa', 'أولفة');
const LocalizedText _hoodMaarouf =
    LocalizedText('Sidi Maarouf', 'Sidi Maârouf', 'سيدي معروف');
const LocalizedText _hoodRacine = LocalizedText('Racine', 'Racine', 'راسين');
const LocalizedText _hoodBelvedere =
    LocalizedText('Belvédère', 'Belvédère', 'بلفدير');
const LocalizedText _hoodHassani =
    LocalizedText('Hay Hassani', 'Hay Hassani', 'الحي الحسني');
const LocalizedText _hoodAnfa = LocalizedText('Anfa', 'Anfa', 'أنفا');
const LocalizedText _hoodCil = LocalizedText('CIL', 'CIL', 'سي إي إل');

Cook _cook({
  required String id,
  required String slug,
  required LocalizedText name,
  required LocalizedText hood,
  required LocalizedText bio,
  required int portrait,
  required double rating,
  required int reviews,
  required int orders,
  required int since,
  required double km,
  bool verified = true,
  bool delivery = true,
  int response = 12,
}) {
  return Cook(
    id: id,
    slug: slug,
    name: name,
    neighborhood: hood,
    bio: bio,
    avatarUrl: MockImages.portraits[portrait],
    kitchenPhotos: MockImages.kitchens,
    verified: verified,
    ratingAvg: rating,
    ratingCount: reviews,
    ordersCompleted: orders,
    cookingSince: since,
    offersDelivery: delivery,
    deliveryFee: 10,
    responseMinutes: response,
    distanceKm: km,
  );
}

/// The 12 marketplace cooks.
List<Cook> buildMockCooks() => <Cook>[
      _cook(
        id: 'c01',
        slug: 'lalla-fatima',
        name: const LocalizedText('Lalla Fatima', 'Lalla Fatima', 'لالة فاطمة'),
        hood: _hoodMaarif,
        bio: _bioFeast,
        portrait: 0,
        rating: 4.9,
        reviews: 312,
        orders: 842,
        since: 2019,
        km: 0.8,
        response: 8,
      ),
      _cook(
        id: 'c02',
        slug: 'lalla-amina',
        name: const LocalizedText('Lalla Amina', 'Lalla Amina', 'لالة أمينة'),
        hood: _hoodGauthier,
        bio: _bioFamily,
        portrait: 1,
        rating: 4.9,
        reviews: 421,
        orders: 1180,
        since: 2018,
        km: 1.4,
        response: 10,
      ),
      _cook(
        id: 'c03',
        slug: 'rachida',
        name: const LocalizedText('Rachida', 'Rachida', 'رشيدة'),
        hood: _hoodBourgogne,
        bio: _bioFeast,
        portrait: 2,
        rating: 4.8,
        reviews: 190,
        orders: 515,
        since: 2020,
        km: 1.9,
      ),
      _cook(
        id: 'c04',
        slug: 'nadia-kitchen',
        name: const LocalizedText('Nadia', 'Nadia', 'نادية'),
        hood: _hoodAinDiab,
        bio: _bioBaker,
        portrait: 3,
        rating: 4.9,
        reviews: 164,
        orders: 430,
        since: 2021,
        km: 3.2,
        response: 15,
      ),
      _cook(
        id: 'c05',
        slug: 'khadija',
        name: const LocalizedText('Khadija', 'Khadija', 'خديجة'),
        hood: _hoodCalifornie,
        bio: _bioLunch,
        portrait: 4,
        rating: 4.7,
        reviews: 98,
        orders: 260,
        since: 2022,
        km: 2.6,
        delivery: false,
      ),
      _cook(
        id: 'c06',
        slug: 'zineb-sweets',
        name: const LocalizedText('Zineb', 'Zineb', 'زينب'),
        hood: _hoodOulfa,
        bio: _bioSweets,
        portrait: 5,
        rating: 4.9,
        reviews: 245,
        orders: 690,
        since: 2017,
        km: 4.1,
        response: 20,
      ),
      _cook(
        id: 'c07',
        slug: 'samira',
        name: const LocalizedText('Samira', 'Samira', 'سميرة'),
        hood: _hoodMaarouf,
        bio: _bioLunch,
        portrait: 6,
        rating: 4.6,
        reviews: 73,
        orders: 188,
        since: 2022,
        km: 4.8,
        verified: false,
      ),
      _cook(
        id: 'c08',
        slug: 'latifa',
        name: const LocalizedText('Latifa', 'Latifa', 'لطيفة'),
        hood: _hoodRacine,
        bio: _bioBaker,
        portrait: 7,
        rating: 4.8,
        reviews: 131,
        orders: 372,
        since: 2020,
        km: 1.1,
        response: 9,
      ),
      _cook(
        id: 'c09',
        slug: 'hafida',
        name: const LocalizedText('Hafida', 'Hafida', 'حفيظة'),
        hood: _hoodBelvedere,
        bio: _bioFamily,
        portrait: 8,
        rating: 4.7,
        reviews: 84,
        orders: 230,
        since: 2021,
        km: 3.7,
        delivery: false,
      ),
      _cook(
        id: 'c10',
        slug: 'malika',
        name: const LocalizedText('Malika', 'Malika', 'مليكة'),
        hood: _hoodHassani,
        bio: _bioSweets,
        portrait: 3,
        rating: 4.9,
        reviews: 205,
        orders: 540,
        since: 2016,
        km: 5.0,
        response: 25,
      ),
      _cook(
        id: 'c11',
        slug: 'chef-youssef',
        name: const LocalizedText('Youssef', 'Youssef', 'يوسف'),
        hood: _hoodAnfa,
        bio: _bioStreet,
        portrait: 9,
        rating: 4.6,
        reviews: 61,
        orders: 154,
        since: 2023,
        km: 2.2,
        verified: false,
      ),
      _cook(
        id: 'c12',
        slug: 'souad',
        name: const LocalizedText('Souad', 'Souad', 'سعاد'),
        hood: _hoodCil,
        bio: _bioFeast,
        portrait: 1,
        rating: 4.8,
        reviews: 112,
        orders: 301,
        since: 2019,
        km: 2.9,
      ),
    ];

/// Reviews shown on cook profiles (a handful per cook).
List<Review> buildMockReviews() {
  final DateTime now = DateTime.now();
  Review r(
    String id,
    String cook,
    String author,
    int rating,
    String comment,
    int daysAgo,
  ) =>
      Review(
        id: id,
        cookId: cook,
        author: author,
        rating: rating,
        comment: comment,
        date: now.subtract(Duration(days: daysAgo)),
      );

  const List<String> cooks = <String>[
    'c01', 'c02', 'c03', 'c04', 'c05', 'c06', //
    'c07', 'c08', 'c09', 'c10', 'c11', 'c12',
  ];
  const List<List<Object>> pool = <List<Object>>[
    <Object>['Salma B.', 5, 'Le meilleur couscous du quartier, exactement comme chez ma mère.', 3],
    <Object>['Omar K.', 5, 'Arrived warm and the portions were generous. Will reorder this week.', 6],
    <Object>['Imane R.', 5, 'بنينة بزاف، الله يعطيك الصحة وعاود تجيب لينا.', 9],
    <Object>['Youssef M.', 4, 'Very tasty, a little late but she messaged me right away.', 14],
    <Object>['Nawal T.', 5, 'Msemen croustillants, parfaits avec le thé. Merci !', 18],
    <Object>['Karim A.', 5, 'Clean packaging, real homemade taste. 10/10.', 25],
    <Object>['Hind E.', 4, 'Très bon, un peu trop salé pour moi mais très généreux.', 31],
    <Object>['Reda S.', 5, 'واجد فالوقت وكلشي مزيان، غادي نعاود الطلب.', 40],
  ];

  final List<Review> out = <Review>[];
  int n = 0;
  for (int c = 0; c < cooks.length; c++) {
    for (int k = 0; k < 4; k++) {
      final List<Object> p = pool[(c + k * 2) % pool.length];
      n++;
      out.add(
        r('r$n', cooks[c], p[0] as String, p[1] as int, p[2] as String,
            (p[3] as int) + k),
      );
    }
  }
  return out;
}

OrderItem _item(Dish d, int qty) => OrderItem(
      dishId: d.id,
      title: d.title,
      price: d.price,
      qty: qty,
      photo: d.cover,
    );

/// Orders for both roles: the signed-in buyer's orders and the orders the
/// signed-in cook receives.
List<Order> buildMockOrders(List<Dish> dishes, List<Cook> cooks) {
  final DateTime now = DateTime.now();
  Dish dish(String id) => dishes.firstWhere((Dish d) => d.id == id);
  Cook cook(String id) => cooks.firstWhere((Cook c) => c.id == id);

  Order buyerOrder({
    required String id,
    required String cookId,
    required List<OrderItem> items,
    required OrderStatus status,
    required Duration createdAgo,
    required Duration forIn,
    Fulfillment fulfillment = Fulfillment.pickup,
    int? rating,
    String note = '',
  }) {
    final Cook c = cook(cookId);
    final DateTime created = now.subtract(createdAgo);
    final List<OrderStatus> path = <OrderStatus>[];
    if (status.isCancelledOrDeclined) {
      path.add(OrderStatus.requested);
      path.add(status);
    } else {
      for (final OrderStatus s in OrderStatusX.happyPath) {
        path.add(s);
        if (s == status) {
          break;
        }
      }
    }
    final List<OrderEvent> history = <OrderEvent>[];
    for (int i = 0; i < path.length; i++) {
      history.add(
        OrderEvent(status: path[i], at: created.add(Duration(minutes: i * 18))),
      );
    }
    return Order(
      id: id,
      buyerId: kMeBuyerId,
      buyerName: 'Me',
      cookId: cookId,
      cookName: c.name,
      cookAvatar: c.avatarUrl,
      items: items,
      fulfillment: fulfillment,
      requestedTime: now.add(forIn),
      status: status,
      createdAt: created,
      history: history,
      addressNote:
          fulfillment == Fulfillment.delivery ? 'Résidence Les Palmiers, 3e étage' : '',
      note: note,
      deliveryFee: c.deliveryFee,
      rating: rating,
    );
  }

  Order cookOrder({
    required String id,
    required String buyer,
    required List<OrderItem> items,
    required OrderStatus status,
    required Duration createdAgo,
    required Duration forIn,
    Fulfillment fulfillment = Fulfillment.pickup,
    String address = '',
    String note = '',
  }) {
    final DateTime created = now.subtract(createdAgo);
    final List<OrderStatus> path = <OrderStatus>[];
    for (final OrderStatus s in OrderStatusX.happyPath) {
      path.add(s);
      if (s == status) {
        break;
      }
    }
    final List<OrderEvent> history = <OrderEvent>[
      for (int i = 0; i < path.length; i++)
        OrderEvent(status: path[i], at: created.add(Duration(minutes: i * 15))),
    ];
    return Order(
      id: id,
      buyerId: 'b_$id',
      buyerName: buyer,
      cookId: kMeCookId,
      cookName: const LocalizedText('Me', 'Moi', 'أنا'),
      cookAvatar: MockImages.portraits[0],
      items: items,
      fulfillment: fulfillment,
      requestedTime: now.add(forIn),
      status: status,
      createdAt: created,
      history: history,
      addressNote: address,
      note: note,
      deliveryFee: 10,
    );
  }

  final List<Dish> mine = buildMockStudioDishes();

  return <Order>[
    // --- The buyer's own orders ---
    buyerOrder(
      id: 'K-2048',
      cookId: 'c04',
      items: <OrderItem>[_item(dish('d12'), 2), _item(dish('d13'), 1)],
      status: OrderStatus.requested,
      createdAgo: const Duration(minutes: 12),
      forIn: const Duration(hours: 2),
      note: 'Please add extra dates 🙏',
    ),
    buyerOrder(
      id: 'K-2046',
      cookId: 'c01',
      items: <OrderItem>[_item(dish('d01'), 1)],
      status: OrderStatus.accepted,
      createdAgo: const Duration(minutes: 40),
      forIn: const Duration(hours: 1, minutes: 30),
    ),
    buyerOrder(
      id: 'K-2044',
      cookId: 'c02',
      items: <OrderItem>[_item(dish('d05'), 1), _item(dish('d07'), 1)],
      status: OrderStatus.preparing,
      createdAgo: const Duration(hours: 1, minutes: 5),
      forIn: const Duration(minutes: 50),
      fulfillment: Fulfillment.delivery,
    ),
    buyerOrder(
      id: 'K-2041',
      cookId: 'c06',
      items: <OrderItem>[_item(dish('d19'), 1)],
      status: OrderStatus.ready,
      createdAgo: const Duration(hours: 3),
      forIn: const Duration(minutes: 10),
    ),
    buyerOrder(
      id: 'K-2030',
      cookId: 'c01',
      items: <OrderItem>[_item(dish('d02'), 1), _item(dish('d03'), 2)],
      status: OrderStatus.completed,
      createdAgo: const Duration(days: 3),
      forIn: const Duration(days: -3),
      rating: 5,
    ),
    buyerOrder(
      id: 'K-2022',
      cookId: 'c03',
      items: <OrderItem>[_item(dish('d09'), 1)],
      status: OrderStatus.completed,
      createdAgo: const Duration(days: 8),
      forIn: const Duration(days: -8),
      fulfillment: Fulfillment.delivery,
    ),
    buyerOrder(
      id: 'K-2015',
      cookId: 'c08',
      items: <OrderItem>[_item(dish('d26'), 2)],
      status: OrderStatus.completed,
      createdAgo: const Duration(days: 15),
      forIn: const Duration(days: -15),
    ),
    buyerOrder(
      id: 'K-2009',
      cookId: 'c05',
      items: <OrderItem>[_item(dish('d17'), 1)],
      status: OrderStatus.cancelledByCook,
      createdAgo: const Duration(days: 20),
      forIn: const Duration(days: -20),
    ),

    // --- Orders the signed-in cook receives ---
    cookOrder(
      id: 'K-3107',
      buyer: 'Salma B.',
      items: <OrderItem>[_item(mine[0], 2), _item(mine[1], 1)],
      status: OrderStatus.requested,
      createdAgo: const Duration(minutes: 6),
      forIn: const Duration(hours: 2),
      note: 'Allergic to sesame, please avoid it.',
    ),
    cookOrder(
      id: 'K-3106',
      buyer: 'Omar K.',
      items: <OrderItem>[_item(mine[2], 2)],
      status: OrderStatus.requested,
      createdAgo: const Duration(minutes: 22),
      forIn: const Duration(hours: 3),
      fulfillment: Fulfillment.delivery,
      address: 'Rue 12, immeuble 4, Maarif',
    ),
    cookOrder(
      id: 'K-3103',
      buyer: 'Imane R.',
      items: <OrderItem>[_item(mine[0], 1)],
      status: OrderStatus.accepted,
      createdAgo: const Duration(hours: 1),
      forIn: const Duration(hours: 1),
    ),
    cookOrder(
      id: 'K-3101',
      buyer: 'Karim A.',
      items: <OrderItem>[_item(mine[1], 2), _item(mine[2], 1)],
      status: OrderStatus.preparing,
      createdAgo: const Duration(hours: 2),
      forIn: const Duration(minutes: 40),
    ),
    cookOrder(
      id: 'K-3098',
      buyer: 'Nawal T.',
      items: <OrderItem>[_item(mine[3], 1)],
      status: OrderStatus.ready,
      createdAgo: const Duration(hours: 4),
      forIn: const Duration(minutes: 5),
    ),
    cookOrder(
      id: 'K-3090',
      buyer: 'Reda S.',
      items: <OrderItem>[_item(mine[0], 2)],
      status: OrderStatus.completed,
      createdAgo: const Duration(days: 1),
      forIn: const Duration(days: -1),
    ),
    cookOrder(
      id: 'K-3085',
      buyer: 'Hind E.',
      items: <OrderItem>[_item(mine[2], 3), _item(mine[1], 1)],
      status: OrderStatus.completed,
      createdAgo: const Duration(days: 2),
      forIn: const Duration(days: -2),
      fulfillment: Fulfillment.delivery,
      address: 'Bd Zerktouni, 2e étage',
    ),
  ];
}

/// Deterministic earnings for the cook studio charts.
EarningsSummary buildMockEarnings(EarningsRange range) {
  final DateTime today = DateTime.now();
  final DateTime day = DateTime(today.year, today.month, today.day);
  switch (range) {
    case EarningsRange.week:
      const List<int> amounts = <int>[180, 240, 95, 310, 275, 420, 205];
      const List<int> orders = <int>[4, 5, 2, 6, 6, 9, 4];
      return EarningsSummary(
        range: range,
        points: <EarningsPoint>[
          for (int i = 0; i < 7; i++)
            EarningsPoint(
              date: day.subtract(Duration(days: 6 - i)),
              amount: amounts[i],
              orders: orders[i],
            ),
        ],
      );
    case EarningsRange.month:
      const List<int> amounts = <int>[1180, 1430, 980, 1610];
      const List<int> orders = <int>[24, 29, 19, 33];
      return EarningsSummary(
        range: range,
        points: <EarningsPoint>[
          for (int i = 0; i < 4; i++)
            EarningsPoint(
              date: day.subtract(Duration(days: (3 - i) * 7)),
              amount: amounts[i],
              orders: orders[i],
            ),
        ],
      );
    case EarningsRange.year:
      const List<int> amounts = <int>[3900, 4300, 5100, 4700, 5600, 6200];
      const List<int> orders = <int>[78, 86, 102, 94, 111, 124];
      return EarningsSummary(
        range: range,
        points: <EarningsPoint>[
          for (int i = 0; i < 6; i++)
            EarningsPoint(
              date: DateTime(today.year, today.month - (5 - i), 1),
              amount: amounts[i],
              orders: orders[i],
            ),
        ],
      );
  }
}
