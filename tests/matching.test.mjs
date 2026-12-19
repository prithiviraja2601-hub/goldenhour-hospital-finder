import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { matchAndRankHospitals } from '../src/utils/matching.js';
import { parseVoiceTranscript } from '../src/utils/voiceTriage.js';

const hospitals = JSON.parse(
  fs.readFileSync(path.resolve('public/data/hospitals.json'), 'utf8')
);
const rules = JSON.parse(
  fs.readFileSync(path.resolve('public/data/rules.json'), 'utf8')
);

const REQUIRED_FIELDS = [
  'id', 'name', 'type', 'address', 'lat', 'lng', 'phone', 'open_24x7',
  'ambulance', 'trauma_level', 'helipad', 'xray', 'ct', 'mri', 'ecg',
  'blood_bank', 'icu_total', 'icu_beds_free', 'ventilators_free', 'ot_count',
  'nicu', 'picu', 'burn_unit', 'cath_lab', 'neurosurgery', 'orthopedics',
  'cardiology', 'plastic_surgery', 'pediatrics', 'obstetrics', 'general_surgery',
  'female_doctor_available', 'er_load', 'specialist_on_call', 'updated_at',
  'verified', 'source', 'verified_on', 'accepts_cashless', 'demo_data'
];

test('hospitals.json contains 40 valid Chennai hospitals with all required fields', () => {
  assert.equal(hospitals.length, 40);
  const types = new Set(hospitals.map((h) => h.type));
  assert.ok(types.has('government'));
  assert.ok(types.has('private'));
  assert.ok(types.has('trust'));

  for (const h of hospitals) {
    for (const field of REQUIRED_FIELDS) {
      assert.ok(field in h, `Hospital ${h.id} missing field ${field}`);
    }
    assert.equal(h.demo_data, true);
    assert.ok(h.lat > 12.6 && h.lat < 13.3, `Unexpected lat for ${h.id}`);
    assert.ok(h.lng > 79.9 && h.lng < 80.4, `Unexpected lng for ${h.id}`);
  }
});

test('rules.json defines all 10 injury rules', () => {
  const expected = [
    'head', 'spine', 'severe_bleeding', 'chest_abdomen', 'fracture',
    'burns', 'cardiac', 'child', 'pregnancy', 'multiple_injuries'
  ];
  for (const key of expected) {
    assert.ok(rules.injuries[key], `Missing rule ${key}`);
    assert.ok(rules.injuries[key].must_have.length > 0);
  }
});

test('Demo flow: Head injury + Unconscious at Guindy skips closer clinics lacking CT/neurosurgery', () => {
  const guindy = { lat: 13.0067, lng: 80.2086 };
  const result = matchAndRankHospitals({
    hospitals,
    rule: rules.injuries.head,
    origin: guindy,
    isCritical: true,
    nowDate: new Date('2026-12-19T12:00:00+05:30')
  });

  assert.equal(result.isPartialFallback, false);
  assert.ok(result.fullMatches.length >= 3);
  assert.ok(result.skippedNearer.length >= 1, 'Expected nearer hospitals without CT/neuro to be skipped');

  const skippedIds = result.skippedNearer.map((s) => s.hospital.id);
  assert.ok(skippedIds.includes('chn-08'), 'Guindy clinic without CT/neuro should be skipped');

  const top = result.fullMatches[0].hospital;
  assert.equal(top.ct, true);
  assert.equal(top.neurosurgery, true);
  assert.ok(top.icu_total > 0);
  assert.ok(top.ot_count > 0 && top.open_24x7);
});

test('Every injury type yields matching hospitals in Chennai', () => {
  const origin = { lat: 13.0585, lng: 80.2565 };
  for (const rule of Object.values(rules.injuries)) {
    const result = matchAndRankHospitals({
      hospitals,
      rule,
      origin,
      isCritical: false,
      nowDate: new Date('2026-12-19T12:00:00+05:30')
    });
    assert.equal(result.isPartialFallback, false, `Expected full matches for ${rule.id}`);
    assert.ok(result.fullMatches.length > 0, `No matches for ${rule.id}`);
  }
});

test('Partial match fallback engages when no hospital meets all must-have facilities', () => {
  const modifiedHospitals = hospitals.map((h) => ({ ...h, burn_unit: false }));
  const result = matchAndRankHospitals({
    hospitals: modifiedHospitals,
    rule: rules.injuries.burns,
    origin: { lat: 13.0067, lng: 80.2086 },
    isCritical: true,
    nowDate: new Date('2026-12-19T12:00:00+05:30')
  });

  assert.equal(result.isPartialFallback, true);
  assert.equal(result.fullMatches.length, 0);
  assert.ok(result.partialMatches.length > 0);
  assert.ok(result.partialMatches[0].missingMustHave.includes('burn_unit'));
});

test('Voice transcript parser extracts injury & critical flag in English and Tamil', () => {
  assert.deepEqual(parseVoiceTranscript('Head injury patient is unconscious'), {
    injuryId: 'head',
    isCritical: true
  });
  assert.deepEqual(parseVoiceTranscript('தலை காயம் மயக்கம்'), {
    injuryId: 'head',
    isCritical: true
  });
  assert.deepEqual(parseVoiceTranscript('leg fracture stable'), {
    injuryId: 'fracture',
    isCritical: false
  });
});
