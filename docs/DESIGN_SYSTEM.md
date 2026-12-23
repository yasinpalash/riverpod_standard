# Design system: "Ledger"

Source of truth: `docs/Mobile-Handoff-ui.pdf` (Finance & Accounts Mobile, UI handoff
v17 Dec 2026, page "Tokens & component library" and its "Developer tokens" JSON).
The code lives in `lib/core/theme/`. Widgets never use raw colors or numbers:
they read the theme (a test enforces it: `test/architecture/theme_rules_test.dart`).

## 1. How to use it in a widget

```dart
final c = context.colors;      // ColorScheme: primary, surface, onSurface, error, outline...
final a = context.appColors;   // semantic extras: success/warning/returned, muted, gradients, shadows
final t = context.textTheme;   // Nunito text roles

Container(
  padding: const EdgeInsets.all(AppSpacing.md),
  decoration: BoxDecoration(
    color: c.surfaceContainerLowest,                    // white card
    borderRadius: BorderRadius.circular(AppRadius.md),  // 14
    boxShadow: a.cardShadow,
  ),
  child: Text('BDT 3,46,200.00', style: AppTextStyles.amount),
);
```

Never write `Color(0x...)`, `Colors.red`, `AppColors.x` or magic numbers like `16` in a widget.

## 2. Files

| File | What |
|---|---|
| `app_palette.dart` | Raw hex values (theme layer only) |
| `app_theme.dart` | Builds light and dark `ThemeData` from named tokens |
| `app_colors_extension.dart` | Status tones, muted/placeholder, gradients, shadows (`context.appColors`) |
| `app_spacing.dart` | `AppSpacing`, `AppRadius`, `AppTouch`, `AppLayout` |
| `app_motion.dart` | Durations, easing, spring, reduce-motion helpers |
| `custom_themes/app_text_styles.dart` | Nunito type scale |
| `custom_themes/button_themes.dart` | Primary / secondary / text buttons, `AppButtonStyles.destructive` |
| `custom_themes/text_field_theme.dart` | Fields |
| `custom_themes/component_themes.dart` | Card, dialog, bottom sheet, snackbar, chip, navigation bar, tab bar, switch... |
| `custom_themes/app_bar_theme.dart` | Top app bar |
| `assets/fonts/Nunito.ttf` | Bundled variable font (SIL OFL, `Nunito-OFL.txt`) |

## 3. Colors (light)

| Token | Hex | In code |
|---|---|---|
| Primary | `#2563EB` | `colors.primary` |
| Primary pressed | `#1D4ED8` | `appColors.primaryPressed` (used by the button theme) |
| Sky light (gradient end) | `#3B82F6` | `appColors.primaryGradient` |
| Tint | `#EFF6FF` | `colors.primaryContainer`, `appColors.brandTint` |
| Ink (text) | `#2B3648` | `colors.onSurface` |
| Text 2 | `#526073` | `colors.onSurfaceVariant` |
| Muted | `#64748B` | `appColors.muted` |
| Placeholder | `#94A3B8` | `appColors.placeholder` |
| Border | `#E2E8F0` | `colors.outlineVariant` (disabled field, ended badge) |
| Border strong (measured) | `#CBD5E1` | `appColors.borderStrong`: field, secondary button, chip outline, sheet handle, disabled primary |
| Surface muted (measured) | `#EEF2F7` | `appColors.surfaceMuted`: segmented track, pressed secondary, DRAFT badge |
| Danger outline (measured) | `#FECDD5` | `appColors.dangerOutline`: Reject button at rest |
| Divider | `#EDF1F6` | `appColors.divider` |
| Ground (page) | `#F5F7FA` | `colors.surface` (= scaffold background) |
| Surface (card, app bar, sheet) | `#FFFFFF` | `colors.surfaceContainerLowest` |
| Danger | `#E11D48` | `colors.error` |
| Hero gradient | `#0F2744` to `#1E40AF` | `appColors.heroGradient`, text `appColors.onHero` |

### Document status tones

Rule: **badge text is always the status word, never color alone.**

| Tone | Meaning | Statuses | Color / background / text |
|---|---|---|---|
| warning (amber) | waiting on someone | PENDING, PENDING APPROVAL, IN TRANSIT | `warning` `warningContainer` `onWarningContainer` |
| returned (purple) | back with the creator | RETURNED | `returned` `returnedContainer` `onReturnedContainer` |
| success (green) | done | APPROVED, POSTED, RECEIVED, PAID | `success` `successContainer` `onSuccessContainer` |
| info (blue) | in progress | CONFIRMED, PARTIALLY RECEIVED | `info` `infoContainer` `onInfoContainer` |
| error (red) | refused | REJECTED, BLACKLISTED | `colors.error` `errorContainer` `onErrorContainer` |
| neutral (grey) | ended | DRAFT (`neutralContainer` #EEF2F7), CANCELLED, CLOSED, REVERSED (`endedContainer` #E2E8F0); text `onNeutralContainer` #3A4558 | |

## 4. Typography (Nunito)

Tabular figures everywhere (Nunito's digits are already equal width).
Format money with BDT lakh/crore grouping and 2 decimals: `BDT 1,24,560.00`.
Nunito has no `৳` glyph, so use the text `BDT` (the handoff screens do too).

| Handoff role | Size / line / weight | Use |
|---|---|---|
| display | 32 / 40 / 800 | `textTheme.displayLarge` (hero counts) |
| page title (board) | 28 / 34 / 700 | `headlineLarge` ("Sign in") |
| amountL | 28 / 32 / 700 | `AppTextStyles.amount`, `displayMedium` |
| title | 22 / 28 / 700 | `titleLarge` |
| headline | 17 / 24 / 600 | `titleMedium`, app bar title |
| body | 15 / 22 / 400 | `bodyMedium` (default text) |
| body small | 13 / 18 / 400 | `bodySmall` |
| label | 13 / 18 / 600 | `labelLarge` |
| caption | 12 / 16 / 500 | `labelSmall` |
| button | 15 / 20 / 700 | `AppTextStyles.button` |
| nav label (board) | 11 / 16 / 600, active 700 | `AppTextStyles.navLabel` |

## 5. Spacing, radius, touch, motion

| | Values |
|---|---|
| Spacing | 4 `xs`, 8 `sm`, 12 `compact`, 16 `md`, 20 `relaxed`, 24 `lg`, 32 `xl` |
| Radius | 6 `badge`, 10 `sm` (toast, banner), 14 `md` (fields, buttons, hero card, segmented control), 20 `card` (cards, dialogs), 20 `sheet` (bottom-sheet top; JSON says 32, screens draw 20), 999 `pill` (chips) |
| Touch target | 44 minimum (`AppTouch.min`), buttons 48 |
| Card shadow | `0 4 16 rgba(30,41,59,.06)` + `0 1 3 rgba(30,41,59,.04)` |
| Primary glow | `0 10 24 -8 rgba(59,130,246,.55)` |
| Motion | press 120 ms, tab 250, push 300, sheet 380, entrance 420 (40 ms stagger, first 6 items), shimmer 1.2 s, count-up 600 |
| Easing / spring | `cubic-bezier(.2,.8,.2,1)`; spring stiffness 400, damping 28 |
| Reduce motion | everything becomes a 150 ms fade: use `AppMotion.of(context, duration)` |

## 6. Components themed (automatically)

App bar (white, left title), primary / secondary / text buttons, destructive button
(`AppButtonStyles.destructive`), text fields (focus 2 px blue, error 2 px red, disabled grey),
card, dialog, bottom sheet (handle, ink 55 % scrim), snackbar (toast), filter chip (pill,
selected = tint), bottom navigation bar (active = blue on a pale pill), segmented tab bar,
switch, checkbox, radio, progress, list tile, badge, drawer, divider, text selection.

**Icons.** Lucide outline (the handoff's set), package `lucide_icons_flutter` (MIT).
Use `AppIcons.*` (`core/theme/app_icons.dart`), never `Icons.*` / `LucideIcons.*` in screens.

**Navigation shell.** `AppBottomNav` (`core/widgets/`), the "liquid crest": flat surface bar with a
hairline; under the active tab the surface swells into a 13 px crest carrying a 44 px
`primaryGradient` orb with a soft glow (none in dark). 22 px Lucide icon over an 11 px label; active
= white icon lifted 10 px into the orb + bold primary label, inactive = muted; pending count = red
pill with a 2 px ring on the icon's top-right (`AdaptiveDestination.badgeCount`, animates when it
changes). Tab change (250 ms): orb and crest stretch and flow to the new tab, icons rise and turn
white as the orb passes, the new one bounces 1 → 1.15 → 1, selection haptic; reduced motion = the
orb cross-fades. The motion follows the handoff's spec; the static screens H01/P01 draw no pill
(deliberate deviation). The crest paints over the page, so it takes no layout space. One controller,
cached shaders, no blur or clipping: keep it that way for low-end devices.
Grows with text size, ≥ 44 touch height, screen reader reads "Inbox, 12" and the selected state.
`AdaptiveScaffold` uses it on phones and a `NavigationRail` on tablet/desktop. The signed-in shell
is `features/home/presentation/screens/home_shell_screen.dart` (Home, Inbox, My docs, Lookup,
More; `homeTabProvider`; back from another tab returns to Home; tabs keep state). To add a real
tab screen, replace its `TabPlaceholder`. Every tab screen uses `AdaptiveScaffold`.

**Component states (board page 13, vector):**

| Component | Rest | Pressed | Disabled |
|---|---|---|---|
| Primary | `#2563EB` (gradient + glow via `AppButton`) | `#1D4ED8` | `#CBD5E1`, text `#526073` |
| Secondary | white, border `#CBD5E1` | `#EEF2F7`, border `#94A3B8` | white, border `#EDF1F6`, text `#94A3B8` |
| Destructive | white, border `#FECDD5`, red text | red fill, white text | as secondary |
| Field | white, 1 px `#CBD5E1`, 48 high | focus 2 px blue, error 2 px red | `#F5F7FA`, border `#E2E8F0` |
| Filter chip | white, `#CBD5E1` outline | selected: `#EFF6FF`, blue border/text + check | |
| Card | white, 1 px `#EDF1F6`, radius 20, `cardShadow` | | |
| App bar | white, 1 px `#EDF1F6` underneath, title 17/600 | | |

**StatusBadge** (`core/widgets/status_badge.dart`): `StatusBadge.fromStatus('pending_approval')`
maps every backend state on the board to its tone (amber waiting, purple returned, green done,
blue in progress, red refused, grey ended; DRAFT a lighter grey) and shows the word in capitals;
unknown states are grey. Regular 24 high / 10 px padding / 12 px; `StatusBadgeSize.small` 20 high /
8 px / 11 px for cards. Radius 6, semibold, screen readers hear the word.

**DocCard** (`core/widgets/doc_card.dart`), measured on P01 (92 high): overline (type · age,
12/500 text-2) + small badge, number and amount (15/700, tabular), subtitle (13 text-2),
optional footnote (12 muted). Without an overline it is the board's list-row variant. White,
radius 20, 1 px divider border, card shadow; press scales to 0.98; `entranceIndex` plays the
handoff entrance (fade + 12 px rise, 40 ms stagger, first 6 only, none with reduced motion).
Format amounts with `MoneyFormatter.bdtAmount(346200)` → `BDT 3,46,200.00`.

**Font weight:** Nunito is variable; use `style.withWeight(FontWeight.w700)`, never
`copyWith(fontWeight:)` (it does not move the weight axis; a test forbids it).
Nunito has no `→`; it falls back to the system font.

**AppSegmentedControl** (`core/widgets/app_segmented_control.dart`): board "Pending | Returned |
All" / P02 "Sort". `#EEF2F7` track radius 14, white thumb radius 10 with 3 px inset that slides in
250 ms, 13/600 labels (ink selected, text-2 others), selection haptic, a11y selected state.
44 high (the board draws 40; the handoff's own touch rule is 44). Grows with text size.

**Skeleton** (`core/widgets/skeleton.dart`): "skeleton rows, no spinner on lists". Wrap a list in
one `Skeleton` (1.2 s shimmer, still with reduced motion, `semanticsLabel` for screen readers);
bars are `SkeletonBox` (radius 6). `SkeletonLines` = the board's three bars (14/12/12 high, 10
apart, 61/78/44 %). `DocCardSkeleton` has the exact `DocCard` frame (92 high), so content replaces
it without a jump; `SkeletonList` stacks five.

**HeroSummaryCard** (`core/widgets/hero_summary_card.dart`), measured on H01 (107 high): navy
135° gradient, radius 14, blue halo (`appColors.heroShadow`), padding 16; label 13, value 32/800
counting up from 0 in 600 ms on first load only, caption 12; white 44-high action button with a
14/600 primary label (`AppTextStyles.buttonCompact`). One screen-reader sentence; `format` for
amounts.

**SectionCard** (`core/widgets/section_card.dart`): white detail-screen section (D02, P03):
radius 20, divider border, padding 16, capitalised 12/500 text-2 header with an optional action
("Edit"), optional muted footnote.

**KeyValueList** (`core/widgets/key_value_list.dart`), measured on D02: 13 px rows, 26 high, muted
key left, ink value right (wraps under itself when long). `KeyValue(..., onTap:)` makes the value a
primary link (phone, email); `valueWidget` for a badge. `KeyValueTone.hero` for the navy card
(P03): soft white keys, bold white values. Each row is one screen-reader sentence.

**ApprovalTimeline** (`core/widgets/approval_timeline.dart`), measured on P08: 24 px nodes on a
2 px `#E2E8F0` line (4 px gap), text 12 px to the right. `TimelineState`: submitted / resubmitted
(grey disc + icon), approved (blue ✓), returned (purple ↩), rejected (red ✕, not drawn in the
handoff but needed), waiting (amber ring, amber subtitle), notStarted (grey ring, text-2 title).
Title 15/700, subtitle 13 text-2, channel as a small grey badge (WEB / MOBILE), remark in quotes
in a faint box. 20 px between steps; each step is one screen-reader sentence.

**SearchField** (`core/widgets/search_field.dart`), D01: the app field (48 high, radius 14, blue
2 px focus) with a search icon, optional muted note at the end ("0.4 s") and a clear button once
there is text. `onChanged` is debounced (300 ms); `onSubmitted` (keyboard search) fires at once
and cancels the pending change.

**LineList** (`core/widgets/line_list.dart`), measured on P03 / P12 / P14: rows 56 high (8 above
and below), title 15/700 ink + subtitle 13 muted, figures right in the same sizes, 1 px divider
between rows. `collapseAfter` + `showMoreLabel` show the first N and a primary "Show N more items ›"
link that expands in place (P14: 3; NF-07: 20). `trailingTone` colors the second figure (P13 amber
rate). Use inside a `SectionCard` ("ITEMS · 14").

**OfflineBanner** (`core/widgets/offline_banner.dart`) + `shared/widgets/internet_status_banner.dart`
(NF-06): full-width strip at the **top of every screen** in the board's "Offline" colors (fill
`#FFFBEB` `warningSurface`, bottom line `#FDE3A7` `warningOutline`, amber wifi-off icon, amber
13/600 + 12 text). It takes the status-bar inset so nothing is covered, slides in and out
(AnimatedSize), and is a live region. Screens read `connectivityStatusProvider` to disable
Approve / Reject / Return / Save; `l10n.offlineShowingCached(time)` for the cached-inbox text.

**App icon & splash**: the mark is drawn in code (`core/widgets/app_logo.dart`, `AppLogoPainter`,
geometry measured on the page-13 vector icon; colors in `core/theme/app_brand.dart`). `make icons`
paints the PNGs into `assets/branding/` (iOS 1024 master without transparency, Android adaptive
foreground / background with the 66 dp safe zone, splash tiles) and runs flutter_launcher_icons and
flutter_native_splash (configs in `tool/branding/`). Never edit the PNGs by hand; change the
painter and run `make icons`. The native splash is navy `#0F2744` with the 96 dp tile, then the
Flutter A00 screen (`features/splash`): navy gradient with a glow top right, logo 96 (radius 24),
app name 26/800 (`AppTextStyles.brand`), tagline, three loading dots (still with reduced motion),
"company · vX.Y.Z" footer (`appVersionProvider`, package_info_plus).

**A01 Sign in** (`features/authentication/presentation/screens/login_screen.dart`), measured on
A01, **password sign-in only**: the Microsoft / company-directory buttons, "or with password" and
"Forgot password?" are left out until their backend (SSO, reset flow) exists. Sky wash, 48 px
`AppLogo` (the brand mark instead of the board's placeholder chart icon), "Sign in" 28/700,
subtitle 15 text-2, labelled 48 px fields 16 apart (`AuthField`: 13/600 label, 8 gap), the failure
in red 12 px under the password (no snackbar, live region), full-width gradient "Sign in", version
at the bottom. No app bar. Scrolls on short / landscape screens; width-capped on tablets.

**H01 Home** (`features/home/presentation/screens/home_overview_screen.dart`, pieces in
`widgets/home_overview_sections.dart`), measured on H01: 69 px header (company 17/700, "All operating
units" 12 muted, bell with a red dot), sky wash, `HeroSummaryCard` (`fullBleed`: no top/side margin, bottom corners 20; H01 draws 16), "Pending by
type" (15/700, 16 above, 12 below) as tiles three to a row 10 apart (`AppRadius.tile` 16, count
`AppTextStyles.tileCount` 20/800, type 12 text-2, 12 × 11 padding; a row takes its tallest tile),
the purple "Returned to you" card (66 high, 36 px count disc, 14/700 + 12 purple), "Your recent
decisions" card (rows 56 high: 14/700 number, 12 muted "Bill · today 10:12", status badge) and the
quick lookup tiles (20 px icon, 12/600 label). Banner and type tiles open Inbox, the returned card
My docs, lookups Lookup; a zero tile is not a link. Zero pending shows "You're all caught up".
Not linked yet (screens not built): the bell (N01), a decision row (detail) and the card's "All".
Data comes from `HomeOverviewDemoDatasource` (fixed demo data) until the API spec exists; swap the
datasource in `home_di.dart`. The inbox tab badge shows the pending total. Large text on a narrow
screen moves the hero's button under the figures.

**P01 Inbox + P02 Filter** (`features/approvals/presentation/`): header "Inbox 12" 22/700, filter
icon (blue dot while a filter is on), type chips (38 high in a 44 touch area, selected =
`primaryGradient`; a type with nothing waiting is hidden); caption "Oldest first · unit" / "Updated
09:14"; `DocCard`s 12 apart. The sheet edits a draft (types, unit, submitted range, sort) and its
button shows the live result count. Home's type tiles open the inbox filtered. The shell gets the
screen from `inboxTabProvider` (features meet only through providers). Not built: "Select" (P09,
phase 3), swipe actions (P04 / P05), detail (P03; a card tap says it is coming), infinite scroll.
Data comes from `InboxDemoDatasource` until the API spec exists; swap it in `approvals_di.dart`.

**X01 Offline** (`core/widgets/offline_view.dart` + `shared/widgets/offline_gate.dart`): pale sky
wash at the top, 120 px soft blue glow with a 48 px wifi-off icon in the upper third, title 24/700
(`AppTextStyles.stateTitle`), body 15 text-2; bottom (28 from the sides): gradient "Try again"
(52), outlined "View cached inbox (read-only)", 12 px muted note. Wrap a screen in
`OfflineGate(hasCachedData:, onViewCached:)`: offline **and** nothing cached → X01, otherwise the
screen with the top banner. It comes back by itself when the connection returns; "Try again"
checks at once.

**Notification icon**: Android status-bar icon `@drawable/ic_stat_notification` (white silhouette
of the mark, lines and check cut out, 24 dp in all densities) plus `@color/notification_color`
(#2563EB), both set as the Firebase Messaging defaults in `AndroidManifest.xml`. Generated by
`make icons` (`AppLogoPainter(monochrome: true)`). iOS uses the app icon.

## 7. Decisions and open questions for the designer

1. **Radii.** Measured from the screen PNGs (2×) and the vector board: fields and buttons 14,
   cards 20, bottom sheets 20, badges 6, chips pill. This matches the JSON except
   `sheet: 32` (every sheet is drawn at 20), so `AppRadius.sheet = 20`; the override is listed
   in `handoff_tokens_test.dart` (`screenOverrides`). The board's small labels ("r10 field",
   "r14 card") do not match its own drawings and were ignored.
2. **Type scale.** The board text says Display 28/34 · 700, Title 22/28 · 600; the JSON
   says display 32/40 · 800, title 22/28 · 700. Both are used in the screens: 32/800 for hero
   counts (JSON `display`), 28/700 for page titles like "Sign in" (`headlineLarge`). Two extra styles the JSON
   does not list: `bodySmall` 13/18/400 (from the board) and `button` 15/20/700.
3. **Dark mode** is not in the handoff. The dark palette in `app_palette.dart` is derived
   from the same hues and passes 4.5:1; it needs designer sign-off before release.
4. **Contrast.** Muted `#64748B` on the grey page ground `#F5F7FA` is 4.43:1, just under
   AA 4.5 (it passes on white cards). White text on the strong green and amber is also
   under 4.5, so badges use the dark `on*Container` text. Both are listed in
   `test/core/theme/app_theme_colors_test.dart`.
5. **Gradient button.** A Material button cannot hold a gradient. `AppButton(gradient:)`
   draws the gradient + `primaryGlow`; use `appColors.primaryGradient`. The gradients are an
   exact CSS 135° (`CssAngleGradientTransform`), not just corner to corner.
6. **Page transitions.** The handoff wants Android shared-axis X; that needs the
   `animations` package, not added yet (default Material transition is used).
7. **Screenshot blocking, rooted-device block, force update** are system behaviors, not theme.

## 8. Cross-check against the handoff

`test/core/theme/handoff_tokens.json` is the PDF's "Developer tokens" JSON, copied verbatim.
`test/core/theme/handoff_tokens_test.dart` compares every key with the code: colors, gradients
and the 135° angle, font, type scale, radius, spacing, shadows, motion, touch target. When the
designer sends new tokens, replace the JSON; any drift fails the test.

Only `fallback: system-ui` is not coded: Flutter already falls back to the platform font for
glyphs Nunito lacks.

## 9. Changing the design

1. Edit the value in `app_palette.dart` / `app_spacing.dart` / `app_text_styles.dart`.
2. `flutter test test/core/theme`: it checks the handoff values and the contrast.
3. UI changed on purpose: `make golden-update`, review the PNGs, commit them.
