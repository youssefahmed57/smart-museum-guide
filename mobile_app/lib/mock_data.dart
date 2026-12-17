
import 'models.dart';

final List<Museum> museums = [
  // --- GIZA ---
  Museum(
    id: 'gem',
    name: LocalizedString(ar: 'المتحف المصري الكبير', en: 'The Grand Egyptian Museum'),
    description: LocalizedString(
      ar: 'أكبر متحف أثري في العالم مخصص لحضارة واحدة. يضم المجموعة الكاملة لكنوز توت عنخ آمون.',
      en: 'The largest archaeological museum in the world dedicated to a single civilization. Houses the full Tutankhamun collection.',
    ),
    imageUrl: 'assets/images/museum_gem.png',
    region: Governorate.giza,
    type: MuseumType.museum,
    location: LocationInfo(
      address: LocalizedString(ar: 'ميدان الرماية، الجيزة', en: 'Remaya Square, Giza'),
      googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=Grand+Egyptian+Museum',
    ),
    price: PriceInfo(adult: 300, student: 150, currency: LocalizedString(ar: 'ج.م', en: 'EGP')),
    rating: 4.9,
    openingHours: '09:00 AM - 05:00 PM',
    features: ['wifi', 'cafe', 'parking', 'audioGuide'],
  ),
  Museum(
    id: 'pyramids',
    name: LocalizedString(ar: 'أهرامات الجيزة وأبو الهول', en: 'Giza Pyramids & Sphinx'),
    description: LocalizedString(
      ar: 'إحدى عجائب الدنيا السبع القديمة. تضم الهرم الأكبر (خوفو)، خفرع، منقرع، وتمثال أبو الهول العظيم.',
      en: 'One of the Seven Wonders of the Ancient World. Includes the Great Pyramid (Khufu), Khafre, Menkaure, and the Great Sphinx.',
    ),
    imageUrl: 'assets/images/museum_gem.png', // Placeholder for Pyramids
    region: Governorate.giza,
    type: MuseumType.historicalSite,
    location: LocationInfo(
      address: LocalizedString(ar: 'هضبة الجيزة', en: 'Giza Plateau'),
      googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=Giza+Pyramids',
    ),
    price: PriceInfo(adult: 540, student: 270, currency: LocalizedString(ar: 'ج.م', en: 'EGP')),
    rating: 5.0,
    openingHours: '07:00 AM - 05:00 PM',
    features: ['parking', 'cafe'],
  ),
  // --- CAIRO ---
  Museum(
    id: 'tahrir',
    name: LocalizedString(ar: 'المتحف المصري بالتحرير', en: 'The Egyptian Museum'),
    description: LocalizedString(
      ar: 'أقدم متحف أثري في الشرق الأوسط، يضم أكبر مجموعة من الآثار المصرية القديمة.',
      en: 'The oldest archaeological museum in the Middle East, housing the largest collection of Pharaonic antiquities.',
    ),
    imageUrl: 'assets/images/museum_gem.png', // Placeholder
    region: Governorate.cairo,
    type: MuseumType.museum,
    location: LocationInfo(
      address: LocalizedString(ar: 'ميدان التحرير، القاهرة', en: 'Tahrir Square, Cairo'),
      googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=The+Egyptian+Museum+Tahrir',
    ),
    price: PriceInfo(adult: 300, student: 150, currency: LocalizedString(ar: 'ج.م', en: 'EGP')),
    rating: 4.7,
    openingHours: '09:00 AM - 05:00 PM',
    features: ['audioGuide', 'cafe'],
  ),
  Museum(
    id: 'nmec',
    name: LocalizedString(ar: 'متحف الحضارة (NMEC)', en: 'NMEC'),
    description: LocalizedString(
      ar: 'يعرض رحلة التاريخ المصري عبر العصور، ويضم قاعة المومياوات الملكية.',
      en: 'Showcases the journey of Egyptian history through ages, features the Royal Mummies Hall.',
    ),
    imageUrl: 'assets/images/museum_gem.png', // Placeholder
    region: Governorate.cairo,
    type: MuseumType.museum,
    location: LocationInfo(
      address: LocalizedString(ar: 'الفسطاط، مصر القديمة', en: 'Fustat, Old Cairo'),
      googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=NMEC',
    ),
    price: PriceInfo(adult: 200, student: 100, currency: LocalizedString(ar: 'ج.م', en: 'EGP')),
    rating: 4.8,
    openingHours: '09:00 AM - 05:00 PM',
    features: ['wifi', 'cafe', 'parking'],
  ),
  Museum(
    id: 'citadel',
    name: LocalizedString(ar: 'قلعة صلاح الدين', en: 'Saladin Citadel'),
    description: LocalizedString(
      ar: 'حصن تاريخي إسلامي يضم مسجد محمد علي ومتاحف حربية، ويوفر إطلالة بانورامية على القاهرة.',
      en: 'A medieval Islamic fortification containing the Mosque of Muhammad Ali and military museums, offering panoramic views of Cairo.',
    ),
    imageUrl: 'assets/images/museum_gem.png', // Placeholder
    region: Governorate.cairo,
    type: MuseumType.historicalSite,
    location: LocationInfo(
      address: LocalizedString(ar: 'الخليفة، القاهرة', en: 'Al Khalifa, Cairo'),
      googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=Saladin+Citadel',
    ),
    price: PriceInfo(adult: 450, student: 230, currency: LocalizedString(ar: 'ج.م', en: 'EGP')),
    rating: 4.6,
    openingHours: '08:00 AM - 04:30 PM',
    features: ['cafe', 'parking'],
  ),
  Museum(
    id: 'islamic-art',
    name: LocalizedString(ar: 'متحف الفن الإسلامي', en: 'Museum of Islamic Art'),
    description: LocalizedString(
      ar: 'أكبر متحف للفن الإسلامي في العالم، يضم مقتنيات نادرة من العصور الأموية والعباسية والعثمانية.',
      en: 'The largest museum of Islamic art in the world, holding rare artifacts from Umayyad, Abbasid, and Ottoman eras.',
    ),
    imageUrl: 'assets/images/museum_gem.png', // Placeholder
    region: Governorate.cairo,
    type: MuseumType.museum,
    location: LocationInfo(
      address: LocalizedString(ar: 'باب الخلق، القاهرة', en: 'Bab Al-Khalq, Cairo'),
      googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=Museum+of+Islamic+Art+Cairo',
    ),
    price: PriceInfo(adult: 270, student: 140, currency: LocalizedString(ar: 'ج.م', en: 'EGP')),
    rating: 4.7,
    openingHours: '09:00 AM - 05:00 PM',
    features: ['audioGuide'],
  ),
  // --- LUXOR ---
  Museum(
    id: 'karnak',
    name: LocalizedString(ar: 'معبد الكرنك', en: 'Karnak Temple Complex'),
    description: LocalizedString(
      ar: 'أكبر دار للعبادة تم بناؤها على وجه الأرض. يضم طريق الكباش والبحيرة المقدسة وصالة الأعمدة الكبرى.',
      en: 'The largest religious building ever made. Features the Avenue of Sphinxes, Sacred Lake, and the Great Hypostyle Hall.',
    ),
    imageUrl: 'assets/images/museum_luxor.png',
    region: Governorate.luxor,
    type: MuseumType.temple,
    location: LocationInfo(
      address: LocalizedString(ar: 'الكرنك، الأقصر', en: 'Karnak, Luxor'),
      googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=Karnak+Temple',
    ),
    price: PriceInfo(adult: 450, student: 230, currency: LocalizedString(ar: 'ج.م', en: 'EGP')),
    rating: 4.9,
    openingHours: '06:00 AM - 05:30 PM',
    features: ['audioGuide', 'cafe'],
  ),
  Museum(
    id: 'luxor-temple',
    name: LocalizedString(ar: 'معبد الأقصر', en: 'Luxor Temple'),
    description: LocalizedString(
      ar: 'معبد مصري قديم يقع على الضفة الشرقية لنهر النيل، شيده أمنحتب الثالث وأكمله رمسيس الثاني.',
      en: 'Large Ancient Egyptian temple complex located on the east bank of the Nile River, constructed by Amenhotep III and Ramses II.',
    ),
    imageUrl: 'assets/images/museum_luxor.png',
    region: Governorate.luxor,
    type: MuseumType.temple,
    location: LocationInfo(
      address: LocalizedString(ar: 'كورنيش النيل، الأقصر', en: 'Corniche el-Nile, Luxor'),
      googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=Luxor+Temple',
    ),
    price: PriceInfo(adult: 400, student: 200, currency: LocalizedString(ar: 'ج.م', en: 'EGP')),
    rating: 4.8,
    openingHours: '06:00 AM - 08:00 PM',
    features: ['audioGuide'],
  ),
  Museum(
    id: 'valley-kings',
    name: LocalizedString(ar: 'وادي الملوك', en: 'Valley of the Kings'),
    description: LocalizedString(
      ar: 'المكان الذي دُفن فيه ملوك الدولة الحديثة، بما في ذلك توت عنخ آمون ورمسيس العظيم.',
      en: 'The burial site of the New Kingdom pharaohs, including Tutankhamun and Ramses the Great.',
    ),
    imageUrl: 'assets/images/museum_luxor.png', // Placeholder
    region: Governorate.luxor,
    type: MuseumType.historicalSite,
    location: LocationInfo(
      address: LocalizedString(ar: 'البر الغربي، الأقصر', en: 'West Bank, Luxor'),
      googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=Valley+of+the+Kings',
    ),
    price: PriceInfo(adult: 600, student: 300, currency: LocalizedString(ar: 'ج.م', en: 'EGP')),
    rating: 5.0,
    openingHours: '06:00 AM - 05:00 PM',
    features: ['parking', 'cafe'],
  ),
  // --- ASWAN ---
  Museum(
    id: 'philae',
    name: LocalizedString(ar: 'معبد فيلة', en: 'Philae Temple'),
    description: LocalizedString(
      ar: 'معبد مخصص للإلهة إيزيس، تم نقله من موقعه الأصلي إلى جزيرة أجيليكا لحمايته من الفيضان.',
      en: 'Temple dedicated to the goddess Isis, relocated to Agilkia Island to save it from flooding.',
    ),
    imageUrl: 'assets/images/museum_luxor.png', // Placeholder
    region: Governorate.aswan,
    type: MuseumType.temple,
    location: LocationInfo(
      address: LocalizedString(ar: 'جزيرة أجيليكا، أسوان', en: 'Agilkia Island, Aswan'),
      googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=Philae+Temple',
    ),
    price: PriceInfo(adult: 450, student: 230, currency: LocalizedString(ar: 'ج.م', en: 'EGP')),
    rating: 4.8,
    openingHours: '07:00 AM - 04:00 PM',
    features: ['cafe'],
  ),
  Museum(
    id: 'abu-simbel',
    name: LocalizedString(ar: 'معبدا أبو سمبل', en: 'Abu Simbel Temples'),
    description: LocalizedString(
      ar: 'معبدان صخريان ضخمان للملك رمسيس الثاني والملكة نفرتاري، يشتهران بظاهرة تعامد الشمس.',
      en: 'Two massive rock-cut temples of Ramses II and Queen Nefertari, famous for the sun alignment phenomenon.',
    ),
    imageUrl: 'assets/images/museum_luxor.png', // Placeholder
    region: Governorate.aswan,
    type: MuseumType.temple,
    location: LocationInfo(
      address: LocalizedString(ar: 'أبو سمبل، أسوان', en: 'Abu Simbel, Aswan'),
      googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=Abu+Simbel',
    ),
    price: PriceInfo(adult: 615, student: 310, currency: LocalizedString(ar: 'ج.م', en: 'EGP')),
    rating: 5.0,
    openingHours: '05:00 AM - 06:00 PM',
    features: ['parking', 'cafe'],
  ),
  Museum(
    id: 'nubian-museum',
    name: LocalizedString(ar: 'متحف النوبة', en: 'Nubian Museum'),
    description: LocalizedString(
      ar: 'يستعرض تاريخ وآثار وثقافة بلاد النوبة من عصور ما قبل التاريخ حتى يومنا هذا.',
      en: 'Showcases the history, art, and culture of Nubia from prehistoric times to the present day.',
    ),
    imageUrl: 'assets/images/museum_luxor.png', // Placeholder
    region: Governorate.aswan,
    type: MuseumType.museum,
    location: LocationInfo(
      address: LocalizedString(ar: 'أسوان', en: 'Aswan'),
      googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=Nubian+Museum',
    ),
    price: PriceInfo(adult: 300, student: 150, currency: LocalizedString(ar: 'ج.م', en: 'EGP')),
    rating: 4.7,
    openingHours: '09:00 AM - 05:00 PM',
    features: ['wifi', 'cafe'],
  ),
  // --- ALEXANDRIA ---
  Museum(
    id: 'alex-national',
    name: LocalizedString(ar: 'متحف الإسكندرية القومي', en: 'Alexandria National Museum'),
    description: LocalizedString(
      ar: 'يضم أكثر من 1800 قطعة أثرية تروي تاريخ الإسكندرية عبر العصور الفرعونية واليونانية والرومانية والإسلامية.',
      en: 'Contains over 1,800 artifacts narrating the history of Alexandria through Pharaonic, Greek, Roman, and Islamic eras.',
    ),
    imageUrl: 'assets/images/museum_gem.png', // Placeholder
    region: Governorate.alexandria,
    type: MuseumType.museum,
    location: LocationInfo(
      address: LocalizedString(ar: 'طريق الحرية، الإسكندرية', en: 'El Horreya Road, Alexandria'),
      googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=Alexandria+National+Museum',
    ),
    price: PriceInfo(adult: 150, student: 75, currency: LocalizedString(ar: 'ج.م', en: 'EGP')),
    rating: 4.5,
    openingHours: '09:00 AM - 04:30 PM',
    features: ['cafe'],
  ),
  Museum(
    id: 'qaitbay',
    name: LocalizedString(ar: 'قلعة قايتباي', en: 'Citadel of Qaitbay'),
    description: LocalizedString(
      ar: 'حصن دفاعي من القرن الخامس عشر يقع على ساحل البحر المتوسط، بُني في موقع منارة الإسكندرية القديمة.',
      en: 'A 15th-century defensive fortress located on the Mediterranean coast, built upon the site of the ancient Lighthouse of Alexandria.',
    ),
    imageUrl: 'assets/images/museum_gem.png', // Placeholder
    region: Governorate.alexandria,
    type: MuseumType.historicalSite,
    location: LocationInfo(
      address: LocalizedString(ar: 'الأنفوشي، الإسكندرية', en: 'El Anfoushi, Alexandria'),
      googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=Citadel+of+Qaitbay',
    ),
    price: PriceInfo(adult: 150, student: 75, currency: LocalizedString(ar: 'ج.م', en: 'EGP')),
    rating: 4.7,
    openingHours: '09:00 AM - 05:00 PM',
    features: ['cafe'],
  ),
];

final List<Artifact> artifacts = [
  // --- TAHRIR MUSEUM ---
  Artifact(
    id: 'tut-mask',
    museumId: 'tahrir',
    name: LocalizedString(ar: 'قناع توت عنخ آمون', en: 'Mask of Tutankhamun'),
    description: LocalizedString(
      ar: 'قناع الموت للفرعون توت عنخ آمون، مصنوع من الذهب الخالص والأحجار الكريمة.',
      en: 'The gold death mask of Pharaoh Tutankhamun, composed of solid gold and semi-precious stones.',
    ),
    images: ['assets/images/museum_gem.png'], // Placeholder
    category: ArtifactCategory.pharaonic,
    history: LocalizedString(
      ar: 'اكتشفه هوارد كارتر عام 1925 في مقبرة الملك بوادي الملوك.',
      en: 'Discovered by Howard Carter in 1925 in the King\'s tomb in the Valley of the Kings.',
    ),
    quiz: Quiz(
      question: LocalizedString(ar: 'من هو مكتشف مقبرة توت عنخ آمون؟', en: 'Who discovered Tutankhamun\'s tomb?'),
      optionsAr: ['زاهي حواس', 'هوارد كارتر', 'شامبليون'],
      optionsEn: ['Zahi Hawass', 'Howard Carter', 'Champollion'],
      correctIndex: 1,
    ),
  ),
  Artifact(
    id: 'narmer-palette',
    museumId: 'tahrir',
    name: LocalizedString(ar: 'لوحة نارمر', en: 'Narmer Palette'),
    description: LocalizedString(
      ar: 'لوحة تصور الملك نارمر وهو يوحد مصر العليا والسفلى. تُعتبر "الوثيقة الأولى" في التاريخ.',
      en: 'Depicts King Narmer uniting Upper and Lower Egypt. Often called the "first historical document".',
    ),
    images: ['assets/images/museum_gem.png'], // Placeholder
    category: ArtifactCategory.pharaonic,
    quiz: Quiz(
      question: LocalizedString(ar: 'ما هو الحدث التاريخي الذي تصور لوحة نارمر؟', en: 'What historical event does the Narmer Palette depict?'),
      optionsAr: ['بناء الأهرامات', 'توحيد القطرين', 'معركة قادش'],
      optionsEn: ['Building the Pyramids', 'Unification of Upper and Lower Egypt', 'Battle of Kadesh'],
      correctIndex: 1,
    ),
  ),
  // --- GEM ---
  Artifact(
    id: 'ramses-colossus',
    museumId: 'gem',
    name: LocalizedString(ar: 'تمثال رمسيس الثاني', en: 'Colossus of Ramses II'),
    description: LocalizedString(
      ar: 'تمثال ضخم يبلغ عمره 3200 عام، يقف شامخاً في البهو العظيم للمتحف.',
      en: 'A 3,200-year-old colossal statue standing in the Grand Hall.',
    ),
    images: ['assets/images/museum_gem.png'], // Placeholder
    category: ArtifactCategory.pharaonic,
    quiz: Quiz(
      question: LocalizedString(ar: 'أين كان يقع هذا التمثال قبل نقله للمتحف؟', en: 'Where was this statue located before?'),
      optionsAr: ['الأقصر', 'ميدان رمسيس', 'الإسكندرية'],
      optionsEn: ['Luxor', 'Ramses Square', 'Alexandria'],
      correctIndex: 1,
    ),
  ),
  Artifact(
    id: 'khufu-ship',
    museumId: 'gem',
    name: LocalizedString(ar: 'مركب الشمس', en: 'Khufu Solar Ship'),
    description: LocalizedString(
      ar: 'أقدم وأكبر سفينة خشبية محفوظة في العالم، صُنعت لنقل الملك خوفو في رحلته للعالم الآخر.',
      en: 'The oldest and largest preserved wooden ship in the world, built for King Khufu.',
    ),
    images: ['assets/images/museum_gem.png'], // Placeholder
    category: ArtifactCategory.pharaonic,
    quiz: Quiz(
      question: LocalizedString(ar: 'من هو الملك صاحب هذه السفينة؟', en: 'Who is the owner of this ship?'),
      optionsAr: ['خفرع', 'خوفو', 'توت عنخ آمون'],
      optionsEn: ['Khafre', 'Khufu', 'Tutankhamun'],
      correctIndex: 1,
    ),
  ),
  // --- NMEC ---
  Artifact(
    id: 'royal-mummies',
    museumId: 'nmec',
    name: LocalizedString(ar: 'المومياوات الملكية', en: 'Royal Mummies'),
    description: LocalizedString(
      ar: 'قاعة مهيبة تضم جثامين 22 ملكاً وملكة من أعظم حكام مصر.',
      en: 'A majestic hall housing the bodies of 22 kings and queens of Egypt.',
    ),
    images: ['assets/images/museum_gem.png'], // Placeholder
    category: ArtifactCategory.pharaonic,
    quiz: Quiz(
      question: LocalizedString(ar: 'كم عدد المومياوات الملكية التي تم نقلها في الموكب الذهبي؟', en: 'How many Royal Mummies were transferred in the Golden Parade?'),
      optionsAr: ['18', '20', '22'],
      optionsEn: ['18', '20', '22'],
      correctIndex: 2,
    ),
  ),
  Artifact(
    id: 'kiswah',
    museumId: 'nmec',
    name: LocalizedString(ar: 'كسوة الكعبة المشرفة', en: 'Kaaba Kiswah'),
    description: LocalizedString(
      ar: 'جزء نادر من كسوة الكعبة التي كانت تُصنع في مصر وتُرسل إلى مكة.',
      en: 'A rare piece of the Kiswah (Kaaba cover) which used to be manufactured in Egypt.',
    ),
    images: ['assets/images/museum_gem.png'], // Placeholder
    category: ArtifactCategory.islamic,
    quiz: Quiz(
      question: LocalizedString(ar: 'أين كانت تُصنع كسوة الكعبة قديماً؟', en: 'Where was the Kiswah made in the past?'),
      optionsAr: ['مكة', 'القاهرة', 'دمشق'],
      optionsEn: ['Mecca', 'Cairo', 'Damascus'],
      correctIndex: 1,
    ),
  ),
  // --- KARNAK ---
  Artifact(
    id: 'hypostyle-hall',
    museumId: 'karnak',
    name: LocalizedString(ar: 'صالة الأعمدة الكبرى', en: 'Great Hypostyle Hall'),
    description: LocalizedString(
      ar: 'غابة من الأعمدة الحجرية الضخمة (134 عموداً) مزينة بنقوش فرعونية مذهلة.',
      en: 'A forest of 134 massive stone columns decorated with stunning Pharaonic reliefs.',
    ),
    images: ['assets/images/museum_luxor.png'], // Placeholder
    category: ArtifactCategory.pharaonic,
    quiz: Quiz(
      question: LocalizedString(ar: 'كم عدد الأعمدة في الصالة الكبرى؟', en: 'How many columns are in the Great Hall?'),
      optionsAr: ['100', '134', '150'],
      optionsEn: ['100', '134', '150'],
      correctIndex: 1,
    ),
  ),
];

final User mockUser = User(
  id: 'u1',
  name: 'Youssef Ahmed',
  email: 'youssef@example.com',
  password: 'password123',
  phoneNumber: '+20 100 000 0000',
  tickets: [
    Ticket(
      id: 'T-1001',
      userId: 'u1',
      museumId: 'gem',
      museumName: LocalizedString(ar: 'المتحف المصري الكبير', en: 'The Grand Egyptian Museum'),
      date: DateTime.now(),
      status: TicketStatus.active,
      qrCodeData: 'GEM-T1001-VALID',
    ),
  ],
  favorites: ['tut-mask', 'ramses-colossus'],
  visitHistory: ['royal-mummies'],
  reviews: [],
  points: 120,
  level: 'Explorer',
  joinedDate: DateTime(2023, 1, 15),
);

// Map for quick translations of UI terms
final Map<String, LocalizedString> translations = {
  'welcome': LocalizedString(ar: 'مرحباً بك في المرشد الذكي', en: 'Welcome to Smart Guide'),
  'startTour': LocalizedString(ar: 'ابدأ الجولة', en: 'Start Tour'),
  'scanning': LocalizedString(ar: 'جاري البحث عن قطع أثرية...', en: 'Scanning for artifacts...'),
  'found': LocalizedString(ar: 'تم العثور على قطعة!', en: 'Artifact Found!'),
  'viewDetails': LocalizedString(ar: 'عرض التفاصيل', en: 'View Details'),
  'images': LocalizedString(ar: 'الصور', en: 'Gallery'),
  'video': LocalizedString(ar: 'فيديو', en: 'Video'),
  'askAI': LocalizedString(ar: 'اسأل المرشد الذكي', en: 'Ask AI Guide'),
  'chatPlaceholder': LocalizedString(ar: 'اكتب سؤالك هنا...', en: 'Type your question here...'),
  'home': LocalizedString(ar: 'الرئيسية', en: 'Home'),
  'museums': LocalizedString(ar: 'المتاحف', en: 'Museums'),
  'scan': LocalizedString(ar: 'بحث', en: 'Scan'),
  'settings': LocalizedString(ar: 'الإعدادات', en: 'Settings'),
  'profile': LocalizedString(ar: 'حسابي', en: 'Profile'),
  'selectLanguage': LocalizedString(ar: 'اختر اللغة', en: 'Select Language'),
  'about': LocalizedString(ar: 'عن التطبيق', en: 'About'),
  'login': LocalizedString(ar: 'تسجيل الدخول', en: 'Login'),
  'register': LocalizedString(ar: 'إنشاء حساب جديد', en: 'Create Account'),
  'email': LocalizedString(ar: 'البريد الإلكتروني', en: 'Email Address'),
  'password': LocalizedString(ar: 'كلمة المرور', en: 'Password'),
  'name': LocalizedString(ar: 'الاسم الكامل', en: 'Full Name'),
  'dontHaveAccount': LocalizedString(ar: 'ليس لديك حساب؟', en: 'Don\'t have an account?'),
  'alreadyHaveAccount': LocalizedString(ar: 'لديك حساب بالفعل؟', en: 'Already have an account?'),
  'loginSuccess': LocalizedString(ar: 'تم التسجيل بنجاح', en: 'Login Successful'),
  'forgotPassword': LocalizedString(ar: 'نسيت كلمة المرور؟', en: 'Forgot Password?'),
  'resetPasswordTitle': LocalizedString(ar: 'استعادة كلمة المرور', en: 'Reset Password'),
  'enterEmailDesc': LocalizedString(ar: 'أدخل بريدك الإلكتروني لاستلام رمز التحقق.', en: 'Enter your email to receive a verification code.'),
  'sendCode': LocalizedString(ar: 'إرسال الرمز', en: 'Send Code'),
  'enterCode': LocalizedString(ar: 'أدخل رمز التحقق', en: 'Enter Verification Code'),
  'verify': LocalizedString(ar: 'تحقق', en: 'Verify'),
  'setNewPassword': LocalizedString(ar: 'تعيين كلمة المرور الجديدة', en: 'Set New Password'),
  'resetSuccess': LocalizedString(ar: 'تم تغيير كلمة المرور بنجاح!', en: 'Password reset successfully!'),
  'invalidEmail': LocalizedString(ar: 'البريد الإلكتروني غير مسجل.', en: 'Email not found.'),
  'invalidCode': LocalizedString(ar: 'رمز غير صحيح.', en: 'Invalid code.'),
  'myTicket': LocalizedString(ar: 'تذكرتي', en: 'My Ticket'),
  'favorites': LocalizedString(ar: 'المفضلة', en: 'Favorites'),
  'history': LocalizedString(ar: 'سجل الزيارات', en: 'Visit History'),
  'categories': LocalizedString(ar: 'الأقسام', en: 'Categories'),
  'planVisit': LocalizedString(ar: 'خطط زيارتك', en: 'Plan Your Visit'),
  'featured': LocalizedString(ar: 'قطع مميزة', en: 'Featured'),
  'logout': LocalizedString(ar: 'تسجيل الخروج', en: 'Logout'),
  'location': LocalizedString(ar: 'الموقع', en: 'Location'),
  'getDirections': LocalizedString(ar: 'الاتجاهات', en: 'Get Directions'),
  'ticketPrice': LocalizedString(ar: 'أسعار التذاكر', en: 'Ticket Prices'),
  'adult': LocalizedString(ar: 'بالغ', en: 'Adult'),
  'student': LocalizedString(ar: 'طالب', en: 'Student'),
  'bookNow': LocalizedString(ar: 'احجز الآن', en: 'Book Ticket'),
  'openNow': LocalizedString(ar: 'مفتوح الآن', en: 'Open Now'),
  'amenities': LocalizedString(ar: 'الخدمات المتاحة', en: 'Amenities'),
  'highlights': LocalizedString(ar: 'أبرز المعروضات', en: 'Highlights'),
  'agentTitle': LocalizedString(ar: 'مساعد المتحف الذكي', en: 'Smart Museum Assistant'),
  'agentGreeting': LocalizedString(ar: 'مرحباً! أنا دليلك الذكي. يمكنني مساعدتك في تخطيط زيارتك أو الإجابة على أسئلتك عن التاريخ المصري.', en: 'Hello! I am your smart guide. I can help plan your visit or answer questions about Egyptian history.'),
  'planner': LocalizedString(ar: 'مخطط الزيارة', en: 'Trip Planner'),
  'createPlan': LocalizedString(ar: 'أنشئ خطة زيارتك', en: 'Create Your Itinerary'),
  'selectGovernorate': LocalizedString(ar: 'اختر المحافظة', en: 'Select Governorate'),
  'timeAvailable': LocalizedString(ar: 'الوقت المتاح', en: 'Time Available'),
  'interests': LocalizedString(ar: 'الاهتمامات', en: 'Interests'),
  'generatePlan': LocalizedString(ar: 'إنشاء الخطة', en: 'Generate Plan'),
  'yourPlan': LocalizedString(ar: 'خطتك المقترحة', en: 'Your Itinerary'),
  'quiz': LocalizedString(ar: 'اختبار معلومات', en: 'Quiz'),
  'takeQuiz': LocalizedString(ar: 'ابدأ الاختبار', en: 'Take Quiz'),
  'correct': LocalizedString(ar: 'إجابة صحيحة! +10 نقاط', en: 'Correct! +10 Points'),
  'wrong': LocalizedString(ar: 'إجابة خاطئة، حاول مرة أخرى', en: 'Wrong answer, try again'),
  'level': LocalizedString(ar: 'المستوى', en: 'Level'),
  'points': LocalizedString(ar: 'النقاط', en: 'Points'),
  'novice': LocalizedString(ar: 'مبتدئ', en: 'Novice'),
  'explorer': LocalizedString(ar: 'مستكشف', en: 'Explorer'),
  'historian': LocalizedString(ar: 'عالم مصريات', en: 'Historian'),
  'all': LocalizedString(ar: 'الكل', en: 'All'),
  'cairo': LocalizedString(ar: 'القاهرة', en: 'Cairo'),
  'giza': LocalizedString(ar: 'الجيزة', en: 'Giza'),
  'luxor': LocalizedString(ar: 'الأقصر', en: 'Luxor'),
  'aswan': LocalizedString(ar: 'أسوان', en: 'Aswan'),
  'alexandria': LocalizedString(ar: 'الإسكندرية', en: 'Alexandria'),
  'personalInfo': LocalizedString(ar: 'المعلومات الشخصية', en: 'Personal Info'),
  'phone': LocalizedString(ar: 'رقم الهاتف', en: 'Phone Number'),
  'changePassword': LocalizedString(ar: 'تغيير كلمة المرور', en: 'Change Password'),
  'currentPassword': LocalizedString(ar: 'كلمة المرور الحالية', en: 'Current Password'),
  'newPassword': LocalizedString(ar: 'كلمة المرور الجديدة', en: 'New Password'),
  'confirmPassword': LocalizedString(ar: 'تأكيد كلمة المرور', en: 'Confirm Password'),
  'saveChanges': LocalizedString(ar: 'حفظ التغييرات', en: 'Save Changes'),
  'accountSecurity': LocalizedString(ar: 'أمان الحساب', en: 'Account Security'),
};
