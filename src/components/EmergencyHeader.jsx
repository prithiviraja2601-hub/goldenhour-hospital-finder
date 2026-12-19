import React from 'react';
import { PhoneCall, Moon, Sun, Languages, Download, WifiOff, ShieldPlus } from 'lucide-react';
import { UI_TEXT } from '../utils/i18n';

export default function EmergencyHeader({
  lang,
  onToggleLang,
  darkMode,
  onToggleDark,
  isOnline,
  canInstall,
  onInstallClick
}) {
  const t = UI_TEXT[lang];

  return (
    <header className="emergency-header">
      <div className="header-inner">
        <div className="header-top-row">
          <div className="brand-wrap">
            <div className="brand-icon" aria-hidden="true">
              <ShieldPlus size={22} color="#ffffff" />
            </div>
            <div style={{ minWidth: 0 }}>
              <h1 className="brand-title">
                {t.appName} <span style={{ fontWeight: 500, fontSize: '0.92rem' }}>{t.appSubtitle}</span>
              </h1>
              <p className="brand-tagline">{t.tagline}</p>
            </div>
          </div>

          <div className="header-controls">
            {canInstall && (
              <button
                type="button"
                className="pill-btn"
                onClick={onInstallClick}
                aria-label={t.installApp}
              >
                <Download size={15} />
                <span>{t.installApp}</span>
              </button>
            )}
            <button
              type="button"
              className="pill-btn"
              onClick={onToggleLang}
              aria-label="Switch language"
            >
              <Languages size={15} />
              <span>{lang === 'en' ? 'தமிழ்' : 'EN'}</span>
            </button>
            <button
              type="button"
              className="pill-btn"
              onClick={onToggleDark}
              aria-label="Toggle night driving mode"
            >
              {darkMode ? <Sun size={15} /> : <Moon size={15} />}
              <span>{darkMode ? t.dayMode : t.nightMode}</span>
            </button>
          </div>
        </div>

        <div className="emergency-dial-row">
          <a href="tel:108" className="dial-btn" aria-label={t.call108}>
            <PhoneCall size={20} />
            <span>{t.call108}</span>
          </a>
          <a href="tel:112" className="dial-btn secondary" aria-label={t.call112}>
            <PhoneCall size={20} />
            <span>{t.call112}</span>
          </a>
        </div>

        {!isOnline && (
          <div className="status-banner offline" style={{ marginBottom: 0 }}>
            <WifiOff size={18} />
            <span>{t.offlineBanner}</span>
          </div>
        )}
      </div>
    </header>
  );
}
