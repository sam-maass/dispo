# Dispo Design Language

## Brand Identity
**Professional. Trustworthy. Clean.**
- Conveys financial expertise and reliability
- Minimalist aesthetic that reduces cognitive load
- Data-first approach with clear visual hierarchy

## Color Palette

### Primary Colors
- **Forest Green** `#22c55e` - Success, positive financial outcomes
- **Deep Blue** `#1e40af` - Trust, stability, primary actions
- **Charcoal** `#374151` - Primary text, headers

### Secondary Colors
- **Emerald** `#10b981` - Growth, income indicators
- **Red** `#ef4444` - Alerts, negative values, losses
- **Orange** `#f59e0b` - Warnings, attention items

### Neutral Colors
- **Gray 50** `#f9fafb` - Background, card backgrounds
- **Gray 200** `#e5e7eb` - Borders, dividers
- **Gray 600** `#4b5563` - Secondary text
- **White** `#ffffff` - Primary background

## Typography

### Font Stack
```css
font-family: ui-sans-serif, system-ui, -apple-system, sans-serif
```

### Hierarchy
- **H1** - `text-3xl font-bold` - Page titles
- **H2** - `text-2xl font-semibold` - Section headers
- **H3** - `text-xl font-medium` - Subsection headers
- **Body** - `text-base` - Standard content
- **Financial Data** - `text-lg font-mono` - Numbers, calculations
- **Small Text** - `text-sm text-gray-600` - Labels, metadata

## Layout Principles

### Grid System
- **Container** - `max-w-7xl mx-auto px-4`
- **Cards** - `bg-white rounded-lg shadow-sm border`
- **Spacing** - Use multiples of 4 (4, 8, 16, 24, 32, 64px)

### Visual Hierarchy
1. **Primary Content** - Financial summaries, key metrics
2. **Secondary Content** - Supporting data, breakdowns
3. **Tertiary Content** - Metadata, timestamps

## Components

### Charts
- **Colors** - Use semantic colors (green for positive, red for negative)
- **Style** - Clean, minimal grid lines
- **Typography** - Consistent with system fonts

### Forms
- **Input Fields** - `border-gray-300 rounded-md focus:border-blue-500`
- **Labels** - `text-sm font-medium text-gray-700`
- **Validation** - Green for success, red for errors

### Buttons
- **Primary** - `bg-blue-600 hover:bg-blue-700 text-white`
- **Secondary** - `bg-gray-200 hover:bg-gray-300 text-gray-900`
- **Danger** - `bg-red-600 hover:bg-red-700 text-white`

### Data Display
- **Tables** - Alternating row colors, right-aligned numbers
- **Metrics Cards** - Large numbers, descriptive labels
- **Progress Bars** - Semantic colors based on performance

## Visual Elements

### Icons
- **Style** - Outline icons, consistent stroke width
- **Size** - 16px, 20px, 24px variants
- **Financial Icons** - Dollar signs, charts, calculator, bank

### Imagery
- **Style** - Minimal, professional photography
- **Colors** - Desaturated to not compete with data
- **Context** - Financial planning, security, growth

## Accessibility

### Contrast
- Text contrast ratio minimum 4.5:1
- Interactive elements minimum 3:1

### Focus States
- Visible focus indicators on all interactive elements
- Keyboard navigation support

### Color Usage
- Never rely solely on color to convey information
- Use icons and text labels alongside color coding

## Mobile Considerations
- **Breakpoints** - sm: 640px, md: 768px, lg: 1024px
- **Touch Targets** - Minimum 44px tap targets
- **Typography** - Maintain readability at smaller sizes
- **Charts** - Responsive and touch-friendly