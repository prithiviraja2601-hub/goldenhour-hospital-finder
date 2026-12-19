import React, { useEffect, useRef, useState } from 'react';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { getFacilityLabel, UI_TEXT } from '../utils/i18n';
import { fetchOsrmRouteGeometry } from '../utils/routing';

function createDivMarker(label, bgColor, borderColor = '#ffffff', size = 32) {
  return L.divIcon({
    className: 'custom-map-pin',
    iconSize: [size, size],
    iconAnchor: [size / 2, size / 2],
    html: `<div style="
      width:${size}px;
      height:${size}px;
      border-radius:50%;
      background:${bgColor};
      border:3px solid ${borderColor};
      color:#ffffff;
      font-weight:900;
      font-size:${Math.round(size * 0.42)}px;
      display:flex;
      align-items:center;
      justify-content:center;
      box-shadow:0 2px 8px rgba(0,0,0,0.4);
    ">${label}</div>`
  });
}

export default function HospitalMap({
  lang,
  origin,
  displayedMatches,
  skippedNearer,
  isPartialFallback,
  isOnline,
  onSelectHospital
}) {
  const t = UI_TEXT[lang];
  const containerRef = useRef(null);
  const mapRef = useRef(null);
  const layerGroupRef = useRef(null);
  const [tileError, setTileError] = useState(false);

  useEffect(() => {
    if (!containerRef.current || mapRef.current) return;

    const map = L.map(containerRef.current, {
      center: [origin.lat, origin.lng],
      zoom: 12,
      zoomControl: true
    });

    const tiles = L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '&copy; OpenStreetMap contributors',
      maxZoom: 18
    });

    tiles.on('tileerror', () => {
      setTileError(true);
    });
    tiles.on('tileload', () => {
      setTileError(false);
    });

    tiles.addTo(map);
    layerGroupRef.current = L.layerGroup().addTo(map);
    mapRef.current = map;

    return () => {
      map.remove();
      mapRef.current = null;
      layerGroupRef.current = null;
    };
  }, []);

  useEffect(() => {
    const map = mapRef.current;
    const group = layerGroupRef.current;
    if (!map || !group) return;

    group.clearLayers();
    const boundsPoints = [[origin.lat, origin.lng]];

    // Patient marker
    const patientMarker = L.marker([origin.lat, origin.lng], {
      icon: createDivMarker('+', '#dc2626', '#fef08a', 34),
      zIndexOffset: 1000
    });
    patientMarker.bindPopup(`<strong>${t.patientPin}</strong><br/>${origin.label || ''}`);
    patientMarker.addTo(group);

    // Skipped nearer hospitals
    skippedNearer.forEach((item) => {
      const h = item.hospital;
      boundsPoints.push([h.lat, h.lng]);
      const missingText = item.missingMustHave
        .map((k) => getFacilityLabel(k, lang))
        .join(', ');
      const marker = L.marker([h.lat, h.lng], {
        icon: createDivMarker('✕', '#64748b', '#fca5a5', 26),
        zIndexOffset: 200
      });
      marker.bindPopup(
        `<strong>${h.name}</strong><br/>` +
          `<span style="color:#dc2626;font-weight:700;">${t.missingLabel} ${missingText}</span><br/>` +
          `${item.distanceKm} km`
      );
      marker.addTo(group);
    });

    // Matched (or partial) hospitals
    displayedMatches.forEach((item, index) => {
      const h = item.hospital;
      boundsPoints.push([h.lat, h.lng]);
      const color = isPartialFallback ? '#d97706' : '#059669';
      const marker = L.marker([h.lat, h.lng], {
        icon: createDivMarker(String(index + 1), color, '#ffffff', 32),
        zIndexOffset: 600 - index * 10
      });
      marker.bindPopup(
        `<strong>#${index + 1} ${h.name}</strong><br/>` +
          `${item.etaMinutes} min (${item.distanceKm} km)<br/>` +
          `ICU free: ${h.icu_beds_free} (Demo)`
      );
      marker.on('click', () => {
        onSelectHospital?.(item);
      });
      marker.addTo(group);
    });

    if (boundsPoints.length > 1) {
      map.fitBounds(boundsPoints, { padding: [32, 32], maxZoom: 14 });
    } else {
      map.setView([origin.lat, origin.lng], 13);
    }

    // Draw driving route to #1 ranked hospital
    let cancelled = false;
    const topTarget = displayedMatches[0]?.hospital;
    if (topTarget) {
      fetchOsrmRouteGeometry(origin, topTarget).then((coords) => {
        if (cancelled || !layerGroupRef.current) return;
        const routeLine = coords
          ? L.polyline(coords, {
              color: isPartialFallback ? '#d97706' : '#059669',
              weight: 5,
              opacity: 0.85
            })
          : L.polyline(
              [
                [origin.lat, origin.lng],
                [topTarget.lat, topTarget.lng]
              ],
              {
                color: isPartialFallback ? '#d97706' : '#059669',
                weight: 4,
                dashArray: '8, 8',
                opacity: 0.8
              }
            );
        routeLine.addTo(layerGroupRef.current);
      });
    }

    return () => {
      cancelled = true;
    };
  }, [origin, displayedMatches, skippedNearer, isPartialFallback, lang, t]);

  return (
    <div>
      <div className="map-wrap" aria-label={t.mapTitle}>
        <div ref={containerRef} style={{ height: '100%', width: '100%' }} />
      </div>
      {(!isOnline || tileError) && (
        <div className="status-banner warning" style={{ marginTop: -6 }}>
          <span>
            {lang === 'ta'
              ? 'ஆஃப்லைன் வரைபடம்: மருத்துவமனை தூரம் & நேரம் தொடர்ந்து செயல்படும்.'
              : 'Map tiles unavailable offline — hospital coordinates, distances & ETAs remain active.'}
          </span>
        </div>
      )}
    </div>
  );
}
