"use client";
import { useCallback, useSyncExternalStore } from "react";

const KEY = "tiremax_compare";
export const MAX_COMPARE = 4;
const listeners = new Set<() => void>();
const EMPTY: number[] = [];
let cache: { raw: string | null; ids: number[] } = { raw: null, ids: EMPTY };

function read(): number[] {
  const raw = localStorage.getItem(KEY);
  if (raw !== cache.raw) {
    let ids: number[] = EMPTY;
    try {
      ids = (JSON.parse(raw ?? "[]") as number[]).filter(Number.isInteger);
    } catch {}
    cache = { raw, ids };
  }
  return cache.ids;
}

function write(ids: number[]) {
  localStorage.setItem(KEY, JSON.stringify(ids));
  listeners.forEach((l) => l());
}

const subscribe = (cb: () => void) => {
  listeners.add(cb);
  window.addEventListener("storage", cb);
  return () => {
    listeners.delete(cb);
    window.removeEventListener("storage", cb);
  };
};

export function useCompare() {
  const ids = useSyncExternalStore(subscribe, read, () => EMPTY);
  const has = useCallback((id: number) => ids.includes(id), [ids]);
  // returns false when the list is full
  const toggle = useCallback((id: number) => {
    const cur = read();
    if (cur.includes(id)) return write(cur.filter((i) => i !== id)), true;
    if (cur.length >= MAX_COMPARE) return false;
    write([...cur, id]);
    return true;
  }, []);
  const remove = useCallback((id: number) => write(read().filter((i) => i !== id)), []);
  const clear = useCallback(() => write([]), []);
  return { ids, has, toggle, remove, clear };
}
