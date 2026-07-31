import Foundation
import CoreData

class RecipeSeeder {

    static func seedIfNeeded(context: NSManagedObjectContext) {
        let request: NSFetchRequest<Recipe> = Recipe.fetchRequest()
        do {
            if (try context.count(for: request)) == 0 {
                createStarterRecipes(context: context)
            }
        } catch {
            print("Seed error:", error)
        }
    }

    // 12 built-in recipes — 3 per cycle phase (omnivore / vegetarian / vegan)
    static func createStarterRecipes(context: NSManagedObjectContext) {

        // MARK: Menstrual — iron-rich, comforting
        createRecipe(
            context: context, name: "Iron Boost Smoothie", diet: "vegan", phase: "Menstrual",
            ingredients: "Spinach\nBanana\nAlmond milk\nChia seeds\nMedjool dates",
            instructions: "Blend all ingredients until smooth. Add ice if desired. Serve immediately.")

        createRecipe(
            context: context, name: "Red Lentil Soup", diet: "vegetarian", phase: "Menstrual",
            ingredients: "Red lentils (200 g)\nCarrot\nOnion\nGarlic\nCumin\nVegetable broth (1 L)",
            instructions: "Sauté onion, garlic and carrot 5 min. Add lentils, broth and cumin. Simmer 20 min. Blend half for creaminess.")

        createRecipe(
            context: context, name: "Pan-Seared Salmon & Spinach", diet: "omnivore", phase: "Menstrual",
            ingredients: "Salmon fillet (200 g)\nBaby spinach (handful)\nGarlic (2 cloves)\nOlive oil\nLemon",
            instructions: "Season salmon with salt and pepper. Sear skin-side down 4 min, flip 3 min. Wilt spinach with garlic in the same pan. Finish with lemon juice.")

        // MARK: Follicular — energising, protein-forward
        createRecipe(
            context: context, name: "Chicken Grain Bowl", diet: "omnivore", phase: "Follicular",
            ingredients: "Chicken breast (200 g)\nBrown rice (80 g)\nBroccoli florets\nSoy sauce\nSesame oil\nSesame seeds",
            instructions: "Grill chicken 6 min each side. Cook rice. Steam broccoli 4 min. Combine in bowl, drizzle with soy sauce and sesame oil, scatter seeds.")

        createRecipe(
            context: context, name: "Quinoa Spring Salad", diet: "vegan", phase: "Follicular",
            ingredients: "Quinoa (100 g)\nCucumber\nCherry tomatoes\nAvocado\nLemon juice\nOlive oil\nFresh mint",
            instructions: "Cook quinoa, cool. Dice vegetables. Toss everything with lemon juice, olive oil, salt and mint.")

        createRecipe(
            context: context, name: "Veggie Egg White Omelette", diet: "vegetarian", phase: "Follicular",
            ingredients: "Egg whites (4)\nRed bell pepper\nMushrooms\nFeta cheese (30 g)\nFresh chives",
            instructions: "Whisk egg whites with a pinch of salt. Pour into non-stick pan. Add sliced vegetables and feta. Fold when almost set. Garnish with chives.")

        // MARK: Ovulation — anti-inflammatory, vibrant
        createRecipe(
            context: context, name: "Prawn & Ginger Stir-Fry", diet: "omnivore", phase: "Ovulation",
            ingredients: "King prawns (200 g)\nMangetout\nFresh ginger (thumb-sized)\nGarlic (2 cloves)\nSoy sauce\nRice noodles (80 g)",
            instructions: "Cook noodles, set aside. Stir-fry prawns with ginger and garlic 3 min. Add mangetout and soy sauce. Toss with noodles.")

        createRecipe(
            context: context, name: "Avocado Sushi Bowl", diet: "vegetarian", phase: "Ovulation",
            ingredients: "Sushi rice (100 g)\nRice vinegar (1 tbsp)\nAvocado\nCucumber\nNori sheets\nSesame seeds\nSoy sauce",
            instructions: "Cook rice, season with rice vinegar. Slice avocado and cucumber. Serve over rice, top with nori strips and sesame seeds.")

        createRecipe(
            context: context, name: "Berry Antioxidant Bowl", diet: "vegan", phase: "Ovulation",
            ingredients: "Mixed berries (200 g)\nCoconut yogurt (150 ml)\nGranola (40 g)\nMaple syrup\nFlaxseeds (1 tsp)",
            instructions: "Spoon yogurt into a bowl. Top with berries and granola. Drizzle with maple syrup and scatter flaxseeds.")

        // MARK: Luteal — complex carbs, magnesium, comfort
        createRecipe(
            context: context, name: "Almond Butter Oats", diet: "vegetarian", phase: "Luteal",
            ingredients: "Rolled oats (80 g)\nOat milk (250 ml)\nBanana\nAlmond butter (1 tbsp)\nCinnamon\nHoney",
            instructions: "Simmer oats in oat milk 5 min, stirring. Top with sliced banana, almond butter, cinnamon and honey.")

        createRecipe(
            context: context, name: "Turkey & Sweet Potato Hash", diet: "omnivore", phase: "Luteal",
            ingredients: "Turkey mince (200 g)\nSweet potato (1 medium)\nOnion\nTomato (1)\nCumin (1 tsp)\nSmoked paprika (1 tsp)",
            instructions: "Dice and roast sweet potato at 200°C for 20 min. Brown turkey with onion and spices. Add tomato, cook 5 min. Combine with sweet potato.")

        createRecipe(
            context: context, name: "Dark Chocolate Energy Balls", diet: "vegan", phase: "Luteal",
            ingredients: "Medjool dates (200 g, pitted)\nRolled oats (100 g)\nDark chocolate chips (50 g)\nAlmond butter (2 tbsp)\nSea salt pinch",
            instructions: "Process dates until paste forms. Mix in oats, chocolate chips, almond butter and salt. Roll into 12 balls. Refrigerate 30 min before serving.")

        save(context)
    }

    static func createRecipe(
        context: NSManagedObjectContext,
        name: String,
        diet: String,
        phase: String,
        ingredients: String,
        instructions: String
    ) {
        let recipe = Recipe(context: context)
        recipe.id           = UUID()
        recipe.title        = name
        recipe.name         = name
        recipe.dietType     = diet
        recipe.phase        = phase
        recipe.ingredients  = ingredients
        recipe.instructions = instructions
        recipe.isFavorite   = false
        recipe.source       = "offline"
    }

    static func save(_ context: NSManagedObjectContext) {
        do {
            try context.save()
        } catch {
            print("Seed save error:", error)
        }
    }
}
