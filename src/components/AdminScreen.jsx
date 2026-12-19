import React, { useState } from 'react';
import { Lock, Unlock, Save, RotateCcw, CheckCircle2 } from 'lucide-react';
import { getFacilityLabel, UI_TEXT } from '../utils/i18n';

const ADMIN_PIN = '1080';

const TOGGLEABLE_SERVICES = [
  'open_24x7',
  'ct',
  'mri',
  'xray',
  'ecg',
  'blood_bank',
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

export default function AdminScreen({
  lang,
  hospitals,
  onUpdateHospital,
  onResetHospitals
}) {
  const t = UI_TEXT[lang];
  const [unlocked, setUnlocked] = useState(false);
  const [pin, setPin] = useState('');
  const [pinError, setPinError] = useState('');
  const [selectedId, setSelectedId] = useState(hospitals[0]?.id || '');
  const [savedToast, setSavedToast] = useState('');

  const selectedHospital = hospitals.find((h) => h.id === selectedId) || hospitals[0];

  const [draft, setDraft] = useState(() => (selectedHospital ? { ...selectedHospital } : null));

  const handleSelectChange = (newId) => {
    setSelectedId(newId);
    const found = hospitals.find((h) => h.id === newId);
    if (found) setDraft({ ...found });
    setSavedToast('');
  };

  const handleUnlock = (e) => {
    e.preventDefault();
    if (pin.trim() === ADMIN_PIN) {
      setUnlocked(true);
      setPinError('');
      if (selectedHospital) setDraft({ ...selectedHospital });
    } else {
      setPinError(t.adminWrongPin);
    }
  };

  const handleSave = (e) => {
    e.preventDefault();
    if (!draft) return;
    const updated = {
      ...draft,
      icu_beds_free: Math.max(0, Number(draft.icu_beds_free) || 0),
      ventilators_free: Math.max(0, Number(draft.ventilators_free) || 0),
      trauma_level: Number(draft.trauma_level) || 0,
      updated_at: new Date().toISOString()
    };
    onUpdateHospital(updated);
    setDraft(updated);
    setSavedToast(t.adminSavedMsg);
    setTimeout(() => setSavedToast(''), 3000);
  };

  const handleMarkVerifiedToday = () => {
    const today = new Date().toISOString().slice(0, 10);
    setDraft((prev) => ({ ...prev, verified_on: today, verified: true }));
  };

  const handleResetAll = async () => {
    const fresh = await onResetHospitals();
    if (fresh && fresh.length > 0) {
      const match = fresh.find((h) => h.id === selectedId) || fresh[0];
      setSelectedId(match.id);
      setDraft({ ...match });
    }
    setSavedToast(t.adminResetConfirm);
    setTimeout(() => setSavedToast(''), 3000);
  };

  if (!unlocked) {
    return (
      <div className="card" style={{ maxWidth: 460, margin: '12px auto' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 8 }}>
          <Lock size={24} color="#dc2626" />
          <h2 style={{ margin: 0, fontSize: '1.2rem', fontWeight: 900 }}>{t.adminLoginTitle}</h2>
        </div>
        <p style={{ margin: '0 0 14px', fontSize: '0.9rem', color: 'var(--text-muted)' }}>
          {t.adminLoginSub}
        </p>

        <form onSubmit={handleUnlock}>
          <div className="form-group">
            <label className="form-label" htmlFor="admin-pin">{t.adminPinLabel}</label>
            <input
              id="admin-pin"
              type="password"
              inputMode="numeric"
              className="input"
              value={pin}
              onChange={(e) => setPin(e.target.value)}
              placeholder="1080"
            />
            <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)', marginTop: 4, fontWeight: 700 }}>
              {t.adminPinHint}
            </div>
          </div>

          {pinError && (
            <div className="status-banner warning" style={{ marginBottom: 10 }}>
              <span>{pinError}</span>
            </div>
          )}

          <button type="submit" className="btn btn-primary" style={{ width: '100%' }}>
            <Unlock size={18} />
            <span>{t.adminUnlock}</span>
          </button>
        </form>
      </div>
    );
  }

  return (
    <div>
      <div className="card" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: 8 }}>
        <div>
          <h2 style={{ margin: 0, fontSize: '1.15rem', fontWeight: 900 }}>{t.adminLoginTitle}</h2>
          <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)', fontWeight: 700 }}>
            {t.demoIntegrationNote}
          </div>
        </div>
        <div style={{ display: 'flex', gap: 8 }}>
          <button
            type="button"
            className="btn btn-outline"
            style={{ minHeight: 44, padding: '8px 12px', fontSize: '0.84rem' }}
            onClick={handleResetAll}
          >
            <RotateCcw size={16} />
            <span>{t.adminResetBtn}</span>
          </button>
          <button
            type="button"
            className="btn btn-outline"
            style={{ minHeight: 44, padding: '8px 12px', fontSize: '0.84rem' }}
            onClick={() => setUnlocked(false)}
          >
            <Lock size={16} />
            <span>{t.adminLogout}</span>
          </button>
        </div>
      </div>

      {savedToast && (
        <div className="status-banner" style={{ background: 'var(--emerald-soft)', color: 'var(--emerald)', border: '1.5px solid var(--emerald)' }}>
          <CheckCircle2 size={18} />
          <span>{savedToast}</span>
        </div>
      )}

      {draft && (
        <form className="card" onSubmit={handleSave}>
          <div className="form-group">
            <label className="form-label" htmlFor="admin-hosp-select">{t.adminSelectHospital}</label>
            <select
              id="admin-hosp-select"
              className="select"
              value={selectedId}
              onChange={(e) => handleSelectChange(e.target.value)}
            >
              {hospitals.map((h) => (
                <option key={h.id} value={h.id}>
                  {h.name} ({h.type})
                </option>
              ))}
            </select>
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10 }}>
            <div className="form-group">
              <label className="form-label" htmlFor="admin-icu">{t.icuBedsFree}</label>
              <input
                id="admin-icu"
                type="number"
                min="0"
                max={draft.icu_total || 100}
                className="input"
                value={draft.icu_beds_free}
                onChange={(e) => setDraft({ ...draft, icu_beds_free: e.target.value })}
              />
            </div>
            <div className="form-group">
              <label className="form-label" htmlFor="admin-vent">{t.ventilatorsFree}</label>
              <input
                id="admin-vent"
                type="number"
                min="0"
                max="50"
                className="input"
                value={draft.ventilators_free}
                onChange={(e) => setDraft({ ...draft, ventilators_free: e.target.value })}
              />
            </div>
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10 }}>
            <div className="form-group">
              <label className="form-label" htmlFor="admin-trauma">Trauma Level (0-3)</label>
              <select
                id="admin-trauma"
                className="select"
                value={draft.trauma_level}
                onChange={(e) => setDraft({ ...draft, trauma_level: Number(e.target.value) })}
              >
                <option value={0}>0 (None)</option>
                <option value={1}>Level 1 (Comprehensive)</option>
                <option value={2}>Level 2 (Major)</option>
                <option value={3}>Level 3 (Stabilization)</option>
              </select>
            </div>
            <div className="form-group">
              <label className="form-label" htmlFor="admin-er">{t.erLoadLabel}</label>
              <select
                id="admin-er"
                className="select"
                value={draft.er_load}
                onChange={(e) => setDraft({ ...draft, er_load: e.target.value })}
              >
                <option value="low">Low</option>
                <option value="medium">Medium</option>
                <option value="high">High</option>
              </select>
            </div>
          </div>

          <div className="form-group">
            <label className="form-label" htmlFor="admin-spec">{t.specialistOnCall}</label>
            <input
              id="admin-spec"
              type="text"
              className="input"
              value={draft.specialist_on_call}
              onChange={(e) => setDraft({ ...draft, specialist_on_call: e.target.value })}
            />
          </div>

          <div className="form-group">
            <label className="form-label" htmlFor="admin-verified">Verified Date</label>
            <div style={{ display: 'flex', gap: 8 }}>
              <input
                id="admin-verified"
                type="date"
                className="input"
                value={draft.verified_on || ''}
                onChange={(e) => setDraft({ ...draft, verified_on: e.target.value })}
              />
              <button
                type="button"
                className="btn btn-outline"
                style={{ whiteSpace: 'nowrap' }}
                onClick={handleMarkVerifiedToday}
              >
                {t.adminMarkVerified}
              </button>
            </div>
          </div>

          <div className="form-label" style={{ marginTop: 12 }}>
            {lang === 'ta' ? 'சேவைகளை இயக்கு / நிறுத்து:' : 'Toggle Hospital Services:'}
          </div>
          <div className="admin-services-grid" style={{ marginBottom: 14 }}>
            {TOGGLEABLE_SERVICES.map((key) => {
              const isOn = Boolean(draft[key]);
              return (
                <button
                  key={key}
                  type="button"
                  className={`service-toggle ${isOn ? 'on' : ''}`}
                  onClick={() => setDraft({ ...draft, [key]: !isOn })}
                >
                  <span>{getFacilityLabel(key, lang)}</span>
                  <strong>{isOn ? 'ON' : 'OFF'}</strong>
                </button>
              );
            })}
          </div>

          <button type="submit" className="btn btn-emerald" style={{ width: '100%' }}>
            <Save size={20} />
            <span>{t.adminSaveBtn}</span>
          </button>
        </form>
      )}
    </div>
  );
}
