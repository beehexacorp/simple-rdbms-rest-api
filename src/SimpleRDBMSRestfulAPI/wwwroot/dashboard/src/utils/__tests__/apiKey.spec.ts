import { afterEach, describe, expect, it, vi } from 'vitest'
import { apiKey, clearApiKey, installApiKeyFetch, setApiKey } from '../apiKey'

describe('apiKey fetch wrapper', () => {
  afterEach(() => {
    clearApiKey()
    vi.restoreAllMocks()
  })

  it('adds X-API-Key to API calls only', async () => {
    const seen: Record<string, string | null> = {}
    window.fetch = vi.fn(async (input: RequestInfo | URL, init?: RequestInit) => {
      const url = typeof input === 'string' ? input : input.toString()
      seen[url] = new Headers(init?.headers).get('X-API-Key')
      return new Response('{}', { status: 200 })
    }) as typeof fetch
    installApiKeyFetch()
    setApiKey('secret-key')

    await fetch('/api/connection')
    await fetch('/dashboard/assets/app.js')
    await fetch('https://example.com/api/x')

    expect(seen['/api/connection']).toBe('secret-key')
    expect(seen['/dashboard/assets/app.js']).toBeNull()
    expect(seen['https://example.com/api/x']).toBeNull()
  })

  it('signs out on 401', async () => {
    window.fetch = vi.fn(async () => new Response('{}', { status: 401 })) as typeof fetch
    installApiKeyFetch()
    setApiKey('wrong')
    await fetch('/api/connection')
    expect(apiKey.value).toBeNull()
  })
})
