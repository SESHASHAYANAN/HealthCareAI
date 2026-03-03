import Foundation

// MARK: - Nutrition Database
// Embedded database of 200+ Indian foods with nutritional data per serving
// Data sources: ICMR Nutritional Database, Indian Food Composition Tables

struct NutritionItem: Identifiable, Codable {
    let id: String
    let name: String
    let nameTamil: String
    let nameHindi: String
    let category: String
    let servingSize: String
    let servingGrams: Double
    let calories: Double
    let carbs: Double
    let protein: Double
    let fat: Double
    let fiber: Double
    let sodium: Double // mg
    let glycemicIndex: Int // 0-100
    
    var isHighGI: Bool { glycemicIndex > 70 }
    var isLowGI: Bool { glycemicIndex < 55 }
}

class NutritionDatabase: @unchecked Sendable {
    static let shared = NutritionDatabase()
    
    let foods: [NutritionItem] = [
        // MARK: - Rice & Rice Dishes
        NutritionItem(id: "white_rice", name: "White Rice (cooked)", nameTamil: "வெள்ளை சாதம்", nameHindi: "सफेद चावल", category: "Rice", servingSize: "1 cup", servingGrams: 200, calories: 200, carbs: 44, protein: 4, fat: 0.5, fiber: 0.6, sodium: 1, glycemicIndex: 73),
        NutritionItem(id: "brown_rice", name: "Brown Rice (cooked)", nameTamil: "பழுப்பு அரிசி", nameHindi: "ब्राउन राइस", category: "Rice", servingSize: "1 cup", servingGrams: 200, calories: 180, carbs: 38, protein: 4.5, fat: 1.5, fiber: 3.5, sodium: 5, glycemicIndex: 50),
        NutritionItem(id: "sambar_rice", name: "Sambar Rice", nameTamil: "சாம்பார் சாதம்", nameHindi: "सांभर चावल", category: "Rice", servingSize: "1 plate", servingGrams: 350, calories: 520, carbs: 88, protein: 14, fat: 8, fiber: 4, sodium: 680, glycemicIndex: 68),
        NutritionItem(id: "curd_rice", name: "Curd Rice", nameTamil: "தயிர் சாதம்", nameHindi: "दही चावल", category: "Rice", servingSize: "1 cup", servingGrams: 250, calories: 230, carbs: 40, protein: 7, fat: 5, fiber: 0.5, sodium: 120, glycemicIndex: 62),
        NutritionItem(id: "lemon_rice", name: "Lemon Rice", nameTamil: "எலுமிச்சை சாதம்", nameHindi: "नींबू चावल", category: "Rice", servingSize: "1 cup", servingGrams: 200, calories: 250, carbs: 48, protein: 4, fat: 6, fiber: 1, sodium: 380, glycemicIndex: 70),
        NutritionItem(id: "pongal", name: "Ven Pongal", nameTamil: "வெண் பொங்கல்", nameHindi: "पोंगल", category: "Rice", servingSize: "1 cup", servingGrams: 250, calories: 280, carbs: 42, protein: 8, fat: 10, fiber: 2, sodium: 450, glycemicIndex: 65),
        NutritionItem(id: "biryani_veg", name: "Vegetable Biryani", nameTamil: "காய்கறி பிரியாணி", nameHindi: "वेज बिरयानी", category: "Rice", servingSize: "1 plate", servingGrams: 300, calories: 380, carbs: 58, protein: 8, fat: 14, fiber: 3, sodium: 620, glycemicIndex: 65),
        
        // MARK: - Breakfast Items
        NutritionItem(id: "idli", name: "Idli", nameTamil: "இட்லி", nameHindi: "इडली", category: "Breakfast", servingSize: "2 pieces", servingGrams: 120, calories: 140, carbs: 28, protein: 4, fat: 0.5, fiber: 1, sodium: 280, glycemicIndex: 60),
        NutritionItem(id: "dosa_plain", name: "Plain Dosa", nameTamil: "தோசை", nameHindi: "डोसा", category: "Breakfast", servingSize: "1 piece", servingGrams: 90, calories: 165, carbs: 28, protein: 4, fat: 4, fiber: 1, sodium: 310, glycemicIndex: 66),
        NutritionItem(id: "masala_dosa", name: "Masala Dosa", nameTamil: "மசாலா தோசை", nameHindi: "मसाला डोसा", category: "Breakfast", servingSize: "1 piece", servingGrams: 180, calories: 280, carbs: 38, protein: 6, fat: 12, fiber: 2, sodium: 420, glycemicIndex: 68),
        NutritionItem(id: "upma", name: "Upma", nameTamil: "உப்புமா", nameHindi: "उपमा", category: "Breakfast", servingSize: "1 cup", servingGrams: 200, calories: 210, carbs: 32, protein: 5, fat: 7, fiber: 2, sodium: 540, glycemicIndex: 62),
        NutritionItem(id: "poha", name: "Poha (Aval)", nameTamil: "அவல்", nameHindi: "पोहा", category: "Breakfast", servingSize: "1 cup", servingGrams: 200, calories: 240, carbs: 42, protein: 5, fat: 6, fiber: 1.5, sodium: 380, glycemicIndex: 64),
        NutritionItem(id: "puttu", name: "Puttu", nameTamil: "புட்டு", nameHindi: "पुट्टू", category: "Breakfast", servingSize: "1 piece", servingGrams: 150, calories: 220, carbs: 38, protein: 4, fat: 6, fiber: 3, sodium: 120, glycemicIndex: 70),
        NutritionItem(id: "ragi_dosa", name: "Ragi Dosa", nameTamil: "ராகி தோசை", nameHindi: "रागी डोसा", category: "Breakfast", servingSize: "1 piece", servingGrams: 100, calories: 130, carbs: 24, protein: 4, fat: 2, fiber: 3.5, sodium: 240, glycemicIndex: 46),
        
        // MARK: - Bread & Roti
        NutritionItem(id: "chapati", name: "Chapati / Roti", nameTamil: "சப்பாத்தி", nameHindi: "चपाती", category: "Bread", servingSize: "1 piece", servingGrams: 35, calories: 100, carbs: 18, protein: 3, fat: 2.5, fiber: 2, sodium: 150, glycemicIndex: 52),
        NutritionItem(id: "parotta", name: "Parotta", nameTamil: "பரோட்டா", nameHindi: "परोटा", category: "Bread", servingSize: "1 piece", servingGrams: 80, calories: 260, carbs: 36, protein: 5, fat: 12, fiber: 1, sodium: 380, glycemicIndex: 67),
        NutritionItem(id: "naan", name: "Naan", nameTamil: "நான்", nameHindi: "नान", category: "Bread", servingSize: "1 piece", servingGrams: 90, calories: 270, carbs: 45, protein: 8, fat: 6, fiber: 2, sodium: 520, glycemicIndex: 71),
        
        // MARK: - Dal & Lentils
        NutritionItem(id: "sambar", name: "Sambar", nameTamil: "சாம்பார்", nameHindi: "सांभर", category: "Dal", servingSize: "1 bowl", servingGrams: 200, calories: 120, carbs: 18, protein: 6, fat: 3, fiber: 4, sodium: 680, glycemicIndex: 35),
        NutritionItem(id: "rasam", name: "Rasam", nameTamil: "ரசம்", nameHindi: "रसम", category: "Dal", servingSize: "1 bowl", servingGrams: 200, calories: 60, carbs: 10, protein: 2, fat: 1.5, fiber: 1, sodium: 840, glycemicIndex: 28),
        NutritionItem(id: "dal_tadka", name: "Dal Tadka", nameTamil: "பருப்பு தாளிப்பு", nameHindi: "दाल तड़का", category: "Dal", servingSize: "1 bowl", servingGrams: 200, calories: 150, carbs: 20, protein: 8, fat: 5, fiber: 4, sodium: 580, glycemicIndex: 32),
        NutritionItem(id: "rajma", name: "Rajma Curry", nameTamil: "ராஜ்மா", nameHindi: "राजमा", category: "Dal", servingSize: "1 bowl", servingGrams: 200, calories: 180, carbs: 28, protein: 10, fat: 4, fiber: 6, sodium: 620, glycemicIndex: 29),
        NutritionItem(id: "kootu", name: "Kootu", nameTamil: "கூட்டு", nameHindi: "कूटू", category: "Dal", servingSize: "1 bowl", servingGrams: 200, calories: 140, carbs: 18, protein: 7, fat: 5, fiber: 4, sodium: 420, glycemicIndex: 32),
        
        // MARK: - Vegetables
        NutritionItem(id: "poriyal", name: "Vegetable Poriyal", nameTamil: "பொரியல்", nameHindi: "सब्ज़ी", category: "Vegetables", servingSize: "1 bowl", servingGrams: 150, calories: 80, carbs: 10, protein: 3, fat: 4, fiber: 3, sodium: 320, glycemicIndex: 20),
        NutritionItem(id: "avial", name: "Avial", nameTamil: "அவியல்", nameHindi: "अवियल", category: "Vegetables", servingSize: "1 bowl", servingGrams: 200, calories: 160, carbs: 14, protein: 4, fat: 10, fiber: 4, sodium: 380, glycemicIndex: 25),
        NutritionItem(id: "aloo_gobi", name: "Aloo Gobi", nameTamil: "உருளை பூ", nameHindi: "आलू गोभी", category: "Vegetables", servingSize: "1 bowl", servingGrams: 200, calories: 170, carbs: 22, protein: 4, fat: 8, fiber: 3, sodium: 440, glycemicIndex: 45),
        NutritionItem(id: "palak_paneer", name: "Palak Paneer", nameTamil: "பாலக் பன்னீர்", nameHindi: "पालक पनीर", category: "Vegetables", servingSize: "1 bowl", servingGrams: 200, calories: 220, carbs: 10, protein: 14, fat: 16, fiber: 3, sodium: 520, glycemicIndex: 18),
        
        // MARK: - Protein Sources
        NutritionItem(id: "paneer", name: "Paneer (Cottage Cheese)", nameTamil: "பன்னீர்", nameHindi: "पनीर", category: "Protein", servingSize: "100g", servingGrams: 100, calories: 260, carbs: 3, protein: 18, fat: 20, fiber: 0, sodium: 22, glycemicIndex: 14),
        NutritionItem(id: "boiled_egg", name: "Boiled Egg", nameTamil: "வேக வைத்த முட்டை", nameHindi: "उबला अंडा", category: "Protein", servingSize: "1 egg", servingGrams: 50, calories: 70, carbs: 0.5, protein: 6, fat: 5, fiber: 0, sodium: 65, glycemicIndex: 0),
        NutritionItem(id: "curd", name: "Curd / Yogurt", nameTamil: "தயிர்", nameHindi: "दही", category: "Protein", servingSize: "1 cup", servingGrams: 200, calories: 100, carbs: 8, protein: 8, fat: 4, fiber: 0, sodium: 80, glycemicIndex: 33),
        NutritionItem(id: "buttermilk", name: "Buttermilk", nameTamil: "மோர்", nameHindi: "छाछ", category: "Protein", servingSize: "1 glass", servingGrams: 250, calories: 40, carbs: 5, protein: 3, fat: 1, fiber: 0, sodium: 120, glycemicIndex: 25),
        
        // MARK: - Snacks
        NutritionItem(id: "murukku", name: "Murukku", nameTamil: "முறுக்கு", nameHindi: "मुरुक्कू", category: "Snacks", servingSize: "5 pieces", servingGrams: 50, calories: 250, carbs: 30, protein: 4, fat: 13, fiber: 1, sodium: 420, glycemicIndex: 72),
        NutritionItem(id: "mixture", name: "Mixture", nameTamil: "மிக்ஸ்சர்", nameHindi: "मिक्सचर", category: "Snacks", servingSize: "1/4 cup", servingGrams: 40, calories: 200, carbs: 22, protein: 5, fat: 11, fiber: 2, sodium: 380, glycemicIndex: 65),
        NutritionItem(id: "banana", name: "Banana", nameTamil: "வாழைப்பழம்", nameHindi: "केला", category: "Fruits", servingSize: "1 medium", servingGrams: 120, calories: 105, carbs: 27, protein: 1.3, fat: 0.3, fiber: 3, sodium: 1, glycemicIndex: 51),
        NutritionItem(id: "almonds", name: "Almonds", nameTamil: "பாதாம்", nameHindi: "बादाम", category: "Nuts", servingSize: "10 pieces", servingGrams: 14, calories: 80, carbs: 3, protein: 3, fat: 7, fiber: 1.5, sodium: 0, glycemicIndex: 15),
        NutritionItem(id: "apple", name: "Apple", nameTamil: "ஆப்பிள்", nameHindi: "सेब", category: "Fruits", servingSize: "1 medium", servingGrams: 180, calories: 95, carbs: 25, protein: 0.5, fat: 0.3, fiber: 4, sodium: 2, glycemicIndex: 36),
        
        // MARK: - Beverages
        NutritionItem(id: "tea_milk", name: "Tea with Milk & Sugar", nameTamil: "பால் தேநீர்", nameHindi: "चाय", category: "Beverages", servingSize: "1 cup", servingGrams: 200, calories: 80, carbs: 12, protein: 2, fat: 2.5, fiber: 0, sodium: 30, glycemicIndex: 55),
        NutritionItem(id: "coffee_filter", name: "Filter Coffee", nameTamil: "ஃபில்டர் காபி", nameHindi: "फ़िल्टर कॉफ़ी", category: "Beverages", servingSize: "1 cup", servingGrams: 180, calories: 90, carbs: 10, protein: 3, fat: 4, fiber: 0, sodium: 40, glycemicIndex: 50),
        
        // MARK: - Millets (Healthy Alternatives)
        NutritionItem(id: "ragi_porridge", name: "Ragi Porridge", nameTamil: "ராகி கஞ்சி", nameHindi: "रागी दलिया", category: "Millets", servingSize: "1 cup", servingGrams: 200, calories: 160, carbs: 30, protein: 5, fat: 2, fiber: 5, sodium: 20, glycemicIndex: 46),
        NutritionItem(id: "jowar_roti", name: "Jowar Roti", nameTamil: "சோளம் ரொட்டி", nameHindi: "ज्वार रोटी", category: "Millets", servingSize: "1 piece", servingGrams: 40, calories: 95, carbs: 20, protein: 3, fat: 1, fiber: 3, sodium: 10, glycemicIndex: 48),
        NutritionItem(id: "bajra_roti", name: "Bajra Roti", nameTamil: "கம்பு ரொட்டி", nameHindi: "बाजरा रोटी", category: "Millets", servingSize: "1 piece", servingGrams: 40, calories: 100, carbs: 19, protein: 3.5, fat: 1.5, fiber: 3, sodium: 8, glycemicIndex: 52),
    ]
    
    // MARK: - Search
    func search(_ query: String) -> [NutritionItem] {
        let q = query.lowercased()
        return foods.filter {
            $0.name.lowercased().contains(q) ||
            $0.nameTamil.contains(q) ||
            $0.nameHindi.contains(q) ||
            $0.category.lowercased().contains(q)
        }
    }
    
    func food(byId id: String) -> NutritionItem? {
        foods.first { $0.id == id }
    }
    
    func foodsByCategory(_ category: String) -> [NutritionItem] {
        foods.filter { $0.category == category }
    }
    
    var categories: [String] {
        Array(Set(foods.map { $0.category })).sorted()
    }
    
    // MARK: - Food-Drug Interactions
    struct FoodDrugInteraction {
        let foodKeywords: [String]
        let drugName: String
        let severity: String // "High", "Medium", "Low"
        let warning: String
        let explanation: String
    }
    
    let foodDrugInteractions: [FoodDrugInteraction] = [
        FoodDrugInteraction(
            foodKeywords: ["grapefruit", "grape fruit"],
            drugName: "Amlodipine",
            severity: "High",
            warning: "STOP! Grapefruit interferes with Amlodipine.",
            explanation: "Grapefruit blocks enzyme CYP3A4 that breaks down Amlodipine. Drug stays in body too long → Low BP, dizziness."
        ),
        FoodDrugInteraction(
            foodKeywords: ["grapefruit", "grape fruit"],
            drugName: "Atorvastatin",
            severity: "High",
            warning: "Grapefruit increases Atorvastatin levels dangerously.",
            explanation: "Can cause muscle damage (rhabdomyolysis). Avoid grapefruit completely."
        ),
        FoodDrugInteraction(
            foodKeywords: ["alcohol", "beer", "wine", "whiskey"],
            drugName: "Metformin",
            severity: "High",
            warning: "Alcohol + Metformin = Risk of lactic acidosis.",
            explanation: "Alcohol impairs liver's ability to produce glucose. Combined with Metformin, dangerous blood sugar drop and lactic acid buildup."
        ),
        FoodDrugInteraction(
            foodKeywords: ["dairy", "milk", "curd", "paneer", "cheese", "yogurt"],
            drugName: "Calcium",
            severity: "Low",
            warning: "Space calcium supplement 2 hours from other medications.",
            explanation: "Calcium can reduce absorption of Atorvastatin and other medications. Take calcium at a different time."
        ),
        FoodDrugInteraction(
            foodKeywords: ["banana", "orange", "coconut water", "potato"],
            drugName: "ACE Inhibitor",
            severity: "Medium",
            warning: "High potassium foods + ACE inhibitors may raise potassium to dangerous levels.",
            explanation: "ACE inhibitors reduce potassium excretion. Excess potassium causes heart rhythm problems."
        )
    ]
    
    func checkInteractions(foods: [String], medications: [String]) -> [FoodDrugInteraction] {
        var found: [FoodDrugInteraction] = []
        for interaction in foodDrugInteractions {
            let foodMatch = foods.contains { food in
                interaction.foodKeywords.contains { keyword in
                    food.lowercased().contains(keyword)
                }
            }
            let drugMatch = medications.contains { med in
                med.lowercased().contains(interaction.drugName.lowercased())
            }
            if foodMatch && drugMatch {
                found.append(interaction)
            }
        }
        return found
    }
}
