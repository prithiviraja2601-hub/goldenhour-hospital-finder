import React, { useState } from 'react';
import {
  CheckCircle2,
  AlertTriangle,
  Navigation,
  Phone,
  Send,
  ArrowLeft,
  ShieldAlert,
  Clock,
  BedDouble,
  ChevronDown,
  ChevronUp
} from 'lucide-react';
import { getFacilityLabel, UI_TEXT } from '../utils/i18n';
import HospitalMap from './HospitalMap';

export default function ResultsScreen({
  lang,
  origin,
  rule,
  isCritical,
  onToggleCritical,
  matchingResult,
  osrmFallback,
  routingLoading,
  isOnline,
  onBackToTriage,
  onOpenHospitalDetail
}) {
  const t = UI_TEXT[lang];
  const [showAll, setShowAll] = useState(false);

  const { fullMatches, partialMatches, skippedNearer, isPartialFallback } = matchingResult;
  const activeList = isPartialFallback ? partialMatches : fullMatches;
  const displayedList = showAll ? activeList : activeList.slice(0, 3);

  const injuryLabel = rule ? (lang === 'ta' ? rule.label_ta : rule.label_en) : '';

  const formatVerifiedBadge = (days) => {
    if (days === 0) return t.verifiedToday;
    if (days === 1) return t.verifiedOneDayAgo;
    return t.verifiedDaysAgo.replace('{days}', String(days));
  };

  return (
    <div>
      {/* Top Triage Summary Bar */}
      <div className="card" style={{ display: 'flex', flexWrap: 'wrap', gap: 10, alignItems: 'center', justifyContent: 'space-between' }}>
        <div>
          <div style={{ fontSize: '0.78rem', fontWeight: 800, color: 'var(--text-muted)', textTransform: 'uppercase' }}>
            {origin.label}
          </div>
          <div style={{ fontSize: '1.15rem', fontWeight: 900, color: 'var(--red)' }}>
            {injuryLabel}
            {isCritical && (
              <span className="badge red" style={{ marginLeft: 8, verticalAlign: 'middle' }}>
                {t.conditionCritical}
              </span>
            )}
          </div>
        </div>
        <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
          <button
            type="button"
            className={`btn ${isCritical ? 'btn-primary' : 'btn-outline'}`}
            style={{ minHeight: 46, padding: '8px 12px', fontSize: '0.86rem' }}
            onClick={() => onToggleCritical(!isCritical)}
          >
            {isCritical ? t.conditionCritical : t.unconsciousCritical}
          </button>
          <button
            type="button"
            className="btn btn-outline"
            style={{ minHeight: 46, padding: '8px 12px', fontSize: '0.86rem' }}
            onClick={onBackToTriage}
          >
            <ArrowLeft size={16} />
            <span>{t.backToTriage}</span>
          </button>
        </div>
      </div>

      {/* OSRM Fallback or Loading Notice */}
      {routingLoading && (
        <div className="status-banner warning">
          <Clock size={18} />
          <span>
            {lang === 'ta'
              ? 'சாலை பயண நேரம் கணக்கிடப்படுகிறது (OSRM)...'
              : 'Calculating real-time road ETAs via OSRM...'}
          </span>
        </div>
      )}

      {!routingLoading && osrmFallback && (
        <div className="status-banner warning">
          <AlertTriangle size={18} />
          <span>{t.osrmFallbackNotice}</span>
        </div>
      )}

      {/* Partial Match Warning */}
      {isPartialFallback && (
        <div className="status-banner warning">
          <ShieldAlert size={20} />
          <span>{t.partialMatchWarning}</span>
        </div>
      )}

      {/* Skipped Nearer Hospitals (Key Feature) */}
      <div className="skipped-section">
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, fontWeight: 900, fontSize: '1rem', color: 'var(--amber)' }}>
          <ShieldAlert size={20} />
          <span>{t.skippedTitle}</span>
        </div>
        {skippedNearer.length === 0 ? (
          <div style={{ fontSize: '0.88rem', marginTop: 6, fontWeight: 600 }}>{t.skippedNone}</div>
        ) : (
          <>
            <div style={{ fontSize: '0.85rem', marginTop: 4, fontWeight: 700 }}>
              {t.skippedSubtitle}
            </div>
            {skippedNearer.slice(0, 4).map((item) => {
              const h = item.hospital;
              const missingLabels = item.missingMustHave
                .map((k) => getFacilityLabel(k, lang))
                .join(', ');
              return (
                <div key={h.id} className="skipped-item">
                  <div style={{ display: 'flex', justifyContent: 'space-between', gap: 8, fontWeight: 800 }}>
                    <span>{h.name}</span>
                    <span style={{ color: 'var(--text-muted)', whiteSpace: 'nowrap' }}>
                      {item.distanceKm} km ({item.etaMinutes} min)
                    </span>
                  </div>
                  <div style={{ fontSize: '0.84rem', color: 'var(--red)', fontWeight: 700, marginTop: 4 }}>
                    {t.missingLabel} {missingLabels}
                  </div>
                </div>
              );
            })}
          </>
        )}
      </div>

      {/* Live Map */}
      <HospitalMap
        lang={lang}
        origin={origin}
        displayedMatches={displayedList}
        skippedNearer={skippedNearer}
        isPartialFallback={isPartialFallback}
        isOnline={isOnline}
        onSelectHospital={(item) => onOpenHospitalDetail(item)}
      />

      {/* Top 3 Matching Hospitals */}
      <h2 className="section-heading">
        {isPartialFallback ? t.partialMatchTitle : t.topMatchesTitle}
      </h2>

      {displayedList.map((item, idx) => {
        const h = item.hospital;
        const mapsUrl = `https://www.google.com/maps/dir/?api=1&origin=${origin.lat},${origin.lng}&destination=${h.lat},${h.lng}&travelmode=driving`;

        return (
          <article
            key={h.id}
            className={`hospital-card ${
              isPartialFallback ? 'partial' : idx === 0 ? 'top-rank' : ''
            }`}
          >
            <div className="hospital-top">
              <div style={{ minWidth: 0 }}>
                <div className={`rank-pill ${isPartialFallback ? 'amber' : ''}`}>
                  <span>#{idx + 1}</span>
                  {isPartialFallback && <span>• {t.partialMatchBadge}</span>}
                  <span>• {item.facilityMatchPercent}% match</span>
                </div>
                <h3 style={{ margin: '6px 0 4px', fontSize: '1.14rem', fontWeight: 900 }}>
                  {h.name}
                </h3>
                <div style={{ fontSize: '0.84rem', color: 'var(--text-muted)' }}>
                  {h.address}
                </div>
              </div>

              <div className="eta-box">
                <div className="eta-number">{item.etaMinutes} min</div>
                <div className="eta-sub">
                  {item.distanceKm} km • {item.routingSource === 'osrm' ? t.etaRoad : t.etaEstimate}
                </div>
              </div>
            </div>

            <div className="badge-row">
              <span className="badge">
                {t.typeLabels[h.type] || h.type}
              </span>
              {h.trauma_level > 0 && (
                <span className="badge green">
                  {t.traumaLabel.replace('{level}', String(h.trauma_level))}
                </span>
              )}
              <span className="badge green">
                <BedDouble size={14} />
                {h.icu_beds_free} {t.icuBedsFree}
              </span>
              <span className="badge">
                {formatVerifiedBadge(item.verifiedDays)}
              </span>
              <span className="badge amber">
                {t.demoDataBadge}
              </span>
            </div>

            <div style={{ fontSize: '0.76rem', color: 'var(--text-muted)', fontWeight: 700 }}>
              {t.demoIntegrationNote}
            </div>

            {/* Matched & Missing Facility Chips */}
            <div className="facility-chips">
              {item.matchedMustHave.map((key) => (
                <span key={key} className="facility-chip">
                  <CheckCircle2 size={14} />
                  {getFacilityLabel(key, lang)}
                </span>
              ))}
              {item.matchedGoodToHave.slice(0, 3).map((key) => (
                <span key={key} className="facility-chip">
                  <CheckCircle2 size={14} />
                  {getFacilityLabel(key, lang)}
                </span>
              ))}
              {item.missingMustHave.map((key) => (
                <span key={key} className="facility-chip missing">
                  <AlertTriangle size={14} />
                  {t.missingLabel} {getFacilityLabel(key, lang)}
                </span>
              ))}
            </div>

            {/* Action Buttons */}
            <div className="card-actions">
              <a
                href={mapsUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="btn btn-emerald"
              >
                <Navigation size={18} />
                <span>{t.navigateBtn}</span>
              </a>
              <a href={`tel:${h.phone}`} className="btn btn-blue">
                <Phone size={18} />
                <span>{t.callBtn}</span>
              </a>
              <button
                type="button"
                className="btn btn-primary btn-prealert"
                onClick={() => onOpenHospitalDetail(item)}
              >
                <Send size={18} />
                <span>{t.preAlertBtn}</span>
              </button>
            </div>
          </article>
        );
      })}

      {activeList.length > 3 && (
        <button
          type="button"
          className="btn btn-outline"
          style={{ width: '100%', marginBottom: 14 }}
          onClick={() => setShowAll(!showAll)}
        >
          {showAll ? <ChevronUp size={18} /> : <ChevronDown size={18} />}
          <span>
            {showAll
              ? t.hideExtraMatches
              : t.showAllMatches.replace('{count}', String(activeList.length))}
          </span>
        </button>
      )}
    </div>
  );
}
