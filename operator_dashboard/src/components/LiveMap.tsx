import React, { useEffect, useRef, useState } from 'react';
import maplibregl from 'maplibre-gl';
import 'maplibre-gl/dist/maplibre-gl.css';
import { Bus, Stop } from '../types';

// MapLibre is an open-source fork of mapbox-gl, so no access token is needed.
// Raster OpenStreetMap tiles keep the whole map stack free and account-less.
const OSM_STYLE: maplibregl.StyleSpecification = {
  version: 8,
  sources: {
    osm: {
      type: 'raster',
      tiles: ['https://tile.openstreetmap.org/{z}/{x}/{y}.png'],
      tileSize: 256,
      attribution: '© OpenStreetMap contributors',
    },
  },
  layers: [{ id: 'osm', type: 'raster', source: 'osm' }],
};

interface LiveMapProps {
  buses: Bus[];
  stops: Stop[];
}

// Popup content is built as raw HTML by maplibre's setHTML, and the values come
// from the database (bus / stop records). Escape every interpolated value so a
// crafted field (e.g. a bus id containing markup) cannot inject script into the
// operator's browser. Marker glyphs use textContent for the same reason.
const esc = (v: string | number): string =>
  String(v).replace(
    /[&<>"']/g,
    (c) =>
      ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c] as string),
  );

export const LiveMap: React.FC<LiveMapProps> = ({ buses, stops }) => {
  const mapContainer = useRef<HTMLDivElement>(null);
  const map = useRef<maplibregl.Map | null>(null);
  const busMarkers = useRef<Map<string, maplibregl.Marker>>(new Map());
  const stopMarkers = useRef<maplibregl.Marker[]>([]);
  // Click-to-select is wired up below; nothing renders the selection yet.
  const [, setSelectedBus] = useState<Bus | null>(null);
  const [ready, setReady] = useState(false);

  // Create the map exactly once.
  useEffect(() => {
    if (!mapContainer.current || map.current) return;

    const instance = new maplibregl.Map({
      container: mapContainer.current,
      style: OSM_STYLE,
      center: [85.324, 27.717],
      zoom: 12,
    });
    instance.addControl(new maplibregl.NavigationControl(), 'top-right');
    instance.on('load', () => setReady(true));
    map.current = instance;

    return () => {
      busMarkers.current.forEach((marker) => marker.remove());
      busMarkers.current.clear();
      stopMarkers.current.forEach((marker) => marker.remove());
      stopMarkers.current = [];
      instance.remove();
      map.current = null;
    };
  }, []);

  // Stops arrive asynchronously from Firebase, well after the map is created,
  // so this has to re-run on every change rather than bail out once the map
  // exists.
  useEffect(() => {
    if (!map.current || !ready) return;

    stopMarkers.current.forEach((marker) => marker.remove());
    stopMarkers.current = stops.map((stop) => {
      const el = document.createElement('div');
      el.className = 'custom-marker bg-blue-500';
      el.textContent = '🚌';
      el.title = `${stop.name} / ${stop.nameNe}`;

      return new maplibregl.Marker({ element: el })
        .setLngLat([stop.lng, stop.lat])
        .setPopup(
          new maplibregl.Popup({ offset: 25 }).setHTML(
            `<strong>${esc(stop.name)}</strong><br/><small>${esc(stop.nameNe)}</small><br/>Zone: ${esc(stop.zone)}`,
          ),
        )
        .addTo(map.current!);
    });
  }, [stops, ready]);

  useEffect(() => {
    if (!map.current || !ready) return;

    const currentBusIds = new Set(buses.map((b) => b.id));

    busMarkers.current.forEach((marker, busId) => {
      if (!currentBusIds.has(busId)) {
        marker.remove();
        busMarkers.current.delete(busId);
      }
    });

    buses.forEach((bus) => {
      const existingMarker = busMarkers.current.get(bus.id);
      const coords: [number, number] = [bus.location.lng, bus.location.lat];

      if (existingMarker) {
        existingMarker.setLngLat(coords);
        return;
      }

      const el = document.createElement('div');
      el.className = 'custom-marker bg-green-500';
      el.textContent = bus.id.slice(-2);
      el.title = `Bus ${bus.id}`;

      const marker = new maplibregl.Marker({ element: el })
        .setLngLat(coords)
        .setPopup(
          new maplibregl.Popup({ offset: 25 }).setHTML(
            `<strong>Bus ${esc(bus.id)}</strong><br/>Route: ${esc(bus.routeId)}<br/>Speed: ${esc(bus.location.speed.toFixed(1))} km/h<br/>Status: ${esc(bus.status)}`,
          ),
        )
        .addTo(map.current!);

      marker.getElement().addEventListener('click', () => setSelectedBus(bus));
      busMarkers.current.set(bus.id, marker);
    });
  }, [buses, ready]);

  return (
    <div
      ref={mapContainer}
      className="w-full h-full min-h-[500px] rounded-lg overflow-hidden"
    />
  );
};
