# Iponna launch video — Remotion → HyperFrames translation notes

- **Source:** `remotion/src/IponnaLaunch.tsx` (Remotion 4, 1080×1920, 30 fps, 900 frames / 30 s)
- **Target:** `hyperframes/` — root `index.html` + 12 sub-compositions in `compositions/`, assets in `assets/`
- **Path:** Native for every part (HTML/CSS + GSAP 3.12.5 via CDN). No generated video, Lottie, or image-sequence clips are used, so there is no `.media` ledger and no reverse-engineered asset.
- **Baseline:** `remotion/out/iponna-launch.mp4` (rendered from the Remotion source at the same 30 fps / 1080×1920)

## Imported parts

| Part | Global frames (30 fps) | Remotion source | Level | What is editable in HyperFrames Studio |
|---|---|---|---|---|
| Hook — drifting peso amounts + "Where did your money go?" | 0–90 | `scenes/Intro.tsx` `Hook` | Native | All amount and word text is live DOM; amounts/words are individual elements with GSAP opacity/top/scale tweens; edit copy, positions, colours, fonts, or retime clips on the timeline. |
| Reveal — converging amounts, burst ring/glow, Iponna logo + "Ipon na!" | 90–180 | `scenes/Intro.tsx` `Reveal` | Native | Amounts, headline, tagline, inline CoinMark SVG and CSS ring/glow are normal elements; GSAP tweens and CSS gradients are editable. |
| VersionTwo — logo lifts, phone rises, "BudgetKo, version two." | 180–240 | `scenes/Intro.tsx` `VersionTwo` | Native | Text, phone screen image (swap `assets/screens/home.png` or replace the `<img>`), logo SVG, layout CSS and GSAP moves. |
| FlutterIntro — 3D phone rise + "Built with Flutter." | 240–300 | `scenes/Intro.tsx` `FlutterIntro` | Native | Text, phone image, perspective/tilt values in CSS, rise/tilt/scale GSAP clips. |
| BeatShell — camera drift, caption, phone frame | shared across beats | `scenes/Beats.tsx`, `components/Phone.tsx`, `components/Caption.tsx` | Native | Phone bezel/screen CSS, caption text per beat, camera keyframes (`PREV`/`CUR` transforms) and entrance tweens. |
| Home — "See where you stand." | 300–360 | `scenes/Beats.tsx` | Native | Screen image `assets/screens/home.png`, caption text, all timing. |
| Expense — "Log your spending in seconds." | 360–435 | `scenes/Beats.tsx` | Native | Screen image `assets/screens/add-expense.png`, caption text, timing. |
| Accounts — income/transfer cross-fade, "Cash, GCash, and Bank, together." | 435–510 | `scenes/Beats.tsx` | Native | Three screen images (`add-income.png`, `transfer.png`), layer visibility clips, caption text. |
| Budgets — "Set limits before you overspend." | 510–585 | `scenes/Beats.tsx` | Native | Screen image `assets/screens/budgets.png`, caption text, timing. |
| Insights — "Know where every peso goes." | 585–645 | `scenes/Beats.tsx` | Native | Screen image `assets/screens/insights.png`, caption text, timing. |
| Goals — "Watch your savings goals grow." | 645–720 | `scenes/Beats.tsx` | Native | Screen image `assets/screens/goals.png`, caption text, timing. |
| Privacy — app-lock toggle animation, "Keep it private with app lock." | 720–795 | `scenes/Beats.tsx` `AppLockToggle` | Native | Settings screen image, caption text, backing/track/knob colours and positions in CSS, toggle tweens. |
| Outro — logo spring, "Start saving today." + GitHub download CTA | 795–900 | `scenes/EndCard.tsx` | Native | Logo/wordmark, caption, CTA copy, GitHub mark SVG, CTA pill styling, all timings; the CTA label is also a root variable (`ctaLabel`) shown in Studio's Variables panel. |
| Root timeline, voices, music | 0–900 | `IponnaLaunch.tsx`, `theme.ts` | Native | Scene hosts (start/duration), 12 voice clips on track 1, `music.mp3` on track 2 with its volume-automation lane, and the `ctaLabel` variable. |

## How parity is kept

- **Scene clocks:** each sub-composition's `data-duration` and frame count match its Remotion `<Sequence>`; all motion is authored against local frames at 30 fps.
- **Springs:** Remotion's `spring()` is reproduced exactly in closed form (under-damped and critically/over-damped branches) and sampled in frame space; hook word scale keeps Remotion's unclamped interpolation.
- **GSAP driving:** each animated property uses `fromTo` with a frame-space function ease (`ease: p => (fn(a + p*(b-a)) - va)/(vb - va)`), so eases may overshoot/non-monotonic exactly like Remotion's. Curves that start and end on the same value (reveal ring opacity, converging-amount opacity, accounts income layer, Flutter label opacity) are split at their turning points; `immediateRender` is only on at local frame 0.
- **Camera:** BeatShell applies `scale`, `x`, `y` camera transforms per beat plus the shared `sin(globalFrame/40)*6` drift; beat transitions use throttled `easeOutCubic` camera interpolation like the source.
- **Colour fades:** Privacy toggle background colours use GSAP `backgroundColor` tweens with the same `easeOutCubic` progress as the knob; RGBA interpolation matches Remotion's `interpolateColors`.
- **Audio:** `assets/voice-01..12.mp3` copied from `remotion/public/audio` sources, volume 1.3, start times from `timing.ts`; `assets/music.mp3` on track 2 with the 98-point `musicVolume()` envelope stored in the root `data-automation` lane (fade-in, per-scene settle/swell, fade-out over frames 840–900). `voice-09` is clipped to its 2.0 s scene slot with `data-duration="2"` because its file (2.018 s) is a hair longer than the Remotion Sequence.
- **Media/fonts:** all 8 screen PNGs copied under `assets/screens/`; DM Sans and JetBrains Mono load from Google Fonts in the root `<head>`. Coin mark and GitHub mark are inline SVG.

## Intentional deviations

1. **Outro GitHub download CTA (added):** below "Start saving today." at `top: 1160px` there is a new block — eyebrow "You can now download" and an accent pill with the GitHub mark and "Download on GitHub". It rises in over outro-local frames 30–46 (global frames 825–841), stays fully visible until the outro fade starts at local frame 91, and fades with the scene. The existing logo and caption are unchanged. The pill label is the root variable `ctaLabel` (default `"Download on GitHub"`), editable from Studio's Variables panel via `data-var-text="ctaLabel"`.
2. **Layout opt-outs:** `data-layout-allow-safe-zone` is set on text that intentionally sits near short-video edges exactly as in Remotion (floating hook amounts, bottom captions, hook "did"/"money", reveal and outro wordmarks, Flutter label, CTA label), and `data-layout-allow-overlap` on the converging reveal amounts that deliberately stack. These are declarations only, no visual change.
3. **First frame:** frame 0 is background-only, matching the Remotion source (hook amounts/words fade in from frame 0+). HyperFrames `check` flags this as `craft: first_frame_empty`; it is kept for parity.

## Verification

All commands were run inside `hyperframes/` with HyperFrames CLI 0.10.78.

### `hyperframes check`

- **lint:** 0 errors, 0 warnings, 0 infos
- **runtime:** 0 errors, 0 warnings, 0 infos
- **layout:** 0 errors, 0 warnings, 0 infos
- **contrast:** 0 errors, 0 warnings, 0 infos
- **audio:** 0 errors, 0 warnings, 0 infos
- **craft:** 0 errors, 1 warning — `first_frame_empty` (intentional, see above)

### Render

`hyperframes render --quality looks` →
1080×1920, 30 fps, 900 frames (30.0 s), H.264 + AAC, ~8.7 MB.
Published as `iponna-launch.mp4` on the GitHub `v1.0.0` release:
<https://github.com/Saintzycode/Iponna/releases/download/v1.0.0/iponna-launch.mp4>

### Frame-by-frame diff vs `remotion/out/iponna-launch.mp4`

Full film (900 frames):

| Metric | Result | Threshold |
|---|---|---|
| SSIM mean | 0.9921 | ≥ 0.92 ✅ |
| SSIM p05 | 0.9756 | ≥ 0.85 ✅ |
| SSIM min | 0.9751 | — |
| Worst-cell p05 | 0.8492 | ≥ 0.75 ✅ |
| Missing content | none, pass | ✅ |
| Cuts | pass | ✅ |
| Sound | offset 0 ms, match 0.97, pass | ✅ |
| Overall | **pass = true** | ✅ |

Clean range, frames 0–791 (0–26.4 s, everything before the outro starts at 26.5 s; no CTA):

| Metric | Result |
|---|---|
| SSIM mean | 0.9931 |
| SSIM p05 | 0.9879 |
| SSIM min | 0.9067 |
| Worst-cell p05 | 0.959 |
| Overall | **pass = true** |

- The full-diff worst moments are frames 840–889 (28.0–29.63 s), i.e. the intentionally added outro CTA block (cell `540,960,270,480`); that is the expected deviation from the baseline.
- The lowest frames in the clean range are 245–247 (8.17–8.23 s) inside FlutterIntro. Both the original Remotion render and this render show the same mid-resample screen tiles on the tilted 3D phone there (a Chrome 3D raster artifact present in the baseline); raster seams differ slightly between renderers, which lowers those three frames' SSIM without any layout or timing difference. Bounding boxes and all other frames agree at ~0.99+.
- Range note: passing `--range=0,26.5` compares 794 of 795 frames and the CLI flips its `pass` flag to false on the "yours ends early" bookkeeping warning although every metric stays above threshold; `--range=0,26.4` compares cleanly and passes as shown.

## Preview / edit

```bash
cd hyperframes
npx hyperframes@0.10.78 preview   # live preview / Studio editing
npx hyperframes@0.10.78 check     # lint, runtime, layout, contrast, craft, audio
npx hyperframes@0.10.78 render --quality looks -o renders/iponna-launch.mp4
```

Scratch artifacts from local runs live in `hyperframes/.hyperframes/` (gitignored).
