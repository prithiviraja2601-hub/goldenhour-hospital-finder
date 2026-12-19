import React, { useState } from 'react';
import {
  ArrowLeft,
  CheckCircle2,
  XCircle,
  Phone,
  Navigation,
  MessageCircle,
  MessageSquare,
  Copy,
  Check,
  UserCheck,
  BedDouble
} from 'lucide-react';
import { getFacilityLabel, UI_TEXT } from '../utils/i18n';
import { checkFacility } from '../utils/matching';

const ALL_FACILITY_KEYS = [
  'ct',
  'mri',
  'xray',
  'ecg',
  'blood_bank',
  'icu',
  'ot_24x7',
  'neurosurgery',
  'orthopedics',
  'cardiology',
  'cath_lab',
  'general_surgery',
  'burn_unit',
  'plastic_surgery',
  'pediatrics',
  'picu',
  'obstetrics',
  'nicu',
  'ambulance',
  'helipad',
  'female_doctor_available'
];

export default function HospitalDetailScreen({
  lang,
  origin,
  hospitalItem,
  rules,
  selectedInjury,
  isCritical,
  onBackToResults
}) {
  const t = UI_TEXT[lang];
  const h = hospitalItem.hospital;

  const [age, setAge] = useState('28');
  const [gender, setGender] = useState('M');
  const [injuryId, setInjuryId] = useState(selectedInjury || 'head');
  const [condition, setCondition] = useState(isCritical ? 'critical' : 'stable');
  const [etaMins, setEtaMins] = useState(String(hospitalItem.etaMinutes || 12));
  const [copied, setCopied] = useState(false);

  const activeRule = rules?.injuries?.[injuryId] || rules?.injuries?.head;
  const injuryText =
    lang === 'ta'
      ? activeRule?.label_ta || 'Head injury'
      : activeRule?.label_en || 'Head injury';
  const needsText =
    lang === 'ta'
      ? activeRule?.pre_alert_needs_ta || 'CT + neurosurgeon + ICU'
      : activeRule?.pre_alert_needs_en || 'CT + neurosurgeon + ICU';

  const agePart = age ? `${age}${gender}` : gender;
  const condPart =
    condition === 'critical'
      ? lang === 'ta'
        ? 'ஆபத்தான நிலை'
        : 'critical'
      : lang === 'ta'
      ? 'சீரான நிலை'
      : 'stable';

  const preAlertMessage =
    lang === 'ta'
      ? `${injuryText}, ${agePart}, ${condPart}, ETA ${etaMins || '?'} நிமிடம். தேவை: ${needsText}`
      : `${injuryText}, ${agePart}, ${condPart}, ETA ${etaMins || '?'} min. Needs ${needsText}`;

  const cleanPhone = (h.phone || '').replace(/[^0-9]/g, '');
  const whatsappUrl = `https://wa.me/${cleanPhone}?text=${encodeURIComponent(preAlertMessage)}`;
  const smsUrl = `sms:${h.phone}?body=${encodeURIComponent(preAlertMessage)}`;
  const mapsUrl = `https://www.google.com/maps/dir/?api=1&origin=${origin.lat},${origin.lng}&destination=${h.lat},${h.lng}&travelmode=driving`;

  const handleCopy = async () => {
    try {
      await navigator.clipboard.writeText(preAlertMessage);
      setCopied(true);
      setTimeout(() => setCopied(false), 2500);
    } catch {
      // ignore clipboard errors on unsupported contexts
    }
  };

  return (
    <div>
      <button
        type="button"
        className="btn btn-outline"
        style={{ marginBottom: 12, minHeight: 48 }}
        onClick={onBackToResults}
      >
        <ArrowLeft size={18} />
        <span>{lang === 'ta' ? 'முடிவுகளுக்குத் திரும்பு' : 'Back to Results'}</span>
      </button>

      {/* Hospital Overview Card */}
      <div className="card">
        <div style={{ display: 'flex', justifyContent: 'space-between', gap: 10, alignItems: 'flex-start' }}>
          <div>
            <h2 style={{ margin: '0 0 4px', fontSize: '1.2rem', fontWeight: 900 }}>{h.name}</h2>
            <div style={{ fontSize: '0.88rem', color: 'var(--text-muted)' }}>{h.address}</div>
          </div>
          <div className="eta-box">
            <div className="eta-number">{hospitalItem.etaMinutes} min</div>
            <div className="eta-sub">{hospitalItem.distanceKm} km</div>
          </div>
        </div>

        <div className="badge-row" style={{ marginTop: 10 }}>
          <span className="badge">{t.typeLabels[h.type] || h.type}</span>
          {h.trauma_level > 0 && (
            <span className="badge green">
              {t.traumaLabel.replace('{level}', String(h.trauma_level))}
            </span>
          )}
          <span className="badge green">
            <BedDouble size={14} />
            {h.icu_beds_free}/{h.icu_total} {t.icuBedsFree}
          </span>
          <span className="badge">
            {h.ventilators_free} {t.ventilatorsFree}
          </span>
          <span className="badge">OT: {h.ot_count}</span>
          <span className="badge">
            {t.erLoadLabel}: {h.er_load}
          </span>
          <span className="badge amber">{t.demoDataBadge}</span>
        </div>

        <div
          style={{
            marginTop: 10,
            padding: '10px 12px',
            borderRadius: 12,
            background: 'var(--surface-alt)',
            border: '1px solid var(--border)'
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: 6, fontWeight: 800, fontSize: '0.88rem' }}>
            <UserCheck size={16} color="#059669" />
            <span>{t.specialistOnCall}</span>
          </div>
          <div style={{ fontSize: '0.92rem', fontWeight: 700, marginTop: 4 }}>
            {h.specialist_on_call}
          </div>
          <div style={{ fontSize: '0.76rem', color: 'var(--text-muted)', marginTop: 4, fontWeight: 700 }}>
            {t.demoIntegrationNote} • Verified on: {h.verified_on}
          </div>
        </div>

        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8, marginTop: 12 }}>
          <a href={mapsUrl} target="_blank" rel="noopener noreferrer" className="btn btn-emerald">
            <Navigation size={18} />
            <span>{t.navigateBtn}</span>
          </a>
          <a href={`tel:${h.phone}`} className="btn btn-blue">
            <Phone size={18} />
            <span>{t.callBtn}</span>
          </a>
        </div>
      </div>

      {/* Pre-Alert Form */}
      <div className="card" style={{ borderColor: 'var(--red)', borderWidth: 2 }}>
        <h3 className="section-heading" style={{ color: 'var(--red)' }}>
          {t.preAlertTitle}
        </h3>

        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10 }}>
          <div className="form-group">
            <label className="form-label" htmlFor="pa-age">{t.patientAge}</label>
            <input
              id="pa-age"
              type="number"
              min="0"
              max="120"
              className="input"
              value={age}
              onChange={(e) => setAge(e.target.value)}
            />
          </div>
          <div className="form-group">
            <label className="form-label" htmlFor="pa-eta">{t.etaMinutesLabel}</label>
            <input
              id="pa-eta"
              type="number"
              min="1"
              max="180"
              className="input"
              value={etaMins}
              onChange={(e) => setEtaMins(e.target.value)}
            />
          </div>
        </div>

        <div className="form-group">
          <div className="form-label">{t.patientGender}</div>
          <div className="segmented">
            {['M', 'F', 'Other'].map((g) => (
              <button
                key={g}
                type="button"
                className={`seg-btn ${gender === g ? 'active' : ''}`}
                onClick={() => setGender(g)}
              >
                {g}
              </button>
            ))}
          </div>
        </div>

        <div className="form-group">
          <label className="form-label" htmlFor="pa-injury">{t.injuryType}</label>
          <select
            id="pa-injury"
            className="select"
            value={injuryId}
            onChange={(e) => setInjuryId(e.target.value)}
          >
            {Object.values(rules?.injuries || {}).map((r) => (
              <option key={r.id} value={r.id}>
                {lang === 'ta' ? r.label_ta : r.label_en}
              </option>
            ))}
          </select>
        </div>

        <div className="form-group">
          <div className="form-label">{t.conditionLabel}</div>
          <div className="segmented two">
            <button
              type="button"
              className={`seg-btn ${condition === 'critical' ? 'active' : ''}`}
              onClick={() => setCondition('critical')}
            >
              {t.conditionCritical}
            </button>
            <button
              type="button"
              className={`seg-btn ${condition === 'stable' ? 'active' : ''}`}
              onClick={() => setCondition('stable')}
            >
              {t.conditionStable}
            </button>
          </div>
        </div>

        <div className="form-label">{t.generatedMsgLabel}</div>
        <div className="message-preview" data-testid="prealert-preview">
          {preAlertMessage}
        </div>

        <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
          <a
            href={whatsappUrl}
            target="_blank"
            rel="noopener noreferrer"
            className="btn btn-whatsapp"
          >
            <MessageCircle size={20} />
            <span>{t.sendWhatsapp}</span>
          </a>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
            <a href={smsUrl} className="btn btn-blue">
              <MessageSquare size={18} />
              <span>{t.sendSms}</span>
            </a>
            <button type="button" className="btn btn-outline" onClick={handleCopy}>
              {copied ? <Check size={18} /> : <Copy size={18} />}
              <span>{copied ? t.copiedToast : t.copyMsg}</span>
            </button>
          </div>
        </div>
      </div>

      {/* Full Facility Checklist */}
      <div className="card">
        <h3 className="section-heading">{t.facilitiesTitle}</h3>
        <div className="admin-services-grid">
          {ALL_FACILITY_KEYS.map((key) => {
            const available = checkFacility(h, key);
            return (
              <div
                key={key}
                className={`service-toggle ${available ? 'on' : ''}`}
                style={{ cursor: 'default' }}
              >
                <span>{getFacilityLabel(key, lang)}</span>
                {available ? <CheckCircle2 size={16} /> : <XCircle size={16} opacity={0.45} />}
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}
