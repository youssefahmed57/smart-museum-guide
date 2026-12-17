class AppStrings {
  AppStrings._();

  // ═══════════════════════════════════════
  // عام
  // ═══════════════════════════════════════
  static const String appName        = 'المتحف الذكي';
  static const String appTagline     = 'استكشف الحضارة بطريقة جديدة';
  static const String loading        = 'جاري التحميل...';
  static const String error          = 'حدث خطأ';
  static const String retry          = 'إعادة المحاولة';
  static const String cancel         = 'إلغاء';
  static const String confirm        = 'تأكيد';
  static const String save           = 'حفظ';
  static const String close          = 'إغلاق';
  static const String back           = 'رجوع';
  static const String next           = 'التالي';
  static const String skip           = 'تخطي';
  static const String done           = 'تم';
  static const String search         = 'بحث...';
  static const String noResults      = 'لا توجد نتائج';
  static const String tryAgain       = 'حاول مجدداً';
  static const String viewAll        = 'عرض الكل';
  static const String seeMore        = 'المزيد';
  static const String free           = 'مجاناً';

  // ═══════════════════════════════════════
  // Splash & Onboarding
  // ═══════════════════════════════════════
  static const String splashTagline  = 'رحلتك إلى عمق الحضارة';
  static const String getStarted     = 'ابدأ الآن';

  static const List<Map<String, String>> onboardingData = [
    {
      'title': 'جولات ذكية تفاعلية',
      'subtitle': 'استكشف المتاحف بطريقة سينمائية غامرة تأخذك عبر الزمن',
      'icon': '🏛️',
    },
    {
      'title': 'تقنية NFC المتطورة',
      'subtitle': 'اقترب من القطع الأثرية واكتشف أسرارها لحظياً عبر هاتفك',
      'icon': '📡',
    },
    {
      'title': 'تذاكر رقمية ذكية',
      'subtitle': 'احجز تذكرتك، امسح رمز QR، وادخل بسلاسة تامة',
      'icon': '🎫',
    },
    {
      'title': 'تجربة غامرة داخل المتحف',
      'subtitle': 'خرائط تفاعلية، سرد صوتي، وإرشاد لحظي في كل خطوة',
      'icon': '🗺️',
    },
    {
      'title': 'إنجازات ومكافآت',
      'subtitle': 'اكسب نقاط الخبرة وافتح إنجازات حصرية مع كل اكتشاف',
      'icon': '🏆',
    },
  ];

  // ═══════════════════════════════════════
  // Authentication
  // ═══════════════════════════════════════
  static const String login          = 'تسجيل الدخول';
  static const String register       = 'إنشاء حساب';
  static const String logout         = 'تسجيل الخروج';
  static const String forgotPassword = 'نسيت كلمة المرور؟';
  static const String resetPassword  = 'إعادة تعيين كلمة المرور';
  static const String noAccount      = 'ليس لديك حساب؟';
  static const String haveAccount    = 'لديك حساب بالفعل؟';
  static const String loginNow       = 'سجل دخولك الآن';
  static const String registerNow    = 'أنشئ حساباً الآن';
  static const String fullName       = 'الاسم الكامل';
  static const String email          = 'البريد الإلكتروني';
  static const String phone          = 'رقم الهاتف';
  static const String password       = 'كلمة المرور';
  static const String emailOrPhone   = 'البريد الإلكتروني أو رقم الهاتف';
  static const String enterEmail     = 'أدخل بريدك الإلكتروني';
  static const String enterPhone     = 'أدخل رقم هاتفك';
  static const String enterPassword  = 'أدخل كلمة المرور';
  static const String enterName      = 'أدخل اسمك الكامل';
  static const String loginWelcome   = 'مرحباً بعودتك';
  static const String loginSubtitle  = 'سجل دخولك لمتابعة رحلتك الاستكشافية';
  static const String registerWelcome= 'انضم إلى عالم الاكتشاف';
  static const String registerSubtitle = 'أنشئ حسابك وابدأ رحلتك الآن';

  // ═══════════════════════════════════════
  // Home
  // ═══════════════════════════════════════
  static const String welcome        = 'مرحباً';
  static const String goodMorning    = 'صباح الخير';
  static const String goodEvening    = 'مساء الخير';
  static const String notifications  = 'الإشعارات';
  static const String featuredMuseums= 'متاحف مميزة';
  static const String featuredExhibits='قطع أثرية مختارة';
  static const String suggestedMuseums='متاحف مقترحة لك';
  static const String didYouKnow     = 'هل تعلم؟';
  static const String activeTicket   = 'تذكرتك النشطة';
  static const String quickActions   = 'اختصارات سريعة';
  static const String searchHint     = 'ابحث عن متحف أو قطعة أثرية...';
  static const String exploreNow     = 'استكشف الآن';
  static const String bookTicket     = 'احجز تذكرة';
  static const String scanNfc        = 'مسح NFC';
  static const String startTour      = 'ابدأ جولة';
  static const String myTickets      = 'تذاكري';
  static const String categories     = 'التصنيفات';
  static const String pharaonic      = 'فرعوني';
  static const String islamic        = 'إسلامي';
  static const String roman          = 'روماني';
  static const String coptic         = 'قبطي';

  static const List<String> didYouKnowFacts = [
    'قناع توت عنخ آمون مصنوع من 11 كجم من الذهب الخالص',
    'المتحف المصري يضم أكثر من 120,000 قطعة أثرية نادرة',
    'حجر رشيد هو المفتاح الذي فك شفرة الهيروغليفية المصرية القديمة',
    'تمثال الكاتب الجالس يعود إلى أكثر من 4,500 سنة',
    'مومياء رمسيس الثاني لا تزال محفوظة بشكل مذهل حتى اليوم',
  ];

  // ═══════════════════════════════════════
  // Museums
  // ═══════════════════════════════════════
  static const String museums        = 'المتاحف';
  static const String allMuseums     = 'جميع المتاحف';
  static const String museumDetails  = 'تفاصيل المتحف';
  static const String exhibits       = 'المعروضات';
  static const String openingHours   = 'مواعيد العمل';
  static const String ticketPrices   = 'أسعار التذاكر';
  static const String location       = 'الموقع';
  static const String rating         = 'التقييم';
  static const String reviews        = 'التقييمات';
  static const String services       = 'الخدمات المتاحة';
  static const String bookNow        = 'احجز الآن';
  static const String filterBy       = 'تصفية حسب';
  static const String sortBy         = 'ترتيب حسب';
  static const String nearest        = 'الأقرب';
  static const String highestRated   = 'الأعلى تقييماً';
  static const String mostVisited    = 'الأكثر زيارة';

  // ═══════════════════════════════════════
  // Booking
  // ═══════════════════════════════════════
  static const String booking        = 'الحجز';
  static const String bookingSteps   = 'خطوات الحجز';
  static const String selectDate     = 'اختر التاريخ';
  static const String selectTime     = 'اختر الوقت';
  static const String visitorCount   = 'عدد الزوار';
  static const String ticketType     = 'نوع التذكرة';
  static const String paymentSummary = 'ملخص الدفع';
  static const String generateQr     = 'إنشاء تذكرة QR';
  static const String totalPrice     = 'السعر الإجمالي';
  static const String pricePerPerson = 'السعر للفرد';
  static const String adult          = 'بالغ';
  static const String child          = 'طفل';
  static const String student        = 'طالب';
  static const String bookingSuccess = 'تم الحجز بنجاح!';
  static const String bookingConfirmed='تم تأكيد حجزك';
  static const String myBookings     = 'تذاكري';
  static const String activeTickets  = 'التذاكر النشطة';
  static const String expiredTickets = 'التذاكر المنتهية';
  static const String cancelledTickets='التذاكر الملغاة';
  static const String cancelBooking  = 'إلغاء الحجز';
  static const String viewQr         = 'عرض رمز QR';
  static const String scanQr         = 'مسح رمز QR';
  static const String bookingDate    = 'تاريخ الحجز';
  static const String bookingTime    = 'وقت الحجز';
  static const String adults         = 'بالغون';
  static const String children       = 'أطفال';
  static const String noBookings     = 'لا توجد تذاكر بعد';
  static const String bookFirstTicket= 'احجز تذكرتك الأولى الآن!';

  // ═══════════════════════════════════════
  // Tour
  // ═══════════════════════════════════════
  static const String tourWelcome    = 'مرحباً أيها المستكشف';
  static const String tourSubtitle   = 'رحلتك داخل الحضارة المصرية تبدأ الآن';
  static const String startInteractiveTour = 'ابدأ الجولة التفاعلية';
  static const String tourMap        = 'الخريطة';
  static const String missions       = 'المهام';
  static const String scanner        = 'الماسح';
  static const String rewards        = 'المكافآت';
  static const String tourProgress   = 'تقدم الجولة';
  static const String discovered     = 'مكتشف';
  static const String remaining      = 'متبقي';
  static const String scanExhibit    = 'مسح قطعة أثرية';
  static const String scanNfcHint    = 'اقترب من القطعة الأثرية لمسح NFC';
  static const String nfcDetected    = 'تم اكتشاف قطعة أثرية!';
  static const String xpEarned       = 'نقاط خبرة مكتسبة';
  static const String achievementUnlocked = 'تم فتح إنجاز جديد!';
  static const String missionComplete= 'تمت المهمة!';
  static const String tourComplete   = 'اكتملت الجولة!';
  static const String tourStats      = 'إحصائيات جولتك';
  static const String totalXp        = 'إجمالي نقاط الخبرة';
  static const String timeTaken      = 'الوقت المستغرق';
  static const String itemsDiscovered= 'قطع مكتشفة';
  static const String missionsCompleted='مهام مكتملة';
  static const String audioNarration = 'السرد الصوتي';
  static const String playAudio      = 'تشغيل';
  static const String pauseAudio     = 'إيقاف مؤقت';
  static const String finishTour     = 'إنهاء الجولة';

  static const List<Map<String, dynamic>> missionsList = [
    {
      'id': 'mask_tutankhamun',
      'title': 'اكتشف قناع توت عنخ آمون',
      'description': 'ابحث عن القناع الذهبي الشهير في قاعة الملوك',
      'xp': 100,
      'icon': '👑',
    },
    {
      'id': 'hidden_room',
      'title': 'استكشف الغرفة المخفية',
      'description': 'اكتشف أسرار الغرفة المخفية في الجناح الفرعوني',
      'xp': 150,
      'icon': '🔐',
    },
    {
      'id': 'royal_hall',
      'title': 'اعثر على القاعة الملكية',
      'description': 'تنقل إلى القاعة الملكية واكتشف التماثيل الملكية',
      'xp': 120,
      'icon': '🏛️',
    },
    {
      'id': 'rosetta_stone',
      'title': 'حجر رشيد',
      'description': 'اكتشف الحجر الذي فك أسرار اللغة المصرية القديمة',
      'xp': 80,
      'icon': '🪨',
    },
    {
      'id': 'mummy_hall',
      'title': 'قاعة المومياوات الملكية',
      'description': 'استكشف أعظم مجموعة مومياوات في العالم',
      'xp': 200,
      'icon': '⚰️',
    },
  ];

  // ═══════════════════════════════════════
  // Achievements
  // ═══════════════════════════════════════
  static const String achievements   = 'الإنجازات';
  static const String myAchievements = 'إنجازاتي';
  static const String level          = 'المستوى';
  static const String explorer       = 'مستكشف';
  static const String xpPoints       = 'نقطة خبرة';
  static const String badge          = 'شارة';
  static const String locked         = 'مقفل';
  static const String unlocked       = 'مفتوح';

  static const List<Map<String, dynamic>> achievementsList = [
    {
      'id': 'first_visit',
      'title': 'المستكشف المبتدئ',
      'description': 'قم بزيارة متحفك الأول',
      'xp': 50,
      'icon': '🌟',
      'rarity': 'عادي',
    },
    {
      'id': 'artifact_hunter',
      'title': 'صياد الآثار',
      'description': 'اكتشف 10 قطع أثرية مختلفة',
      'xp': 200,
      'icon': '🏺',
      'rarity': 'نادر',
    },
    {
      'id': 'nfc_master',
      'title': 'خبير NFC',
      'description': 'امسح 5 قطع أثرية عبر NFC',
      'xp': 150,
      'icon': '📡',
      'rarity': 'نادر',
    },
    {
      'id': 'pro_archaeologist',
      'title': 'عالم آثار محترف',
      'description': 'أكمل 3 جولات كاملة',
      'xp': 500,
      'icon': '🎓',
      'rarity': 'أسطوري',
    },
    {
      'id': 'speed_explorer',
      'title': 'المستكشف السريع',
      'description': 'أكمل جولة كاملة في أقل من ساعة',
      'xp': 300,
      'icon': '⚡',
      'rarity': 'نادر جداً',
    },
    {
      'id': 'history_buff',
      'title': 'عاشق التاريخ',
      'description': 'اقرأ وصف 20 قطعة أثرية كاملاً',
      'xp': 250,
      'icon': '📚',
      'rarity': 'نادر',
    },
  ];

  static const List<Map<String, dynamic>> explorerLevels = [
    {'level': 1, 'title': 'مستكشف مبتدئ',    'minXp': 0,    'maxXp': 500},
    {'level': 2, 'title': 'زائر متحمس',       'minXp': 500,  'maxXp': 1200},
    {'level': 3, 'title': 'باحث آثار',        'minXp': 1200, 'maxXp': 2500},
    {'level': 4, 'title': 'صياد الآثار',      'minXp': 2500, 'maxXp': 5000},
    {'level': 5, 'title': 'عالم آثار محترف',  'minXp': 5000, 'maxXp': 999999},
  ];

  // ═══════════════════════════════════════
  // Profile
  // ═══════════════════════════════════════
  static const String profile        = 'الملف الشخصي';
  static const String myProfile      = 'ملفي الشخصي';
  static const String myStats        = 'إحصائياتي';
  static const String toursCount     = 'الجولات';
  static const String visitsCount    = 'الزيارات';
  static const String achievementsCount = 'الإنجازات';
  static const String editProfile    = 'تعديل الملف الشخصي';
  static const String bookingHistory = 'سجل الحجوزات';

  // ═══════════════════════════════════════
  // Settings
  // ═══════════════════════════════════════
  static const String settings       = 'الإعدادات';
  static const String language       = 'اللغة';
  static const String theme          = 'المظهر';
  static const String notifications_ = 'الإشعارات';
  static const String sound         = 'الصوت';
  static const String darkMode       = 'الوضع الداكن';
  static const String arabic         = 'العربية';
  static const String english        = 'الإنجليزية';
  static const String help           = 'المساعدة';
  static const String faq            = 'الأسئلة الشائعة';
  static const String support        = 'الدعم الفني';
  static const String privacyPolicy  = 'سياسة الخصوصية';
  static const String termsOfService = 'شروط الخدمة';
  static const String appVersion     = 'إصدار التطبيق';
  static const String aboutApp       = 'عن التطبيق';

  // ═══════════════════════════════════════
  // Navigation
  // ═══════════════════════════════════════
  static const String navHome        = 'الرئيسية';
  static const String navMuseums     = 'المتاحف';
  static const String navTickets     = 'التذاكر';
  static const String navProfile     = 'حسابي';

  // ═══════════════════════════════════════
  // Errors & Messages
  // ═══════════════════════════════════════
  static const String networkError   = 'تعذر الاتصال بالخادم';
  static const String sessionExpired = 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجدداً';
  static const String loginRequired  = 'يجب تسجيل الدخول أولاً';
  static const String fieldRequired  = 'هذا الحقل مطلوب';
  static const String invalidEmail   = 'البريد الإلكتروني غير صحيح';
  static const String invalidPhone   = 'رقم الهاتف غير صحيح';
  static const String successLogin   = 'تم تسجيل الدخول بنجاح!';
  static const String successRegister= 'تم إنشاء الحساب بنجاح!';
  static const String successLogout  = 'تم تسجيل الخروج';
}
