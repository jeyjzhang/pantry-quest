# Pantry Quest — Product & Engineering Spec (MVP)

_Last updated: 2026-12-15 · Target: iPhone, iOS 17+, Swift 5.10 / SwiftUI / SwiftData_

---

## 1. Product specification

**One-liner:** A cozy pixel-art recipe journal that turns recipes saved from links, pasted captions or your own memory into a tidy, game-like cookbook you actually cook from.

**Who it's for:** Home cooks who save recipes from Instagram and the web, then can't find them again or find them buried in a caption.

**Core loop:** *Save → Tidy → Find → Cook.*

| Pillar | What it means in the MVP |
|---|---|
| Save | Three ways in: source URL, pasted text, manual entry. Every import is a **draft** shown on a review screen before it's saved. Nothing is invented when an import fails. |
| Tidy | Structured ingredients (sections, quantity, unit), ordered steps, collections ("shelves"), tags, status, notes, favorites. |
| Find | Home cookbook (recent, favorites, shelves), search across titles/ingredients/notes/tags, filters, sorting. |
| Cook | One-step-at-a-time cooking mode, screen kept awake, progress remembered. |

**Principles**
1. **Local-first & offline.** All data lives on the device. No account, no backend, no API key.
2. **Honest imports.** Only publicly available metadata is ever fetched. Parsed values that might be wrong are labelled "Double-check" until the user confirms them. Original pasted text is kept for recovery.
3. **Cozy, not cluttered.** Original pixel-art UI in the spirit of an indie-game inventory, with a readable body typeface wherever people read real content.
4. **Accessible by default.** Dynamic Type, VoiceOver, contrast, non-color status cues, 44pt+ targets, Reduce Motion.

**Out of scope (MVP):** accounts, social, comments, meal planning, grocery delivery, nutrition, background scraping, iPad/Mac layouts, subscriptions.

---

## 2. Screen map & navigation

Root is a tab bar (Cookbook · Pantry · Shelves) since Phase 6; each tab keeps its own navigation stack.

```
App
├── Cookbook Home ............................ (Phase 1)
│   ├── [Add Recipe] → Add Recipe Method Sheet (Phase 1 shell; methods wired 2–4)
│   │   ├── Paste a Link → URL Import → Import Review → Recipe Editor   (Phase 4)
│   │   ├── Paste Recipe Text → Text Import → Import Review → Editor     (Phase 3)
│   │   └── Write It by Hand → Recipe Editor                             (Phase 2)
│   ├── Recipe card → Recipe Detail ........... (Phase 1, read + favorite)
│   │   ├── Edit → Recipe Editor (sheet) ...... (Phase 2)
│   │   ├── Open Original Link → Safari ....... (Phase 1)
│   │   └── Start Cooking → Cooking Mode (full-screen cover)  (Phase 5)
│   │         └── Ingredients drawer (sheet)
│   └── Shelf slot → Collection Detail ........ (Phase 1, read)
├── Pantry (Library: search, filter, sort) .... (Phase 6)
└── Shelves (create / edit / delete / reorder) (Phase 6)
    └── Shelf page → Add or Remove Recipes picker
```

Modal rules: editing = sheet with explicit Save/Cancel and draft autosave; cooking = full-screen cover with a always-visible **Exit** button; destructive actions = confirmation dialog.

---

## 3. Data model (SwiftData, CloudKit-ready)

All models: `id: UUID`, `createdAt`, `updatedAt`. To stay compatible with a future `ModelConfiguration(cloudKitDatabase: .private(...))`:
every stored property has a default or is optional, every relationship is optional, and **no `@Attribute(.unique)`** (uniqueness is enforced in the repository). SwiftData relationships are unordered, so ordered children carry `sortIndex`.

| Model | Key fields | Relationships & delete rules |
|---|---|---|
| `Recipe` | title, summary?, imageData? (external storage), prepMinutes?, cookMinutes?, servings? (text, e.g. "4–6"), notes?, statusRaw (`wantToTry`/`cooked`/`regularRotation`), isFavorite, lastCookedAt?, originalImportText?, isSampleData | source → **cascade**; ingredientSections → **cascade**; steps → **cascade**; cookingSession → **cascade**; collections ↔ **nullify**; tags ↔ **nullify** |
| `SourceReference` | urlString?, normalizedURL? (duplicate key), sourceName?, creatorName?, platformRaw (`instagram`/`website`/`pastedText`/`manual`), importStatusRaw (`notAttempted`/`succeeded`/`partial`/`failed`), lastCheckedAt? | recipe (inverse) |
| `IngredientSection` | title? (nil = untitled main section), sortIndex | recipe; ingredients → **cascade** |
| `Ingredient` | sortIndex, quantity? (text: "1 ½"), unit?, name, note?, isUncertain | section (inverse) |
| `InstructionStep` | sortIndex, text, isUncertain | recipe (inverse) |
| `RecipeCollection` | name, colorToken, iconToken, sortIndex | recipes ↔ **nullify** (deleting a shelf never deletes recipes) |
| `Tag` | name, normalizedName | recipes ↔ **nullify** |
| `CookingSession` | currentStepIndex, checkedIngredientIDsRaw, completedAt? | recipe (inverse) |

Quantities are stored as text on purpose: parsing must never "round" or invent a number. Scaling/conversion can add a parsed numeric field later.

**Persistence layering**
- `PersistenceController` builds the `ModelContainer` for a `StoreMode` (`.user`, `.sample`, `.preview`).
- `RecipeQueries` = single source of `FetchDescriptor`s used by both `@Query` in views and the repository.
- `RecipeRepository` (protocol) owns all writes and business rules (timestamps, duplicate names/URLs, deletion semantics). `SwiftDataRecipeRepository` is the implementation, injected through the environment.
- **Sample data is a separate store file** (`PantryQuest-Sample.store`), used only in DEBUG with the `-PQUseSampleStore` launch argument (on by default in the shared Debug scheme). Sample records are also flagged `isSampleData`. Release builds never compile sample data.

---

## 4. Visual design tokens

**Color** (light / dark). Text on accents is chosen per mode to keep ≥ 4.5:1.

| Token | Light | Dark | Use |
|---|---|---|---|
| background (parchment) | `#F4E4C1` | `#231915` | screen background + paper flecks |
| surface (card) | `#FBF1D9` | `#3A2C23` | panels, cards |
| surfaceSunken | `#E9D4A7` | `#2C2019` | inset wells, chips, disabled fills |
| ink (cocoa) | `#3B2418` | `#F6E7C8` | primary text |
| inkMuted | `#6E4F3A` | `#CDB594` | secondary text (≥ 6:1 on surface) |
| outline | `#3B2418` | `#0E0806` | pixel borders |
| moss | `#6B8E4E` | `#86AD63` | positive, "Cooked" |
| pumpkin | `#D9792B` | `#E8914A` | primary action, "Want to Try" |
| berry | `#A8434F` | `#CF6B76` | destructive, errors |
| gold | `#E8B84A` | `#F0C960` | favorites, focus/selection ring, "Regular Rotation" |
| cocoa accent | `#8B5A3C` | `#A87252` | neutral shelves |

**Spacing (4-pt grid):** xxs 2 · xs 4 · s 8 · m 12 · l 16 · xl 24 · xxl 32.
**Pixel geometry:** pixel unit 3pt · border 3pt · stepped corner 3pt ×2 · hard drop-shadow 4pt · button depth 4pt · min touch target 44pt · button min height 52pt.
**Typography (revised 2026-12-15):** one family everywhere, SF Rounded, so screens read calmly and consistently. Hierarchy comes from size and weight only: display/title bold, headings and buttons semibold, labels footnote semibold, body regular. No uppercase or letter-spacing tricks. The cozy game feel lives in the pixel panels, sprites, palette and chunky buttons, not in the type. Body text is never capped for Dynamic Type; labels and headings cap at `accessibility3` so fixed-height chrome still fits.
**Motion:** ≤ 0.35s, springy; simmering pot (2-frame), star sparkle, checkbox bounce, button press. All disabled or reduced to fades under Reduce Motion.
**Sprites:** original 7–16px character-grid sprites rendered with `Canvas` (no image assets): pot, cookbook, star, carrot, bread, tomato, mushroom, jar, bookmark, check, medal, sparkle, plus.

---

## 5. Project folder structure

```
Cook Book/
├── PantryQuest.xcodeproj            ← generated by tools/generate_xcodeproj.py
├── PantryQuest/
│   ├── App/                         app entry, root view, environment, appearance
│   ├── DesignSystem/
│   │   ├── Tokens/                  colors, typography, metrics
│   │   ├── Components/              panels, buttons, slots, badges, chips, states
│   │   └── Sprites/                 sprite renderer + library
│   ├── Models/                      SwiftData models + schema/migration plan
│   ├── Persistence/                 container, queries, repository protocol + impl
│   ├── Domain/                      business rules (URL normalizing, formatting)
│   ├── Import/                      (Phase 3–4) parser & link-metadata protocols + impls
│   ├── Features/
│   │   ├── Cookbook/                home, shelves, collection detail
│   │   ├── RecipeDetail/
│   │   ├── AddRecipe/
│   │   ├── RecipeEditor/            (Phase 2)
│   │   ├── CookingMode/             (Phase 5)
│   │   └── Library/                 (Phase 6)
│   ├── DevelopmentSupport/          DEBUG-only sample data, preview container, gallery
│   └── Resources/Assets.xcassets
├── PantryQuestTests/
├── tools/                           project generator, app-icon renderer
└── docs/
```

---

## 6. MVP phases & acceptance criteria

### Phase 1 — Foundation & Cookbook shell
Project, design system, data model, persistence + repository, sample store, Cookbook Home, Collection Detail, read-only Recipe Detail.
- [ ] Project builds for iOS 17 simulator with zero errors; unit tests pass.
- [ ] All 8 models exist with UUID + timestamps; deleting a collection keeps its recipes; deleting a recipe removes its sections, ingredients, steps, source and cooking session (tests).
- [ ] Debug scheme launches into a clearly labelled **Sample Kitchen** store; without the flag the real store is empty and untouched.
- [ ] Home shows recent recipes, favorites and shelves; each has a pixel-art empty state; Add Recipe is prominent and opens the method chooser.
- [ ] Recipe Detail shows meta, source attribution + Open Original, ingredient sections with temporary checkboxes, ordered steps, notes, tags, shelves; favorite toggle persists.
- [ ] Works in light & dark, at AX5 Dynamic Type without clipped text, with VoiceOver labels on every sprite/card/checkbox.

### Phase 2 — Recipe Editor & manual entry ✅ (built 2026-12-15)
Implementation notes: the editor edits a value-type `RecipeDraft`, never the live model. Drafts autosave (debounced, plus when the app backgrounds) to JSON files beside the store, never into SwiftData. `RecipeRepository.save(_:)` diffs rows by ID, so ingredient and step IDs survive edits. Reordering is native List drag in "Reorder" mode, plus row menus and VoiceOver actions (Move up / Move down / Move to section).
- [ ] Create/edit every field in §3, including image (PhotosPicker), sections, reorder ingredients/steps (drag + VoiceOver move actions).
- [ ] Assign multiple shelves; create tags inline (deduped case-insensitively).
- [ ] Unsaved edits survive app termination (draft autosave) and can be resumed or discarded.
- [ ] Validation: title required; empty rows dropped on save; delete recipe with confirmation.

### Phase 3 — Paste-text import ✅ (built 2026-12-15)
- [x] `RecipeTextParsing` protocol + heuristic parser (headings, bullet/numbered lists, "for the X:" sections, quantity/unit detection incl. unicode fractions).
- [x] Empty text rejected with friendly message; parser never invents fields.
- [x] Review screen labels uncertain fields; original text preserved and viewable.
- [x] Parser unit tests with ≥ 10 fixture captions (messy, multi-section, no units, very long).

Implementation notes:
- `HeuristicRecipeTextParser` runs on the device. It uses headings when present ("Ingredients", "Method", "Notes" and variants). Without them it sorts lines by shape, and every such guess is marked Double-check.
- It pulls out hashtags as tags, the first web link as the source, and an explicit credit ("recipe by @name") as the creator. It reads servings and times only from lines that are clearly metadata, never from steps or descriptions.
- Social sign-offs ("follow for more", "link in bio") are dropped. They are still in the original text.
- A title is taken only from a short first line. Long prose becomes the description, and the review screen asks for a title instead of guessing one.
- The whole add journey (choose method → paste → review) lives in one sheet (`AddRecipeFlow`), so no sheet-to-sheet handoff can be dropped.
- The editor doubles as the review screen ("Review Recipe"). It shows a summary of what was found, a live count of lines still to check, and the original pasted text.
- A saved paste with no credit is recorded as a "Pasted text" source. With a link, the source is credited to Instagram or the website, and the link is saved but never fetched.
- Text is capped at 20,000 characters.
- The system `PasteButton` reads the clipboard only on a real tap, with no permission prompt. It could not be exercised in the simulator, so check it on a device.

### Phase 4 — URL import ✅ (built 2026-12-15)
- [x] URL validation (scheme, host), duplicate detection via normalized URL with "Open It / Add It Again" (re-adding skips the save-time duplicate alert).
- [x] `LinkMetadataProviding` protocol; default `PublicPageMetadataProvider` reads public schema.org Recipe JSON-LD and Open Graph/meta tags only: ephemeral session (no cookies, no credentials, no cache), https only, 10 s request / 20 s total timeouts, 3 MB page / 8 MB image caps.
- [x] Instagram (and Facebook, TikTok, Threads, X): never fetched, not even preview metadata. The link is kept, status `notAttempted`, and the cook is asked to paste the caption (link chip shown) or fill it in. Redirects that land on a social site or a login page are refused too.
- [x] Unreachable, deleted (404/410), login-protected (401, login redirect), blocked (403), server-error, non-HTML or oversized pages: friendly message, Try Again when it can help, paste text, or save the link and fill in by hand (`failed`).
- [x] Always routes through Review before save.

Implementation notes:
- `Import/LinkMetadataProviding.swift` (protocol, `LinkReadProblem`, `LinkImportPolicy`), `Import/PublicPageMetadataProvider.swift` (fetcher behind `HTTPFetching` for tests), `Import/RecipePageParser.swift` (JSON-LD incl. `@graph`, HowToSection, ISO-8601 durations, entities; page body text is never scraped).
- Status is carried on the draft as `LinkImportRecord { normalizedKey, status }` and written to `SourceReference.importStatus` on save only if the link wasn't changed during review: `succeeded` (recipe data found), `partial` (page metadata only), `failed`, `notAttempted`.
- Structured-data lines are not marked "Double-check"; nothing absent from the page is filled in.
- Verified in the simulator against a live public recipe page (title, photo, 11 ingredients, 9 steps, times, servings, author), an Instagram reel, an unresolvable host, and duplicate detection of a reworded link.

### Phase 5 — Cooking mode ✅ (built 2026-12-15)
- [x] One step per page (swipe or large Previous/Next), "Step x of y" with a pixel progress bar, Exit always visible.
- [x] Ingredients drawer (medium/large sheet) with checks persisted in `CookingSession`; the top bar shows checked/total.
- [x] `isIdleTimerDisabled` while active; the previous value is restored on exit and whenever the app leaves the foreground.
- [x] Reopening resumes the saved step and checks ("Left off at step 3 of 9 · 2 ingredients checked", with Start Over); finishing offers "Mark as Cooked" (Want to Try → Cooked, Regular Rotation kept, sets lastCookedAt) or "Finish Without Marking".

Implementation notes:
- `Features/CookingMode/CookingModeView.swift`; `Persistence/SwiftDataRecipeRepository+Cooking.swift` (`cookingSession(for:)`, `saveCookingProgress`, `finishCooking`, `discardCookingProgress`).
- Progress is saved on every step change and check, so quitting the app mid-cook loses nothing. Saved progress is clamped if the recipe was edited to have fewer steps or ingredients. A finished cook starts fresh next time.
- Recipes with no steps show "Add steps in the editor…" instead of Start Cooking.
- VoiceOver: each step reads as "Step x of y. …", with Next/Previous step custom actions; Previous/Next stack vertically at accessibility text sizes; page animation is off under Reduce Motion.

### Phase 5.5 — Screenshots & covers ✅ (built 2026-12-15)
- [x] **Read Screenshots** on the paste screen: pick up to 6 screenshots (system picker, no library permission); Apple Vision reads the text on the device. Social-app chrome (clock, "name • Follow", likes, comment counts, timestamps, "… more") is removed, wrapped caption lines are rejoined using line geometry, and overlap between consecutive screenshots is dropped. The text lands in the box for checking before sorting. This is the main Instagram path, since posts are never fetched.
- [x] **Pixel-art covers**: photos are shown as on-device pixel art (aspect-fill crop, 28-color warm palette, 4×4 ordered dither) at a grid sized per placement (32×32 thumbnails, 56×40 cards, 84×46 banner), cached in memory. A Show Photo / Show Pixel Art toggle on the detail banner sets the app-wide `pq.coverStyle`. The stored photo is never changed.
- [x] **Ingredient sprite covers** for photo-less recipes: up to three original sprites chosen from title and ingredient keywords (8 new sprites: egg, cheese, fish, lemon, chili, leaf, noodle bowl, cookie), with a stable fallback.

Implementation notes: `Import/ScreenshotTextReading.swift`, `Domain/PixelArtRenderer.swift`, `DesignSystem/Sprites/IngredientSprites.swift`, `Features/Cookbook/RecipeArtwork.swift`. No AI model or network is involved in any of these.

### Phase 6 — Organization & Library ✅
- [x] Cookbook-tab bar; Library with search (title, ingredients, notes, tags), filters (shelf, tag, favorite, status) and sorts (recent, A–Z, recently cooked).
- [x] Shelves: create, rename, delete (confirmation states recipes are kept), reorder.

Implementation notes: three tabs, each with its own `NavigationStack` and shared recipe/shelf destinations (`cookbookDestinations()`). Search and filters are a plain value (`RecipeLibraryFilter`) applied in memory: every search word must match the title, an ingredient, a tag, the notes or the description, accents and case ignored, and a non-title match shows why ("Ingredient: chickpeas"). The sort choice persists (`pq.librarySort`). Shelves can be edited (name, color, any of 16 icons), reordered with Edit, swiped to delete, and filled from the shelf page with a recipe picker; taking a recipe off a shelf never deletes it.

### Phase 6.5 — Sprite covers for every recipe ✅ (built 2026-12-16)
- [x] 65 more original 12×12 sprites (80 food and kitchen sprites in all): produce, proteins, pantry items, dishes from many cuisines, bakes, drinks, cooking methods and a covered dish. Six palette colors were added (fresh green, butter yellow, salmon pink and its darker shade, plum, dusk blue). See `docs/sprite-sheet.png`.
- [x] Layered picker (`RecipeSpritePicker`), no AI: title and tags (the dish named last leads; anything after "with" comes later) → ingredients (main ones before staples) → cuisine or occasion → cooking method found in the steps → a covered dish. Every recipe always gets 1–3 sprites. A longer phrase beats a word inside it ("california roll" isn't bread), and phrases like "rice vinegar" or "oyster sauce" are rewritten so they don't trigger the wrong sprite.
- [x] Measured: 208/208 tuned dish titles and 118/120 untuned titles matched from the title alone, before the two misses were added.

### Phase 6.6 — Signature dish sprites ✅ (built 2026-12-16)
- [x] 27 detailed 24×24 dish sprites, starting with Asian home cooking (galbi jjim, Hainan chicken rice, ramen, bibimbap, xiao long bao, hot pot…). See `docs/sprite-signature-dishes.png`.
- [x] Made in style B: dishes are drawn as simple shapes in `tools/sprite-lab/dishes.py`, then pixelated to the app palette with automatic outlines and shading. `export_swift.py` writes `SignatureDishArt.swift`; don't edit that file by hand. Drawing lessons are noted at the top of `dishes.py`.
- [x] Picker layer 0: when the title or tags name one of these dishes, its sprite is the whole cover. The title's main part beats "with …", which beats the tags, and the dish named last wins. Keywords are kept specific, so Western lookalikes (chicken and dumplings, Bing cherries) keep their old covers.
- [x] Expanded to 372 dishes in 8 packs (`tools/sprite-lab/packs/`): East Asian (42 more), South & Southeast Asian (39), European (42), American (37), Latin American (38), Middle Eastern & African (34), desserts & bakery (56), and breakfast, salads, seafood, snacks & drinks (57). About 2,500 title keywords in all.
- [x] Checks: `catalog.py` rejects a keyword used by two dishes, and the tests check that every keyword typed alone picks its own dish. Signature keywords go through the same phrase rewrites as titles. Dish sprite names that clash with generic ones get a `Dish` suffix. The old generic layers still cover anything no dish names, and are tested on their own through `genericSprites`.
- [ ] Weakest sprites to redraw sometime: picadillo, pancit, paratha, peking duck, kimchi, oysters, horchata, gazpacho, philly cheesesteak, pulled pork.

### Phase 7 — Polish & hardening ✅ (built 2026-12-16)
- [x] **Accessibility.**
  - Cooking mode reads each new step aloud and supports swipe up or down to change steps, with the actions on the step card.
  - At large text the cooking title gets its own row, and the editor's time and servings rows stack.
  - Contrast fixes: dark-mode cocoa text 3.8 → 5.1:1, selected tab icon 2.8 → 4.2:1, progress blocks 2.3 → 3.2:1.
  - Fixed-size "?" and "!" marks scale with text. The tag chip has a 44pt tap target.
  - Pantry result counts are announced. Shelf icons and colours have spoken names. Editor animations respect Reduce Motion.
  - Checked at the largest accessibility text size in the simulator.
- [x] **Images and performance.**
  - Recipes keep a ~300px thumbnail plus a photo version. Cards never load the full photo, and covers render off the main thread with caches keyed by id and version.
  - Search uses a stored, pre-folded search index, filters outside `body` with a 150ms debounce, and no longer loads relationships per keystroke.
  - Sprite paths are cached per sprite. The sprite picker uses a keyword index, which made a cold pick about 6× faster.
  - The editor decodes a small photo preview once, not on every keystroke.
  - Schema goes 1.0 → 1.1 through a lightweight migration stage. It was checked against a real store from the previous build.
  - Scale tests cover 500 recipes and a 60-step recipe.
- [x] **Empty, error and loading states.**
  - Raw system error text is replaced with plain language through `friendlyMessage`.
  - "Keep as Draft" no longer closes if the draft couldn't be written.
  - A failed save rolls back half-applied changes.
  - A recipe or shelf deleted in another tab shows "This … was removed" instead of reading a deleted object.
  - The cookbook-couldn't-open screen has Try Again and collapsed details.
  - Cooking mode warns once if saving fails, and asks before leaving unsaved.
  - Picking a new photo cancels an older one still loading. Odd HTTP statuses say "couldn't reach that site".
- [x] Pixel font swap dropped: SF Rounded was kept for readability (see risks).
- [x] Polish (2026-12-17): screenshot reading has a Stop button and keeps the pages it already read; one unreadable screenshot no longer discards the others (`ScreenshotBatchReader`). A saved draft that no longer decodes is moved aside as `<key>.unreadable-<time>.json` (newest 3 kept) instead of being overwritten by the next autosave. The empty home shelf has a "New Shelf" button.

---

## 7. Technical risks & assumptions

| Risk / assumption | Mitigation |
|---|---|
| **Instagram content is mostly login-gated** and its ToS forbid scraping; oEmbed now requires an app token. | MVP never scrapes; URL import is "best effort public metadata", with a first-class "paste the caption" fallback. Expect most Instagram imports to fall back. |
| SwiftData maturity on iOS 17 (predicate limits on optional relationships, many-to-many quirks). | Simple predicates only; child lookups through the child entity; text search done in memory over a fetched set (fine at MVP scale); repository tests for every delete rule. |
| Future CloudKit sync constraints. | Models already follow CloudKit rules; `VersionedSchema` + migration plan in place from V1. |
| Typography readability. | Settled on one rounded family (no pixel font) after review; `PQFont` remains the single place to adjust. |
| Heuristic parsing will be wrong sometimes. | Everything is a draft; `isUncertain` flags; original text kept. |
| Large images bloating the store. | `externalStorage` + downsample on import (Phase 2). |
| Project file is generated (no XcodeGen installed). | `tools/generate_xcodeproj.py` regenerates `project.pbxproj` + shared scheme from the folders; re-run after adding files. |
| Bundle identifier / signing team are placeholders. | Set your team in Xcode before running on device. |
