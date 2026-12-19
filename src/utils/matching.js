const EARTH_RADIUS_KM = 6371;

export function toRad(deg) {
  return (deg * Math.PI) / 180;
}

export function haversineKm(lat1, lng1, lat2, lng2) {
  const dLat = toRad(lat2 - lat1);
  const dLng = toRad(lng2 - lng1);
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRad(lat1)) *
      Math.cos(toRad(lat2)) *
      Math.sin(dLng / 2) *
      Math.sin(dLng / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return EARTH_RADIUS_KM * c;
}

export function estimateFallbackEtaMinutes(distanceKm) {
  // Chennai urban/arterial realistic ambulance speed estimate
  const effectiveRoadKm = distanceKm * 1.25;
  const avgSpeedKmh = distanceKm < 8 ? 26 : 36;
  const mins = Math.round((effectiveRoadKm / avgSpeedKmh) * 60);
  return Math.max(2, mins);
}

export function checkFacility(hospital, ruleKey) {
  switch (ruleKey) {
    case 'ct':
      return Boolean(hospital.ct);
    case 'mri':
      return Boolean(hospital.mri);
    case 'mri_or_ct':
      return Boolean(hospital.mri || hospital.ct);
    case 'xray':
      return Boolean(hospital.xray);
    case 'ecg':
      return Boolean(hospital.ecg);
    case 'blood_bank':
      return Boolean(hospital.blood_bank);
    case 'icu':
      return Number(hospital.icu_total) > 0;
    case 'ot':
      return Number(hospital.ot_count) > 0;
    case 'ot_24x7':
      return Number(hospital.ot_count) > 0 && Boolean(hospital.open_24x7);
    case 'open_24x7':
      return Boolean(hospital.open_24x7);
    case 'neurosurgery':
      return Boolean(hospital.neurosurgery);
    case 'orthopedics':
      return Boolean(hospital.orthopedics);
    case 'cardiology':
      return Boolean(hospital.cardiology);
    case 'plastic_surgery':
      return Boolean(hospital.plastic_surgery);
    case 'pediatrics':
      return Boolean(hospital.pediatrics);
    case 'obstetrics':
      return Boolean(hospital.obstetrics);
    case 'general_surgery':
      return Boolean(hospital.general_surgery);
    case 'burn_unit':
      return Boolean(hospital.burn_unit);
    case 'cath_lab':
      return Boolean(hospital.cath_lab);
    case 'nicu':
      return Boolean(hospital.nicu);
    case 'picu':
      return Boolean(hospital.picu);
    case 'trauma_center':
      return Number(hospital.trauma_level) >= 1 && Number(hospital.trauma_level) <= 3;
    case 'trauma_level_1_or_2':
      return Number(hospital.trauma_level) === 1 || Number(hospital.trauma_level) === 2;
    case 'ventilators':
      return Number(hospital.ventilators_free) > 0;
    case 'helipad':
      return Boolean(hospital.helipad);
    case 'ambulance':
      return Boolean(hospital.ambulance);
    case 'female_doctor_available':
      return Boolean(hospital.female_doctor_available);
    default:
      return Boolean(hospital[ruleKey]);
  }
}

export function daysSinceVerified(verifiedOn, nowDate = new Date()) {
  if (!verifiedOn) return 30;
  const verifiedTime = new Date(verifiedOn).getTime();
  if (Number.isNaN(verifiedTime)) return 30;
  const diffDays = Math.floor((nowDate.getTime() - verifiedTime) / (1000 * 60 * 60 * 24));
  return Math.max(0, diffDays);
}

/**
 * Evaluates and ranks all hospitals for a given injury rule and origin.
 * score = 0.5*travel_time_score + 0.3*facility_match_percent + 0.1*bed_availability + 0.1*verification_freshness
 */
export function matchAndRankHospitals({
  hospitals,
  rule,
  origin,
  routeMetricsMap = {},
  isCritical = false,
  weights = {
    travel_time: 0.5,
    facility_match: 0.3,
    bed_availability: 0.1,
    verification_freshness: 0.1
  },
  nowDate = new Date()
}) {
  if (!rule || !Array.isArray(hospitals)) {
    return {
      fullMatches: [],
      partialMatches: [],
      skippedNearer: [],
      isPartialFallback: false
    };
  }

  const mustHave = rule.must_have || [];
  const goodToHave = rule.good_to_have || [];
  const totalRuleItems = mustHave.length + goodToHave.length;

  const evaluated = hospitals.map((hospital) => {
    const matchedMustHave = [];
    const missingMustHave = [];
    for (const req of mustHave) {
      if (checkFacility(hospital, req)) {
        matchedMustHave.push(req);
      } else {
        missingMustHave.push(req);
      }
    }

    const matchedGoodToHave = [];
    const missingGoodToHave = [];
    for (const opt of goodToHave) {
      if (checkFacility(hospital, opt)) {
        matchedGoodToHave.push(opt);
      } else {
        missingGoodToHave.push(opt);
      }
    }

    const straightLineKm = haversineKm(origin.lat, origin.lng, hospital.lat, hospital.lng);
    const osrmMetric = routeMetricsMap[hospital.id];
    const hasOsrm =
      osrmMetric &&
      typeof osrmMetric.durationSeconds === 'number' &&
      typeof osrmMetric.distanceMeters === 'number' &&
      osrmMetric.durationSeconds > 0;

    const distanceKm = hasOsrm
      ? Number((osrmMetric.distanceMeters / 1000).toFixed(1))
      : Number(straightLineKm.toFixed(1));

    const etaMinutes = hasOsrm
      ? Math.max(1, Math.round(osrmMetric.durationSeconds / 60))
      : estimateFallbackEtaMinutes(straightLineKm);

    const routingSource = hasOsrm ? 'osrm' : 'fallback';

    // Score components normalized to [0, 1]
    const travelTimeScore = Math.max(0, Math.min(1, 1 - etaMinutes / 60));

    const facilityMatchPercent =
      totalRuleItems > 0
        ? (matchedMustHave.length + matchedGoodToHave.length) / totalRuleItems
        : 1;

    const icuFree = Number(hospital.icu_beds_free) || 0;
    const ventFree = Number(hospital.ventilators_free) || 0;
    let bedAvailability = Math.min(1, icuFree / 8);
    if (isCritical && icuFree > 0 && ventFree > 0) {
      bedAvailability = Math.min(1, bedAvailability * 0.8 + 0.2);
    }

    const verifiedDays = daysSinceVerified(hospital.verified_on, nowDate);
    const verificationFreshness = Math.max(0, Math.min(1, 1 - verifiedDays / 30));

    const score =
      weights.travel_time * travelTimeScore +
      weights.facility_match * facilityMatchPercent +
      weights.bed_availability * bedAvailability +
      weights.verification_freshness * verificationFreshness;

    // If critical/unconscious and 0 ICU beds free when ICU is required, demote slightly within fullMatches
    const criticalBedPenalty = isCritical && mustHave.includes('icu') && icuFree === 0 ? 0.12 : 0;

    return {
      hospital,
      matchedMustHave,
      missingMustHave,
      matchedGoodToHave,
      missingGoodToHave,
      distanceKm,
      straightLineKm: Number(straightLineKm.toFixed(1)),
      etaMinutes,
      routingSource,
      verifiedDays,
      facilityMatchPercent: Math.round(facilityMatchPercent * 100),
      score: Number((score - criticalBedPenalty).toFixed(4)),
      isFullMatch: missingMustHave.length === 0
    };
  });

  const fullMatches = evaluated
    .filter((item) => item.isFullMatch)
    .sort((a, b) => b.score - a.score || a.etaMinutes - b.etaMinutes);

  if (fullMatches.length > 0) {
    const bestMatch = fullMatches[0];
    // Any disqualified hospital closer (or faster ETA) than the #1 full match is a "Skipped nearer hospital"
    const skippedNearer = evaluated
      .filter(
        (item) =>
          !item.isFullMatch &&
          (item.distanceKm <= bestMatch.distanceKm || item.etaMinutes <= bestMatch.etaMinutes)
      )
      .sort((a, b) => a.distanceKm - b.distanceKm);

    return {
      fullMatches,
      partialMatches: [],
      skippedNearer,
      isPartialFallback: false
    };
  }

  // Fallback: no hospital matched all must-have requirements
  const partialMatches = evaluated
    .map((item) => {
      const mustRatio =
        mustHave.length > 0 ? item.matchedMustHave.length / mustHave.length : 1;
      const partialScore = mustRatio * 0.65 + item.score * 0.35;
      return {
        ...item,
        partialScore: Number(partialScore.toFixed(4))
      };
    })
    .sort((a, b) => b.partialScore - a.partialScore || a.etaMinutes - b.etaMinutes);

  return {
    fullMatches: [],
    partialMatches,
    skippedNearer: [],
    isPartialFallback: true
  };
}
