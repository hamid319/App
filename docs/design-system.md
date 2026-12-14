# Out We Go design system

The rules every screen follows. Read this before changing anything visual.
The tokens live in code; this file says which one to use when.
For general UI/UX checks, the `ui-ux-pro-max` skill is installed in
`.claude/skills/` (Flutter stack, checklist in `references/pro-rules.md`).

## 1. Spacing: a 4 pt grid, only these steps

| Token | Value | Use for |
|---|---|---|
| `AppSizes.space2` | 2 | only between two stacked lines of text |
| `AppSizes.space4` | 4 | icon to its label, inside chips |
| `AppSizes.space8` | 8 | between items in a row, label to field |
| `AppSizes.space12` | 12 | inside list rows, between cards in a list |
| `AppSizes.space16` | 16 | card padding, `screenEdge` (screen edge to content) |
| `AppSizes.space24` | 24 | between sections (`groupGap`) |
| `AppSizes.space32` | 32 | above big headlines, empty states |

- No other numbers in `EdgeInsets`, `SizedBox` or `gap`. If a value seems
  needed, it is a new token here first.
- Content starts `screenEdge` (16) from the screen edge, on every screen.
- Section headings (`TripSectionHeader`) start on the same edge as the
  content below them; no extra indent.
- Values above 32 (room for a fixed bottom bar, a map inset) and numbers
  inside drawings (city scenes, duck, suitcase, logo) stay as they are.

## 2. Corners: four radii

| Token | Value | Use for |
|---|---|---|
| `radiusXs` | 8 | small chips, thumbnails in rows |
| `radiusSm` | 12 | inputs, small buttons, list-row icons |
| `radiusMd` | 16 | cards, tiles, toasts |
| `radiusLg` | 24 | sheets, big hero cards |

Plus `999` only for pills and round buttons. `radiusTicket` (18) and
`radiusCard` (28) are kept for tickets and swipe cards only.

## 3. Colour: by meaning, never by hex

- Screens read colours from the theme (`Theme.of(context).colorScheme`,
  `context.swipeColors`) or the named tokens in `core/constants/colors.dart`.
  **No `Color(0x…)` in feature code.** Illustrations (city scenes, duck,
  suitcase) are the only exception.
- Meaning of the brand colours:
  - **Forest** `#0B5A45`: brand, selected states, links
  - **Mandarin** `#FF5A1F`: the one main action per screen (filled button)
  - **Heart red** `#E5484D`: likes and favourites only
  - **Lime** `#E3EE6B`: success, highlights on dark surfaces
  - **Danger** `#D70015`: destructive actions and errors only
- One filled Mandarin button per screen. Everything else is secondary
  (outlined or text).

## 4. Messages: one toast for everything

- Always `context.toast(...)` or `messenger.toast(...)`
  (`common/widgets/app_toast.dart`). Never build a `SnackBar` by hand.
- Same dark pill everywhere; the tone only changes the icon:
  `ToastTone.info` (default), `success` (lime check), `error` (red).
- Errors pass through `userMessage(...)` and use `ToastTone.error`.
- On screens with controls at the bottom (swipe buttons), pass
  `bottomGap` so the toast never covers a button.
- At most one action per toast ("Open", "Sign up").

## 5. Icons

- **Hugeicons, stroke rounded**, always through `AppIcon(AppIcons.<name>)`
  (`common/widgets/app_icon.dart`). Never `Icons.*` or `HugeIcons.*` in a
  screen; a missing icon is added to `AppIcons` first, by meaning
  (`AppIcons.delete`, not `AppIcons.trash`).
- Line width `AppSizes.iconStroke` (1.6) everywhere.
- Selected states (tab bar, chips) show through colour, not a filled icon.
  The only filled icons are `heartFilled` and `starFilled` (and the Apple
  logo), from Material, because free Hugeicons has no filled style.
- Sizes: 16 (inline with small text), 20 (list rows, buttons),
  24 (app bar, tab bar). No other sizes.
- Every icon-only button has a tooltip / semantic label and a tap area of
  at least 44 × 44.

## 6. Reusable pieces (use these before building new ones)

| Need | Widget |
|---|---|
| Main action | `PrimaryButton` (`common/widgets/primary_button.dart`) |
| Message | `context.toast` |
| Confirm a risky action | `confirmDialog` |
| Loading | `Skeleton` |
| Error with retry | `ErrorView` |
| Empty state | `EmptyState` / `EmptyPage` (`common/widgets/empty_state.dart`): duck, title, one line, one action. Mood: `idle` = nothing yet, `sleep` = nothing found, `wave` = all done. `compact` in sheets. Errors and missing permissions are not empty states: keep `ErrorView` / an icon. |

## 7. Before you call a screen done

- Spacing and radii only from the tables above
- No hex colours, no hand-made SnackBars
- Light and dark mode checked in the simulator
- Largest text size does not break the layout
- Every tap target at least 44 × 44
