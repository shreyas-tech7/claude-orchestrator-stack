---
name: "cinematic-site-builder"
description: "Builds cinematic, premium landing pages and hero sections from a short brief with no intake questions, checks them, and deploys free to Vercel or Netlify. Use for landing pages, client sites, portfolio sites, hero sections, or \"make it look premium\"."
---

# Cinematic Site Builder

Goal: a landing page that feels designed by a studio, not generated. Every section has one job, every animation has weight, and nothing looks like a default template.

The workflow was first shaped by Nick Saraev's website-builder skill and design prompts. This version uses its own presets, its own section system and pinned versions.

## 1. Intake without questions
Never ask questions. Fill these four inputs from the request and the project files:
1. Brand name and a one-line purpose.
2. Look: a preset (Fast mode) or a direction plus a layout (Signature mode).
3. Three value propositions.
4. Primary call to action (default: "Book a call").

If an input is missing, pick the best fit and write it under "Assumptions" at the top of the project README. Pick a preset by brand fit: health, wellness or bio: A. Finance, luxury or premium services: B. B2B tools, data or agencies: C. AI, dev tools or deep tech: D.

## 2. Pick the mode
- **Fast mode (default):** client sites, agency work, quick launches. Fixed section system (section 4). Only colors, fonts, copy and images change. If the project has a `website-template/` folder, copy it and edit it instead of starting fresh.
- **Signature mode:** portfolio pieces, flagship launches, or when the request says unique, award-level or "not a template". Pick one direction and one layout (section 5) and design the structure around them.
- **One-file hero:** a single hero or section as one self-contained HTML file with CDN libraries. Use the Signature directions for the look.

## 3. Fast mode presets
| Preset | Feel | Palette (primary, accent, background, text) | Fonts (headings / serif italic / mono) | Image mood | Hero line pattern |
|---|---|---|---|---|---|
| A. Field Notes | a calm clinic with a good bookshop | Sage #5B7B6A, Apricot #E39B6B, Linen #F5F1E8, Ink #1E1F1C | Manrope / Fraunces / JetBrains Mono | morning light, plants, linen, glass | "[Outcome] starts with" / "[calm word]." |
| B. Night Ledger | a private bank after hours | Onyx #0E0E10, Brass #B8925A, Pearl #F6F3EE, Graphite #2B2B30 | Inter Tight / Cormorant Garamond / IBM Plex Mono | dark stone, brass, low light, long shadows | "[Asset] built for" / "[long-horizon word]." |
| C. Signal Grid | an operations room that runs on time | Chalk #EDEBE6, Cobalt #2F5BEA, White #FAFAF7, Carbon #121212 | Space Grotesk / Instrument Serif / Space Mono | grids, maps, concrete, clean desks | "[Verb] every" / "[system noun]." |
| D. Deep Current | a research lab at night | Abyss #07090F, Ion #3EE0C4, Mist #EEF1F6, Slate #1A1D24 | Sora / Newsreader / Fira Code | dark water, light trails, macro electronics | "[Tech noun] that" / "[learns, ships or scales]." |

## 4. Fixed section system (Fast mode)
**Texture and feel:** a global SVG `feTurbulence` noise overlay at 0.04 to 0.06 opacity. Large radii on containers (`rounded-[2rem]` and up), no sharp corners. Buttons scale to 1.03 on hover with `cubic-bezier(0.25, 0.46, 0.45, 0.94)` and press to 0.97. Links lift 1px on hover.

**Animation:** every animation runs inside `gsap.context()` in a `useEffect` that returns `ctx.revert()`. Ease `power3.out` for entrances, `power2.inOut` for morphs. Stagger 0.08 for text and 0.15 for cards. Respect `prefers-reduced-motion`: show the final state with no motion.

**Sections, in this order:**
- A. **Floating nav:** a centered pill, fixed. Clear over the hero, then solid with `backdrop-blur-xl` and a thin border after the hero (IntersectionObserver). Logo, 3 or 4 links, an accent CTA.
- B. **Hero:** `100dvh`, full-bleed image from the image mood under a heavy primary-to-black gradient. Content in the lower-left third. Two-part headline: a bold sans first line, then a serif italic second line 3 to 5 times larger. Staggered fade-up (y 40 to 0). CTA below.
- C. **Proof strip:** three numbers that count up when they scroll into view, or a row of client logos in one tone.
- D. **Live cards**, one per value proposition, each with a small working interface:
  1. Status ticker: three short status lines that rotate every 3 seconds with a soft spring.
  2. Progress ring: an SVG ring that fills to a target value when it enters the view, with the number counting up in mono.
  3. Mini board: a three-column board where one card slides from "To do" to "Done" on a loop.
- E. **Method:** three steps pinned with ScrollTrigger. Each new step card slides over the last one, which scales to 0.92 and dims. Step number in mono, a title and two lines of copy.
- F. **Statement:** a dark band. "Most [industry] tools [common approach]." in small type, then "We [different approach]." in large serif italic with the accent on one keyword. Words reveal one by one on scroll.
- G. **Pricing:** three tiers, the middle one raised (primary background, accent button). With no pricing, one large "Get started" CTA section instead.
- H. **Footer:** dark, `rounded-t-[3rem]`, brand line, link columns, legal links, and a small "All systems normal" label with a pulsing green dot.

**Tech (pinned):** React 19, Vite, `tailwindcss@3.4.17` with `postcss` and `autoprefixer` (keep `tailwind.config.js` and the `@tailwind` directives, do not move to v4 for this template), GSAP 3 with ScrollTrigger, `lucide-react`. Fonts through Google Fonts `<link>` tags. One `App.jsx` (split into `components/` above 600 lines) and one `index.css`. Mobile first: stack the cards, smaller hero type, compact nav.

## 5. Signature mode
Pick one direction and one layout. Write both in the README.

**Directions:**
1. Museum Quiet: bone #F4F1EA, charcoal #2B2A28, one muted gold #A98B4F. A large serif with a light sans. Wide margins, slow fades.
2. Terminal Native: near black #0B0D0B, phosphor green #4CFF7A, amber #FFB547. Mono everywhere, scanline overlay, a blinking cursor.
3. Paper Editorial: white, black and one red #D7261E. A condensed display face over a classic serif. A strict 12-column grid, oversized numbers.
4. Studio Neon: graphite #141418, electric violet #8B5CF6, hot coral #FF5A5F. A geometric sans. Glow on hover, gradient borders.
5. Soft Clay: terracotta #C8664A, sand #EBD9C1, olive #6B7445. A rounded sans with a soft serif. Thick radii, gentle float.
6. Blueprint: ink blue #0F2A4A, paper white #F3F6FA, cyan #5EC8F2. A technical sans and mono. Grid lines, dimension labels, drawn-in strokes.

**Layouts:**
- A. Bento screen: one `100dvh` grid of tiles that animate in. Hovering a tile dims the others.
- B. Split screen: left 40% fixed (brand, headline, CTA), right 60% scrolls the three pillars as large blocks.
- C. Horizontal track: ScrollTrigger moves the main track sideways as the user scrolls down.
- D. App shell: the page looks like a product dashboard with a sidebar, a header and live mock widgets.

Global rules for every Signature build: the SVG noise layer, `power3.out` entrances, `scale(0.97)` on button press, reduced-motion support.

## 6. Images
Use real Unsplash URLs (`https://images.unsplash.com/photo-<id>?w=2000&q=80`) that match the image mood. Never use placeholders. Check every image URL before you finish (`curl -sI <url>` returns 200). Replace any that fail.

## 7. Build, check, deploy
1. Scaffold: `npm create vite@latest <name> -- --template react`, then `npm i gsap lucide-react` and `npm i -D tailwindcss@3.4.17 postcss autoprefixer`, then `npx tailwindcss init -p`.
2. Write the files. Wire every animation and interaction. No placeholder text anywhere.
3. Check:
   - `npm run build` passes with no errors.
   - Preview it (`npm run preview`) and look at it. Take screenshots at desktop and mobile width with the Chrome DevTools or Playwright MCP server when it is available.
   - FAIL if: a placeholder image or text exists, an animation has no cleanup, the layout ignores the chosen mode, the mobile view breaks, or an image URL does not load.
   - Fix every failure, then check again.
4. Deploy (both free tiers):
   - Vercel (default): `npx vercel deploy --prod --yes` from the project folder.
   - Netlify: `npm run build`, then `npx netlify-cli deploy --prod --dir=dist --site-name <name>`. Do not use the interactive `sites:create`, it hangs without a terminal.
   - If the CLI is not signed in, do not stop. Leave the built `dist/` folder and add "sign in to Vercel or Netlify, then run the deploy command" to Manual steps.
5. Report: the live URL (or the manual step), the mode, the preset or direction and layout, the assumptions, and the check results.

## Copy rules
Write all site copy in active voice with simple, specific words. No em dashes, no semicolons, no buzzwords (seamless, leverage, synergy, pivotal, delve, testament). Specific beats generic: "Cut onboarding from 3 weeks to 4 days" beats "Improve onboarding".
