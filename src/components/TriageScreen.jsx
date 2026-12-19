import React, { useState } from 'react';
import {
  Brain,
  Bone,
  Droplets,
  HeartPulse,
  Flame,
  Baby,
  Users,
  Activity,
  AlertTriangle,
  Stethoscope,
  MapPin,
  Mic,
  MicOff,
  Navigation,
  ChevronRight,
  X
} from 'lucide-react';
import { CHENNAI_LOCATIONS, UI_TEXT } from '../utils/i18n';
import { isSpeechSupported, startVoiceRecognition } from '../utils/voiceTriage';

const INJURY_ICONS = {
  head: Brain,
  spine: Activity,
  severe_bleeding: Droplets,
  chest_abdomen: Stethoscope,
  fracture: Bone,
  burns: Flame,
  cardiac: HeartPulse,
  child: Baby,
  pregnancy: Users,
  multiple_injuries: AlertTriangle
};

const INJURY_ORDER = [
  'head',
  'spine',
  'severe_bleeding',
  'chest_abdomen',
  'fracture',
  'burns',
  'cardiac',
  'child',
  'pregnancy',
  'multiple_injuries'
];

export default function TriageScreen({
  lang,
  rules,
  location,
  gpsStatus,
  onUseGps,
  onSelectPresetLocation,
  selectedInjury,
  isCritical,
  onToggleCritical,
  onSelectInjuryAndSearch
}) {
  const t = UI_TEXT[lang];
  const [showLocationModal, setShowLocationModal] = useState(false);
  const [customLat, setCustomLat] = useState(String(location.lat));
  const [customLng, setCustomLng] = useState(String(location.lng));
  const [listening, setListening] = useState(false);
  const [voiceTranscript, setVoiceTranscript] = useState('');
  const [voiceNotice, setVoiceNotice] = useState('');

  const speechAvailable = isSpeechSupported();

  const handleVoiceTap = () => {
    if (!speechAvailable) {
      setVoiceNotice(t.voiceUnsupported);
      return;
    }
    setVoiceNotice('');
    setListening(true);
    startVoiceRecognition({
      lang,
      onResult: (transcript, parsed) => {
        setVoiceTranscript(transcript);
        if (parsed.isCritical && !isCritical) {
          onToggleCritical(true);
        }
        if (parsed.injuryId) {
          onSelectInjuryAndSearch(parsed.injuryId, parsed.isCritical || isCritical);
        } else {
          setVoiceNotice(
            lang === 'ta'
              ? 'காயத்தின் வகை புரியவில்லை — கீழே உள்ள பட்டனைத் தட்டவும்.'
              : 'Could not match injury keyword — please tap an injury button below.'
          );
        }
      },
      onError: () => {
        setVoiceNotice(
          lang === 'ta' ? 'குரல் உள்ளீடு தோல்வியுற்றது' : 'Voice capture failed. Please tap an injury.'
        );
      },
      onEnd: () => {
        setListening(false);
      }
    });
  };

  const handleApplyCustom = (e) => {
    e.preventDefault();
    const lat = parseFloat(customLat);
    const lng = parseFloat(customLng);
    if (!Number.isNaN(lat) && !Number.isNaN(lng)) {
      onSelectPresetLocation({
        id: 'custom',
        label: `Custom (${lat.toFixed(4)}, ${lng.toFixed(4)})`,
        lat,
        lng
      });
      setShowLocationModal(false);
    }
  };

  return (
    <div>
      {/* Location Card */}
      <div className="card location-card">
        <div className="location-info">
          <MapPin size={22} color="#dc2626" style={{ marginTop: 2, flexShrink: 0 }} />
          <div>
            <div className="location-title">
              {gpsStatus === 'detecting'
                ? t.detectingGps
                : gpsStatus === 'gps'
                ? t.gpsActive
                : t.demoLocation}
            </div>
            <div className="location-name">{location.label}</div>
          </div>
        </div>
        <button
          type="button"
          className="btn btn-outline"
          style={{ minHeight: 48, padding: '8px 14px', fontSize: '0.9rem' }}
          onClick={() => {
            setCustomLat(String(location.lat));
            setCustomLng(String(location.lng));
            setShowLocationModal(true);
          }}
        >
          {t.changeLocation}
        </button>
      </div>

      {/* Voice Input */}
      <button
        type="button"
        className={`voice-btn ${listening ? 'listening' : ''}`}
        onClick={handleVoiceTap}
      >
        {listening ? <MicOff size={22} /> : <Mic size={22} />}
        <span>{listening ? t.voiceListening : t.voicePrompt}</span>
      </button>

      {voiceTranscript && (
        <div className="status-banner warning" style={{ marginBottom: 10 }}>
          <span>
            {t.voiceRecognized} &ldquo;{voiceTranscript}&rdquo;
          </span>
        </div>
      )}
      {voiceNotice && (
        <div className="status-banner warning" style={{ marginBottom: 10 }}>
          <span>{voiceNotice}</span>
        </div>
      )}

      {/* Unconscious / Critical Toggle */}
      <button
        type="button"
        className={`critical-toggle ${isCritical ? 'active' : ''}`}
        onClick={() => onToggleCritical(!isCritical)}
        aria-pressed={isCritical}
      >
        <div>
          <div style={{ fontSize: '1.08rem', fontWeight: 900 }}>{t.unconsciousCritical}</div>
          <div style={{ fontSize: '0.82rem', opacity: isCritical ? 0.92 : 0.78, marginTop: 2 }}>
            {t.unconsciousSub}
          </div>
        </div>
        <div className="toggle-switch" aria-hidden="true">
          <div className="toggle-knob" />
        </div>
      </button>

      {/* Injury Selection Grid */}
      <h2 className="section-heading">{t.selectInjury}</h2>
      <div className="injury-grid">
        {INJURY_ORDER.map((injuryId) => {
          const rule = rules?.injuries?.[injuryId];
          if (!rule) return null;
          const Icon = INJURY_ICONS[injuryId] || AlertTriangle;
          const label = lang === 'ta' ? rule.label_ta : rule.label_en;
          const isSelected = selectedInjury === injuryId;

          return (
            <button
              key={injuryId}
              type="button"
              className={`injury-btn ${isSelected ? 'selected' : ''}`}
              onClick={() => onSelectInjuryAndSearch(injuryId, isCritical)}
            >
              <div className="injury-icon-circle">
                <Icon size={24} />
              </div>
              <span>{label}</span>
            </button>
          );
        })}
      </div>

      {selectedInjury && (
        <button
          type="button"
          className="btn btn-primary"
          style={{ width: '100%', marginTop: 14 }}
          onClick={() => onSelectInjuryAndSearch(selectedInjury, isCritical)}
        >
          <span>{t.findHospitals}</span>
          <ChevronRight size={20} />
        </button>
      )}

      {/* Change Location Modal */}
      {showLocationModal && (
        <div className="modal-backdrop" onClick={() => setShowLocationModal(false)}>
          <div className="modal-sheet" onClick={(e) => e.stopPropagation()}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 12 }}>
              <h3 style={{ margin: 0, fontSize: '1.1rem', fontWeight: 900 }}>{t.changeLocation}</h3>
              <button
                type="button"
                className="btn btn-outline"
                style={{ minHeight: 44, padding: '6px 10px' }}
                onClick={() => setShowLocationModal(false)}
              >
                <X size={20} />
              </button>
            </div>

            <button
              type="button"
              className="btn btn-blue"
              style={{ width: '100%', marginBottom: 12 }}
              onClick={() => {
                onUseGps();
                setShowLocationModal(false);
              }}
            >
              <Navigation size={18} />
              <span>{t.useMyGps}</span>
            </button>

            <div style={{ fontWeight: 800, fontSize: '0.88rem', marginBottom: 8 }}>
              {lang === 'ta' ? 'சென்னை விபத்து முக்கிய இடங்கள் (மாதிரி):' : 'Chennai Accident Hotspots (Demo):'}
            </div>

            <div style={{ display: 'flex', flexDirection: 'column', gap: 8, marginBottom: 14 }}>
              {CHENNAI_LOCATIONS.map((loc) => (
                <button
                  key={loc.id}
                  type="button"
                  className="btn btn-outline"
                  style={{ justifyContent: 'flex-start', textAlign: 'left', minHeight: 52 }}
                  onClick={() => {
                    onSelectPresetLocation({
                      id: loc.id,
                      label: lang === 'ta' ? loc.name_ta : loc.name_en,
                      lat: loc.lat,
                      lng: loc.lng
                    });
                    setShowLocationModal(false);
                  }}
                >
                  <MapPin size={18} color="#dc2626" />
                  <span>{lang === 'ta' ? loc.name_ta : loc.name_en}</span>
                </button>
              ))}
            </div>

            <form onSubmit={handleApplyCustom} style={{ borderTop: '1px solid var(--border)', paddingTop: 12 }}>
              <div style={{ fontWeight: 800, fontSize: '0.86rem', marginBottom: 8 }}>
                {lang === 'ta' ? 'தனிப்பயன் GPS ஆயத்தொலைவுகள்:' : 'Custom Coordinates:'}
              </div>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8, marginBottom: 8 }}>
                <input
                  type="number"
                  step="any"
                  className="input"
                  value={customLat}
                  onChange={(e) => setCustomLat(e.target.value)}
                  placeholder="Lat"
                />
                <input
                  type="number"
                  step="any"
                  className="input"
                  value={customLng}
                  onChange={(e) => setCustomLng(e.target.value)}
                  placeholder="Lng"
                />
              </div>
              <button type="submit" className="btn btn-primary" style={{ width: '100%' }}>
                {lang === 'ta' ? 'இந்த இடத்தைப் பயன்படுத்து' : 'Set Custom Location'}
              </button>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
