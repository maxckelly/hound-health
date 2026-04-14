# Design System Strategy: The Kinetic Pulse

## 1. Overview & Creative North Star

The Creative North Star for this design system is **"The Bio-Digital Athlete."**

We are moving away from the "cute" or "cuddly" aesthetic typical of pet apps and instead treating our subjects—the pets—as high-performance athletes. This system translates raw biological data into a sophisticated, editorial experience. We break the standard mobile template by utilizing **intentional asymmetry** and **kinetic layering**. Expect data visualizations to bleed off the edges of containers and typography to shift between massive display sizes and ultra-precise micro-labels. The goal is a UI that feels alive, urgent, and authoritative.

---

## 2. Colors & Tonal Depth

This system operates on a "True Dark" foundation. We do not use "off-black"; we use absolute depth to make high-performance data pop.

### The Palette

- **Background / Surface:** `#0e0e0e` (Deep Black). This is our canvas.
- **Primary (Recovery):** `#f3ffca` (Neon Lime). Used for peak performance and optimal health states.
- **Secondary (Strain):** `#ff7162` (Vibrant Coral/Red). Used for exertion, high activity, or critical alerts.
- **Tertiary (Sleep):** `#679cff` (Electric Blue). Used for recovery cycles and rest metrics.

### The "No-Line" Rule

**Explicit Instruction:** Designers are prohibited from using 1px solid borders to section content. Boundaries must be defined by background color shifts.

- Place a `surface_container` (`#1a1919`) card atop a `surface` (`#0e0e0e`) background.
- For nested data, use `surface_container_high` (`#201f1f`) to create distinction.
- **Result:** A layout that feels carved from a single block of obsidian rather than a collection of boxes.

### The "Glass & Gradient" Rule

To avoid a flat "Material" look, CTAs and primary data points should utilize **Signature Textures**.

- **Hero Actions:** Use a linear gradient from `primary` (`#f3ffca`) to `primary_container` (`#cafd00`) at a 135-degree angle.
- **Glassmorphism:** For floating navigation or modals, use `surface_container_highest` (`#262626`) at 70% opacity with a `20px` backdrop-blur. This creates the "Frosted Obsidian" effect.

---

## 3. Typography: Editorial Precision

We use **Inter** exclusively. It is a typeface built for screens, but we will use it with editorial intent—varying tracking and weight to create an authoritative hierarchy.

- **Display (lg/md):** `3.5rem` / `2.75rem`. Use these for "Strain" or "Recovery" scores. Tighten tracking by `-2%`. These should feel massive and undeniable.
- **Headline (sm):** `1.5rem`. Used for section headers (e.g., "Last 24 Hours"). Use Semi-Bold weight.
- **Title (md/sm):** `1.125rem` / `1rem`. Used for card titles.
- **Body (md):** `0.875rem`. The workhorse. High legibility against dark backgrounds.
- **Label (sm):** `0.6875rem`. Uppercase with `+5%` letter spacing. Use `on_surface_variant` (`#adaaaa`) for units of measurement (e.g., "BPM" or "KCAL").

---

## 4. Elevation & Depth: Tonal Layering

Traditional shadows are too "soft" for this high-performance vibe. We use **Tonal Layering** to define the Z-axis.

- **The Layering Principle:**
  1.  Base Level: `surface` (`#0e0e0e`)
  2.  Content Areas: `surface_container_low` (`#131313`)
  3.  Interactive Cards: `surface_container` (`#1a1919`)
  4.  Overlays/Modals: `surface_bright` (`#2c2c2c`)
- **Ambient Shadows:** For floating elements, use a shadow with a `40px` blur, `0%` spread, and `on_background` color at only `6%` opacity. It should be felt, not seen.
- **The Ghost Border Fallback:** If a container sits on a background of the same color, use a 1px stroke of `outline_variant` (`#484847`) at **15% opacity**. This creates a "holographic" edge.

---

## 5. Components

### Buttons

- **Primary:** `primary` background, `on_primary_fixed` text. Roundedness: `full`. No shadow.
- **Secondary:** `surface_container_highest` background, `on_surface` text.
- **Micro-Interactions:** Upon press, scale the button down to `97%` to simulate physical resistance.

### Data Visualization (The Core)

- **The "Bleed" Effect:** Charts should not be confined by padding. Let line graphs bleed to the absolute left and right edges of cards (`0px` margin) to emphasize the continuity of time.
- **Strain Rings:** Use `secondary` for the active track and `secondary_container` for the unfilled track.

### Cards & Lists

- **Forbid Dividers:** Use vertical white space (`1.5rem` or `xl` scale) to separate list items.
- **Interactive Cards:** Use `md` (`0.75rem`) roundedness. When a card is active, transition the background from `surface_container` to `surface_container_highest`.

### High-Performance Inputs

- **Fields:** No bottom line. Use a `surface_container_low` background with a `sm` (`0.25rem`) corner radius.
- **Focus State:** Shift background to `surface_container_high` and change the label color to `primary`.

---

## 6. Do’s and Don’ts

### Do:

- **Do** use extreme contrast. A `primary` lime green element on a `surface` black background is our signature.
- **Do** lean into the "asymmetric" grid. A large display metric on the left balanced by a small label on the right creates dynamic energy.
- **Do** use `9999px` (full) roundedness for status indicators and "pill" buttons to contrast with the `0.75rem` card corners.

### Don’t:

- **Don't** use standard "Grey" for text. Use `on_surface_variant` (`#adaaaa`) for secondary info to maintain the slate-gray tonal harmony.
- **Don't** use icons with fills. Use "Outline" or "Lightweight" stroke icons to keep the interface feeling precise and "engineered."
- **Don't** use pure white (`#ffffff`) for large blocks of text. Stick to `on_surface` for headlines and `on_surface_variant` for long-form reading to reduce eye strain in dark mode.
