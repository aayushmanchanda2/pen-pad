# Components, A to P

Distilled from Apple's Human Interface Guidelines, fetched 2026-12-02. Our own wording, not Apple's. For Apple's exact text, specs and images, run `python3 .claude/skills/apple-hig/scripts/hig.py <slug>`.

## Action sheets (`action-sheets`)
Web: yes
- Use an action sheet, not an alert, for choices tied to an action the person just started (e.g. save or delete a draft on cancel). Alerts are for unexpected problems.
- Use sparingly; each one interrupts the task.
- Keep the title to one line. Add a message only when the title and context do not explain the choices.
- Offer a Cancel button when the action can destroy data. Put it at the bottom ([watchOS] upper-left).
- Style destructive choices as destructive and put them at the top, where they are most noticeable.
- [iOS] [iPadOS] Use an action sheet, not a menu, for action-related choices. A menu is what people expect after they ask to reveal one.
- [iOS] [iPadOS] Avoid a scrolling action sheet: more buttons mean slower choices and accidental taps.
- [watchOS] Max 4 buttons including Cancel (so 3 real choices). Styles: default, destructive, cancel.
- [visionOS] Not supported.

## Activity rings (`activity-rings`)
Web: no
- Use only for Move, Exercise and Stand progress of one person, in health or fitness apps. Never repurpose the rings for other data or imitate them with another ring-like element.
- Label whose progress it is (name, photo or avatar).
- Keep the look fixed everywhere: no recoloring, filters or opacity changes; always on a black background.
- Round the enclosing view with corner radius rather than a circular mask. Keep the black visible around the outer ring; no gradient or shadow.
- Keep an outer margin at least equal to the gap between rings; nothing may crop or overlap it.
- Set apart any other rings with padding, lines, labels, color or scale.
- Use the matching ring colors for ring-specific labels and values.
- Do not send notifications that duplicate the Activity app's progress alerts. Do not show rings inside notifications.
- Never use rings as decoration, in the app icon, or in marketing.
- [iOS] `HKActivityRingView` shows three rings with a paired Apple Watch, otherwise only the Move ring (an estimate from steps and workouts).

## Activity views (`activity-views`)
Web: partly; maps to the Web Share API / share button
- Open the share sheet from the system Share button. Do not invent a second way to do the same thing.
- Do not duplicate system actions such as Print. If your version differs, give it a distinct title ("Print Transaction").
- Title each custom action with one verb or a short verb phrase, without your company or product name. Long titles wrap and truncate.
- Prefer an SF Symbol for a custom action. A custom icon sits in about 70x70 px.
- Exclude system activities that do not make sense in your app and show custom ones only when relevant. You cannot reorder system activities.
- Share extensions: reuse the system composition view. Action extensions: show your app name and reuse some of your app's interface.
- Keep extension tasks to a few steps (ideally one tap). Avoid stacking modal views above an extension (an alert is acceptable).
- The sheet dismisses once the extension finishes. For slow work, continue in the background and show status in the main app. Notify only on problems, not on completion.
- [iOS] [iPadOS] Appears as a sheet or popover. [macOS] has no activity view; use share and action extensions.

## Alerts (`alerts`)
Web: yes
- Use sparingly: each alert should carry essential information and useful actions. Do not use one for information that needs no action; show it in context instead.
- Skip alerts for common undoable actions, even destructive ones (deleting an email). Alert for rare, irreversible destructive actions.
- Do not show an alert at launch. Show cached or placeholder data with a quiet label about the problem.
- Content: a title, optional message, up to 3 buttons. [iOS] [iPadOS] [macOS] [visionOS] may add a text field, only if input is needed to resolve the situation (e.g. a password).
- Write a specific title saying what happened and why. Never "Error" or an error number alone. Max 2 lines. Complete sentence: sentence case with punctuation; fragment: title case, no punctuation.
- Keep the message short, in full sentences, only if it adds value. Do not explain what the buttons do; if you must, say "choose" and use the exact button title.
- Button titles: one or two words, verb-led ("Delete", "Convert"), sentence case, no end punctuation. "OK" only on informational alerts (never "Yes" or "No"). Use "Cancel" for cancel.
- Put the default and most likely button trailing in a row or on top in a stack. Cancel goes leading or at the bottom.
- Use the destructive style for a destructive action the person did not deliberately choose. If they chose it (Empty Trash), skip the destructive style so Return confirms their intent.
- With a destructive action, include Cancel, and do not make Cancel the default. If you want people to read first, make no button the default. A lone default button should be "Done".
- Support quick dismissal: Esc or Command-Period on a keyboard [iOS] [iPadOS] [macOS] [visionOS]; Menu on the remote [tvOS]; going Home [iOS] [iPadOS].
- [iOS] [iPadOS] Use an action sheet for choices about an intentional action. Keep alerts short so they do not scroll at large text sizes.
- [macOS] Show the app icon by default (can swap). Can add a suppression checkbox for repeats, an accessory view, a Help button. Use a caution symbol (`exclamationmark.triangle`) sparingly, only for likely unexpected data loss, not plain save or empty trash.
- [visionOS] Alert accessory view: max height 154 pt, 16 pt corner radius.

## App Shortcuts (`app-shortcuts`)
Web: no
- Built on App Intents; max 10 App Shortcuts per app. They work right after install, before the app first opens.
- Apps in common domains can adopt app schemas so Siri and Apple Intelligence surface features. Use App Shortcuts for unique features outside those schemas.
- Offer shortcuts for the most common, important tasks, ideally ones that finish without leaving the current context.
- Allow at most one optional parameter, with predictable values people remember ("Start [morning, daily, sleep] meditation"). Ask a follow-up if it is missing; suggest the most likely default plus a short list.
- Keep spoken phrases simple. Ask for extra required info in a later step, not in the phrase.
- Show occasional in-app tips (`SiriTipUIView`) so people learn the shortcut exists.
- Respond with snippets (static info, confirmations) or Live Activities (timers, ongoing state). Put all critical info in the full dialogue text for audio-only devices (AirPods, HomePod).
- Phrase must include the app name, be brief, and have natural variants (`AppShortcutPhrase`).
- Copy: "App Shortcuts" and "Shortcuts app" in title case, "Shortcuts" always plural. Individual user shortcuts are lowercase.
- [iOS] [iPadOS] Appear in Spotlight Top Hit and the Shortcuts area. Each has an SF Symbol or preview image. List the most useful first; the system reorders by use.
- [macOS] App Shortcuts are unsupported, but App Intents actions work in the Shortcuts app. [tvOS] Not supported.

## Boxes (`boxes`)
Web: yes
- Keep a box small relative to its container. A box near window size stops separating content and crowds it.
- Use padding and alignment for subgroups instead of nesting boxes, which gets busy.
- Add a short title only when it clarifies contents; it also helps VoiceOver users. Sentence case, no end punctuation (colon only in a macOS settings pane).
- [iOS] [iPadOS] Default fills use secondary and tertiary background colors. [macOS] Title sits above the box. [tvOS] [watchOS] Not supported.

## Buttons (`buttons`)
Web: yes
- Give every button a hit region of at least 44x44 pt ([visionOS] 60x60 pt) with enough surrounding space to tell it apart from neighbors.
- Always give a custom button a press state, or it feels dead.
- Make the single most likely action prominent (accent-colored). Max 1 or 2 prominent buttons per view.
- Distinguish the preferred choice by style, not size. Equal-size buttons read as a set of peers.
- Liquid Glass: on bright, colorful content keep button labels in the default monochrome; do not tint labels close to the content color behind them.
- Use familiar symbols for familiar actions (`square.and.arrow.up` for share). Use a short text label when it is clearer than an icon, title-case, verb first ("Add to Cart").
- Roles: normal, primary (default; answers Return and can auto-close a sheet or alert), cancel, destructive (system red). Never make a destructive button primary, since people press primary without reading.
- [iOS] [iPadOS] For slow actions, show an activity indicator inside the button and change the label ("Checkout" becomes "Checking out...").
- [macOS] Push button is the standard; add a trailing ellipsis when it opens another window, view or app. Use flexible-height only for two-line or tall content. Consider spring loading on trackpads.
- [macOS] Square, help and image buttons live in a view, not in the toolbar or window frame (use toolbar items there). Square buttons: symbols, no text labels. Image button: about 10 px padding inside the edges, label below.
- [macOS] Help button: system circular "?", one per window, no intro text. Place it in the lower corner opposite the dismissal buttons, or lower-left or lower-right if none. Open the topic for the current context, else the help top level.
- [visionOS] Sizes: mini 28, small 32, regular 44, large 52, extra large 64 pt. Prefer circle or capsule shapes; text-only stacks use rounded rectangle vertically, capsule horizontally.
- [visionOS] Keep button centers at least 60 pt apart; add 4 pt padding around buttons of 60 pt or more. Do not use a white fill with black content (reserved for the toggled state). Use the thin material on glass, the system material when floating. Prefer standard controls for their audible feedback (no haptics here).
- [watchOS] Inline buttons are capsules. Use full-width buttons for primary actions; if two share a row, equal height with short text or images. Put corner buttons in a toolbar, which gets the Liquid Glass look. Keep stacked one- and two-line buttons the same height.

## Charts (`charts`)
Web: yes
- Choose the mark by the message: bars to compare categories or show sums per period or parts of a whole, lines for trends over time, points for relationships and outliers. Combine (points on a line) when it helps.
- Use a fixed axis range when min and max are meaningful (battery 0% to 100%). Use a dynamic range when values vary widely and marks should fill the plot.
- Start bar charts at zero so heights compare honestly. Do not force zero when meaningful differences sit far from it (heart rate).
- Use familiar tick sequences (0, 5, 10), not 1, 6, 11.
- Tune grid line count and weight to the use. If points are inspectable, use fewer grid lines and lighter labels so data stays dominant.
- Write a title and subtitle that state the main message before people read the details. Data most prominent; axes and descriptions subordinate.
- In compact spaces, maximize plot width: short vertical-axis labels, units in the title, long category names inside the plot.
- Do not require interaction to reveal critical information. For scrubbing, make the whole plot area the hit target when marks are tiny. Make keyboard and Switch Control order logical (along X, or by subsets for big datasets).
- Do not rely on color alone: add shapes or patterns, and separators between adjacent colored areas such as stacked bars.
- Highlight changes to marks or axes beyond animation, so VoiceOver users and reduced-motion users notice them.
- Accessibility: supply an overview (chart type, what each axis is, bounds) or use Audio Graphs. Label per element or per group depending on purpose (per bar for exact counts, summaries for terrain). Use real values, not "rapidly"; spell out "June 6" and "60 minutes"; describe meaning, not color; name axes in a consistent order.
- Hide the visible axis and tick labels from assistive tech, since marks and Audio Graphs already carry the values.
- Align the chart's leading edge with neighboring views (trailing-side grid labels, Y axis on the trailing side).
- [watchOS] Keep charts glanceable with simple interactions; leave detail to the iPhone version.

## Collections (`collections`)
Web: yes
- Use the standard row or grid layout; avoid custom layouts that confuse or draw attention to themselves. Best for image-based content; use a list or table for text.
- Pad around items so focus and hover effects are visible and items do not overlap.
- Defaults are tap to select, touch and hold to edit, swipe to scroll. Add gestures only for needed custom actions.
- Animate inserts, deletes and reorders as feedback.
- [iOS] [iPadOS] Avoid changing the layout while people are looking at or using it, unless an explicit action caused it.

## Color wells (`color-wells`)
Web: yes
- Prefer the system color picker (familiar, and lets people save colors across apps). On the web, `<input type="color">` is the equivalent.
- [macOS] The well highlights when active, updates to the chosen color, and supports dragging colors between wells and from the picker.

## Column views (`column-views`)
Web: partly; Miller-column browser works on web too
- Use for deep hierarchies where people move back and forth between levels and do not need sortable columns. Otherwise use a list or table. [iPadOS] [visionOS] use split views instead.
- Show the root level in the first column. Mark parents with a disclosure triangle.
- When a selected item has no children, show its preview and details (dates, type, size).
- Let people resize columns for long names.
- [macOS] only.

## Combo boxes (`combo-boxes`)
Web: yes; like `<input list>` with datalist
- Combine a free-text field with a pull-down list; a typed custom value is not added to the list.
- Prefill with a meaningful default from the list (need not be first), so the hidden choices are hinted.
- Add an intro label in title case ending with a colon. Offer only relevant choices.
- Keep list items no wider than the field, or they truncate.
- [macOS] only.

## Complications (`complications`)
Web: no
- [watchOS] Build with WidgetKit (watchOS 9+); families include circular, corner, inline, rectangular, plus legacy ClockKit templates.
- Show essential, changing data people want at a glance; a static complication tends to be dropped from the face.
- Support every family you can; where you have nothing useful, show the app icon so it still launches the app. Offer several complications per family and a different deep link for each.
- Plan timeline entries (updates per day and stored entries are limited). Time entries to when data matters (meeting an hour before, forecast at forecast time).
- Mind privacy: the Always-On display can be seen by others.
- Gauge styles: closed for a percentage of a whole (battery), open for arbitrary ranges (speed), segmented for ranges with fast changes (noise).
- Tinted mode desaturates content and tints it one color. Never rely on color alone, and supply a tinted-mode image variant if full-color art looks bad desaturated.
- Use line widths of at least 2 pt. Provide static placeholder images per complication.
- Default SwiftUI text is rounded; circular medium weight 12 to 14.5 pt, corner semibold 10 to 12 pt, rectangular medium 16.5 to 19.5 pt by case size. Image sizes vary per case size and layout; check the page before drawing assets.
- Rectangular layouts can appear in the Smart Stack (watchOS 10+): give them a background, relevancy intents, or a custom Smart Stack layout.

## Context menus (`context-menus`)
Web: yes
- Include only the commands most relevant to the item (Mail message: reply, move; not mailbox management). Keep it short.
- Offer context menus consistently across the app, and always expose the same commands in the main UI too (toolbar, menu bar); the menu is hidden by default.
- Hide unavailable items instead of dimming them. Exception: [macOS] Cut, Copy, Paste may show disabled.
- Submenus: one level max, with a title that predicts the contents. Separators: about 3 groups max.
- Put the most used items nearest where the menu opens; reverse the order when the menu opens upward.
- Show keyboard shortcuts in main menus, not in context menus.
- [iOS] [iPadOS] [visionOS] Put destructive items (Delete, Remove) last and mark them destructive (red).
- Add a title only when it clarifies scope (e.g. count of selected messages). Use standard icons for Copy, Share, Delete.
- [iOS] [iPadOS] Do not give one item both a context menu and an edit menu.
- [iOS] [iPadOS] Prefer a graphical preview of the item. Match the preview's clipping path (rounded corners) to its shape so contours do not change while animating.
- [iPadOS] A context menu can also create new objects (e.g. new folder in empty space).
- [visionOS] Prefer a context menu over a panel or inspector window for frequent commands. Keep its height under the window height so it does not cover system controls.

## Controls (`controls`)
Web: no
- [iOS] Controls are buttons or toggles for Control Center, the Lock Screen and the Action button, with a symbol, title and optional value. The Lock Screen shows only the symbol, so the symbol must carry the meaning.
- Offer controls for actions that pay off without opening the app (e.g. start a Live Activity).
- For toggles, give a symbol for both on and off (`door.garage.open`, `door.garage.closed`) and animate the transition. For long actions, animate until they finish.
- Refresh control state on interaction, on completion, and by push notification.
- Pick a brand tint (used for the on-state symbol and the Dynamic Island value from the Action button).
- Prompt for configuration when the control is first added (`promptsForUserConfiguration()`); allow reconfiguring later.
- Write Action button hint text with verbs. Provide placeholders for variable titles or values.
- Redact title and value on a locked device when sensitive. Require authentication for security-affecting actions (`IntentAuthenticationPolicy`).
- Camera on a locked device (iOS 18+): reuse your app's camera UI, explain how to add the control, and require unlock for anything beyond capture.

## Digit entry views (`digit-entry-views`)
Web: partly; PIN input pattern
- Use secure fields that show asterisks for sensitive digits like PINs.
- State why digits are needed with a title and prompt.
- [tvOS] only.

## Disclosure controls (`disclosure-controls`)
Web: yes; maps to `<details>`/accordion
- Hide advanced details until relevant. Keep the most-used controls visible at the top of the hierarchy.
- Disclosure triangle (shows or hides a view or list): points inward from the leading edge when collapsed, down when expanded. Give it a descriptive label ("Advanced Options").
- Disclosure button (expands options for one specific control): points down when collapsed, up when expanded. Place it near what it reveals; max 1 per view.
- [iOS] [iPadOS] [visionOS] SwiftUI `DisclosureGroup`.

## Dock menus (`dock-menus`)
Web: no
- [macOS] Menu from secondary-clicking the Dock icon. Mirror every custom item in the menu bar or the interface, since many people never use it.
- Favor high-value items: open or recent windows, plus actions useful when the app is not frontmost or has no windows (Mail: Get New Mail, Compose).
- Label items briefly and group logically. iOS/iPadOS equivalent is Home Screen quick actions.

## Edit menus (`edit-menus`)
Web: partly; selection toolbar/context menu pattern
- Use the system edit menu and its familiar reveal gestures (touch and hold, pinch and hold in visionOS, secondary click). Do not invent a custom menu or gesture.
- Show only commands that apply: hide or dim Copy and Cut with no selection, Paste with nothing to paste.
- Put custom commands next to related system ones (formatting after system format commands), keep few, and name them with a short verb or verb phrase.
- Let people select and copy static content text (captions, statuses), but not control labels.
- Support undo and redo, since edit menu actions do not confirm. Do not duplicate edit commands with extra controls.
- Distinguish Delete (like the Delete key) from Cut (copies to the pasteboard first).
- [iOS] [iPadOS] Compact horizontal menu for touch (chevron expands it into a context menu); vertical context-menu style for keyboard or pointer. Make sure both work. Menu sits above or below the selection; you can reposition it so it does not cover important content, but not reshape it.
- Never give an item both an edit menu and a context menu.

## Gauges (`gauges`)
Web: yes
- A gauge shows one value in a range on a circular or linear path. Standard style has an indicator; capacity style has a fill. The accessory variant mimics complications (e.g. [iOS] Lock Screen widgets).
- Label the current value and both range endpoints concisely; VoiceOver reads the visible labels.
- Consider a gradient along the path to convey meaning (red to blue for hot to cold).
- [macOS] Level indicators: capacity (continuous or discrete), rating, relevance. Use continuous for large ranges, because discrete segments get too small. Segments fill fully, never partially. Default fill is green; change or tier the color at meaningful thresholds.

## Home Screen quick actions (`home-screen-quick-actions`)
Web: no; similar to PWA manifest shortcuts
- [iOS] [iPadOS] Menu from touching and holding the app icon. Max 4 quick actions; give at least one valuable action (search nearby, directions home, new message).
- Each has a short title that states the result, an optional subtitle for state (unread counts), and an icon. Leave the app name out of both, keep them short, and plan for localization.
- Dynamic updates (location, recent activity, time, settings) must change in predictable ways.
- Use SF Symbols or the Quick Action Icon Template from Apple Design Resources. Never use emoji: quick action icons are monochrome and adapt to Dark Mode.

## Image views (`image-views`)
Web: yes
- Use an image view only to show an image. For a clickable image, use a real button, not button behavior on the view.
- For icons, prefer SF Symbols or template icons that take accent color over bitmaps.
- Text over an image: ensure contrast, add a shadow or background layer if needed.
- Animated sequences: prescale frames and keep them one size and shape for performance.
- [macOS] Use an image well for editable images and an image button for clickable ones.
- [watchOS] Prefer SwiftUI animation; WatchKit (`WKImageAnimatable`) if needed.
- [visionOS] Image views can show 2D, stereoscopic and spatial photos. [tvOS] images are layered for depth.

## Image wells (`image-wells`)
Web: partly; drop-zone with paste and clear
- [macOS] An editable image view: supports copy, paste, drag-in (without selecting first) and Delete to clear.
- Show the default image again when the content is cleared (if an image is required).
- Provide the standard Copy and Paste menu items and shortcuts.

## Labels (`labels`)
Web: yes
- Use for small, uneditable text. Use a text field to edit short text and a text view for long text.
- Prefer system fonts (Dynamic Type works by default). If you use custom fonts or styles, keep text legible.
- Use the four system label colors for hierarchy: label (primary), secondary (subheads, supplemental), tertiary (unavailable items or behavior), quaternary (watermarks).
- Make useful label text selectable and copyable (error messages, locations, IP addresses).
- [watchOS] Use the system date, time and countdown timer components: they fit the space and update on their own. Good in complications.

## Lists and tables (`lists-and-tables`)
Web: yes
- Use rows for text that people scan. For widely varying item sizes or many images use a collection.
- Allow editing when sensible; reordering alone is valued. [iOS] [iPadOS] People must enter edit mode before selecting rows.
- Selection feedback: navigation lists keep the selected row highlighted; option lists flash the highlight, then show a checkmark.
- Keep row text short to avoid wrap and truncation. For long content list titles and show the body in a detail view. When clipping is unavoidable, a middle ellipsis keeps both ends recognizable.
- Multicolumn tables: noun or short noun-phrase headings, title case, no end punctuation. A single column without a heading needs a label or header for context.
- Pick the list style for the data: [iOS] [iPadOS] grouped (headers, footers, spacing); [macOS] bordered with alternating row colors for wide tables; [watchOS] elliptical. Pick a row layout that fits (leading image plus label).
- [iOS] [iPadOS] [visionOS] Use an info (detail disclosure) button only to reveal more about a row, never to navigate; use the disclosure indicator for drill-in. Do not add an alphabetical index to a table with trailing-edge controls: they collide.
- [macOS] Click a column heading to sort (click again to reverse). Let people resize columns. Use an outline view for hierarchies.
- [tvOS] Focused rows grow and get rounded corners; check adjacent images and do not add your own corner masks.
- [watchOS] Limit rows (most relevant first, plus "view more"). Vertical page navigation between details works only if detail views do not scroll.

## Lockups (`lockups`)
Web: no
- [tvOS] Lockups merge content, header and footer into one focusable unit that scales together; types are cards (ratings and reviews), caption buttons, monograms, posters.
- Leave enough space between lockups so a focused (enlarged) one does not overlap neighbors. Keep one size within a row or group.
- Caption buttons tilt with swipe direction: up and down in a vertical layout, left and right in a horizontal one, both in a grid.
- Monograms: circular photo with name (initials fallback); prefer photos over initials.
- Posters: image with title and subtitle hidden until focus.

## Ornaments (`ornaments`)
Web: no
- [visionOS] Floats parallel to a window and slightly in front, follows the window, stays fixed while content scrolls. Can sit on any edge. Toolbars and tab bars already appear as ornaments; use system ones unless you need custom.
- Use for frequent controls or info in a steady spot (Now Playing controls). Keep it visible except when content takes over (video, photo).
- With several ornaments, protect the window's visual balance; limit the count, or fold elements back into the window.
- Keep ornament width at most the window width, or it can collide with a side tab bar.
- Borderless buttons work well, since the glass-material background already shows them and gets the hover effect.

## Outline views (`outline-views`)
Web: yes; tree-table
- [macOS] Use for hierarchical, mostly text data, often in the leading pane of a split view. Non-hierarchical data belongs in a table.
- Show the hierarchy in the first column only; other columns hold attributes (size, date).
- Give every column in a multicolumn view a noun heading in title case, with no punctuation and no trailing colon. Single-column views need a label for context.
- Clickable headings sort (ascending, descending on repeat). Sorting the primary column sorts each level.
- Let people resize columns. Expanding a parent expands only it; Option-click expands all descendants.
- Persist expansion state between visits.
- Alternate row colors in wide multicolumn views.
- Editable cells: single-click edits, double-click can open (Finder pattern); allow reorder, add, remove where useful.
- Truncate with a middle ellipsis rather than clipping. Add a toolbar search field for long outlines.

## Page controls (`page-controls`)
Web: yes; pagination dots / carousel indicator
- Use only for a flat, ordered list of pages, not hierarchies or non-sequential relations (use a sidebar or split view then).
- Center it horizontally near the bottom of the view.
- Keep to about 10 dots or fewer; beyond that use a grid or other arrangement.
- Custom indicator images: simple shapes only (no negative space, text or inner lines), SF Symbols preferred. Change the default image only when it adds meaning. At most 2 different indicator images (e.g. current-location icon in Weather). Do not color indicators; let the system keep contrast.
- [iOS] [iPadOS] Tap leading or trailing side of the current dot for next or previous; scrub by dragging. Animate page transitions on tap only, not during scrubbing (lag, flashes). [iPadOS] pointer can target a specific dot.
- [iOS] [iPadOS] Background styles: automatic (shows on interaction; secondary navigation), prominent (always; primary navigation), minimal (never). Do not enable scrubbing with minimal, because it gives no feedback. Too many dots shrink at the edges.
- [tvOS] Use with full-screen peer pages and no other controls competing for focus. [visionOS] Indicator only, not interactive.
- [watchOS] Bottom for horizontal pages, or beside the Digital Crown for vertical tab views. Prefer vertical pagination with purposeful pages; keep each page to one screen height, and variable-height pages only after fixed-height ones.

## Live Activities (`live-activities`)
Web: no
- [iOS] [iPadOS] Use for tasks or events with a defined start and end, no longer than 8 hours. Appears on Lock Screen, Dynamic Island, StandBy, Mac menu bar, Apple Watch Smart Stack and CarPlay Dashboard. Must support compact, minimal, expanded and Lock Screen presentations.
- Show only the glanceable essentials; tapping opens the app at the exact related screen. No ads or promotions. Do not show sensitive data (redact or show a neutral summary).
- Match your brand in light and dark. A logo mark goes without a container; never the full app icon. Text in medium weight or heavier; small text sparingly.
- Compact: leading and trailing read as one unit, narrow, snug to the TrueDepth camera, balanced sizes, both link to the same screen. Minimal: show live data (remaining time), not just a logo.
- Limited width (e.g. landscape): fit compact and minimal into a 28 pt circle with abbreviations or graphics; if the pair does not work, use leading only and leave trailing empty (`isDynamicIslandLimitedInWidth`).
- Expanded: keep element placement consistent with compact or minimal; wrap tightly around the camera. Lock Screen height varies 84 to 160 pt; shrink or grow height to content.
- Lock Screen: do not copy notification layouts; standard margin 14 pt; use custom background or tint sparingly, check Dark Mode and Always-On reduced luminance; verify the auto-generated dismiss button color (`activitySystemActionForegroundColor`). Dynamic Island backgrounds are fixed black; use bold content colors and tint the key line to match.
- Match corner radii with `ContainerRelativeShape`; keep margins concentric. Set off content blocks with an inset container or thick line, not to the island edge.
- StandBy: minimal presentation, scaled 2x on tap; prefer the default background, standard margins, and verify Night Mode red tint.
- Animations: max 2 s, none on reduced-luminance Always-On. Animate existing elements to new positions rather than remove and re-add; animate only the moving item in lists.
- Interactivity: only one simple essential control, for once-off or pause and resume actions. Offer a way to respond to updates (contact driver).
- Lifecycle: start at expected times, let people turn them off in-app, offer an App Shortcut to start. Update only when content changes. Alert (screen lights, sound) only for essential updates, and do not also push-notify the same update. One Live Activity can rotate through multiple events.
- End immediately when the task ends. It leaves the Dynamic Island and CarPlay at once but stays up to 4 hours on the Lock Screen, Mac menu bar and Smart Stack; set a dismissal time, typically 15 to 30 minutes.
- Design iPhone first, then custom layouts for StandBy, CarPlay and Watch. CarPlay disables buttons and toggles (sizes 240x78, 240x100, 170x78); declare `ActivityFamily.small` for a custom layout; prefer timely content over controls. Watch default combines compact leading and trailing; Smart Stack sizes run from 152x69.5 (40mm) to 198x81.5 pt (49mm Ultra 3, 4). [macOS] Click opens iPhone Mirroring.
- iPhone sizes: compact 62.33x36.67 (430 wide) or 52.33x36.67 (393 wide); expanded and Lock Screen 408 or 371 pt wide; minimal 36.67 to 45 pt wide.

## Menus (`menus`)
Web: yes
- Label each item with a verb or verb phrase for actions, title case, without articles ("View Settings", not "View the Settings"). Add a trailing ellipsis (...) when the action needs more input before it completes.
- Show unavailable items dimmed and unresponsive. Keep the menu itself openable even if every item is unavailable (same for a submenu with all-disabled items).
- Icons: use sparingly, for key actions, file locations, devices, visual concepts and user content. Use standard icons for Share, Print, Search. Icons for all items in a group or none; skip when no icon clearly fits.
- Order: most important or frequent first. Group related commands with separators, even when importance differs (Paste and Match Style stays with Paste).
- Keep menus short; split or use a submenu. Exception: user-generated lists (History, Bookmarks) may be long and scroll.
- Submenus: sparingly, one level deep, about 5 items max. Use when a term repeats in more than 2 items ("Sort by" > Date, Score, Time). Use a submenu, never indentation.
- Toggles: a changing label (Show Map / Hide Map), add a verb if ambiguous ("Turn HDR On"), show both items when seeing both states helps, use checkmarks for active attributes, offer a "Plain"-style item to clear many at once.
- Games: in-game menus use the platform's native navigation and must stay readable and tappable at every screen size; enlarge targets on small screens.
- [iOS] [iPadOS] Layouts: small (row of 4 symbol-only items, for tightly related actions like Bold, Italic, Underline, Strikethrough), medium (row of 3 with short labels, e.g. Scan, Lock, Pin), large (default list). Use `preferredElementSize`.
- [visionOS] Small or large layouts only. Show menus near the content they affect. Prefer the subtle breakthrough effect; prominent can cause discomfort; none hides menus behind 3D content.

## Notifications (`notifications`)
Web: partly; push content, actions and badge rules carry over
- Get consent before sending; let people tune styles and delivery.
- Be concise and high-value. Send one notification per event, even if unanswered. Never instruct people to do tasks in the app; offer notification actions instead.
- Show errors in an alert, not a notification.
- When the app is foreground, do not notify; update in place (badge, new row in the list).
- No sensitive or private content: it may be visible to others.
- Title: short, informative (headline, event name, subject), title case, no end punctuation; if only generic ("New Document"), let the system show the app name. Body: complete sentences, sentence case, do not truncate yourself.
- Supply generic body text for hidden previews ("Friend request", "New comment", `hiddenPreviewsBodyPlaceholder`). Do not add your app name or icon; the system adds it.
- Sound: optional; custom ones short, distinctive, professional. Never rely on sound for key information. You cannot trigger vibration yourself.
- Actions: up to 4 buttons, short title-case labels with no app name, each with a simple interface icon. Choose time-saving actions (Snooze); no action that merely opens the app; prefer nondestructive ones.
- Badge: only for unread notification count (never weather, scores, prices). Do not depend on it for essential info. Clear it as soon as the notification is opened (zero also clears Notification Center). No fake badges.
- [watchOS] Short look is brief and discreet: no sensitive titles, never the only channel. Long look: provide a static interface at minimum (packaged in advance) plus a dynamic one; sash is blurred or colored; default content background is white at 18% opacity; up to 4 custom actions above the system Dismiss button.
- [watchOS] Double tap runs the first nondestructive action, so order actions with the most common first.

