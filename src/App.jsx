import React, { useEffect, useMemo, useState, useCallback } from 'react';
import { Stethoscope, MapPin, Shield } from 'lucide-react';
import EmergencyHeader from './components/EmergencyHeader';
import TriageScreen from './components/TriageScreen';
import ResultsScreen from './components/ResultsScreen';
import HospitalDetailScreen from './components/HospitalDetailScreen';
import AdminScreen from './components/AdminScreen';
import { CHENNAI_LOCATIONS, UI_TEXT } from './utils/i18n';
import { haversineKm, matchAndRankHospitals } from './utils/matching';
import { fetchOsrmTable } from './utils/routing';

const LS_HOSPITALS_KEY = 'goldenhour_hospitals_v1';
const LS_RULES_KEY = 'goldenhour_rules_v1';
const LS_DARK_KEY = 'goldenhour_dark_v1';
const LS_LANG_KEY = 'goldenhour_lang_v1';

const DEFAULT_ORIGIN = {
  id: CHENNAI_LOCATIONS[0].id,
  label: CHENNAI_LOCATIONS[0].name_en,
  lat: CHENNAI_LOCATIONS[0].lat,
  lng: CHENNAI_LOCATIONS[0].lng
};

export default function App() {
  const [lang, setLang] = useState(() => localStorage.getItem(LS_LANG_KEY) || 'en');
  const [darkMode, setDarkMode] = useState(() => localStorage.getItem(LS_DARK_KEY) === 'true');
  const [isOnline, setIsOnline] = useState(() =>
    typeof navigator !== 'undefined' ? navigator.onLine : true
  );
  const [installPrompt, setInstallPrompt] = useState(null);

  const [screen, setScreen] = useState('triage'); // 'triage' | 'results' | 'detail' | 'admin'
  const [rules, setRules] = useState(null);
  const [hospitals, setHospitals] = useState([]);
  const [dataError, setDataError] = useState('');

  const [origin, setOrigin] = useState(DEFAULT_ORIGIN);
  const [gpsStatus, setGpsStatus] = useState('detecting'); // 'detecting' | 'gps' | 'demo'

  const [selectedInjury, setSelectedInjury] = useState('head');
  const [isCritical, setIsCritical] = useState(false);

  const [routeMetricsMap, setRouteMetricsMap] = useState({});
  const [osrmFallback, setOsrmFallback] = useState(false);
  const [routingLoading, setRoutingLoading] = useState(false);
  const [selectedHospitalId, setSelectedHospitalId] = useState(null);

  const t = UI_TEXT[lang];

  // Apply dark mode attribute
  useEffect(() => {
    document.documentElement.setAttribute('data-theme', darkMode ? 'dark' : 'light');
    localStorage.setItem(LS_DARK_KEY, String(darkMode));
  }, [darkMode]);

  useEffect(() => {
    localStorage.setItem(LS_LANG_KEY, lang);
  }, [lang]);

  // Online / Offline listeners + PWA install prompt
  useEffect(() => {
    const goOnline = () => setIsOnline(true);
    const goOffline = () => setIsOnline(false);
    const handleBeforeInstall = (e) => {
      e.preventDefault();
      setInstallPrompt(e);
    };

    window.addEventListener('online', goOnline);
    window.addEventListener('offline', goOffline);
    window.addEventListener('beforeinstallprompt', handleBeforeInstall);

    return () => {
      window.removeEventListener('online', goOnline);
      window.removeEventListener('offline', goOffline);
      window.removeEventListener('beforeinstallprompt', handleBeforeInstall);
    };
  }, []);

  // Load rules.json and hospitals.json with localStorage offline cache
  useEffect(() => {
    let mounted = true;

    async function loadData() {
      const cachedRules = localStorage.getItem(LS_RULES_KEY);
      const cachedHospitals = localStorage.getItem(LS_HOSPITALS_KEY);

      if (cachedRules) {
        try {
          setRules(JSON.parse(cachedRules));
        } catch {
          // ignore malformed cache
        }
      }
      if (cachedHospitals) {
        try {
          setHospitals(JSON.parse(cachedHospitals));
        } catch {
          // ignore malformed cache
        }
      }

      try {
        const [rulesRes, hospitalsRes] = await Promise.all([
          fetch('/data/rules.json'),
          fetch('/data/hospitals.json')
        ]);

        if (rulesRes.ok) {
          const rulesJson = await rulesRes.json();
          if (mounted) {
            setRules(rulesJson);
            localStorage.setItem(LS_RULES_KEY, JSON.stringify(rulesJson));
          }
        }

        // Preserve admin edits if already stored in localStorage; otherwise seed from hospitals.json
        if (hospitalsRes.ok && !cachedHospitals) {
          const hospitalsJson = await hospitalsRes.json();
          if (mounted) {
            setHospitals(hospitalsJson);
            localStorage.setItem(LS_HOSPITALS_KEY, JSON.stringify(hospitalsJson));
          }
        }
      } catch {
        if (mounted && (!cachedRules || !cachedHospitals)) {
          setDataError('Could not load hospital dataset. Check connection.');
        }
      }
    }

    loadData();
    return () => {
      mounted = false;
    };
  }, []);

  const detectGps = useCallback((forceOutsideChennai = false) => {
    if (!navigator.geolocation) {
      setGpsStatus('demo');
      return;
    }
    setGpsStatus('detecting');
    navigator.geolocation.getCurrentPosition(
      (pos) => {
        const lat = pos.coords.latitude;
        const lng = pos.coords.longitude;
        const distFromChennai = haversineKm(lat, lng, 13.0827, 80.2707);
        if (forceOutsideChennai || distFromChennai <= 80) {
          setOrigin({
            id: 'gps',
            label: `GPS (${lat.toFixed(4)}, ${lng.toFixed(4)})`,
            lat,
            lng
          });
          setGpsStatus('gps');
        } else {
          // Tester is outside Chennai metro; keep Guindy Chennai demo default so Chennai hospitals are nearby
          setOrigin(DEFAULT_ORIGIN);
          setGpsStatus('demo');
        }
      },
      () => {
        setOrigin(DEFAULT_ORIGIN);
        setGpsStatus('demo');
      },
      { enableHighAccuracy: true, timeout: 4500, maximumAge: 60000 }
    );
  }, []);

  useEffect(() => {
    detectGps(false);
  }, [detectGps]);

  // Fetch OSRM travel times whenever origin or hospitals change
  useEffect(() => {
    if (!hospitals.length) return;
    if (!isOnline) {
      setRouteMetricsMap({});
      setOsrmFallback(true);
      return;
    }

    let cancelled = false;
    setRoutingLoading(true);
    fetchOsrmTable(origin, hospitals, 4500).then((res) => {
      if (cancelled) return;
      setRoutingLoading(false);
      if (res.ok) {
        setRouteMetricsMap(res.metrics);
        setOsrmFallback(false);
      } else {
        setRouteMetricsMap({});
        setOsrmFallback(true);
      }
    });

    return () => {
      cancelled = true;
    };
  }, [origin.lat, origin.lng, hospitals.length, isOnline]);

  const activeRule = rules?.injuries?.[selectedInjury] || null;

  const matchingResult = useMemo(() => {
    return matchAndRankHospitals({
      hospitals,
      rule: activeRule,
      origin,
      routeMetricsMap,
      isCritical,
      weights: rules?.scoring_weights
    });
  }, [hospitals, activeRule, origin, routeMetricsMap, isCritical, rules]);

  const selectedHospitalItem = useMemo(() => {
    const allItems = [
      ...matchingResult.fullMatches,
      ...matchingResult.partialMatches,
      ...matchingResult.skippedNearer
    ];
    return allItems.find((item) => item.hospital.id === selectedHospitalId) || allItems[0] || null;
  }, [matchingResult, selectedHospitalId]);

  const handleSelectInjuryAndSearch = (injuryId, criticalVal) => {
    setSelectedInjury(injuryId);
    setIsCritical(Boolean(criticalVal));
    setScreen('results');
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const handleOpenHospitalDetail = (item) => {
    setSelectedHospitalId(item.hospital.id);
    setScreen('detail');
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const handleUpdateHospital = (updatedHospital) => {
    setHospitals((prev) => {
      const next = prev.map((h) => (h.id === updatedHospital.id ? updatedHospital : h));
      localStorage.setItem(LS_HOSPITALS_KEY, JSON.stringify(next));
      return next;
    });
  };

  const handleResetHospitals = async () => {
    try {
      const res = await fetch('/data/hospitals.json', { cache: 'no-store' });
      if (res.ok) {
        const fresh = await res.json();
        setHospitals(fresh);
        localStorage.setItem(LS_HOSPITALS_KEY, JSON.stringify(fresh));
        return fresh;
      }
    } catch {
      // ignore if offline
    }
    return hospitals;
  };

  const handleInstallClick = async () => {
    if (!installPrompt) return;
    installPrompt.prompt();
    await installPrompt.userChoice;
    setInstallPrompt(null);
  };

  return (
    <div className="app-shell">
      <EmergencyHeader
        lang={lang}
        onToggleLang={() => setLang((prev) => (prev === 'en' ? 'ta' : 'en'))}
        darkMode={darkMode}
        onToggleDark={() => setDarkMode((prev) => !prev)}
        isOnline={isOnline}
        canInstall={Boolean(installPrompt)}
        onInstallClick={handleInstallClick}
      />

      <main className="container">
        {dataError && (
          <div className="status-banner warning">
            <span>{dataError}</span>
          </div>
        )}

        {screen === 'triage' && rules && (
          <TriageScreen
            lang={lang}
            rules={rules}
            location={origin}
            gpsStatus={gpsStatus}
            onUseGps={() => detectGps(true)}
            onSelectPresetLocation={(loc) => {
              setOrigin(loc);
              setGpsStatus('demo');
            }}
            selectedInjury={selectedInjury}
            isCritical={isCritical}
            onToggleCritical={setIsCritical}
            onSelectInjuryAndSearch={handleSelectInjuryAndSearch}
          />
        )}

        {screen === 'results' && rules && (
          <ResultsScreen
            lang={lang}
            origin={origin}
            rule={activeRule}
            isCritical={isCritical}
            onToggleCritical={setIsCritical}
            matchingResult={matchingResult}
            osrmFallback={osrmFallback}
            routingLoading={routingLoading}
            isOnline={isOnline}
            onBackToTriage={() => setScreen('triage')}
            onOpenHospitalDetail={handleOpenHospitalDetail}
          />
        )}

        {screen === 'detail' && selectedHospitalItem && (
          <HospitalDetailScreen
            lang={lang}
            origin={origin}
            hospitalItem={selectedHospitalItem}
            rules={rules}
            selectedInjury={selectedInjury}
            isCritical={isCritical}
            onBackToResults={() => setScreen('results')}
          />
        )}

        {screen === 'admin' && (
          <AdminScreen
            lang={lang}
            hospitals={hospitals}
            onUpdateHospital={handleUpdateHospital}
            onResetHospitals={handleResetHospitals}
          />
        )}
      </main>

      <footer className="app-footer">
        <strong>{t.footerDisclaimer}</strong>
      </footer>

      <nav className="bottom-nav" aria-label="Main navigation">
        <button
          type="button"
          className={`nav-item ${screen === 'triage' ? 'active' : ''}`}
          onClick={() => setScreen('triage')}
        >
          <Stethoscope size={20} />
          <span>{t.triageTab}</span>
        </button>
        <button
          type="button"
          className={`nav-item ${screen === 'results' || screen === 'detail' ? 'active' : ''}`}
          onClick={() => setScreen('results')}
        >
          <MapPin size={20} />
          <span>{t.resultsTab}</span>
        </button>
        <button
          type="button"
          className={`nav-item ${screen === 'admin' ? 'active' : ''}`}
          onClick={() => setScreen('admin')}
        >
          <Shield size={20} />
          <span>{t.adminTab}</span>
        </button>
      </nav>
    </div>
  );
}
