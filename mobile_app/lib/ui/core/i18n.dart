class ChennaiHotspot {
  const ChennaiHotspot({
    required this.id,
    required this.nameEn,
    required this.nameTa,
    required this.lat,
    required this.lng,
  });

  final String id;
  final String nameEn;
  final String nameTa;
  final double lat;
  final double lng;
}

const List<ChennaiHotspot> chennaiHotspots = [
  ChennaiHotspot(
    id: 'guindy',
    nameEn: 'Guindy / Kathipara Junction',
    nameTa: 'கிண்டி / கத்திப்பாரா சந்திப்பு',
    lat: 13.0067,
    lng: 80.2086,
  ),
  ChennaiHotspot(
    id: 'omr',
    nameEn: 'OMR Sholinganallur Junction',
    nameTa: 'OMR சோழிங்கநல்லூர் சந்திப்பு',
    lat: 12.9010,
    lng: 80.2279,
  ),
  ChennaiHotspot(
    id: 'gst_tambaram',
    nameEn: 'GST Road, Tambaram',
    nameTa: 'GST சாலை, தாம்பரம்',
    lat: 12.9280,
    lng: 80.1230,
  ),
  ChennaiHotspot(
    id: 'ecr',
    nameEn: 'ECR Neelankarai',
    nameTa: 'ECR நீலாங்கரை',
    lat: 12.9482,
    lng: 80.2585,
  ),
  ChennaiHotspot(
    id: 'koyambedu',
    nameEn: 'Koyambedu CMBT / 100 Ft Rd',
    nameTa: 'கோயம்பேடு CMBT / 100 அடி சாலை',
    lat: 13.0694,
    lng: 80.1948,
  ),
  ChennaiHotspot(
    id: 'nh16',
    nameEn: 'NH16 Red Hills Highway',
    nameTa: 'NH16 செங்குன்றம் நெடுஞ்சாலை',
    lat: 13.1865,
    lng: 80.1850,
  ),
  ChennaiHotspot(
    id: 'anna_salai',
    nameEn: 'Anna Salai / Thousand Lights',
    nameTa: 'அண்ணா சாலை / ஆயிரம் விளக்கு',
    lat: 13.0585,
    lng: 80.2565,
  ),
];

const Map<String, Map<String, String>> facilityLabels = {
  'ct': {'en': 'CT Scan', 'ta': 'CT ஸ்கேன்'},
  'mri': {'en': 'MRI Scan', 'ta': 'MRI ஸ்கேன்'},
  'mri_or_ct': {'en': 'MRI / CT Scan', 'ta': 'MRI / CT ஸ்கேன்'},
  'xray': {'en': 'X-Ray', 'ta': 'எக்ஸ்-ரே'},
  'ecg': {'en': 'ECG', 'ta': 'ECG'},
  'blood_bank': {'en': 'Blood Bank', 'ta': 'இரத்த வங்கி'},
  'icu': {'en': 'ICU', 'ta': 'ICU (தீவிர சிகிச்சை)'},
  'ot': {'en': 'Operation Theatre (OT)', 'ta': 'அறுவை சிகிச்சை அரங்கம்'},
  'ot_24x7': {'en': '24x7 OT', 'ta': '24x7 அறுவை சிகிச்சை'},
  'open_24x7': {'en': 'Open 24x7', 'ta': '24x7 சேவை'},
  'neurosurgery': {'en': 'Neurosurgery', 'ta': 'நரம்பியல் அறுவை சிகிச்சை'},
  'orthopedics': {'en': 'Orthopedics', 'ta': 'எலும்பியல்'},
  'cardiology': {'en': 'Cardiology', 'ta': 'இதயவியல்'},
  'plastic_surgery': {'en': 'Plastic Surgery', 'ta': 'பிளாஸ்டிக் அறுவை சிகிச்சை'},
  'pediatrics': {'en': 'Pediatrics', 'ta': 'குழந்தை மருத்துவம்'},
  'obstetrics': {'en': 'Obstetrics (OBG)', 'ta': 'மகப்பேறு பிரிவு'},
  'general_surgery': {
    'en': 'General / Trauma Surgeon',
    'ta': 'பொது / விபத்து அறுவை சிகிச்சை'
  },
  'burn_unit': {'en': 'Burn Unit', 'ta': 'தீக்காயப் பிரிவு'},
  'cath_lab': {'en': 'Cath Lab', 'ta': 'கேத் லேப்'},
  'nicu': {'en': 'NICU', 'ta': 'NICU (பச்சிளம் குழந்தை)'},
  'picu': {'en': 'PICU', 'ta': 'PICU (குழந்தைகள் ICU)'},
  'trauma_center': {'en': 'Trauma Center', 'ta': 'விபத்து அவசர மையம்'},
  'trauma_level_1_or_2': {
    'en': 'Level 1 / 2 Trauma Center',
    'ta': 'நிலை 1 / 2 விபத்து மையம்'
  },
  'ventilators': {'en': 'Ventilator Available', 'ta': 'வென்டிலேட்டர்'},
  'helipad': {'en': 'Helipad', 'ta': 'ஹெலிபேட்'},
  'ambulance': {'en': '24x7 Ambulance', 'ta': 'ஆம்புலன்ஸ்'},
  'female_doctor_available': {
    'en': 'Female Doctor Available',
    'ta': 'பெண் மருத்துவர்'
  },
};

String getFacilityLabel(String key, String lang) {
  return facilityLabels[key]?[lang] ?? facilityLabels[key]?['en'] ?? key;
}

class AppStrings {
  const AppStrings._();

  static String get(String key, String lang) {
    return _strings[lang]?[key] ?? _strings['en']?[key] ?? key;
  }

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'appName': 'GoldenHour',
      'appSubtitle': 'Hospital Finder',
      'tagline': 'Emergency Care that Saves Crash Victims',
      'call108': 'Call 108',
      'call112': 'Call 112',
      'triageTab': 'Triage',
      'resultsTab': 'Results',
      'adminTab': 'Admin',
      'nightMode': 'Night',
      'dayMode': 'Day',
      'detectingGps': 'Detecting GPS location...',
      'gpsActive': 'GPS Locked',
      'demoLocation': 'Selected Location',
      'changeLocation': 'Change Location',
      'useMyGps': 'Use My GPS',
      'voicePrompt': 'Voice Input (Tap & Speak Injury)',
      'voiceListening': 'Listening... Speak injury',
      'unconsciousCritical': 'Unconscious / Critical Patient',
      'unconsciousSub': 'Prioritizes ICU availability & 24x7 readiness',
      'selectInjury': 'Select Injury Type',
      'findHospitals': 'Find Equipped Hospitals',
      'backToTriage': 'Change Injury',
      'topMatchesTitle': 'Top 3 Equipped Hospitals',
      'partialMatchTitle': 'No Full Match — Best Partial Matches',
      'partialMatchBadge': 'PARTIAL MATCH',
      'partialMatchWarning':
          'No hospital matched all required facilities. Verify missing equipment by phone before transport.',
      'skippedTitle': 'Skipped Nearer Hospitals',
      'skippedSubtitle':
          'Closer facilities excluded because they lack critical equipment:',
      'skippedNone':
          'No nearer hospitals were skipped — nearest hospital is fully equipped.',
      'missingLabel': 'Missing:',
      'etaRoad': 'by road',
      'etaEstimate': 'straight-line est.',
      'osrmFallbackNotice':
          'OSRM road routing unavailable — using straight-line distance & estimated ETA.',
      'icuBedsFree': 'ICU beds free',
      'ventilatorsFree': 'Ventilators free',
      'verifiedToday': 'Verified today',
      'verifiedOneDayAgo': 'Verified 1 day ago',
      'demoDataBadge': 'Demo data',
      'demoIntegrationNote': 'Demo data - needs hospital integration',
      'navigateBtn': 'Navigate',
      'callBtn': 'Call',
      'preAlertBtn': 'Pre-Alert',
      'mapTitle': 'Chennai Live Triage Map',
      'patientPin': 'Crash / Patient Location',
      'facilitiesTitle': 'Hospital Facilities & Capacity',
      'specialistOnCall': 'Specialist on Call',
      'preAlertTitle': 'Send Nurse / Paramedic Pre-Alert',
      'patientAge': 'Patient Age',
      'patientGender': 'Gender',
      'injuryType': 'Injury Type',
      'conditionLabel': 'Condition',
      'conditionCritical': 'Critical / Unconscious',
      'conditionStable': 'Stable',
      'etaMinutesLabel': 'ETA (minutes)',
      'generatedMsgLabel': 'Pre-Alert Message Preview',
      'sendWhatsapp': 'Send via WhatsApp',
      'sendSms': 'Send via SMS',
      'copyMsg': 'Copy Message',
      'copiedToast': 'Pre-alert message copied!',
      'offlineBanner': 'Offline mode — using last-known cached hospital data',
      'footerDisclaimer':
          'Decision-support tool. Does not replace medical triage. Call 108/112.',
      'adminLoginTitle': 'Hospital Admin Portal',
      'adminLoginSub':
          'Update live ICU beds, services, and on-call specialists (saved locally).',
      'adminPinLabel': 'Admin Access PIN',
      'adminPinHint': 'Demo PIN: 1080',
      'adminUnlock': 'Unlock Admin Panel',
      'adminWrongPin': 'Invalid PIN. Try demo PIN: 1080',
      'adminLogout': 'Lock Admin',
      'adminSelectHospital': 'Select Hospital to Update',
      'adminSaveBtn': 'Save Changes',
      'adminSavedMsg': 'Hospital data updated & cached locally!',
      'adminMarkVerified': 'Verified Today',
      'adminResetBtn': 'Reset Demo',
      'adminResetConfirm': 'Demo data restored from original hospitals.json.',
      'erLoadLabel': 'ER Load',
    },
    'ta': {
      'appName': 'GoldenHour',
      'appSubtitle': 'மருத்துவமனை தேடல்',
      'tagline': 'விபத்தில் சிக்கியவர்களை காக்கும் அவசர சிகிச்சை',
      'call108': '108 அழை',
      'call112': '112 அழை',
      'triageTab': 'தேர்வு',
      'resultsTab': 'முடிவுகள்',
      'adminTab': 'நிர்வாகம்',
      'nightMode': 'இரவு',
      'dayMode': 'பகல்',
      'detectingGps': 'GPS இடம் கண்டறியப்படுகிறது...',
      'gpsActive': 'GPS இணைக்கப்பட்டது',
      'demoLocation': 'தேர்ந்தெடுத்த இடம்',
      'changeLocation': 'இடத்தை மாற்று',
      'useMyGps': 'என் GPS',
      'voicePrompt': 'குரல் உள்ளீடு (தட்டிப் பேசுங்கள்)',
      'voiceListening': 'கேட்கிறது... காயத்தைச் சொல்லுங்கள்',
      'unconsciousCritical': 'மயக்கம் / ஆபத்தான நிலை',
      'unconsciousSub': 'ICU படுக்கைகள் & 24x7 அவசர சிகிச்சைக்கு முன்னுரிமை',
      'selectInjury': 'காயத்தின் வகையைத் தேர்ந்தெடுக்கவும்',
      'findHospitals': 'தகுதியான மருத்துவமனைகளைக் காட்டு',
      'backToTriage': 'காயத்தை மாற்று',
      'topMatchesTitle': 'சிறந்த 3 தகுதியான மருத்துவமனைகள்',
      'partialMatchTitle': 'முழு பொருத்தம் இல்லை — பகுதி பொருத்தங்கள்',
      'partialMatchBadge': 'பகுதி பொருத்தம்',
      'partialMatchWarning':
          'அனைத்து வசதிகளும் உள்ள மருத்துவமனை இல்லை. அழைத்து உறுதிப்படுத்தவும்.',
      'skippedTitle': 'தவிர்க்கப்பட்ட அருகிலுள்ள மருத்துவமனைகள்',
      'skippedSubtitle':
          'முக்கிய வசதிகள் இல்லாததால் தவிர்க்கப்பட்ட அருகிலுள்ளவை:',
      'skippedNone': 'அருகிலுள்ள மருத்துவமனை எதுவும் தவிர்க்கப்படவில்லை.',
      'missingLabel': 'இல்லாதவை:',
      'etaRoad': 'சாலை வழி',
      'etaEstimate': 'நேர்க்கோட்டு மதிப்பீடு',
      'osrmFallbackNotice':
          'OSRM வழித்தடம் கிடைக்கவில்லை — நேர்க்கோட்டு தூர மதிப்பீடு காட்டப்படுகிறது.',
      'icuBedsFree': 'காலி ICU படுக்கைகள்',
      'ventilatorsFree': 'வென்டிலேட்டர்கள்',
      'verifiedToday': 'இன்று சரிபார்க்கப்பட்டது',
      'verifiedOneDayAgo': '1 நாள் முன் சரிபார்க்கப்பட்டது',
      'demoDataBadge': 'மாதிரி தரவு',
      'demoIntegrationNote': 'மாதிரி தரவு - மருத்துவமனை இணைப்பு தேவை',
      'navigateBtn': 'வழிகாட்டு',
      'callBtn': 'அழை',
      'preAlertBtn': 'முன்-அறிவிப்பு',
      'mapTitle': 'சென்னை நேரடி மருத்துவமனை வரைபடம்',
      'patientPin': 'விபத்து / நோயாளி இடம்',
      'facilitiesTitle': 'மருத்துவமனை வசதிகள் & திறன்',
      'specialistOnCall': 'பணியில் உள்ள நிபுணர்',
      'preAlertTitle': 'மருத்துவமனைக்கு முன்-அறிவிப்பு அனுப்பு',
      'patientAge': 'நோயாளி வயது',
      'patientGender': 'பாலினம்',
      'injuryType': 'காயத்தின் வகை',
      'conditionLabel': 'நிலை',
      'conditionCritical': 'ஆபத்தான நிலை / மயக்கம்',
      'conditionStable': 'சீரான நிலை',
      'etaMinutesLabel': 'வரும் நேரம் (நிமிடங்கள்)',
      'generatedMsgLabel': 'முன்-அறிவிப்பு செய்தி',
      'sendWhatsapp': 'WhatsApp மூலம் அனுப்பு',
      'sendSms': 'SMS மூலம் அனுப்பு',
      'copyMsg': 'நகலெடு',
      'copiedToast': 'செய்தி நகலெடுக்கப்பட்டது!',
      'offlineBanner':
          'இணையம் இல்லை — சேமிக்கப்பட்ட மருத்துவமனை தரவு காட்டப்படுகிறது',
      'footerDisclaimer':
          'உதவி கருவி மட்டுமே. மருத்துவ ஆலோசனைக்கு மாற்றல்ல. 108/112 அழைக்கவும்.',
      'adminLoginTitle': 'மருத்துவமனை நிர்வாகப் பக்கம்',
      'adminLoginSub':
          'ICU படுக்கைகள், வசதிகள் மற்றும் மருத்துவர்களைப் புதுப்பிக்கவும்.',
      'adminPinLabel': 'நிர்வாக PIN',
      'adminPinHint': 'மாதிரி PIN: 1080',
      'adminUnlock': 'திறக்கவும்',
      'adminWrongPin': 'தவறான PIN. மாதிரி PIN: 1080',
      'adminLogout': 'வெளியேறு',
      'adminSelectHospital': 'மருத்துவமனையைத் தேர்ந்தெடுக்கவும்',
      'adminSaveBtn': 'மாற்றங்களைச் சேமி',
      'adminSavedMsg': 'தரவு புதுப்பிக்கப்பட்டது!',
      'adminMarkVerified': 'இன்று சரிபார்த்தது',
      'adminResetBtn': 'மீட்டமை',
      'adminResetConfirm': 'அசல் தரவு மீட்டமைக்கப்பட்டது.',
      'erLoadLabel': 'அவசர பிரிவு',
    },
  };
}
