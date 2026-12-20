"use client";
import { useCallback, useSyncExternalStore } from "react";

// Device-only state the spec keeps off the server: my car, recently viewed, offer bar, saved coupon.
const listeners = new Set<() => void>();
const cache = new Map<string, { raw: string | null; value: unknown }>();

const subscribe = (cb: () => void) => {
  listeners.add(cb);
  window.addEventListener("storage", cb);
  return () => {
    listeners.delete(cb);
    window.removeEventListener("storage", cb);
  };
};

export function readLocal<T>(key: string, fallback: T): T {
  const raw = localStorage.getItem(key);
  const hit = cache.get(key);
  if (hit && hit.raw === raw) return hit.value as T;
  let value = fallback;
  try {
    if (raw !== null) value = JSON.parse(raw) as T;
  } catch {}
  cache.set(key, { raw, value });
  return value;
}

export function writeLocal<T>(key: string, value: T | null) {
  if (value === null) localStorage.removeItem(key);
  else localStorage.setItem(key, JSON.stringify(value));
  listeners.forEach((l) => l());
}

export function useLocalStore<T>(key: string, fallback: T) {
  const value = useSyncExternalStore(
    subscribe,
    () => readLocal(key, fallback),
    () => fallback,
  );
  const set = useCallback((v: T | null) => writeLocal(key, v), [key]);
  return [value, set] as const;
}
