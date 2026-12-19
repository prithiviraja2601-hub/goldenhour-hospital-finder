# GoldenHour Hospital Finder (PWA)

> **Emergency Care that Saves Crash Victims** — Mobile-first, installable PWA for ambulance drivers, nurses/paramedics, and hospital admins in Chennai, Tamil Nadu.

## Features Implemented
- **Home / Triage Screen**:
  - Auto-detects GPS location with a **Change Location** modal (Chennai hotspots: Guindy/Kathipara, OMR Sholinganallur, GST Road Tambaram, ECR Neelankarai, Koyambedu, NH16 Red Hills, Anna Salai, plus custom lat/lng).
  - **10 injury type buttons** (Head, Spine, Severe Bleeding, Chest/Abdomen, Fracture, Burns, Cardiac, Child, Pregnancy, Multiple Injuries) with large >= 56px touch targets.
  - **Unconscious / Critical** high-contrast toggle.
  - **Voice Input** via browser Web Speech API (`en-IN` / `ta-IN`).
  - Always-visible **Call 108** and **Call 112** buttons.
  - **English / Tamil** language switch and **Night Driving** dark mode toggle.
- **Results Screen**:
  - Filters out hospitals missing any `must_have` facility in [rules.json](file:///c:/Users/Prithivi%20Raj%20A/Emergency%20Care/public/data/rules.json) and ranks by `0.5*travel_time_score + 0.3*facility_match_percent + 0.1*bed_availability + 0.1*verification_freshness`.
  - Uses the free **OSRM API** (`https://router.project-osrm.org`) for road ETA & route polyline, with automatic **straight-line Haversine fallback** and banner notice if OSRM is unreachable.
  - **Skipped Nearer Hospitals** section explaining why closer facilities were excluded.
  - **Top 3 hospital cards** with ETA, distance, matched facility ticks, ICU beds free, `Verified X days ago` badge, `Demo data` label, **Navigate** (Google Maps), **Call**, and **Pre-Alert**.
  - **Best Partial Match** fallback clearly marked in amber if no hospital satisfies all `must_have` items.
  - Interactive **Leaflet + OpenStreetMap** map showing patient, ranked hospitals, and skipped hospitals.
- **Hospital Detail + Pre-Alert Screen**:
  - Full facility checklist, specialists on call, ICU/ventilator counts (labeled *"Demo data - needs hospital integration"*).
  - Nurse/paramedic **Pre-Alert** form generating messages like `"Head injury, 28M, critical, ETA 12 min. Needs CT + neurosurgeon + ICU"` and opening **WhatsApp**, **SMS**, or **Copy**.
- **Hospital Admin Portal**:
  - PIN-protected demo portal (Demo PIN: `1080`) to update ICU beds, ventilators, trauma level, ER load, specialists on call, verified date, and facility toggles (persisted in `localStorage` with a reset option).
- **Offline PWA Support**:
  - Installable via [manifest.json](file:///c:/Users/Prithivi%20Raj%20A/Emergency%20Care/public/manifest.json) and [sw.js](file:///c:/Users/Prithivi%20Raj%20A/Emergency%20Care/public/sw.js), caching rules and all 40 Chennai hospitals in `localStorage` + Service Worker cache.

## Quick Start
```bash
npm install
npm run dev
```

## Run Tests & Build
```bash
npm test
npm run build
```

Deploy the `dist/` folder directly to **Netlify** ([netlify.toml](file:///c:/Users/Prithivi%20Raj%20A/Emergency%20Care/netlify.toml) included) or **Vercel** ([vercel.json](file:///c:/Users/Prithivi%20Raj%20A/Emergency%20Care/vercel.json) included).

> **Disclaimer:** Decision-support tool. Does not replace medical triage. Call 108/112.
