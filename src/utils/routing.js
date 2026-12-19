const OSRM_BASE = 'https://router.project-osrm.org';

/**
 * Fetches road duration (seconds) & distance (meters) from origin to all hospitals
 * in a single OSRM Table API call. Throws on failure/timeout so caller can fall back.
 */
export async function fetchOsrmTable(origin, hospitals, timeoutMs = 4500) {
  if (!origin || !Array.isArray(hospitals) || hospitals.length === 0) {
    return { metrics: {}, ok: false };
  }

  const coords = [
    `${origin.lng},${origin.lat}`,
    ...hospitals.map((h) => `${h.lng},${h.lat}`)
  ].join(';');

  const url = `${OSRM_BASE}/table/v1/driving/${coords}?sources=0&annotations=duration,distance`;
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);

  try {
    const response = await fetch(url, { signal: controller.signal });
    clearTimeout(timer);

    if (!response.ok) {
      throw new Error(`OSRM HTTP ${response.status}`);
    }

    const data = await response.json();
    if (data.code !== 'Ok' || !data.durations?.[0] || !data.distances?.[0]) {
      throw new Error('OSRM returned invalid table payload');
    }

    const durations = data.durations[0];
    const distances = data.distances[0];
    const metrics = {};

    hospitals.forEach((h, idx) => {
      const dur = durations[idx + 1];
      const dist = distances[idx + 1];
      if (typeof dur === 'number' && typeof dist === 'number') {
        metrics[h.id] = {
          durationSeconds: dur,
          distanceMeters: dist
        };
      }
    });

    return { metrics, ok: true };
  } catch (err) {
    clearTimeout(timer);
    return { metrics: {}, ok: false, error: err?.message || 'OSRM failed' };
  }
}

/**
 * Fetches driving polyline geometry between origin and a single destination hospital.
 */
export async function fetchOsrmRouteGeometry(origin, destination, timeoutMs = 4000) {
  if (!origin || !destination) return null;

  const url = `${OSRM_BASE}/route/v1/driving/${origin.lng},${origin.lat};${destination.lng},${destination.lat}?overview=full&geometries=geojson`;
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);

  try {
    const res = await fetch(url, { signal: controller.signal });
    clearTimeout(timer);
    if (!res.ok) return null;
    const data = await res.json();
    const coords = data?.routes?.[0]?.geometry?.coordinates;
    if (!Array.isArray(coords)) return null;
    // Convert [lng, lat] -> [lat, lng] for Leaflet
    return coords.map(([lng, lat]) => [lat, lng]);
  } catch {
    clearTimeout(timer);
    return null;
  }
}
