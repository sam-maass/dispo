import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = []

  connect() {
    // Add click listeners to all display values for inline editing
    this.element.addEventListener('click', this.handleClick.bind(this))
  }

  handleClick(event) {
    const displayValue = event.target.closest('.display-value')
    if (displayValue) {
      const field = displayValue.closest('.inline-edit-field')
      if (field) {
        this.startEdit(field)
      }
    }
  }

  startEdit(field) {
    const displayValue = field.querySelector('.display-value')
    const editInput = field.querySelector('.edit-input')
    
    if (displayValue && editInput) {
      displayValue.classList.add('hidden')
      editInput.classList.remove('hidden')
      editInput.focus()
      
      // For selects, trigger change to prefill defaults if needed
      if (editInput.tagName === 'SELECT') {
        this.handleCategoryChange(editInput)
      }
    }
  }

  cancelEdit(field) {
    const displayValue = field.querySelector('.display-value')
    const editInput = field.querySelector('.edit-input')
    
    if (displayValue && editInput) {
      editInput.classList.add('hidden')
      displayValue.classList.remove('hidden')
    }
  }

  handleKeydown(event) {
    if (event.key === 'Enter') {
      event.preventDefault()
      const assetId = event.target.closest('.inline-edit-field').dataset.assetId
      
      if (assetId === 'new') {
        this.saveNewAsset(event)
      } else {
        this.saveField(event)
      }
    } else if (event.key === 'Escape') {
      event.preventDefault()
      const assetId = event.target.closest('.inline-edit-field').dataset.assetId
      
      if (assetId === 'new') {
        this.cancelNewAsset(event)
      } else {
        const field = event.target.closest('.inline-edit-field')
        this.cancelEdit(field)
      }
    }
  }

  async saveField(event) {
    const input = event.target
    const field = input.closest('.inline-edit-field')
    const fieldName = field.dataset.field
    const assetId = field.dataset.assetId
    const value = input.value

    try {
      const response = await fetch(`/portfolio/${assetId}/update_field`, {
        method: 'PATCH',
        headers: {
          'Content-Type': 'application/json',
          'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
        },
        body: JSON.stringify({
          field: fieldName,
          value: value
        })
      })

      const data = await response.json()

      if (data.status === 'success') {
        // Update the display value
        const displayValue = field.querySelector('.display-value')
        if (fieldName === 'asset_category_id') {
          // For category, update the badge text
          const badge = displayValue.querySelector('span')
          const selectedOption = input.querySelector(`option[value="${value}"]`)
          if (badge && selectedOption) {
            badge.textContent = selectedOption.textContent
          }
        } else {
          // For other fields, update the text content
          displayValue.textContent = data.formatted_value
        }

        // Update monthly return if it changed
        if (data.monthly_return) {
          const monthlyReturnElement = document.querySelector(`[data-monthly-return="${assetId}"]`)
          if (monthlyReturnElement) {
            monthlyReturnElement.textContent = data.monthly_return
          }
        }

        // Update totals if current_value changed
        if (fieldName === 'current_value') {
          this.updateTotalsAfterValueChange(assetId, value)
        }

        this.cancelEdit(field)
        this.showSuccess('Updated successfully')
      } else {
        this.showError(data.errors ? data.errors.join(', ') : 'Update failed')
      }
    } catch (error) {
      console.error('Error updating field:', error)
      this.showError('Network error occurred')
    }
  }

  async handleCategoryChange(select) {
    const field = select.closest('.inline-edit-field')
    const assetId = field.dataset.assetId
    const categoryId = select.value
    
    if (categoryId && assetId === 'new') {
      // For new assets, prefill expected return and volatility
      try {
        const response = await fetch(`/portfolio/category_defaults/${categoryId}`)
        const data = await response.json()
        
        if (response.ok) {
          // Update the expected return field
          const returnField = document.querySelector(`[data-asset-id="new"][data-field="expected_return"] input`)
          const volatilityField = document.querySelector(`[data-asset-id="new"][data-field="volatility"] input`)
          
          if (returnField) returnField.value = data.expected_return
          if (volatilityField) volatilityField.value = data.volatility
        }
      } catch (error) {
        console.error('Error fetching category defaults:', error)
      }
    }
  }

  addAsset(event) {
    const mainCategory = event.currentTarget.dataset.mainCategory
    const categorySection = event.currentTarget.closest('.bg-white')
    const tbody = categorySection.querySelector('tbody')
    
    if (tbody) {
      // Check if there's already a new asset row
      const existingNewRow = tbody.querySelector('[data-asset-id="new"]')
      if (existingNewRow) {
        // Focus on the existing new row's name field
        const nameField = existingNewRow.querySelector('[data-field="name"] input')
        if (nameField) {
          nameField.focus()
        }
        return
      }
      
      // Create new blank row
      const newRow = this.createNewAssetRow(mainCategory)
      tbody.appendChild(newRow)
      
      // Focus on the name field
      const nameField = newRow.querySelector('[data-field="name"] input')
      if (nameField) {
        nameField.focus()
        this.startEdit(nameField.closest('.inline-edit-field'))
      }
    }
  }

  createNewAssetRow(mainCategory) {
    const row = document.createElement('tr')
    row.className = 'bg-blue-25 border-l-4 border-blue-400'
    row.dataset.assetId = 'new'
    
    // Get categories for this main category
    const categoryOptions = this.getCategoryOptionsForMainCategory(mainCategory)
    
    row.innerHTML = `
      <td class="px-4 py-3">
        <div class="inline-edit-field" data-field="name" data-asset-id="new">
          <span class="display-value font-medium text-gray-900 cursor-pointer hover:bg-gray-50 px-1 py-1 rounded border-b border-dotted border-gray-300 hidden">
            [Asset Name]
          </span>
          <input type="text" 
            class="edit-input w-full px-2 py-1 text-sm border border-blue-300 rounded focus:outline-none focus:ring-1 focus:ring-blue-500" 
            placeholder="Enter asset name..."
            data-action="keydown->inline-edit#handleKeydown">
        </div>
      </td>
      <td class="px-4 py-3">
        <div class="inline-edit-field" data-field="asset_category_id" data-asset-id="new">
          <span class="display-value cursor-pointer hover:bg-gray-50 px-1 py-1 rounded border-b border-dotted border-gray-300 hidden">
            <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-purple-100 text-purple-800">
              [Category]
            </span>
          </span>
          <select class="edit-input w-full px-2 py-1 text-sm border border-blue-300 rounded focus:outline-none focus:ring-1 focus:ring-blue-500"
            data-action="change->inline-edit#handleCategoryChangeNew">
            <option value="">Select category...</option>
            ${categoryOptions}
          </select>
        </div>
      </td>
      <td class="px-4 py-3">
        <div class="inline-edit-field" data-field="current_value" data-asset-id="new">
          <span class="display-value text-sm font-medium text-green-600 cursor-pointer hover:bg-gray-50 px-1 py-1 rounded border-b border-dotted border-gray-300 hidden">
            $0.00
          </span>
          <input type="number" 
            step="0.01" 
            min="0"
            class="edit-input w-full px-2 py-1 text-sm border border-blue-300 rounded focus:outline-none focus:ring-1 focus:ring-blue-500" 
            placeholder="0.00"
            data-action="keydown->inline-edit#handleKeydown">
        </div>
      </td>
      <td class="px-4 py-3">
        <div class="inline-edit-field" data-field="expected_return" data-asset-id="new">
          <span class="display-value text-sm text-gray-900 cursor-pointer hover:bg-gray-50 px-1 py-1 rounded border-b border-dotted border-gray-300 hidden">
            0.00%
          </span>
          <input type="number" 
            step="0.01" 
            min="0"
            class="edit-input w-full px-2 py-1 text-sm border border-blue-300 rounded focus:outline-none focus:ring-1 focus:ring-blue-500" 
            placeholder="Auto-filled"
            data-action="keydown->inline-edit#handleKeydown">
        </div>
      </td>
      <td class="px-4 py-3">
        <div class="inline-edit-field" data-field="volatility" data-asset-id="new">
          <span class="display-value text-sm text-orange-600 cursor-pointer hover:bg-gray-50 px-1 py-1 rounded border-b border-dotted border-gray-300 hidden">
            0.00%
          </span>
          <input type="number" 
            step="0.01" 
            min="0"
            class="edit-input w-full px-2 py-1 text-sm border border-blue-300 rounded focus:outline-none focus:ring-1 focus:ring-blue-500" 
            placeholder="Auto-filled"
            data-action="keydown->inline-edit#handleKeydown">
        </div>
      </td>
      <td class="px-4 py-3">
        <div class="text-sm text-gray-400">--</div>
        <div class="text-sm text-gray-400">--</div>
      </td>
      <td class="px-4 py-3 text-sm font-medium">
        <div class="flex space-x-2">
          <button class="text-green-600 hover:text-green-900 font-medium" data-action="click->inline-edit#saveNewAsset">
            Save
          </button>
          <button class="text-red-600 hover:text-red-900" data-action="click->inline-edit#cancelNewAsset">
            Cancel
          </button>
        </div>
        <div class="text-xs text-gray-500 mt-1">Press Enter to save</div>
      </td>
    `
    
    return row
  }

  getCategoryOptionsForMainCategory(mainCategory) {
    // This should match the server-side logic in Asset.main_category_names
    const categoryMapping = {
      'Cash': ['Cash'],
      'Bonds & Stocks': ['Stocks', 'Bonds', 'Index ETFs', 'Mutual Funds'],
      'Crypto': ['Cryptocurrency'],
      'Commodities': ['Commodities', 'Real Estate'],
      'Other': []
    }
    
    const categoryNames = categoryMapping[mainCategory] || []
    
    // Get all category options from the page (assuming they're in the existing selects)
    const existingSelect = document.querySelector('select[class*="edit-input"]')
    if (!existingSelect) return ''
    
    const options = Array.from(existingSelect.options)
      .filter(option => option.value && (categoryNames.length === 0 || categoryNames.includes(option.textContent.trim())))
      .map(option => `<option value="${option.value}">${option.textContent}</option>`)
      .join('')
    
    return options
  }

  async handleCategoryChangeNew(event) {
    const select = event.target
    const categoryId = select.value
    
    if (categoryId) {
      await this.handleCategoryChange(select)
    }
  }

  async saveNewAsset(event) {
    const row = event.target.closest('tr[data-asset-id="new"]')
    if (!row) return
    
    // Collect all field values
    const fields = row.querySelectorAll('.inline-edit-field input, .inline-edit-field select')
    const assetData = {}
    const missingFields = []
    
    fields.forEach(field => {
      const fieldName = field.closest('.inline-edit-field').dataset.field
      const value = field.value.trim()
      
      if (fieldName === 'name' && !value) missingFields.push('Asset Name')
      if (fieldName === 'asset_category_id' && !value) missingFields.push('Category')
      if (fieldName === 'current_value' && (!value || value === '0')) missingFields.push('Current Value')
      
      assetData[fieldName] = value
    })
    
    if (missingFields.length > 0) {
      this.showError(`Please fill in: ${missingFields.join(', ')}`)
      return
    }
    
    try {
      const response = await fetch('/portfolio', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content,
          'Accept': 'application/json',
          'X-Requested-With': 'XMLHttpRequest'
        },
        body: JSON.stringify({ asset: assetData })
      })
      
      if (!response.ok) {
        const errorText = await response.text()
        console.error('Response error:', errorText)
        this.showError(`Server error: ${response.status}`)
        return
      }
      
      const data = await response.json()
      
      if (data.status === 'success') {
        // Replace the new row with a real asset row
        const newAssetRow = this.createAssetRow(data.asset)
        row.parentNode.replaceChild(newAssetRow, row)
        
        // Update totals after adding new asset
        this.updateTotalsAfterAssetAdded(data.asset)
        
        this.showSuccess('Asset created successfully')
      } else {
        this.showError(data.errors ? data.errors.join(', ') : 'Failed to create asset')
      }
    } catch (error) {
      console.error('Error creating asset:', error)
      this.showError(`Network error: ${error.message}`)
    }
  }

  cancelNewAsset(event) {
    const row = event.target.closest('tr[data-asset-id="new"]')
    if (row) {
      row.remove()
    }
  }

  createAssetRow(asset) {
    const row = document.createElement('tr')
    row.dataset.assetId = asset.id
    row.dataset.assetValue = asset.current_value
    row.dataset.mainCategory = asset.main_category.toLowerCase().replace(/[^a-z0-9]/g, '-')
    
    row.innerHTML = `
      <td class="px-4 py-3">
        <div class="inline-edit-field" data-field="name" data-asset-id="${asset.id}">
          <span class="display-value font-medium text-gray-900 cursor-pointer hover:bg-gray-50 px-1 py-1 rounded border-b border-dotted border-gray-300">
            ${asset.name}
          </span>
          <input type="text" 
            class="edit-input hidden w-full px-2 py-1 text-sm border border-blue-300 rounded focus:outline-none focus:ring-1 focus:ring-blue-500" 
            value="${asset.name}"
            data-action="keydown->inline-edit#handleKeydown blur->inline-edit#saveField">
        </div>
      </td>
      <td class="px-4 py-3">
        <div class="inline-edit-field" data-field="asset_category_id" data-asset-id="${asset.id}">
          <span class="display-value cursor-pointer hover:bg-gray-50 px-1 py-1 rounded border-b border-dotted border-gray-300">
            <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-purple-100 text-purple-800">
              ${asset.asset_category_name}
            </span>
          </span>
          <select class="edit-input hidden w-full px-2 py-1 text-sm border border-blue-300 rounded focus:outline-none focus:ring-1 focus:ring-blue-500"
            data-action="change->inline-edit#saveField blur->inline-edit#cancelEdit">
            ${this.getAllCategoryOptions(asset.asset_category_id)}
          </select>
        </div>
      </td>
      <td class="px-4 py-3">
        <div class="inline-edit-field" data-field="current_value" data-asset-id="${asset.id}">
          <span class="display-value text-sm font-medium text-green-600 cursor-pointer hover:bg-gray-50 px-1 py-1 rounded border-b border-dotted border-gray-300">
            ${asset.formatted_current_value}
          </span>
          <input type="number" 
            step="0.01" 
            min="0"
            class="edit-input hidden w-full px-2 py-1 text-sm border border-blue-300 rounded focus:outline-none focus:ring-1 focus:ring-blue-500" 
            value="${asset.current_value}"
            data-action="keydown->inline-edit#handleKeydown blur->inline-edit#saveField">
        </div>
      </td>
      <td class="px-4 py-3">
        <div class="inline-edit-field" data-field="expected_return" data-asset-id="${asset.id}">
          <span class="display-value text-sm text-gray-900 cursor-pointer hover:bg-gray-50 px-1 py-1 rounded border-b border-dotted border-gray-300">
            ${asset.formatted_expected_return}
          </span>
          <input type="number" 
            step="0.01" 
            min="0"
            class="edit-input hidden w-full px-2 py-1 text-sm border border-blue-300 rounded focus:outline-none focus:ring-1 focus:ring-blue-500" 
            value="${(asset.expected_return * 100).toFixed(2)}"
            data-action="keydown->inline-edit#handleKeydown blur->inline-edit#saveField">
        </div>
      </td>
      <td class="px-4 py-3">
        <div class="inline-edit-field" data-field="volatility" data-asset-id="${asset.id}">
          <span class="display-value text-sm text-orange-600 cursor-pointer hover:bg-gray-50 px-1 py-1 rounded border-b border-dotted border-gray-300">
            ${asset.formatted_volatility}
          </span>
          <input type="number" 
            step="0.01" 
            min="0"
            class="edit-input hidden w-full px-2 py-1 text-sm border border-blue-300 rounded focus:outline-none focus:ring-1 focus:ring-blue-500" 
            value="${(asset.volatility * 100).toFixed(2)}"
            data-action="keydown->inline-edit#handleKeydown blur->inline-edit#saveField">
        </div>
      </td>
      <td class="px-4 py-3">
        <div class="text-sm text-gray-900">${asset.formatted_expected_monthly_return}</div>
        <div class="text-sm text-green-600" data-monthly-return="${asset.id}">${asset.formatted_expected_monthly_return_amount}</div>
      </td>
      <td class="px-4 py-3 text-sm font-medium">
        <button class="text-red-600 hover:text-red-900" data-action="click->inline-edit#deleteAsset" data-asset-id="${asset.id}">
          Delete
        </button>
      </td>
    `
    
    return row
  }

  getAllCategoryOptions(selectedId) {
    const existingSelect = document.querySelector('select[class*="edit-input"]')
    if (!existingSelect) return ''
    
    return Array.from(existingSelect.options)
      .map(option => `<option value="${option.value}" ${option.value == selectedId ? 'selected' : ''}>${option.textContent}</option>`)
      .join('')
  }

  updateTotalsAfterValueChange(assetId, newValue) {
    const assetRow = document.querySelector(`tr[data-asset-id="${assetId}"]`)
    if (!assetRow) return

    const oldValue = parseFloat(assetRow.dataset.assetValue) || 0
    const newValueFloat = parseFloat(newValue) || 0
    const difference = newValueFloat - oldValue
    const mainCategory = assetRow.dataset.mainCategory

    // Update the row's stored value
    assetRow.dataset.assetValue = newValueFloat

    // Update category total
    this.updateCategoryTotal(mainCategory, difference)
    
    // Update main total
    this.updateMainTotal(difference)
  }

  updateTotalsAfterAssetAdded(asset) {
    const value = parseFloat(asset.current_value) || 0
    const mainCategory = asset.main_category.toLowerCase().replace(/[^a-z0-9]/g, '-')

    // Update category total and count
    this.updateCategoryTotal(mainCategory, value)
    this.updateCategoryCount(mainCategory, 1)
    
    // Update main total and count
    this.updateMainTotal(value)
    this.updateMainCount(1)
  }

  updateCategoryTotal(categoryKey, difference) {
    const categoryTotalElement = document.querySelector(`[data-category-total="${categoryKey}"]`)
    if (!categoryTotalElement) return

    // Extract current value (remove currency symbol and parse)
    const currentText = categoryTotalElement.textContent
    const currentValue = this.parseCurrency(currentText)
    const newValue = currentValue + difference

    // Update with proper currency formatting
    const currencySymbol = this.getCurrencySymbol()
    categoryTotalElement.textContent = `${currencySymbol}${newValue.toFixed(2)}`
  }

  updateCategoryCount(categoryKey, difference) {
    const categoryCountElement = document.querySelector(`[data-category-count="${categoryKey}"]`)
    if (!categoryCountElement) return

    const currentText = categoryCountElement.textContent
    const currentCount = parseInt(currentText.match(/\d+/)[0]) || 0
    const newCount = currentCount + difference

    categoryCountElement.textContent = `${newCount} asset${newCount !== 1 ? 's' : ''}`
  }

  updateMainTotal(difference) {
    const mainTotalElement = document.querySelector('[data-total-assets]')
    if (!mainTotalElement) return

    const currentValue = this.parseCurrency(mainTotalElement.textContent)
    const newValue = currentValue + difference

    const currencySymbol = this.getCurrencySymbol()
    mainTotalElement.textContent = `${currencySymbol}${newValue.toFixed(2)}`
  }

  updateMainCount(difference) {
    // For now, we could update the main asset count, but it's less critical
    // since it shows all assets across all categories
  }

  parseCurrency(text) {
    // Remove currency symbols and parse the number
    return parseFloat(text.replace(/[^0-9.-]/g, '')) || 0
  }

  getCurrencySymbol() {
    // Extract currency symbol from existing display
    const mainTotalElement = document.querySelector('[data-total-assets]')
    if (mainTotalElement) {
      const match = mainTotalElement.textContent.match(/^[^0-9]+/)
      return match ? match[0] : '$'
    }
    return '$'
  }

  showSuccess(message) {
    this.showNotification(message, 'success')
  }

  showError(message) {
    this.showNotification(message, 'error')
  }

  showNotification(message, type) {
    // Simple notification system - you could enhance this
    const notification = document.createElement('div')
    notification.className = `fixed top-4 right-4 px-4 py-2 rounded-md text-white z-50 ${
      type === 'success' ? 'bg-green-600' : 'bg-red-600'
    }`
    notification.textContent = message
    
    document.body.appendChild(notification)
    
    setTimeout(() => {
      notification.remove()
    }, 3000)
  }
}