import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { 
    projections: String,
    currency: String
  }

  connect() {
    this.projections = JSON.parse(this.projectionsValue || "[]")
    this.createTooltip()
  }

  createTooltip() {
    // Create tooltip element if it doesn't exist
    if (!this.tooltip) {
      this.tooltip = document.createElement('div')
      this.tooltip.classList.add('asset-tooltip', 'hidden')
      document.body.appendChild(this.tooltip)
    }
  }

  showStartAssets(event) {
    const row = event.currentTarget.closest('tr')
    const year = parseInt(row.dataset.year)
    const projection = this.projections.find(p => p.calendar_year === year)
    
    if (projection && projection.asset_breakdown_start) {
      this.displayTooltip(event, projection.asset_breakdown_start, 'Assets at Start')
    }
  }

  showEndAssets(event) {
    const row = event.currentTarget.closest('tr')
    const year = parseInt(row.dataset.year)
    const projection = this.projections.find(p => p.calendar_year === year)
    
    if (projection && projection.asset_breakdown_end) {
      this.displayTooltip(event, projection.asset_breakdown_end, 'Assets at End')
    }
  }

  displayTooltip(event, assets, title) {
    const tooltip = this.tooltip
    const currency = this.currencyValue || '$'
    
    // Build tooltip content
    let content = `<div class="font-semibold mb-2">${title}</div>`
    content += '<div class="space-y-1">'
    
    // Sort assets by value (descending)
    const sortedAssets = Object.entries(assets).sort((a, b) => b[1].value - a[1].value)
    
    sortedAssets.forEach(([assetId, assetData]) => {
      const value = this.formatCurrency(assetData.value, currency)
      content += `
        <div class="flex justify-between gap-4 text-sm">
          <div class="flex-1">
            <span class="font-medium">${assetData.name}</span>
            <span class="text-gray-500 text-xs block">${assetData.category}</span>
          </div>
          <div class="text-right">
            <span class="font-medium">${value}</span>
            <span class="text-gray-500 text-xs block">${assetData.percentage}%</span>
          </div>
        </div>
      `
    })
    
    content += '</div>'
    tooltip.innerHTML = content
    
    // Position tooltip - need to show it first to get accurate dimensions
    tooltip.style.visibility = 'hidden'
    tooltip.classList.remove('hidden')
    
    const rect = event.currentTarget.getBoundingClientRect()
    const tooltipRect = tooltip.getBoundingClientRect()
    
    let top = rect.top + window.scrollY - tooltipRect.height - 10
    let left = rect.left + window.scrollX + (rect.width / 2) - (tooltipRect.width / 2)
    
    // Adjust if tooltip would go off screen
    if (rect.top - tooltipRect.height - 10 < 0) {
      top = rect.bottom + window.scrollY + 10
    }
    
    if (left < 10) {
      left = 10
    } else if (left + tooltipRect.width > window.innerWidth - 10) {
      left = window.innerWidth - tooltipRect.width - 10
    }
    
    tooltip.style.top = `${top}px`
    tooltip.style.left = `${left}px`
    tooltip.style.visibility = 'visible'
  }

  hideTooltip() {
    if (this.tooltip) {
      this.tooltip.classList.add('hidden')
    }
  }

  formatCurrency(value, currency) {
    return `${currency}${value.toLocaleString('en-US', {
      minimumFractionDigits: 0,
      maximumFractionDigits: 0
    })}`
  }

  disconnect() {
    // Clean up tooltip when controller disconnects
    if (this.tooltip && this.tooltip.parentNode) {
      this.tooltip.parentNode.removeChild(this.tooltip)
    }
  }
}