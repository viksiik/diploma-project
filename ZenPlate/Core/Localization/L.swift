import Foundation

enum L {

    static func t(_ key: String) -> String {
        let lang = AppSettings.shared.language
        return translations[lang]?[key]
            ?? translations[.uk]?[key]
            ?? key
    }

    static func t(_ key: String, _ args: CVarArg...) -> String {
        let template = t(key)
        return String(format: template, arguments: args)
    }

    private static let translations: [AppLanguage: [String: String]] = [
        .uk: uk,
        .en: en
    ]

    private static let uk: [String: String] = [
        // Common
        "common.ok": "OK",
        "common.cancel": "Скасувати",
        "common.save": "Зберегти",
        "common.done": "Готово",
        "common.delete": "Видалити",
        "common.add": "Додати",
        "common.error": "Помилка",
        "common.loading": "Завантаження…",
        "common.search": "Пошук",
        "common.today": "Сьогодні",
        "common.tomorrow": "Завтра",
        "common.name": "Імʼя",
        "common.email": "Email",
        "common.password": "Пароль",
        "common.all": "Усі",
        "common.noResults": "Нічого не знайдено",
        "common.noResultsHint": "Спробуй інший запит або категорію",

        // Tabs
        "tab.home": "Головна",
        "tab.plan": "План",
        "tab.list": "Список",
        "tab.library": "Академія",

        // Home
        "home.goodDay": "Добрий день 👋",
        "home.hello": "Привіт, %@!",
        "home.helloFriend": "Привіт, друже!",
        "home.allRecipes": "Усі рецепти",
        "home.favorites": "Улюблені",
        "home.seeAll": "Усі >",
        "home.emptyFavorites": "Поки немає улюблених рецептів",
        "home.emptyFavoritesHint": "Натисни ♡ на рецепті, щоб зберегти",
        "home.favoritesTitle": "Улюблені рецепти",

        // Settings
        "settings.title": "Налаштування",
        "settings.appearance": "Зовнішній вигляд",
        "settings.language": "Мова",
        "settings.languageFooter": "Системні елементи (дати, кнопки) одразу зміняться. Власні тексти оновляться після зміни мови.",
        "settings.about": "Про додаток",
        "settings.version": "Версія",
        "settings.support": "Звʼязатись з підтримкою",
        "settings.privacy": "Політика конфіденційності",
        "settings.editProfile": "Редагувати профіль",
        "settings.logout": "Вийти з акаунту",
        "settings.logoutConfirm": "Вийти з акаунту?",

        // Profile / Edit
        "profile.title": "Профіль",
        "profile.personalData": "Особисті дані",
        "profile.emailHint": "Email не можна змінити з цього екрана.",

        // Theme
        "theme.system": "Як у системі",
        "theme.light": "Світла",
        "theme.dark": "Темна",

        // Plan
        "plan.title": "План на тиждень",
        "plan.schedule": "Запланувати %@",

        // Meal types
        "meal.breakfast": "Сніданок",
        "meal.lunch": "Обід",
        "meal.dinner": "Вечеря",

        // Shopping
        "shopping.title": "Список покупок",
        "shopping.generating": "Генеруємо…",
        "shopping.generateFromPlan": "Згенерувати з плану",
        "shopping.addItem": "Додати пункт",
        "shopping.clearChecked": "Прибрати куплене",
        "shopping.clearAll": "Очистити все",
        "shopping.week": "Тиждень",
        "shopping.progress": "Куплено %d з %d",
        "shopping.empty": "Список порожній",
        "shopping.emptyHint": "Заплануй страви на тиждень — і ми зберемо\nсписок покупок автоматично",
        "shopping.addManually": "або додати вручну",
        "shopping.fresh": "свіже",
        "shopping.manual": "вручну",
        "shopping.needBy": "потрібно: %@",
        "shopping.fromRecipes": "· %d рецепти",
        "shopping.itemName": "Назва",
        "shopping.itemNamePlaceholder": "Наприклад: банан",
        "shopping.amount": "Кількість",
        "shopping.category": "Категорія",

        // Recipe categories
        "category.recipe.breakfast": "Сніданок",
        "category.recipe.main": "Основні страви",
        "category.recipe.dessert": "Десерти",
        "category.recipe.vegan": "Веганське",
        "category.recipe.soup": "Супи",
        "category.recipe.snack": "Перекуси",

        // Ingredient categories
        "category.ingredient.vegetables": "Овочі",
        "category.ingredient.fruits": "Фрукти",
        "category.ingredient.dairy": "Молочні",
        "category.ingredient.meat": "Мʼясо",
        "category.ingredient.fish": "Риба",
        "category.ingredient.grains": "Крупи",
        "category.ingredient.bakery": "Випічка",
        "category.ingredient.spices": "Спеції",
        "category.ingredient.other": "Інше",

        // Recipe detail
        "recipe.servings": "Кількість порцій",
        "recipe.reset": "Скинути",
        "recipe.ingredients": "Інгредієнти",
        "recipe.preparation": "Приготування",
        "recipe.minutes": "%d хв",
        "recipe.portions": "%d порцій",

        // Create recipe
        "create.title": "Новий рецепт",
        "create.basic": "Основне",
        "create.name": "Назва",
        "create.description": "Короткий опис",
        "create.category": "Категорія",
        "create.time": "Час: %d хв",
        "create.servingsLabel": "Порцій: %d",
        "create.photo": "Фото",
        "create.imageURL": "URL зображення (поки що)",
        "create.ingredients": "Інгредієнти",
        "create.addIngredient": "Додати інгредієнт",
        "create.ingredientFooter": "Познач один інгредієнт як «опорний» — він буде базою для перерахунку пропорцій.",
        "create.steps": "Кроки приготування",
        "create.stepDescription": "Опис кроку",
        "create.addStep": "Додати крок",
        "create.publish": "Опублікувати для всіх",
        "create.publishHint": "Якщо вимкнено — рецепт буде видимий лише вам.",

        // Recipe picker
        "picker.empty": "Поки немає рецептів. Створи перший!",
        "picker.searchPrompt": "Пошук рецептів",
        "picker.title": "Обрати рецепт",
        "picker.minPortions": "%d хв · %d порцій",

        // Academy
        "academy.title": "Кулінарна академія",
        "academy.learn": "Вчись готувати",
        "academy.subtitle": "Короткі уроки від професіоналів",
        "academy.all": "Усі",
        "academy.allLessons": "Усі уроки",
        "academy.empty": "У цій категорії поки порожньо",
        "academy.featuredBadge": "Урок дня",
        "academy.viewCount": "%d переглядів",

        // Academy categories
        "academy.category.basics": "Основи",
        "academy.category.knife": "Робота з ножем",
        "academy.category.techniques": "Техніки",
        "academy.category.baking": "Випічка",
        "academy.category.desserts": "Десерти",
        "academy.category.drinks": "Напої",
        "academy.category.tips": "Лайфхаки",

        // Video player
        "video.description": "Опис",
        "video.loadError": "Не вдалося завантажити відео",
        "video.invalidURL": "Невірний URL: %@",

        // Difficulty
        "difficulty.beginner": "Початківець",
        "difficulty.intermediate": "Середній",
        "difficulty.advanced": "Просунутий",

        // Auth
        "auth.welcomeTitle": "З поверненням!",
        "auth.welcomeSubtitle": "Увійдіть, щоб продовжити користуватись додатком",
        "auth.signIn": "Увійти",
        "auth.signUp": "Реєстрація",
        "auth.welcomeBack": "З поверненням",
        "auth.enterEmail": "Введіть Email",
        "auth.enterPassword": "Введіть пароль",
        "auth.rememberMe": "Запамʼятати мене",
        "auth.forgotPassword": "Забули пароль?",
        "auth.loading": "Завантаження…",
        "auth.signInWith": "Увійти через",
        "auth.noAccount": "Ще немає акаунту?",
        "auth.getStarted": "Розпочати",
        "auth.fullName": "Повне імʼя",
        "auth.enterFullName": "Введіть повне імʼя",
        "auth.iAgree": "Я погоджуюсь з обробкою персональних даних",
        "auth.hasAccount": "Вже маєте акаунт?",
        "auth.resetTitle": "Відновлення паролю",
        "auth.resetPrompt": "Надішлемо лист на %@",
        "auth.resetSent": "Лист надіслано",
        "auth.resetSentMessage": "Перевірте пошту та перейдіть за посиланням",
        "auth.resetEnterEmail": "Спочатку введіть email",
        "auth.send": "Надіслати",

        // ComingSoon
        "comingSoon.message": "Скоро тут зʼявиться функціонал",

        // Units
        "unit.pcs": "шт",
        "unit.g": "г",
        "unit.kg": "кг",
        "unit.ml": "мл",
        "unit.l": "л",
        "unit.tbsp": "ст. л.",
        "unit.tsp": "ч. л.",
        "unit.pack": "пачка",
        "unit.clove": "зубчик",
        "unit.bunch": "пучок",
        "unit.cup": "склянка",

        // Create recipe (extra)
        "create.ingredientName": "Назва",
        "create.ingredientAmount": "Кількість",
        "create.pickPhoto": "Обрати фото з бібліотеки",
        "create.changePhoto": "Змінити фото",
        "create.uploadingPhoto": "Завантаження фото…",

        // Timer
        "timer.title": "Таймер приготування",
        "timer.reset": "Скинути",
        "timer.done": "Час вийшов! 🎉",
        "timer.doneMessage": "Страва готова. Смачного!",
        "timer.totalMinutes": "з %d хв",

        // Recipe detail
        "recipe.startTimer": "Таймер",

        // Common (extra)
        "common.close": "Закрити",

        // Shopping
        "shopping.notCurrentWeek": "Ви переглядаєте іншу неділю",

        // Validation
        "validation.nameRequired": "Введіть імʼя",
        "validation.emailRequired": "Введіть email",
        "validation.emailInvalid": "Невірний формат email",
        "validation.passwordRequired": "Введіть пароль",
        "validation.passwordTooShort": "Пароль має бути щонайменше 8 символів",
        "validation.passwordNoUppercase": "Пароль має містити хоча б одну велику літеру",
        "validation.passwordNoDigit": "Пароль має містити хоча б одну цифру",

        // Auth errors
        "auth.error.invalidEmail": "Невірний формат email",
        "auth.error.wrongPassword": "Невірний email або пароль",
        "auth.error.userNotFound": "Акаунт з таким email не знайдено",
        "auth.error.emailInUse": "Цей email вже використовується",
        "auth.error.weakPassword": "Пароль надто простий — спробуйте надійніший",
        "auth.error.networkError": "Перевірте підключення до інтернету",
        "auth.error.tooManyRequests": "Забагато спроб. Спробуйте пізніше",
        "auth.error.unknown": "Сталася помилка. Спробуйте ще раз",

        // Plan
        "plan.servings": "Порції",

        // My Recipes tab
        "tab.myRecipes": "Мої",
        "myRecipes.filterAll": "Всі",
        "myRecipes.filterPublic": "Публічні",
        "myRecipes.filterPrivate": "Приватні",
        "myRecipes.total": "рецептів",
        "myRecipes.empty": "Рецептів поки немає",
        "myRecipes.emptyHint": "Натисніть «+», щоб створити свій перший рецепт",
        "myRecipes.createFirst": "Створити рецепт",

        // Recipe editing / deletion
        "create.editTitle": "Редагувати рецепт",
        "recipe.deleteConfirmTitle": "Видалити рецепт?",
        "recipe.deleteConfirmMessage": "Цю дію не можна скасувати. Рецепт буде видалено назавжди.",

        // Meal Combos
        "combo.saveTitle": "Зберегти комбінацію",
        "combo.browserTitle": "Збережені комбінації",
        "combo.nameLabel": "Назва комбінації",
        "combo.namePlaceholder": "Наприклад: ПН — здорове меню",
        "combo.saveHint": "Комбінація збереже всі страви поточного дня для повторного використання",
        "combo.apply": "Застосувати",
        "combo.empty": "Немає збережених комбінацій",
        "combo.emptyHint": "Складіть меню на будь-який день і збережіть його як комбінацію"
    ]

    private static let en: [String: String] = [
        // Common
        "common.ok": "OK",
        "common.cancel": "Cancel",
        "common.save": "Save",
        "common.done": "Done",
        "common.delete": "Delete",
        "common.add": "Add",
        "common.error": "Error",
        "common.loading": "Loading…",
        "common.search": "Search",
        "common.today": "Today",
        "common.tomorrow": "Tomorrow",
        "common.name": "Name",
        "common.email": "Email",
        "common.password": "Password",
        "common.all": "All",
        "common.noResults": "Nothing found",
        "common.noResultsHint": "Try a different query or category",

        // Tabs
        "tab.home": "Home",
        "tab.plan": "Plan",
        "tab.list": "List",
        "tab.library": "Academy",

        // Home
        "home.goodDay": "Good day 👋",
        "home.hello": "Hello, %@!",
        "home.helloFriend": "Hello, friend!",
        "home.allRecipes": "All recipes",
        "home.favorites": "Favorites",
        "home.seeAll": "See all >",
        "home.emptyFavorites": "No favorite recipes yet",
        "home.emptyFavoritesHint": "Tap ♡ on a recipe to save it",
        "home.favoritesTitle": "Favorite Recipes",

        // Settings
        "settings.title": "Settings",
        "settings.appearance": "Appearance",
        "settings.language": "Language",
        "settings.languageFooter": "System elements (dates, buttons) will update immediately. Custom texts update when language changes.",
        "settings.about": "About",
        "settings.version": "Version",
        "settings.support": "Contact support",
        "settings.privacy": "Privacy policy",
        "settings.editProfile": "Edit profile",
        "settings.logout": "Sign out",
        "settings.logoutConfirm": "Sign out?",

        // Profile / Edit
        "profile.title": "Profile",
        "profile.personalData": "Personal data",
        "profile.emailHint": "Email cannot be changed from this screen.",

        // Theme
        "theme.system": "System",
        "theme.light": "Light",
        "theme.dark": "Dark",

        // Plan
        "plan.title": "Weekly Plan",
        "plan.schedule": "Plan %@",

        // Meal types
        "meal.breakfast": "Breakfast",
        "meal.lunch": "Lunch",
        "meal.dinner": "Dinner",

        // Shopping
        "shopping.title": "Shopping List",
        "shopping.generating": "Generating…",
        "shopping.generateFromPlan": "Generate from plan",
        "shopping.addItem": "Add item",
        "shopping.clearChecked": "Clear bought",
        "shopping.clearAll": "Clear all",
        "shopping.week": "Week",
        "shopping.progress": "Bought %d of %d",
        "shopping.empty": "List is empty",
        "shopping.emptyHint": "Plan meals for the week — we'll build\nyour shopping list automatically",
        "shopping.addManually": "or add manually",
        "shopping.fresh": "fresh",
        "shopping.manual": "manual",
        "shopping.needBy": "need by: %@",
        "shopping.fromRecipes": "· from %d recipes",
        "shopping.itemName": "Name",
        "shopping.itemNamePlaceholder": "E.g.: banana",
        "shopping.amount": "Amount",
        "shopping.category": "Category",

        // Recipe categories
        "category.recipe.breakfast": "Breakfast",
        "category.recipe.main": "Main dishes",
        "category.recipe.dessert": "Desserts",
        "category.recipe.vegan": "Vegan",
        "category.recipe.soup": "Soups",
        "category.recipe.snack": "Snacks",

        // Ingredient categories
        "category.ingredient.vegetables": "Vegetables",
        "category.ingredient.fruits": "Fruits",
        "category.ingredient.dairy": "Dairy",
        "category.ingredient.meat": "Meat",
        "category.ingredient.fish": "Fish",
        "category.ingredient.grains": "Grains",
        "category.ingredient.bakery": "Bakery",
        "category.ingredient.spices": "Spices",
        "category.ingredient.other": "Other",

        // Recipe detail
        "recipe.servings": "Servings",
        "recipe.reset": "Reset",
        "recipe.ingredients": "Ingredients",
        "recipe.preparation": "Preparation",
        "recipe.minutes": "%d min",
        "recipe.portions": "%d servings",

        // Create recipe
        "create.title": "New Recipe",
        "create.basic": "Basic",
        "create.name": "Title",
        "create.description": "Short description",
        "create.category": "Category",
        "create.time": "Time: %d min",
        "create.servingsLabel": "Servings: %d",
        "create.photo": "Photo",
        "create.imageURL": "Image URL (for now)",
        "create.ingredients": "Ingredients",
        "create.addIngredient": "Add ingredient",
        "create.ingredientFooter": "Mark one ingredient as «main» — it will be used for proportions recalculation.",
        "create.steps": "Cooking steps",
        "create.stepDescription": "Step description",
        "create.addStep": "Add step",
        "create.publish": "Publish for everyone",
        "create.publishHint": "If disabled — recipe is visible only to you.",

        // Recipe picker
        "picker.empty": "No recipes yet. Create your first!",
        "picker.searchPrompt": "Search recipes",
        "picker.title": "Pick a recipe",
        "picker.minPortions": "%d min · %d servings",

        // Academy
        "academy.title": "Culinary Academy",
        "academy.learn": "Learn cooking",
        "academy.subtitle": "Short lessons from professionals",
        "academy.all": "All",
        "academy.allLessons": "All lessons",
        "academy.empty": "Nothing here yet",
        "academy.featuredBadge": "Lesson of the day",
        "academy.viewCount": "%d views",

        // Academy categories
        "academy.category.basics": "Basics",
        "academy.category.knife": "Knife skills",
        "academy.category.techniques": "Techniques",
        "academy.category.baking": "Baking",
        "academy.category.desserts": "Desserts",
        "academy.category.drinks": "Drinks",
        "academy.category.tips": "Tips",

        // Video player
        "video.description": "Description",
        "video.loadError": "Could not load video",
        "video.invalidURL": "Invalid URL: %@",

        // Difficulty
        "difficulty.beginner": "Beginner",
        "difficulty.intermediate": "Intermediate",
        "difficulty.advanced": "Advanced",

        // Auth
        "auth.welcomeTitle": "Welcome Back!",
        "auth.welcomeSubtitle": "Sign in to continue using the app",
        "auth.signIn": "Sign in",
        "auth.signUp": "Sign up",
        "auth.welcomeBack": "Welcome back",
        "auth.enterEmail": "Enter email",
        "auth.enterPassword": "Enter password",
        "auth.rememberMe": "Remember me",
        "auth.forgotPassword": "Forgot password?",
        "auth.loading": "Loading…",
        "auth.signInWith": "Sign in with",
        "auth.noAccount": "Don't have an account?",
        "auth.getStarted": "Get Started",
        "auth.fullName": "Full Name",
        "auth.enterFullName": "Enter Full Name",
        "auth.iAgree": "I agree to the processing of personal data",
        "auth.hasAccount": "Already have an account?",
        "auth.resetTitle": "Reset Password",
        "auth.resetPrompt": "We'll send a reset link to %@",
        "auth.resetSent": "Email sent",
        "auth.resetSentMessage": "Check your inbox and follow the link",
        "auth.resetEnterEmail": "Please enter your email first",
        "auth.send": "Send",

        // ComingSoon
        "comingSoon.message": "Feature coming soon",

        // Units
        "unit.pcs": "pcs",
        "unit.g": "g",
        "unit.kg": "kg",
        "unit.ml": "ml",
        "unit.l": "L",
        "unit.tbsp": "tbsp",
        "unit.tsp": "tsp",
        "unit.pack": "pack",
        "unit.clove": "clove",
        "unit.bunch": "bunch",
        "unit.cup": "cup",

        // Create recipe (extra)
        "create.ingredientName": "Name",
        "create.ingredientAmount": "Amount",
        "create.pickPhoto": "Pick photo from library",
        "create.changePhoto": "Change photo",
        "create.uploadingPhoto": "Uploading photo…",

        // Timer
        "timer.title": "Cooking Timer",
        "timer.reset": "Reset",
        "timer.done": "Time's up! 🎉",
        "timer.doneMessage": "Your dish is ready. Enjoy!",
        "timer.totalMinutes": "of %d min",

        // Recipe detail
        "recipe.startTimer": "Timer",

        // Common (extra)
        "common.close": "Close",

        // Shopping
        "shopping.notCurrentWeek": "You're viewing another week",

        // Validation
        "validation.nameRequired": "Name is required",
        "validation.emailRequired": "Email is required",
        "validation.emailInvalid": "Invalid email format",
        "validation.passwordRequired": "Password is required",
        "validation.passwordTooShort": "Password must be at least 8 characters",
        "validation.passwordNoUppercase": "Password must contain at least one uppercase letter",
        "validation.passwordNoDigit": "Password must contain at least one digit",

        // Auth errors
        "auth.error.invalidEmail": "Invalid email format",
        "auth.error.wrongPassword": "Incorrect email or password",
        "auth.error.userNotFound": "No account found with this email",
        "auth.error.emailInUse": "This email is already in use",
        "auth.error.weakPassword": "Password is too weak — try a stronger one",
        "auth.error.networkError": "Check your internet connection",
        "auth.error.tooManyRequests": "Too many attempts. Please try again later",
        "auth.error.unknown": "Something went wrong. Please try again",

        // Plan
        "plan.servings": "Servings",

        // My Recipes tab
        "tab.myRecipes": "Mine",
        "myRecipes.filterAll": "All",
        "myRecipes.filterPublic": "Public",
        "myRecipes.filterPrivate": "Private",
        "myRecipes.total": "recipes",
        "myRecipes.empty": "No recipes yet",
        "myRecipes.emptyHint": "Tap «+» to create your first recipe",
        "myRecipes.createFirst": "Create recipe",

        // Recipe editing / deletion
        "create.editTitle": "Edit Recipe",
        "recipe.deleteConfirmTitle": "Delete recipe?",
        "recipe.deleteConfirmMessage": "This action cannot be undone. The recipe will be permanently deleted.",

        // Meal Combos
        "combo.saveTitle": "Save Combination",
        "combo.browserTitle": "Saved Combinations",
        "combo.nameLabel": "Combination name",
        "combo.namePlaceholder": "e.g. Monday — healthy menu",
        "combo.saveHint": "The combination saves all dishes of the current day for reuse",
        "combo.apply": "Apply",
        "combo.empty": "No saved combinations",
        "combo.emptyHint": "Set up a menu for any day and save it as a combination"
    ]
}
