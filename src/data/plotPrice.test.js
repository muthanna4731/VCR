import { describe, it, expect } from 'vitest'
import { lowestPrice, plotPriceLabel } from './mockData'

describe('plotPriceLabel', () => {
  it('is empty when no price is set', () => {
    expect(plotPriceLabel({ totalPrice: 0, pricePerSqft: 0 })).toBe('')
  })
  it('shows only the rate when there is no total', () => {
    expect(plotPriceLabel({ totalPrice: 0, pricePerSqft: 2500 })).toBe('₹2,500/sqft')
  })
  it('shows only the total when there is no rate', () => {
    expect(plotPriceLabel({ totalPrice: 4320000, pricePerSqft: 0 })).toBe('₹43.20 L')
  })
  it('shows both when both are set', () => {
    expect(plotPriceLabel({ totalPrice: 4320000, pricePerSqft: 1800 })).toBe('₹43.20 L (₹1,800/sqft)')
  })
})

describe('lowestPrice', () => {
  it('ignores plots with no price', () => {
    expect(lowestPrice([0, 2500, 2000])).toBe(2000)
  })
  it('is 0 when no plot has a price', () => {
    expect(lowestPrice([0, 0])).toBe(0)
    expect(lowestPrice([])).toBe(0)
  })
})
