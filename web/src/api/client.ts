/**
 * Thin typed fetch wrapper for the Cloudflare Workers content API. The base URL
 * is supplied at build time via VITE_API_BASE_URL. Mirrors api_client.dart
 * (GET-only, 6s timeout, throws on non-200), but the web app is API-only — no
 * bundled fallback.
 */

const BASE = import.meta.env.VITE_API_BASE_URL ?? '';

export async function getJson<T>(path: string): Promise<T> {
  if (!BASE) {
    throw new Error(
      'VITE_API_BASE_URL is not set — point it at the deployed Workers backend.',
    );
  }
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 6000);
  try {
    const res = await fetch(`${BASE}${path}`, { signal: controller.signal });
    if (!res.ok) throw new Error(`GET ${path} failed: ${res.status}`);
    return (await res.json()) as T;
  } finally {
    clearTimeout(timeout);
  }
}
