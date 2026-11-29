---
name: Igongo Heritage Portal
colors:
  surface: '#fef8f3'
  surface-dim: '#ded9d4'
  surface-bright: '#fef8f3'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f8f3ee'
  surface-container: '#f2ede8'
  surface-container-high: '#ece7e2'
  surface-container-highest: '#e6e2dd'
  on-surface: '#1d1b19'
  on-surface-variant: '#5a403f'
  inverse-surface: '#32302d'
  inverse-on-surface: '#f5f0eb'
  outline: '#8e706e'
  outline-variant: '#e2bebc'
  surface-tint: '#b4262d'
  primary: '#950a1a'
  on-primary: '#ffffff'
  primary-container: '#b8292f'
  on-primary-container: '#ffd3d0'
  inverse-primary: '#ffb3af'
  secondary: '#5e5e5e'
  on-secondary: '#ffffff'
  secondary-container: '#e3e2e2'
  on-secondary-container: '#646464'
  tertiary: '#892426'
  on-tertiary: '#ffffff'
  tertiary-container: '#a93c3b'
  on-tertiary-container: '#ffd3d0'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffdad7'
  primary-fixed-dim: '#ffb3af'
  on-primary-fixed: '#410005'
  on-primary-fixed-variant: '#910518'
  secondary-fixed: '#e3e2e2'
  secondary-fixed-dim: '#c7c6c6'
  on-secondary-fixed: '#1b1c1c'
  on-secondary-fixed-variant: '#464747'
  tertiary-fixed: '#ffdad7'
  tertiary-fixed-dim: '#ffb3af'
  on-tertiary-fixed: '#410005'
  on-tertiary-fixed-variant: '#852224'
  background: '#fef8f3'
  on-background: '#1d1b19'
  surface-variant: '#e6e2dd'
typography:
  display:
    fontFamily: Domine
    fontSize: 26px
    fontWeight: '700'
    lineHeight: 34px
    letterSpacing: 0.02em
  headline:
    fontFamily: Source Sans 3
    fontSize: 20px
    fontWeight: '700'
    lineHeight: 26px
  title:
    fontFamily: Source Sans 3
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 22px
  subtitle:
    fontFamily: Source Sans 3
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
  body:
    fontFamily: Source Sans 3
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 18px
  label:
    fontFamily: Source Sans 3
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.01em
  caption:
    fontFamily: Source Sans 3
    fontSize: 11px
    fontWeight: '400'
    lineHeight: 14px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-mobile: 1rem
  margin: 1rem
  margin-mobile: 1rem
  margin-tablet: 1.5rem
  margin-desktop: 2rem
  space-xs: 0.375rem
  space-sm: 0.5rem
  space-md: 0.75rem
  space-lg: 1rem
  space-xl: 1.5rem
---

## Brand & Style

This design system expresses the sovereign heritage, warm hospitality, and regional richness of southwestern Uganda. Rooted in the pastoral and monarchical history of Ankole, the aesthetic balances stately dignity with modern resort functionality.

### Emotional Resonance & Tone
- **Regal & Grounded:** Conveyed through resonant crimson tones, balanced parchment neutrals, and considered structural symmetry.
- **Warm & Hospitable:** Eliciting the tactile grace of East African earthen textures, unhurried pacing, and sunlit courtyard stone.
- **Curated & Authoritative:** Delivering museum-grade clarity alongside premium leisure booking interfaces.

### Design Movement
The system implements **Modern Heritage Minimalism**—combining clean structural framing, refined content-first whitespace, and high-contrast typography with deliberate tactile accents. It avoids synthetic, glossy tropes in favor of deep-hued earth pigments, matte-finished surface elevations, and structural boundaries reminiscent of traditional crafted architecture.

## Colors

The palette is anchored by the historic earth-reds of Western Uganda, anchored by deep volcanic charcoals and natural parchment grounds.

### Palette Architecture

- **Primary (`#B8292F` - Igongo Red):** The visual heartbeat. Applied to primary CTAs, active tab indicators, high-level navigational anchors, and brand signifiers across both modes.
- **Secondary (`#222323` Charcoal Light / `#F6F1EC` Parchment Dark):** Provides grounding structure and authoritative contrast for primary body text, dominant structural buttons, and headers in light mode.
- **Tertiary (`#8F292A` - Deep Red):** Reserved for hovered/pressed states of primary surfaces, critical historical highlights, and deep accent borders.
- **Neutral Grounds (`#F6F1EC` Light / `#1A1210` Dark):** The warm canvas foundation. It avoids clinical digital blue-whites, referencing natural limestone and weathered red loam.

### Container & Contextual Tokens

- **Red Container:** `#F7E1DF` (Light) / `#5A1616` (Dark) for badges, notifications, and subtle alert backgrounds.
- **Surfaces:** `#FFFFFF` (Light) / `#241A17` (Dark) for cards, dialogs, and elevated sheets.
- **Text Hierarchy:**
  - Base Text: `#1C1C1C` (Light) / `#F6F1EC` (Dark)
  - Muted Text: `#665C56` (Light) / `#B3A69F` (Dark)
  - Red Text Accent: `#B8292F` (Light) / `#F6F1EC` with Red Accent indicator (Dark)
- **Dividers & Structure:**
  - Border: `#E2D9D1` (Light) / `#3D302B` (Dark)
  - Outline: `#857A73` (Light) / `#857670` (Dark)
- **Functional Semantics:**
  - Success: `#256B43` (Light) / `#6CC08F` (Dark)
  - Warning: `#855600` (Light) / `#E0B25A` (Dark)
  - Error: `#B3261E` (Light) / `#FF8A80` (Dark)
  - Info: `#2F6690` (Light) / `#8DB9DE` (Dark)

## Typography

The typographic hierarchy is calibrated for crisp mobile legibility within data-dense cultural guides, booking forms, and editorial exhibition notes.

### Font Pairing Strategy
- **Display Accent:** A classical, high-dignity serif reserved specifically for standalone prestige moments—cultural center monument milestones, hero welcomes, and named gallery exhibitions.
- **Core Interface Sans:** Clear, open humanist letterforms optimized for small-screen reading, directional signage, and compact reservation cards.

### Scaling & Legibility
1. **Vertical Rhythm:** Strict, compact line-height matching to avoid accidental page bloating on standard 390px-wide viewport displays.
2. **Tabular Figures:** Numbers inside receipts, room prices, and itinerary timestamps must default to tabular alignment to prevent layout shifts.
3. **Contrast Discipline:** The 11px Caption and 12px Label tiers are restricted to uppercase tracking (`+0.01em` to `+0.02em`) when used as badges, metadata flags, or sub-headers.

## Layout & Spacing

The layout is built mobile-first around the standard 390x844 viewport grid, expanding dynamically across larger viewports.

### Grid & Margins
- **Canvas Base:** Mobile screens conform to a strict 16px (`1rem`) outer margin gutter. Content columns stretch fluidly between these safe bounds.
- **Column Architecture:**
  - **Mobile (<600px):** 4 fluid columns with 16px gutters.
  - **Tablet (600–1024px):** 8 fluid columns with 24px gutters and margins.
  - **Desktop (>1024px):** 12 fluid columns, constrained to a maximum content container of 1200px centered on screen.

### Touch & Accessibility Standards
- **Interactive Targets:** Every tap target maintains a strict minimum bounding box of 44x44px, regardless of the visual glyph or button height.
- **Vertical Spacing Cadence:** Group elements using `space-xs` (6px) or `space-sm` (8px); separate related component clusters with `space-md` (12px); divide structural cards and form sections with `space-lg` (16px) or `space-xl` (24px).

## Elevation & Depth

This design system rejects deep artificial drop shadows in favor of structured borders and warm, low-opacity ambient diffusion.

### Elevation Hierarchy

1. **Level 0 (Flat Ground):**
   - Background canvas (`#F6F1EC` Light / `#1A1210` Dark). No shadows, no borders.
2. **Level 1 (Card & Section Containers):**
   - Background: Surface (`#FFFFFF` Light / `#241A17` Dark).
   - Border: 1px solid `#E2D9D1` (Light) / `#3D302B` (Dark).
   - Shadow: `0 1px 3px rgba(34, 35, 35, 0.04)`.
3. **Level 2 (Dropdowns, Floating Badges, Interactive Cards Active):**
   - Background: Surface.
   - Border: 1px solid `#E2D9D1` (Light) / `#3D302B` (Dark).
   - Shadow: `0 4px 12px rgba(34, 35, 35, 0.08)`.
4. **Level 3 (Modal Sheets & Overlays):**
   - 16px top-rounded bottom sheets.
   - Backdrop: `#1A1210` at 60% opacity with 4px backdrop blur.
   - Shadow: `0 -4px 24px rgba(0, 0, 0, 0.18)`.

## Shapes

The geometric framework balances architectural discipline with approachable organic curves:

- **6px Small Radius:** Form input fields, chips, small metadata badges, tooltips, and checkboxes.
- **10px Medium Radius:** Standard buttons, hero cards, reservation blocks, menu list cards, and modal dialog bodies.
- **16px Large Radius:** Mobile bottom sheets, slide-up reservation summaries, and prominent image containers.
- **Circular (Full Pill):** Status indicators, avatar discs, and icon-only floating action buttons.

## Components

### Buttons
- **Primary:** Background `#B8292F`, text `#FFFFFF`, radius 10px, minimum height 44px. Hover/active states transition to Deep Red `#8F292A`.
- **Secondary:** Background transparent, border 1.5px solid `#222323` (Light) / `#F6F1EC` (Dark), text matching border color.
- **Text-Only / Tertiary:** Padding 8px 12px, font-weight 600, color `#B8292F` (Light) / `#F6F1EC` (Dark). Minimum touch container maintained at 44x44px.

### Cards
- **Structure:** Surface background with 10px border radius, enclosed by a 1px border (`#E2D9D1` / `#3D302B`).
- **Internal Padding:** 16px uniform padding. Image headers within cards stretch flush to the top and side borders with 10px top corner radius.

### Input Fields & Selectors
- **Geometry:** Height 44px, radius 6px, horizontal padding 12px.
- **Default State:** Background Surface, border 1px solid `#857A73` (Light) / `#857670` (Dark), text `13px` Lato.
- **Focus State:** 2px outline `#B8292F`, background remains solid.
- **Error State:** Border `#B3261E` (Light) / `#FF8A80` (Dark) with 11px helper text beneath.

### Checkboxes & Radio Buttons
- **Touch Target:** Centered within a 44x44px interactive tap zone.
- **Visual Footprint:** 18x18px box (radius 4px for checkbox; 50% circular for radio).
- **Checked State:** Fill `#B8292F` with `#FFFFFF` checkmark or interior dot.

### Chips & Filter Tags
- **Dimensions:** Height 32px, radius 6px, horizontal padding 12px.
- **Inactive:** Background Surface, border 1px solid `#E2D9D1` (Light) / `#3D302B` (Dark), text Muted (`#665C56` / `#B3A69F`).
- **Active:** Background Red Container (`#F7E1DF` / `#5A1616`), border 1px solid `#B8292F`, text `#B8292F` (Light) / `#F6F1EC` (Dark).

### Lists & Navigation Rows
- **Dividers:** 1px solid `#E2D9D1` (Light) / `#3D302B` (Dark).
- **Row Heights:** Minimum 52px to ensure effortless single-handed thumb tapping.
- **Trailing Accents:** Simple chevron glyphs tinted with Outline `#857A73`.

### Sheets & Overlays
- **Bottom Sheets:** Top-left and top-right radii set to 16px. Background Surface, top grab handle 36x4px in `#857A73` centered 8px from the top edge.