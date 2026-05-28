---

name: Epicurean Heritage

colors:

  surface: '#fdf9f0'

  surface-dim: '#dddad1'

  surface-bright: '#fdf9f0'

  surface-container-lowest: '#ffffff'

  surface-container-low: '#f7f3ea'

  surface-container: '#f1eee5'

  surface-container-high: '#ece8df'

  surface-container-highest: '#e6e2d9'

  on-surface: '#1c1c16'

  on-surface-variant: '#4d4540'

  inverse-surface: '#31302b'

  inverse-on-surface: '#f4f0e7'

  outline: '#7e7570'

  outline-variant: '#d0c4be'

  surface-tint: '#625d5b'

  primary: '#000000'

  on-primary: '#ffffff'

  primary-container: '#1e1b19'

  on-primary-container: '#888380'

  inverse-primary: '#ccc5c2'

  secondary: '#9b4500'

  on-secondary: '#ffffff'

  secondary-container: '#fd8a42'

  on-secondary-container: '#682c00'

  tertiary: '#000000'

  on-tertiary: '#ffffff'

  tertiary-container: '#00210b'

  on-tertiary-container: '#49935c'

  error: '#ba1a1a'

  on-error: '#ffffff'

  error-container: '#ffdad6'

  on-error-container: '#93000a'

  primary-fixed: '#e9e1dd'

  primary-fixed-dim: '#ccc5c2'

  on-primary-fixed: '#1e1b19'

  on-primary-fixed-variant: '#4a4643'

  secondary-fixed: '#ffdbca'

  secondary-fixed-dim: '#ffb68e'

  on-secondary-fixed: '#331200'

  on-secondary-fixed-variant: '#763300'

  tertiary-fixed: '#a6f4b5'

  tertiary-fixed-dim: '#8bd79b'

  on-tertiary-fixed: '#00210b'

  on-tertiary-fixed-variant: '#005226'

  background: '#fdf9f0'

  on-background: '#1c1c16'

  surface-variant: '#e6e2d9'

  harvest-gold: '#A16207'

  stone-black: '#1C1917'

  paper-cream: '#FAF6ED'

  spice-amber: '#B45309'

  forest-green: '#166534'

typography:

  display-lg:

    fontFamily: ebGaramond

    fontSize: 64px

    fontWeight: '500'

    lineHeight: 72px

    letterSpacing: -0.02em

  display-lg-mobile:

    fontFamily: ebGaramond

    fontSize: 40px

    fontWeight: '500'

    lineHeight: 48px

    letterSpacing: -0.01em

  headline-xl:

    fontFamily: ebGaramond

    fontSize: 48px

    fontWeight: '500'

    lineHeight: 56px

  headline-xl-mobile:

    fontFamily: ebGaramond

    fontSize: 32px

    fontWeight: '500'

    lineHeight: 40px

  headline-md:

    fontFamily: ebGaramond

    fontSize: 32px

    fontWeight: '500'

    lineHeight: 40px

  body-lg:

    fontFamily: inter

    fontSize: 18px

    fontWeight: '400'

    lineHeight: 28px

  body-md:

    fontFamily: inter

    fontSize: 16px

    fontWeight: '400'

    lineHeight: 24px

  label-caps:

    fontFamily: inter

    fontSize: 12px

    fontWeight: '600'

    lineHeight: 16px

    letterSpacing: 0.1em

  caption:

    fontFamily: inter

    fontSize: 14px

    fontWeight: '400'

    lineHeight: 20px

rounded:

  sm: 0.125rem

  DEFAULT: 0.25rem

  md: 0.375rem

  lg: 0.5rem

  xl: 0.75rem

  full: 9999px

spacing:

  unit: 8px

  gutter: 24px

  margin-mobile: 16px

  margin-desktop: 64px

  max-width: 1280px

---

## Brand & Style

The brand personality is sophisticated, artisanal, and deeply rooted in culinary excellence. It targets a discerning audience that values the story behind the ingredients as much as the final dish. The UI must evoke a sense of "quiet luxury"—calm, confident, and intentional.

The design style is **Modern Minimalism with a Tactile Editorial influence**. It prioritizes high-quality photography and intentional white space to allow the culinary content to breathe. By combining the precision of modern UI with the warmth of traditional print journalism, the system creates a digital environment that feels as curated as a chef’s tasting menu.

## Colors

The palette is inspired by natural ingredients and heirloom kitchen materials. The primary color is **Stone Black**, used for high-impact typography and structural elements to provide a grounded, premium feel. The background is a soft **Paper Cream**, which reduces eye strain and provides a warmer, more organic canvas than pure white.

**Spice Amber** acts as the primary action color, used sparingly for buttons and calls to action to represent heat and craft. **Forest Green** serves as a secondary accent, signifying freshness and herb-driven aromatics. Neutral tones should be derived from the Paper Cream base, moving toward desaturated stone greys for UI utility.

## Typography

The typography system relies on a high-contrast pairing of a classical serif and a functional sans-serif. **EB Garamond** (standing in for the editorial Cormorant style) is used for all headlines and display text to evoke the tradition of printed menus and culinary journals.

**Inter** provides the functional backbone for body text, interface labels, and data-heavy components. Its neutrality ensures legibility and a modern feel. 

- Use **display-lg** for hero sections and chapter headings.

- Use **label-caps** for section headers, categories, and breadcrumbs to create clear visual anchors.

- Large serif headings should utilize optical kerning and tighter letter spacing for a refined appearance.

## Layout & Spacing

The layout follows a **Fixed-Fluid hybrid grid**. On desktop, content is constrained to a 1280px container to maintain editorial control over line lengths and image placement. On mobile, a single-column fluid layout is utilized.

A generous 8px base unit drives the spacing rhythm. To maintain the "high-end" feel, the design utilizes asymmetrical white space—often leaving a column or two empty in a 12-column grid to draw the eye toward featured photography or key messaging. Vertical spacing between sections should be expansive (e.g., 120px on desktop) to allow the culinary imagery to feel like an art gallery exhibition.

## Elevation & Depth

This design system avoids heavy shadows and traditional skeuomorphism. Depth is achieved through **Tonal Layering** and **Subtle Overlaps**.

- **Surfaces:** Use slightly darker or lighter variations of Paper Cream to define containers.

- **Overlaps:** Images may slightly overlap text blocks or other containers to create a three-dimensional, "scrapbook" editorial effect.

- **Borders:** When necessary, use ultra-fine 1px lines in Stone Black (at 10-15% opacity) to separate content.

- **Micro-elevation:** A very soft, diffused shadow (15% opacity, 20px blur) is reserved exclusively for primary floating elements like "Book a Table" modals or mobile navigation menus.

## Shapes

The shape language is primarily **Soft (0.25rem)**. This slight rounding takes the edge off of digital boxes, making the UI feel more approachable and organic without losing the precision of a high-end brand.

Featured photography should occasionally use "soft-masking" (irregular organic shapes or high-radius curves on only one or two corners) to mimic the fluidity of ingredients and cooking. Buttons and input fields should strictly adhere to the `rounded-sm` (0.25rem) or `rounded-md` (0.5rem) tokens.

## Components

- **Buttons:** Primary buttons use a solid Stone Black background with Paper Cream text. Secondary buttons use a transparent background with a 1px Stone Black border. Hover states should involve a subtle shift to Spice Amber.

- **Cards:** Cards should be "ghost-style" (no border or shadow) with the image taking up the top 70% of the space. Typography below the image should be perfectly aligned to a grid.

- **Input Fields:** Use a simple bottom-border only (1px Stone Black) to mimic high-end stationery. Labels should use the `label-caps` typography style.

- **Chips/Badges:** Use Forest Green for dietary tags (e.g., "Vegan", "GF") with low-opacity backgrounds and high-opacity text.

- **Lists:** Menu items should be presented as a "Dotted Leader" list, where the item name and price are connected by a subtle dotted line, reinforcing the chef-driven restaurant experience.

- **Navigation:** A minimal top-bar navigation that transitions from transparent to Paper Cream on scroll. The "Book a Table" action should always be the most prominent element, styled as a primary button.