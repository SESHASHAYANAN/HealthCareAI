import Foundation

// MARK: - Localization Manager
// Dynamic language switching for all UI strings
// Supports: Tamil, Hindi, English, Kannada, Telugu

@Observable
class LocalizationManager: @unchecked Sendable {
    static let shared = LocalizationManager()
    
    var currentLanguage: AppLanguage = .english {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: "seva_language")
        }
    }
    
    private init() {
        if let saved = UserDefaults.standard.string(forKey: "seva_language"),
           let lang = AppLanguage(rawValue: saved) {
            currentLanguage = lang
        }
    }
    
    // MARK: - Localized String Lookup
    func localized(_ key: String) -> String {
        return translations[currentLanguage]?[key] ?? translations[.english]?[key] ?? key
    }
    
    // MARK: - Greeting
    func greeting(name: String) -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        let timeKey: String
        switch hour {
        case 5..<12: timeKey = "good_morning"
        case 12..<17: timeKey = "good_afternoon"
        case 17..<21: timeKey = "good_evening"
        default: timeKey = "good_night"
        }
        return "\(localized(timeKey)), \(name)!"
    }
    
    // MARK: - Locale for TTS
    var ttsLocale: String {
        switch currentLanguage {
        case .tamil: return "ta-IN"
        case .hindi: return "hi-IN"
        case .english: return "en-IN"
        case .kannada: return "kn-IN"
        case .telugu: return "te-IN"
        }
    }
    
    // MARK: - Translation Dictionaries
    private let translations: [AppLanguage: [String: String]] = [
        .english: [
            // Greetings
            "good_morning": "Good morning",
            "good_afternoon": "Good afternoon",
            "good_evening": "Good evening",
            "good_night": "Good night",
            
            // Dashboard
            "dashboard": "Dashboard",
            "todays_summary": "Today's Summary",
            "medication": "Medication",
            "meals": "Meals",
            "steps": "Steps",
            "water": "Water",
            "progress": "Progress",
            "goal_reached": "Goal Reached! 🎉",
            "view_details": "View Details",
            
            // Medications
            "take_now": "Take Now",
            "skip": "Skip",
            "taken": "Taken",
            "pending": "Pending",
            "missed": "Missed",
            "add_medication": "Add Medication",
            "medication_reminder": "Medication Reminder",
            "adherence": "Adherence",
            
            // Meals
            "breakfast": "Breakfast",
            "lunch": "Lunch",
            "dinner": "Dinner",
            "snack": "Snack",
            "log_meal": "Log Meal",
            "default_meal": "Quick Select",
            "custom_meal": "Custom Entry",
            "meal_feedback": "Chef's Tip",
            
            // Activity
            "steps_today": "Steps Today",
            "daily_goal": "Daily Goal",
            "keep_going": "Keep going!",
            "activity": "Activity",
            "exercise": "Exercise",
            
            // Hydration
            "water_intake": "Water Intake",
            "glasses": "glasses",
            "add_water": "Add Water",
            "hydration": "Hydration",
            
            // Health Coach
            "health_coach": "Health Coach",
            "ask_question": "Ask a question...",
            "ai_thinking": "AI is thinking...",
            
            // Leaderboard
            "leaderboard": "Leaderboard",
            "your_rank": "Your Rank",
            "points": "Points",
            
            // General
            "loading": "Loading...",
            "error": "Error",
            "retry": "Retry",
            "cancel": "Cancel",
            "save": "Save",
            "done": "Done",
            "today": "Today",
            "yesterday": "Yesterday",
            "this_week": "This Week",
            "settings": "Settings",
            "language": "Language",
        ],
        
        .tamil: [
            "good_morning": "காலை வணக்கம்",
            "good_afternoon": "மதிய வணக்கம்",
            "good_evening": "மாலை வணக்கம்",
            "good_night": "இரவு வணக்கம்",
            
            "dashboard": "டாஷ்போர்டு",
            "todays_summary": "இன்றைய சுருக்கம்",
            "medication": "மருந்து",
            "meals": "உணவு",
            "steps": "அடிகள்",
            "water": "தண்ணீர்",
            "progress": "முன்னேற்றம்",
            "goal_reached": "இலக்கு எட்டியது! 🎉",
            "view_details": "விவரங்கள் காண",
            
            "take_now": "இப்போது எடு",
            "skip": "தவிர்",
            "taken": "எடுத்தது",
            "pending": "நிலுவை",
            "missed": "தவறவிட்டது",
            "add_medication": "மருந்து சேர்",
            "medication_reminder": "மருந்து நினைவூட்டல்",
            "adherence": "கடைபிடிப்பு",
            
            "breakfast": "காலை உணவு",
            "lunch": "மதிய உணவு",
            "dinner": "இரவு உணவு",
            "snack": "சிற்றுண்டி",
            "log_meal": "உணவு பதிவு",
            "default_meal": "விரைவு தேர்வு",
            "custom_meal": "தனிப்பயன் உள்ளீடு",
            "meal_feedback": "சமையல் ஆலோசனை",
            
            "steps_today": "இன்று அடிகள்",
            "daily_goal": "தினசரி இலக்கு",
            "keep_going": "தொடருங்கள்!",
            "activity": "செயல்பாடு",
            "exercise": "உடற்பயிற்சி",
            
            "water_intake": "தண்ணீர் உட்கொள்ளல்",
            "glasses": "கிளாஸ்",
            "add_water": "தண்ணீர் சேர்",
            "hydration": "நீரேற்றம்",
            
            "health_coach": "ஆரோக்கிய ஆலோசகர்",
            "ask_question": "கேள்வி கேளுங்கள்...",
            "ai_thinking": "AI யோசிக்கிறது...",
            
            "leaderboard": "பட்டியல்",
            "your_rank": "உங்கள் தரவரிசை",
            "points": "புள்ளிகள்",
            
            "loading": "ஏற்றுகிறது...",
            "error": "பிழை",
            "retry": "மீண்டும் முயற்சி",
            "cancel": "ரத்து",
            "save": "சேமி",
            "done": "முடிந்தது",
            "today": "இன்று",
            "yesterday": "நேற்று",
            "this_week": "இந்த வாரம்",
            "settings": "அமைப்புகள்",
            "language": "மொழி",
        ],
        
        .hindi: [
            "good_morning": "सुप्रभात",
            "good_afternoon": "नमस्कार",
            "good_evening": "शुभ संध्या",
            "good_night": "शुभ रात्रि",
            
            "dashboard": "डैशबोर्ड",
            "todays_summary": "आज का सारांश",
            "medication": "दवाई",
            "meals": "भोजन",
            "steps": "कदम",
            "water": "पानी",
            "progress": "प्रगति",
            "goal_reached": "लक्ष्य पूरा! 🎉",
            "view_details": "विवरण देखें",
            
            "take_now": "अभी लें",
            "skip": "छोड़ें",
            "taken": "ली गई",
            "pending": "बाकी",
            "missed": "छूट गई",
            "add_medication": "दवाई जोड़ें",
            "medication_reminder": "दवाई अनुस्मारक",
            "adherence": "पालन",
            
            "breakfast": "नाश्ता",
            "lunch": "दोपहर का भोजन",
            "dinner": "रात का भोजन",
            "snack": "नाश्ता",
            "log_meal": "भोजन दर्ज करें",
            "default_meal": "त्वरित चयन",
            "custom_meal": "कस्टम प्रविष्टि",
            "meal_feedback": "रसोई सुझाव",
            
            "steps_today": "आज के कदम",
            "daily_goal": "दैनिक लक्ष्य",
            "keep_going": "जारी रखें!",
            "activity": "गतिविधि",
            "exercise": "व्यायाम",
            
            "water_intake": "पानी की मात्रा",
            "glasses": "गिलास",
            "add_water": "पानी जोड़ें",
            "hydration": "जलयोजन",
            
            "health_coach": "स्वास्थ्य कोच",
            "ask_question": "सवाल पूछें...",
            "ai_thinking": "AI सोच रहा है...",
            
            "leaderboard": "लीडरबोर्ड",
            "your_rank": "आपकी रैंक",
            "points": "अंक",
            
            "loading": "लोड हो रहा...",
            "error": "त्रुटि",
            "retry": "पुनः प्रयास",
            "cancel": "रद्द",
            "save": "सहेजें",
            "done": "हो गया",
            "today": "आज",
            "yesterday": "कल",
            "this_week": "इस सप्ताह",
            "settings": "सेटिंग्स",
            "language": "भाषा",
        ],
        
        .kannada: [
            "good_morning": "ಶುಭೋದಯ",
            "good_afternoon": "ಶುಭ ಮಧ್ಯಾಹ್ನ",
            "good_evening": "ಶುಭ ಸಂಜೆ",
            "good_night": "ಶುಭ ರಾತ್ರಿ",
            
            "dashboard": "ಡ್ಯಾಶ್‌ಬೋರ್ಡ್",
            "medication": "ಔಷಧ",
            "meals": "ಊಟ",
            "steps": "ಹೆಜ್ಜೆಗಳು",
            "water": "ನೀರು",
            "progress": "ಪ್ರಗತಿ",
            
            "breakfast": "ಬೆಳಗಿನ ಉಪಾಹಾರ",
            "lunch": "ಮಧ್ಯಾಹ್ನದ ಊಟ",
            "dinner": "ರಾತ್ರಿ ಊಟ",
            
            "health_coach": "ಆರೋಗ್ಯ ಕೋಚ್",
            "leaderboard": "ಲೀಡರ್‌ಬೋರ್ಡ್",
            "settings": "ಸೆಟ್ಟಿಂಗ್‌ಗಳು",
            "language": "ಭಾಷೆ",
        ],
        
        .telugu: [
            "good_morning": "శుభోదయం",
            "good_afternoon": "శుభ మధ్యాహ్నం",
            "good_evening": "శుభ సాయంత్రం",
            "good_night": "శుభ రాత్రి",
            
            "dashboard": "డాష్‌బోర్డ్",
            "medication": "మందులు",
            "meals": "భోజనం",
            "steps": "అడుగులు",
            "water": "నీళ్ళు",
            "progress": "పురోగతి",
            
            "breakfast": "అల్పాహారం",
            "lunch": "మధ్యాహ్న భోజనం",
            "dinner": "రాత్రి భోజనం",
            
            "health_coach": "ఆరోగ్య కోచ్",
            "leaderboard": "లీడర్‌బోర్డ్",
            "settings": "సెట్టింగ్‌లు",
            "language": "భాష",
        ],
    ]
}
