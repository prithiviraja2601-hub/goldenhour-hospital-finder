/// Immutable domain model representing a hospital and its trauma capabilities.
class Hospital {
  const Hospital({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.lat,
    required this.lng,
    required this.phone,
    required this.open24x7,
    required this.ambulance,
    required this.traumaLevel,
    required this.helipad,
    required this.xray,
    required this.ct,
    required this.mri,
    required this.ecg,
    required this.bloodBank,
    required this.icuTotal,
    required this.icuBedsFree,
    required this.ventilatorsFree,
    required this.otCount,
    required this.nicu,
    required this.picu,
    required this.burnUnit,
    required this.cathLab,
    required this.neurosurgery,
    required this.orthopedics,
    required this.cardiology,
    required this.plasticSurgery,
    required this.pediatrics,
    required this.obstetrics,
    required this.generalSurgery,
    required this.femaleDoctorAvailable,
    required this.erLoad,
    required this.specialistOnCall,
    required this.updatedAt,
    required this.verified,
    required this.source,
    required this.verifiedOn,
    required this.acceptsCashless,
    required this.demoData,
  });

  final String id;
  final String name;
  final String type;
  final String address;
  final double lat;
  final double lng;
  final String phone;
  final bool open24x7;
  final bool ambulance;
  final int traumaLevel;
  final bool helipad;
  final bool xray;
  final bool ct;
  final bool mri;
  final bool ecg;
  final bool bloodBank;
  final int icuTotal;
  final int icuBedsFree;
  final int ventilatorsFree;
  final int otCount;
  final bool nicu;
  final bool picu;
  final bool burnUnit;
  final bool cathLab;
  final bool neurosurgery;
  final bool orthopedics;
  final bool cardiology;
  final bool plasticSurgery;
  final bool pediatrics;
  final bool obstetrics;
  final bool generalSurgery;
  final bool femaleDoctorAvailable;
  final String erLoad;
  final String specialistOnCall;
  final String updatedAt;
  final bool verified;
  final String source;
  final String verifiedOn;
  final bool acceptsCashless;
  final bool demoData;

  factory Hospital.fromJson(Map<String, dynamic> json) {
    return Hospital(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? 'private',
      address: json['address'] as String? ?? '',
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
      phone: json['phone'] as String? ?? '',
      open24x7: json['open_24x7'] as bool? ?? false,
      ambulance: json['ambulance'] as bool? ?? false,
      traumaLevel: (json['trauma_level'] as num?)?.toInt() ?? 0,
      helipad: json['helipad'] as bool? ?? false,
      xray: json['xray'] as bool? ?? false,
      ct: json['ct'] as bool? ?? false,
      mri: json['mri'] as bool? ?? false,
      ecg: json['ecg'] as bool? ?? false,
      bloodBank: json['blood_bank'] as bool? ?? false,
      icuTotal: (json['icu_total'] as num?)?.toInt() ?? 0,
      icuBedsFree: (json['icu_beds_free'] as num?)?.toInt() ?? 0,
      ventilatorsFree: (json['ventilators_free'] as num?)?.toInt() ?? 0,
      otCount: (json['ot_count'] as num?)?.toInt() ?? 0,
      nicu: json['nicu'] as bool? ?? false,
      picu: json['picu'] as bool? ?? false,
      burnUnit: json['burn_unit'] as bool? ?? false,
      cathLab: json['cath_lab'] as bool? ?? false,
      neurosurgery: json['neurosurgery'] as bool? ?? false,
      orthopedics: json['orthopedics'] as bool? ?? false,
      cardiology: json['cardiology'] as bool? ?? false,
      plasticSurgery: json['plastic_surgery'] as bool? ?? false,
      pediatrics: json['pediatrics'] as bool? ?? false,
      obstetrics: json['obstetrics'] as bool? ?? false,
      generalSurgery: json['general_surgery'] as bool? ?? false,
      femaleDoctorAvailable: json['female_doctor_available'] as bool? ?? false,
      erLoad: json['er_load'] as String? ?? 'low',
      specialistOnCall: json['specialist_on_call'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
      verified: json['verified'] as bool? ?? false,
      source: json['source'] as String? ?? '',
      verifiedOn: json['verified_on'] as String? ?? '',
      acceptsCashless: json['accepts_cashless'] as bool? ?? false,
      demoData: json['demo_data'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'address': address,
        'lat': lat,
        'lng': lng,
        'phone': phone,
        'open_24x7': open24x7,
        'ambulance': ambulance,
        'trauma_level': traumaLevel,
        'helipad': helipad,
        'xray': xray,
        'ct': ct,
        'mri': mri,
        'ecg': ecg,
        'blood_bank': bloodBank,
        'icu_total': icuTotal,
        'icu_beds_free': icuBedsFree,
        'ventilators_free': ventilatorsFree,
        'ot_count': otCount,
        'nicu': nicu,
        'picu': picu,
        'burn_unit': burnUnit,
        'cath_lab': cathLab,
        'neurosurgery': neurosurgery,
        'orthopedics': orthopedics,
        'cardiology': cardiology,
        'plastic_surgery': plasticSurgery,
        'pediatrics': pediatrics,
        'obstetrics': obstetrics,
        'general_surgery': generalSurgery,
        'female_doctor_available': femaleDoctorAvailable,
        'er_load': erLoad,
        'specialist_on_call': specialistOnCall,
        'updated_at': updatedAt,
        'verified': verified,
        'source': source,
        'verified_on': verifiedOn,
        'accepts_cashless': acceptsCashless,
        'demo_data': demoData,
      };

  bool checkFacility(String ruleKey) {
    switch (ruleKey) {
      case 'ct':
        return ct;
      case 'mri':
        return mri;
      case 'mri_or_ct':
        return mri || ct;
      case 'xray':
        return xray;
      case 'ecg':
        return ecg;
      case 'blood_bank':
        return bloodBank;
      case 'icu':
        return icuTotal > 0;
      case 'ot':
        return otCount > 0;
      case 'ot_24x7':
        return otCount > 0 && open24x7;
      case 'open_24x7':
        return open24x7;
      case 'neurosurgery':
        return neurosurgery;
      case 'orthopedics':
        return orthopedics;
      case 'cardiology':
        return cardiology;
      case 'plastic_surgery':
        return plasticSurgery;
      case 'pediatrics':
        return pediatrics;
      case 'obstetrics':
        return obstetrics;
      case 'general_surgery':
        return generalSurgery;
      case 'burn_unit':
        return burnUnit;
      case 'cath_lab':
        return cathLab;
      case 'nicu':
        return nicu;
      case 'picu':
        return picu;
      case 'trauma_center':
        return traumaLevel >= 1 && traumaLevel <= 3;
      case 'trauma_level_1_or_2':
        return traumaLevel == 1 || traumaLevel == 2;
      case 'ventilators':
        return ventilatorsFree > 0;
      case 'helipad':
        return helipad;
      case 'ambulance':
        return ambulance;
      case 'female_doctor_available':
        return femaleDoctorAvailable;
      default:
        return false;
    }
  }

  Hospital copyWith({
    bool? open24x7,
    bool? ambulance,
    int? traumaLevel,
    bool? helipad,
    bool? xray,
    bool? ct,
    bool? mri,
    bool? ecg,
    bool? bloodBank,
    int? icuBedsFree,
    int? ventilatorsFree,
    bool? nicu,
    bool? picu,
    bool? burnUnit,
    bool? cathLab,
    bool? neurosurgery,
    bool? orthopedics,
    bool? cardiology,
    bool? plasticSurgery,
    bool? pediatrics,
    bool? obstetrics,
    bool? generalSurgery,
    bool? femaleDoctorAvailable,
    String? erLoad,
    String? specialistOnCall,
    String? updatedAt,
    bool? verified,
    String? verifiedOn,
  }) {
    return Hospital(
      id: id,
      name: name,
      type: type,
      address: address,
      lat: lat,
      lng: lng,
      phone: phone,
      open24x7: open24x7 ?? this.open24x7,
      ambulance: ambulance ?? this.ambulance,
      traumaLevel: traumaLevel ?? this.traumaLevel,
      helipad: helipad ?? this.helipad,
      xray: xray ?? this.xray,
      ct: ct ?? this.ct,
      mri: mri ?? this.mri,
      ecg: ecg ?? this.ecg,
      bloodBank: bloodBank ?? this.bloodBank,
      icuTotal: icuTotal,
      icuBedsFree: icuBedsFree ?? this.icuBedsFree,
      ventilatorsFree: ventilatorsFree ?? this.ventilatorsFree,
      otCount: otCount,
      nicu: nicu ?? this.nicu,
      picu: picu ?? this.picu,
      burnUnit: burnUnit ?? this.burnUnit,
      cathLab: cathLab ?? this.cathLab,
      neurosurgery: neurosurgery ?? this.neurosurgery,
      orthopedics: orthopedics ?? this.orthopedics,
      cardiology: cardiology ?? this.cardiology,
      plasticSurgery: plasticSurgery ?? this.plasticSurgery,
      pediatrics: pediatrics ?? this.pediatrics,
      obstetrics: obstetrics ?? this.obstetrics,
      generalSurgery: generalSurgery ?? this.generalSurgery,
      femaleDoctorAvailable:
          femaleDoctorAvailable ?? this.femaleDoctorAvailable,
      erLoad: erLoad ?? this.erLoad,
      specialistOnCall: specialistOnCall ?? this.specialistOnCall,
      updatedAt: updatedAt ?? this.updatedAt,
      verified: verified ?? this.verified,
      source: source,
      verifiedOn: verifiedOn ?? this.verifiedOn,
      acceptsCashless: acceptsCashless,
      demoData: demoData,
    );
  }

  Hospital withToggle(String key, bool value) {
    switch (key) {
      case 'open_24x7':
        return copyWith(open24x7: value);
      case 'ct':
        return copyWith(ct: value);
      case 'mri':
        return copyWith(mri: value);
      case 'xray':
        return copyWith(xray: value);
      case 'ecg':
        return copyWith(ecg: value);
      case 'blood_bank':
        return copyWith(bloodBank: value);
      case 'neurosurgery':
        return copyWith(neurosurgery: value);
      case 'orthopedics':
        return copyWith(orthopedics: value);
      case 'cardiology':
        return copyWith(cardiology: value);
      case 'cath_lab':
        return copyWith(cathLab: value);
      case 'general_surgery':
        return copyWith(generalSurgery: value);
      case 'burn_unit':
        return copyWith(burnUnit: value);
      case 'plastic_surgery':
        return copyWith(plasticSurgery: value);
      case 'pediatrics':
        return copyWith(pediatrics: value);
      case 'picu':
        return copyWith(picu: value);
      case 'obstetrics':
        return copyWith(obstetrics: value);
      case 'nicu':
        return copyWith(nicu: value);
      case 'ambulance':
        return copyWith(ambulance: value);
      case 'helipad':
        return copyWith(helipad: value);
      case 'female_doctor_available':
        return copyWith(femaleDoctorAvailable: value);
      default:
        return this;
    }
  }
}
