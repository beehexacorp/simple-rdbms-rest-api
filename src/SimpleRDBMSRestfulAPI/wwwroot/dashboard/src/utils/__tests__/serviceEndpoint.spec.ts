import { describe, expect, it } from 'vitest'
import { useServiceEndpoint } from '../serviceEndpoint'

describe('useServiceEndpoint', () => {
  it('builds a root-relative API path', () => {
    const url = useServiceEndpoint().normalize('api/connection')
    expect(url.endsWith('/api/connection')).toBe(true)
  })
})
