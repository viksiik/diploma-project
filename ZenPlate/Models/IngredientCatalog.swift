import Foundation

enum IngredientCatalog {
    static let items: [CatalogIngredient] = [
        // ОВОЧІ
        .init(id: "tomato",       name: "Помідор",          icon: "🍅", defaultUnit: "шт",     category: .vegetables, isPerishable: true,  aliases: ["томат", "tomato"]),
        .init(id: "cucumber",     name: "Огірок",            icon: "🥒", defaultUnit: "шт",     category: .vegetables, isPerishable: true,  aliases: ["cucumber"]),
        .init(id: "potato",       name: "Картопля",         icon: "🥔", defaultUnit: "кг",     category: .vegetables, isPerishable: false, aliases: ["картошка", "potato"]),
        .init(id: "carrot",       name: "Морква",            icon: "🥕", defaultUnit: "шт",     category: .vegetables, isPerishable: false, aliases: ["морковь", "carrot"]),
        .init(id: "onion",        name: "Цибуля",            icon: "🧅", defaultUnit: "шт",     category: .vegetables, isPerishable: false, aliases: ["лук", "onion"]),
        .init(id: "garlic",       name: "Часник",            icon: "🧄", defaultUnit: "зубчик", category: .vegetables, isPerishable: false, aliases: ["чеснок", "garlic"]),
        .init(id: "zucchini",     name: "Кабачок",           icon: "🥒", defaultUnit: "шт",     category: .vegetables, isPerishable: true,  aliases: ["zucchini"]),
        .init(id: "cabbage",      name: "Капуста",           icon: "🥬", defaultUnit: "шт",     category: .vegetables, isPerishable: false, aliases: ["cabbage"]),
        .init(id: "broccoli",     name: "Броколі",           icon: "🥦", defaultUnit: "шт",     category: .vegetables, isPerishable: true,  aliases: ["брокколи", "broccoli"]),
        .init(id: "cauliflower",  name: "Цвітна капуста",    icon: "🥦", defaultUnit: "шт",     category: .vegetables, isPerishable: true,  aliases: ["cauliflower"]),
        .init(id: "bell_pepper",  name: "Перець солодкий",   icon: "🫑", defaultUnit: "шт",     category: .vegetables, isPerishable: true,  aliases: ["болгарський перець", "bell pepper"]),
        .init(id: "chili",        name: "Перець гострий",    icon: "🌶️", defaultUnit: "шт",     category: .vegetables, isPerishable: true,  aliases: ["чілі", "chili"]),
        .init(id: "eggplant",     name: "Баклажан",          icon: "🍆", defaultUnit: "шт",     category: .vegetables, isPerishable: false, aliases: ["eggplant"]),
        .init(id: "mushrooms",    name: "Гриби",             icon: "🍄", defaultUnit: "г",      category: .vegetables, isPerishable: true,  aliases: ["шампіньйони", "mushrooms"]),
        .init(id: "beetroot",     name: "Буряк",             icon: "🥗", defaultUnit: "шт",     category: .vegetables, isPerishable: false, aliases: ["свекла", "beet"]),
        .init(id: "corn",         name: "Кукурудза",         icon: "🌽", defaultUnit: "шт",     category: .vegetables, isPerishable: false, aliases: ["corn"]),
        .init(id: "pumpkin",      name: "Гарбуз",            icon: "🎃", defaultUnit: "кг",     category: .vegetables, isPerishable: false, aliases: ["тыква", "pumpkin"]),
        .init(id: "lettuce",      name: "Салат",             icon: "🥬", defaultUnit: "пучок",  category: .vegetables, isPerishable: true,  aliases: ["айсберг", "lettuce"]),
        .init(id: "spinach",      name: "Шпинат",            icon: "🥬", defaultUnit: "пучок",  category: .vegetables, isPerishable: true,  aliases: ["spinach"]),
        .init(id: "arugula",      name: "Руккола",           icon: "🥬", defaultUnit: "пучок",  category: .vegetables, isPerishable: true,  aliases: ["arugula"]),

        // ФРУКТИ
        .init(id: "apple",        name: "Яблуко",            icon: "🍎", defaultUnit: "шт", category: .fruits, isPerishable: false, aliases: ["apple"]),
        .init(id: "banana",       name: "Банан",             icon: "🍌", defaultUnit: "шт", category: .fruits, isPerishable: true,  aliases: ["banana"]),
        .init(id: "orange",       name: "Апельсин",          icon: "🍊", defaultUnit: "шт", category: .fruits, isPerishable: false, aliases: ["orange"]),
        .init(id: "lemon",        name: "Лимон",             icon: "🍋", defaultUnit: "шт", category: .fruits, isPerishable: false, aliases: ["lemon"]),
        .init(id: "lime",         name: "Лайм",              icon: "🍋", defaultUnit: "шт", category: .fruits, isPerishable: false, aliases: ["lime"]),
        .init(id: "mandarin",     name: "Мандарин",          icon: "🍊", defaultUnit: "шт", category: .fruits, isPerishable: false, aliases: ["mandarin"]),
        .init(id: "pear",         name: "Груша",             icon: "🍐", defaultUnit: "шт", category: .fruits, isPerishable: true,  aliases: ["pear"]),
        .init(id: "grapes",       name: "Виноград",          icon: "🍇", defaultUnit: "кг", category: .fruits, isPerishable: true,  aliases: ["grapes"]),
        .init(id: "strawberry",   name: "Полуниця",          icon: "🍓", defaultUnit: "г",  category: .fruits, isPerishable: true,  aliases: ["клубника", "strawberry"]),
        .init(id: "raspberry",    name: "Малина",            icon: "🍓", defaultUnit: "г",  category: .fruits, isPerishable: true,  aliases: ["raspberry"]),
        .init(id: "blueberry",    name: "Чорниця",           icon: "🫐", defaultUnit: "г",  category: .fruits, isPerishable: true,  aliases: ["blueberry"]),
        .init(id: "avocado",      name: "Авокадо",           icon: "🥑", defaultUnit: "шт", category: .fruits, isPerishable: true,  aliases: ["avocado"]),
        .init(id: "mango",        name: "Манго",             icon: "🥭", defaultUnit: "шт", category: .fruits, isPerishable: true,  aliases: ["mango"]),
        .init(id: "kiwi",         name: "Ківі",              icon: "🥝", defaultUnit: "шт", category: .fruits, isPerishable: true,  aliases: ["kiwi"]),
        .init(id: "peach",        name: "Персик",            icon: "🍑", defaultUnit: "шт", category: .fruits, isPerishable: true,  aliases: ["peach"]),
        .init(id: "plum",         name: "Слива",             icon: "🍇", defaultUnit: "шт", category: .fruits, isPerishable: true,  aliases: ["plum"]),

        // МОЛОЧНІ
        .init(id: "milk",            name: "Молоко",             icon: "🥛", defaultUnit: "мл", category: .dairy, isPerishable: true,  aliases: ["milk"]),
        .init(id: "yogurt",          name: "Йогурт",             icon: "🥛", defaultUnit: "г",  category: .dairy, isPerishable: true,  aliases: ["yogurt"]),
        .init(id: "greek_yogurt",    name: "Йогурт грецький",    icon: "🥛", defaultUnit: "г",  category: .dairy, isPerishable: true,  aliases: ["greek yogurt"]),
        .init(id: "kefir",           name: "Кефір",              icon: "🥛", defaultUnit: "мл", category: .dairy, isPerishable: true,  aliases: ["kefir"]),
        .init(id: "sour_cream",      name: "Сметана",            icon: "🥛", defaultUnit: "г",  category: .dairy, isPerishable: true,  aliases: ["sour cream"]),
        .init(id: "cream",           name: "Вершки",             icon: "🥛", defaultUnit: "мл", category: .dairy, isPerishable: true,  aliases: ["сливки", "cream"]),
        .init(id: "hard_cheese",     name: "Твердий сир",        icon: "🧀", defaultUnit: "г",  category: .dairy, isPerishable: false, aliases: ["сир", "hard cheese"]),
        .init(id: "cottage_cheese",  name: "Кисломолочний сир",  icon: "🧀", defaultUnit: "г",  category: .dairy, isPerishable: true,  aliases: ["творог", "cottage"]),
        .init(id: "butter",          name: "Масло вершкове",     icon: "🧈", defaultUnit: "г",  category: .dairy, isPerishable: false, aliases: ["butter"]),
        .init(id: "mozzarella",      name: "Моцарела",           icon: "🧀", defaultUnit: "г",  category: .dairy, isPerishable: true,  aliases: ["mozzarella"]),
        .init(id: "feta",            name: "Фета",               icon: "🧀", defaultUnit: "г",  category: .dairy, isPerishable: true,  aliases: ["feta"]),
        .init(id: "parmesan",        name: "Пармезан",           icon: "🧀", defaultUnit: "г",  category: .dairy, isPerishable: false, aliases: ["parmesan"]),

        // МʼЯСО
        .init(id: "chicken_breast", name: "Куряче філе",       icon: "🍗", defaultUnit: "г",  category: .meat, isPerishable: true, aliases: ["chicken breast"]),
        .init(id: "chicken_thigh",  name: "Куряча гомілка",    icon: "🍗", defaultUnit: "шт", category: .meat, isPerishable: true, aliases: ["chicken thigh"]),
        .init(id: "chicken_wings",  name: "Курячі крильця",    icon: "🍗", defaultUnit: "г",  category: .meat, isPerishable: true, aliases: ["chicken wings"]),
        .init(id: "pork",           name: "Свинина",            icon: "🥩", defaultUnit: "г",  category: .meat, isPerishable: true, aliases: ["pork"]),
        .init(id: "beef",           name: "Яловичина",          icon: "🥩", defaultUnit: "г",  category: .meat, isPerishable: true, aliases: ["beef"]),
        .init(id: "minced_meat",    name: "Фарш",               icon: "🥩", defaultUnit: "г",  category: .meat, isPerishable: true, aliases: ["minced"]),
        .init(id: "bacon",          name: "Бекон",              icon: "🥓", defaultUnit: "г",  category: .meat, isPerishable: true, aliases: ["bacon"]),
        .init(id: "sausages",       name: "Сосиски",            icon: "🌭", defaultUnit: "шт", category: .meat, isPerishable: true, aliases: ["sausages"]),
        .init(id: "ham",            name: "Шинка",              icon: "🥓", defaultUnit: "г",  category: .meat, isPerishable: true, aliases: ["ham"]),

        // РИБА
        .init(id: "salmon",   name: "Лосось",     icon: "🐟", defaultUnit: "г", category: .fish, isPerishable: true, aliases: ["salmon"]),
        .init(id: "tuna",     name: "Тунець",     icon: "🐟", defaultUnit: "г", category: .fish, isPerishable: true, aliases: ["tuna"]),
        .init(id: "mackerel", name: "Скумбрія",   icon: "🐟", defaultUnit: "г", category: .fish, isPerishable: true, aliases: ["mackerel"]),
        .init(id: "trout",    name: "Форель",     icon: "🐟", defaultUnit: "г", category: .fish, isPerishable: true, aliases: ["trout"]),
        .init(id: "shrimp",   name: "Креветки",   icon: "🦐", defaultUnit: "г", category: .fish, isPerishable: true, aliases: ["shrimp"]),
        .init(id: "squid",    name: "Кальмари",   icon: "🦑", defaultUnit: "г", category: .fish, isPerishable: true, aliases: ["squid"]),
        .init(id: "cod",      name: "Тріска",     icon: "🐟", defaultUnit: "г", category: .fish, isPerishable: true, aliases: ["cod"]),

        // КРУПИ / БОРОШНО
        .init(id: "rice",         name: "Рис",            icon: "🍚", defaultUnit: "г", category: .grains, isPerishable: false, aliases: ["rice"]),
        .init(id: "buckwheat",    name: "Гречка",         icon: "🌾", defaultUnit: "г", category: .grains, isPerishable: false, aliases: ["buckwheat"]),
        .init(id: "oats",         name: "Вівсянка",       icon: "🌾", defaultUnit: "г", category: .grains, isPerishable: false, aliases: ["овсянка", "oats"]),
        .init(id: "quinoa",       name: "Кіноа",          icon: "🌾", defaultUnit: "г", category: .grains, isPerishable: false, aliases: ["quinoa"]),
        .init(id: "pearl_barley", name: "Перлова крупа",  icon: "🌾", defaultUnit: "г", category: .grains, isPerishable: false, aliases: ["pearl barley"]),
        .init(id: "semolina",     name: "Манна крупа",    icon: "🌾", defaultUnit: "г", category: .grains, isPerishable: false, aliases: ["манка", "semolina"]),
        .init(id: "pasta",        name: "Макарони",       icon: "🍝", defaultUnit: "г", category: .grains, isPerishable: false, aliases: ["pasta"]),
        .init(id: "spaghetti",    name: "Спагеті",        icon: "🍝", defaultUnit: "г", category: .grains, isPerishable: false, aliases: ["spaghetti"]),
        .init(id: "millet",       name: "Пшоно",          icon: "🌾", defaultUnit: "г", category: .grains, isPerishable: false, aliases: ["millet"]),
        .init(id: "bulgur",       name: "Булгур",         icon: "🌾", defaultUnit: "г", category: .grains, isPerishable: false, aliases: ["bulgur"]),
        .init(id: "flour",        name: "Борошно",        icon: "🌾", defaultUnit: "г", category: .grains, isPerishable: false, aliases: ["flour"]),

        // ВИПІЧКА
        .init(id: "bread",    name: "Хліб",     icon: "🍞", defaultUnit: "шт", category: .bakery, isPerishable: true,  aliases: ["bread"]),
        .init(id: "baton",    name: "Батон",    icon: "🥖", defaultUnit: "шт", category: .bakery, isPerishable: true,  aliases: ["baguette"]),
        .init(id: "lavash",   name: "Лаваш",    icon: "🫓", defaultUnit: "шт", category: .bakery, isPerishable: true,  aliases: ["lavash"]),
        .init(id: "tortilla", name: "Тортилья", icon: "🫓", defaultUnit: "шт", category: .bakery, isPerishable: false, aliases: ["tortilla"]),

        // СПЕЦІЇ
        .init(id: "salt",         name: "Сіль",             icon: "🧂", defaultUnit: "г", category: .spices, isPerishable: false, aliases: ["salt"]),
        .init(id: "black_pepper", name: "Перець чорний",    icon: "🌶️", defaultUnit: "г", category: .spices, isPerishable: false, aliases: ["black pepper"]),
        .init(id: "paprika",      name: "Паприка",          icon: "🌶️", defaultUnit: "г", category: .spices, isPerishable: false, aliases: ["paprika"]),
        .init(id: "turmeric",     name: "Куркума",          icon: "🌶️", defaultUnit: "г", category: .spices, isPerishable: false, aliases: ["turmeric"]),
        .init(id: "oregano",      name: "Орегано",          icon: "🌿", defaultUnit: "г", category: .spices, isPerishable: false, aliases: ["oregano"]),
        .init(id: "dried_basil",  name: "Базилік сушений",  icon: "🌿", defaultUnit: "г", category: .spices, isPerishable: false, aliases: ["dried basil"]),
        .init(id: "thyme",        name: "Чебрець",          icon: "🌿", defaultUnit: "г", category: .spices, isPerishable: false, aliases: ["thyme"]),
        .init(id: "curry",        name: "Карі",             icon: "🌶️", defaultUnit: "г", category: .spices, isPerishable: false, aliases: ["curry"]),

        // ІНШЕ
        .init(id: "sugar",          name: "Цукор",              icon: "🍯", defaultUnit: "г",  category: .other, isPerishable: false, aliases: ["sugar"]),
        .init(id: "sunflower_oil",  name: "Олія соняшникова",   icon: "🛢️", defaultUnit: "мл", category: .other, isPerishable: false, aliases: ["sunflower oil"]),
        .init(id: "olive_oil",      name: "Олія оливкова",      icon: "🛢️", defaultUnit: "мл", category: .other, isPerishable: false, aliases: ["olive oil"]),
        .init(id: "vinegar",        name: "Оцет",               icon: "🫗", defaultUnit: "мл", category: .other, isPerishable: false, aliases: ["vinegar"]),
        .init(id: "soy_sauce",      name: "Соєвий соус",        icon: "🫗", defaultUnit: "мл", category: .other, isPerishable: false, aliases: ["soy sauce"]),
        .init(id: "honey",          name: "Мед",                icon: "🍯", defaultUnit: "г",  category: .other, isPerishable: false, aliases: ["honey"]),
        .init(id: "cocoa",          name: "Какао",              icon: "🍫", defaultUnit: "г",  category: .other, isPerishable: false, aliases: ["cocoa"]),
        .init(id: "egg",            name: "Яйце",               icon: "🥚", defaultUnit: "шт", category: .other, isPerishable: false, aliases: ["яйцо", "egg"]),
        .init(id: "chocolate",      name: "Шоколад",            icon: "🍫", defaultUnit: "г",  category: .other, isPerishable: false, aliases: ["chocolate"])
    ]

    static func search(_ query: String, limit: Int = 8) -> [CatalogIngredient] {
        let lower = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !lower.isEmpty else { return [] }

        struct Match { let item: CatalogIngredient; let score: Int }

        let matches: [Match] = items.compactMap { item in
            let name = item.name.lowercased()
            if name == lower            { return Match(item: item, score: 100) }
            if name.hasPrefix(lower)    { return Match(item: item, score: 90)  }
            if name.contains(lower)     { return Match(item: item, score: 70)  }
            for alias in item.aliases {
                let a = alias.lowercased()
                if a == lower           { return Match(item: item, score: 80) }
                if a.hasPrefix(lower)   { return Match(item: item, score: 60) }
                if a.contains(lower)    { return Match(item: item, score: 40) }
            }
            return nil
        }

        return matches
            .sorted { $0.score > $1.score }
            .prefix(limit)
            .map { $0.item }
    }
}
