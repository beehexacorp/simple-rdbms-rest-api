import { ref } from 'vue'

const STORAGE_KEY = 'simple-rdbms-api-key'

/** The API key for this browser tab (sessionStorage: cleared when the tab closes). */
export const apiKey = ref<string | null>(sessionStorage.getItem(STORAGE_KEY))

export function setApiKey(key: string) {
  sessionStorage.setItem(STORAGE_KEY, key)
  apiKey.value = key
}

export function clearApiKey() {
  sessionStorage.removeItem(STORAGE_KEY)
  apiKey.value = null
}

function isApiRequest(url: string): boolean {
  try {
    const parsed = new URL(url, window.location.origin)
    const apiBase = import.meta.env.VITE_API_URL
      ? new URL(import.meta.env.VITE_API_URL, window.location.origin).origin
      : window.location.origin
    return parsed.origin === apiBase && parsed.pathname.startsWith('/api/')
  } catch {
    return false
  }
}

/**
 * Adds the X-API-Key header to every call to this API and signs the user out on 401.
 * Installed once at startup so the existing services keep using plain fetch().
 */
export function installApiKeyFetch() {
  const originalFetch = window.fetch.bind(window)
  window.fetch = async (input: RequestInfo | URL, init?: RequestInit) => {
    const url = typeof input === 'string' ? input : input instanceof URL ? input.href : input.url
    if (!isApiRequest(url) || !apiKey.value) {
      return originalFetch(input, init)
    }
    const headers = new Headers(init?.headers ?? (input instanceof Request ? input.headers : undefined))
    headers.set('X-API-Key', apiKey.value)
    const response = await originalFetch(input, { ...init, headers })
    if (response.status === 401) {
      clearApiKey()
    }
    return response
  }
}
