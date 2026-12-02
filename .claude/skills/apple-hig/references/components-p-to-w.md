# Components, P to W

Distilled from Apple's Human Interface Guidelines, fetched 2026-12-02. Our own wording, not Apple's. For Apple's exact text, specs and images, run `python3 .claude/skills/apple-hig/scripts/hig.py <slug>`.

## Panels (`panels`)
Web: partly   floating tool windows map to docked inspectors or popovers
- [macOS] Use a panel for quick controls or info tied to the active window or selection; it floats above other windows.
- Build an inspector (details of the current selection, updating as selection changes) as a panel or a split-view pane; an Info window that stays fixed on one item is a regular window instead.
- Fill a panel with simple adjusters (sliders, steppers); avoid text entry or pick-then-act flows that need several steps.
- Give a panel a short noun title (title-style caps, e.g. "Fonts", "Inspector"); it needs a title bar so people can move it. In menus say "Show Inspector", not "Show Inspector panel".
- [macOS] Bring all panels forward when the app activates and hide them when it deactivates; leave panels out of the Window menu's document list; skip the minimize button.
- Use a dark translucent HUD panel only for media-heavy apps, when a standard panel would hide essential content, or when it needs no controls (most system controls look wrong in a HUD).
- Keep one panel style when the app switches modes (HUD in full screen stays HUD windowed), use color sparingly in HUDs, keep them small so they never cover the content they adjust.
- On non-Mac platforms, use a modal view for this role.

## Path controls (`path-controls`)
Web: partly   breadcrumb pattern only; no file-system control
- [macOS] Standard style is a linear breadcrumb of icon plus name from root disk to selection; long paths hide the middle items. Pop-up style shows only the selected item and opens a menu of ancestors.
- Make it editable to allow dragging an item onto it (pop-up style also gets a Choose command).
- Place it in the window body (Finder puts it at the bottom), never in a toolbar or status bar.

## Pickers (`pickers`)
Web: partly   native date inputs cover most cases
- Use a picker for medium-to-long lists; for a short list use a pull-down button, for a very large set use a list or table (tables can have an index).
- Order values predictably (e.g. alphabetized countries) because most wheel values are hidden until scrolled.
- Show the picker in context, near the field being edited (bottom of window or a popover); do not push to another view.
- Offer coarser minute steps in date pickers when sensible; the interval must divide 60 evenly (quarter hours: 0, 15, 30, 45).
- [iOS/iPadOS] Date picker styles: compact, inline, wheels, automatic. Modes: date, time, date and time, countdown timer (max 23:59, not available in inline or compact).
- [iOS/iPadOS] Use compact when space is tight: it shows the value in the accent color and opens a modal calendar/time editor where people can make several edits, then tap outside to confirm.
- [macOS] Textual date picker for tight space and precise entry; graphical for browsing a calendar, choosing ranges, or a clock face.
- [watchOS] Pickers use the Digital Crown; long lists show as a navigation-link button, and the crown can scrub values without opening it.

## Pop-up buttons (`pop-up-buttons`)
Web: yes
- Use for a flat list of mutually exclusive options or states; use a pull-down button for actions, multi-select, or submenus.
- The button label updates to the current choice; set a default most people will want.
- Make the options predictable before opening via an intro label or a label naming the effect.
- Good when space is limited and options need not stay visible.
- Add a Custom item for rare extras instead of cluttering the UI; optional explanatory text can sit under the list.
- [iPadOS] In a popover or modal, prefer a pop-up button over a disclosure indicator for a small, well-defined set of per-row options.

## Popovers (`popovers`)
Web: yes
- Use for a small amount of info or a few related tasks; it vanishes after interaction. Good when a sidebar or panel would take too much space.
- Point the arrow directly at the triggering element and do not cover it or content people need.
- Add Close/Cancel/Done only when it adds clarity (save vs discard); otherwise close on outside click or on selecting an item. Stay open for multi-select until explicit dismissal.
- Autosave when a nonmodal popover closes by outside click; discard only on explicit Cancel.
- Show one popover at a time, never nested; nothing sits above one except an alert. Let one click switch from one popover to another.
- Size it to its content; animate size changes between condensed and expanded states.
- Never use a popover for a warning (easy to miss or dismiss); use an alert.
- [iOS/iPadOS] Avoid popovers in compact size classes; use a sheet there.
- [macOS] Consider letting people drag a popover off into a detached panel, with minimal appearance change.

## Progress indicators (`progress-indicators`)
Web: yes
- Prefer determinate (bar or circular, fills leading to trailing / clockwise) whenever duration is known; use indeterminate (spinner) only for unquantifiable work.
- Report progress honestly and evenly paced; 90% in 5 seconds then 10% in 5 minutes looks broken or deceptive.
- Keep the indicator moving; if work stalls, say why and what people can do.
- Switch indeterminate to determinate once duration becomes known, but never swap spinner for bar (or back); shapes and sizes differ.
- Add a short specific description only if useful; skip vague words like "loading" or "authenticating".
- Show it in a consistent location across screens.
- Offer Cancel when stopping is harmless; add Pause too when stopping loses work (e.g. partial download). Warn with an alert when canceling loses progress.
- [iOS/iPadOS] Pull-to-refresh is hidden until dragged down; also refresh automatically on a schedule. Add a title only if it carries information (e.g. last update time), never "pull to refresh".
- [macOS] Use a small spinner for background work or tight spaces (inside a text field, next to a button); do not label it.

## Pull-down buttons (`pull-down-buttons`)
Web: yes   dropdown menu button
- Use for commands tied to the button's purpose: Add (choose what), Sort (choose attribute), Back (choose destination). Mutually exclusive non-command choices belong in a pop-up button.
- Do not hide a view's primary actions in one menu button; they must be discoverable.
- List at least 3 items; with 1 or 2, use plain buttons or toggles. Very long menus slow lookup.
- Add a menu title only if it adds meaning.
- Mark destructive items in red and confirm via an action sheet (iOS) or popover (iPadOS).
- Add icons to items only when they clarify; prefer SF Symbols for alignment.
- [iOS/iPadOS] A More (ellipsis) button holds low-priority items but hurts discoverability; weigh that. Touch-and-hold on a button can also reveal its menu (e.g. Safari's Tabs).

## Rating indicators (`rating-indicators`)
Web: partly   macOS-only control; star-row pattern transfers
- [macOS] Shows whole symbols only (rounds values), fixed spacing, default star.
- Let people change a rank inline in a list, not on a separate edit screen.
- Use a custom symbol only if its meaning as a rating is obvious.

## Segmented controls (`segmented-controls`)
Web: yes
- Use for a few closely related choices affecting an object, state, or view; it keeps grouping at any size and shows selection clearly.
- Keep it either selection-state (single choice; multiple in macOS) or momentary actions; never mix actions into a selection control.
- Limit to about 5-7 segments in wide layouts, about 5 on iPhone.
- Keep segments equal width and content similar in size; use all text or all images, not a mix.
- Label segments with nouns or noun phrases in title-style caps; no intro text needed for text labels.
- [iOS/iPadOS] Use for switching related subviews (e.g. new event vs new reminder); for separate app sections use a tab bar.
- [macOS] Add intro text or per-segment labels for icon-only controls, plus tooltips; use a tab view (not segments) for main-area view switching; segments are fine in a toolbar or inspector; consider spring loading.
- [tvOS] Prefer a split view for filtering; keep other focusable items away because focus selects a segment.
- [visionOS] Icon segments show a tooltip on gaze.

## Sliders (`sliders`)
Web: yes
- Minimum on the leading side, maximum on the trailing (horizontal); minimum at bottom, maximum at top (vertical).
- Optional left/right icons clarify the extremes; track fill shows value. Customize track, thumb, and tint when it adds meaning.
- For wide ranges, pair with a text field (exact entry) and a stepper (whole increments).
- [iOS/iPadOS] Do not use a plain slider for audio volume; use the system volume view (includes output device control).
- [macOS] Give live feedback while dragging; add tick marks, and label at least the min and max (periodic labels for nonlinear scales); show a tooltip with the value on hover. Intro label uses sentence case and ends with a colon.
- [macOS] Use a circular slider for values that wrap or continue (rotation 0-360, or 1440 degrees for four spins); horizontal for fixed ranges like opacity 0-100%.
- [visionOS] Prefer horizontal sliders; side-to-side gestures are easier.
- [watchOS] Plus/minus side buttons step by a preset amount; custom glyphs allowed.

## Scroll views (`scroll-views`)
Web: partly   scroll edge effect and paging carry over; Look to Scroll does not
- Keep native scroll gestures and keyboard shortcuts; custom scrolling must keep elastic indicator behavior.
- Hint that content continues: let partial content peek at the edge, since indicators are often hidden.
- Never nest scroll views with the same orientation; vertical inside horizontal (or reverse) is fine.
- For page-by-page scrolling, page size is the view's height or width; subtract a small overlap (a text line, a row) to keep context.
- Auto-scroll only as much as needed, and only to bring hidden content into view: search hit, insertion point off-screen when typing starts, selection drag past the edge, or acting on an off-screen selection.
- If zoom is supported, set sensible min and max scale.
- Liquid Glass: [iOS/iPadOS/macOS] a scroll edge effect separates floating bars (toolbars) from content scrolling behind them. Default to the automatic style (more opaque for toolbars with many controls, text outside glass controls, pinned table headers); test legibility thoroughly if you choose soft; hard is the other option.
- Use a scroll edge effect only when a scroll view sits behind floating UI (it is not decoration and does not dim); one per view, and in split panes keep each pane's effect the same height.
- [iOS/iPadOS] With a page control in paged mode, hide the scroll indicator on that axis.
- [macOS] Use small or mini scroll bars in panels, same size for every control there.
- [visionOS] Indicator is fixed, trailing-center (vertical) or bottom-center (horizontal); widen margins so it does not overlap content. Look to Scroll is opt-in per view: add it to reading/browsing views, keep it consistent across similar views, skip dense or control-heavy views, use full-width/height or clearly bounded areas, and remove parallax-style scroll effects first.
- [watchOS] Prefer vertical scrolling with the Digital Crown; use tab views for paged content, keep each page to one screen height, put variable-height pages after fixed ones.
- [tvOS] No scroll indicators; the system scrolls to keep focus visible.

## Search fields (`search-fields`)
Web: yes
- Use placeholder text to state what is searchable.
- Search as the user types when possible; show recent searches before typing and predictive suggestions while typing.
- Rank the most relevant results first and group them into categories; offer filtering via a scope bar in the results area.
- Scope bar: for clearly defined categories; default to the broader scope and let people narrow it (Mail: all mailboxes to current one).
- Tokens: turn common terms (a contact, "photos") into editable single-item chips that filter further terms; pair with suggestions so people discover which tokens exist.
- [iOS] Three entry points: a search tab, a toolbar, or an inline field.
- [iOS] Search tab, standard style: dedicated landing page with suggestions and categories, best for rich browsable content. Button style: opens keyboard immediately and returns to the previous tab on exit, best for quick lookups.
- [iOS] Prefer a bottom toolbar when there is room (expanded field or button that animates into a field above the keyboard); use the top only when bottom content must stay visible or there is no bottom toolbar.
- [iOS] Use an inline field when search applies to one view's content (e.g. filtering a library); put it above the list and consider pinning it on scroll.
- [iPadOS/macOS] Put search at the trailing side of the toolbar for common cases (results shown in the detail view, split views). Put it at the top of the sidebar to filter navigation; use a sidebar or tab item for a dedicated discovery area and focus the field on arrival (except on iPad with only a virtual keyboard). Keep the experience consistent across iPad and Mac, and move search sensibly when the window goes compact.
- [tvOS] Offer popular, contextual and recent suggestions to cut typing.
- [watchOS] Tapping the field opens a full-screen text input until Cancel or Search.

## Sheets (`sheets`)
Web: yes   modal dialog / bottom sheet pattern
- Use for a scoped task tied to the current context (supply info, attach a file, pick a save location). For long or complex flows use full-screen modal (iOS/iPadOS), a new window or full screen (macOS), or a Full Space (visionOS).
- Show one sheet at a time; if a sheet needs another, close the first, and optionally reopen it after.
- Use a nonmodal presentation (nonmodal sheet in iOS/iPadOS, panel in macOS, split view in visionOS) when people must keep working in the parent view while using it.
- Cancel dismisses without saving, Done finishes or saves, Back steps within a flow (not a dismiss). Always pair Done with Cancel or Back; never show all three together.
- [iOS/iPadOS] Cancel on the leading edge of the top toolbar, Done on the trailing edge (single-view sheets); multi-step flows may vary per step.
- [iOS] Detents: large (full) and medium (about half) are system-defined, custom heights allowed; large is automatic. Offer medium for progressive disclosure (share sheet); full-only for composing (Mail, Messages).
- [iOS] Include a grabber on resizable sheets (tap cycles detents, works with VoiceOver). Support swipe-down to dismiss; with unsaved changes, confirm via action sheet.
- [iPadOS] Prefer page or form sheet styles (centered, dimmed backdrop).
- [macOS] Default to a sensible size (resizable is a bonus); dim the parent but let people bring other app windows forward; use a panel for repeated input with visible results (find and replace).
- [visionOS] Center the sheet in the field of view, not rising from the window bottom; keep it from covering most of the window.
- [watchOS] Full-screen, blurred backdrop; use only for custom title/content, briefly and rarely; prefer alerts or action sheets for choices; a title-like label in the top-leading corner hides how to dismiss.

## Sidebars (`sidebars`)
Web: yes
- Use for navigating top-level areas or collections (folders, playlists) on the leading side; needs wide and tall space, so on small screens use a tab bar. Many apps can use the tab bar style that converts to a sidebar.
- Liquid Glass: [iOS/iPadOS/macOS] the sidebar floats above content; extend rich content beneath it (horizontal scroll or a background extension effect that mirrors adjacent content, `backgroundExtensionEffect()`).
- Let people customize items and order where possible.
- Show at most two hierarchy levels, grouped with disclosure controls and short group titles; deeper data needs a split view with a content list between sidebar and detail.
- Prefer SF Symbols (or custom symbols, not bitmaps) for items.
- Let people hide and show it (iPadOS edge swipe, macOS button or View menu commands) but do not hide it by default, so it stays discoverable.
- Icon color: default is the app accent; in macOS honor the user's system accent color; use fixed colors sparingly for meaning (Mail's yellow VIP).
- [iOS/iPadOS] Try a tab bar first; the `sidebarAdaptable` tab style switches between tab bar and sidebar (button toggles; adapts to width and rotation). Sidebar-only: `NavigationSplitView` or `UISplitViewController`.
- [macOS] Row height and glyph size follow small/medium/large (set in General settings); auto-collapse when the window narrows; never put critical info or actions at the bottom (windows get moved off-screen).
- [visionOS] For deep hierarchies, put a sidebar inside a tab, and make sidebar selection not change the active tab.

## Snippets (`snippets`)
Web: no   Siri/App Intents result cards
- [iOS/iPadOS/macOS] Two types: confirmation (system Cancel plus a primary button with your label) and result (single Done button). An intent with a snippet always shows a result; confirmation is optional.
- Keep the custom view at or under 400 pt tall, concise, and legible at larger text sizes; deep-link to the app for more detail.
- Label the confirm button with the action (Order, not OK or Proceed); default is Continue.
- Check contrast against the system background in light and dark; keep consistent margins.
- Convey purpose visually in the custom view; omit the spoken dialogue text from the visual layout.

## Split views (`split-views`)
Web: yes   multi-pane master/detail layout
- Use to show several hierarchy levels side by side: primary pane (sidebar/collections) drives secondary, optionally tertiary. Rarely, panes hold supplementary tools around a main canvas (Keynote: navigator, notes, inspector).
- Keep the current selection persistently highlighted in every pane leading to the detail view.
- Consider drag and drop between panes.
- [iOS] Use only in regular width; on compact (iPhone portrait) panes truncate, so collapse to stacked navigation.
- [iPadOS] Two or three vertical panes; windows resize fluidly, so check narrow, compact, and intermediate widths and keep navigation between panes logical (`NavigationSplitView`, `UISplitViewController`).
- [macOS] Panes can split vertically, horizontally, or both with draggable dividers; set min and max pane sizes so the divider never vanishes; allow hiding a pane and give several ways to restore it (toolbar button, menu command with shortcut); prefer the 1 pt thin divider unless both sides have strong linear content.
- [tvOS] Good for filtering: default is one-third primary, two-thirds secondary (half-and-half allowed); use one title above the whole view, centered for collections, over the primary pane for a single main view.
- [visionOS] Prefer a split view over a new window for supplementary info; use a sheet for a small blocking task.
- [watchOS] Shows list or detail full-screen; open on the most relevant detail (by location, time, recent actions); multiple detail pages go in a vertical tab view.

## Status bars (`status-bars`)
Web: partly   PWA/mobile web status area only
- [iOS/iPadOS] The status bar is transparent by default; put a blurred scroll edge effect behind it so it stays readable and content behind it does not look tappable.
- Hide it temporarily for full-screen media (Photos), never permanently, and let a simple tap bring it back.

## Steppers (`steppers`)
Web: yes
- A stepper is a two-segment minus/plus control that shows no value; place it beside a visible field showing the value, and make it obvious what it changes.
- For wide or large-change ranges pair it with a text field (e.g. print copies).
- [macOS] Support Shift-click to change by a larger step (e.g. 10x default).

## Tab bars (`tab-bars`)
Web: yes
- Use for navigation between top-level sections only, not actions (actions belong in a toolbar). Keep it visible while navigating, except under a covering modal.
- Fewer tabs are easier; for complex structures use a sidebar or a tab bar that converts to a sidebar. Avoid overflow: on iOS/iPadOS the trailing tab becomes "More" and hides items.
- Never disable or hide a tab, even if empty; explain emptiness in the section.
- Add short labels (single words) and SF Symbols icons (filled preferred); icons sit above labels in compact layouts and beside them in regular.
- Badge (red oval with a number or exclamation point) only for critical updates.
- Liquid Glass: [iOS] the bar floats at the bottom on a glass layer; avoid tab label colors similar to colorful content behind it; prefer a monochrome bar or a clearly differentiated accent.
- [iOS] With an attached accessory (Music MiniPlayer) the bar can minimize on scroll down and restore on tab tap or scroll to top (`TabBarMinimizeBehavior`). A dedicated search tab can sit at the trailing end.
- [iPadOS] Bar sits near the top; make it fixed (`tabBarOnly`) or convertible to a sidebar (`sidebarAdaptable`). Let people customize tabs; keep the default list to five or fewer.
- [tvOS] Fixed 68 pt tall, top edge 46 pt from the screen top; the selected tab is opaque with a shadow on focus; may scroll off-screen for single-view tabs but stays pinned over split views; Menu returns focus to it. In live-viewing apps order tabs: live, recorded/DVR, other.
- [visionOS] Vertical, fixed at the window's leading side, expands on gaze; supply symbol plus short label; sidebar inside a tab must not change the active tab.

## Tab views (`tab-views`)
Web: yes   in-page tab panel
- [macOS] Use for closely related, mutually exclusive panes; each pane's controls must affect only that pane.
- Label tabs with nouns or short noun phrases in title-style caps.
- Do not switch tabs with a pop-up button (two clicks, hidden choices) unless there are too many panes.
- Keep to six tabs or fewer; beyond that move to a pop-up menu of views.
- The tab control sits on the top edge; it may be hidden when switching in code. Inset the view with window-body margin on all sides.
- [iOS/iPadOS] Not provided; use a segmented control. [watchOS] Shown as pages with a page control.

## Text fields (`text-fields`)
Web: yes
- Use for small inputs (name, email); long text goes in a text view.
- Placeholder text states purpose but vanishes on typing, so also keep a separate label.
- Use a secure field for passwords and other sensitive data.
- Size each field to the expected input length; stack fields vertically with even spacing and consistent widths; keep tab order logical.
- Validate at the right moment: email on leaving the field; usernames and passwords before leaving it. Use a number formatter for numeric fields (decimals, percent, currency), remembering formats vary by locale.
- Choose overflow behavior deliberately: clip (default), wrap by character or word, or truncate with an ellipsis at start, middle or end; show an expansion tooltip for clipped text.
- [iOS/iPadOS/tvOS/visionOS] Show the matching keyboard type (numbers, URL, etc.).
- [iOS/iPadOS] Add a Clear button at the trailing end; use the leading end for an icon showing purpose and the trailing end for extra features (e.g. bookmarks).
- [macOS] Use a combo box to pair typing with a list of choices.
- [tvOS/watchOS] Minimize text entry; gather input with buttons or lists instead.

## Text views (`text-views`)
Web: yes
- Use for long, editable or specially formatted text; use a label or a text field for small amounts.
- Keep text legible: adopt Dynamic Type (scalable text), and test with accessibility options such as bold text.
- Make useful text selectable and copyable (error messages, serial numbers, IP addresses).
- [iOS/iPadOS] Show the keyboard type that suits the content.
- [tvOS] Display only; editable text uses text fields.

## Token fields (`token-fields`)
Web: yes   chip input pattern
- [macOS] Converts typed text into selectable, draggable, reorderable chips (Mail recipients), with optional suggestions that insert as tokens.
- Add a context menu per token for info or edit options (edit name, mark VIP, show contact card).
- Typing a comma makes a token by default; add other triggers such as Return.
- Tune the suggestion delay; instant suggestions can distract while typing.
- Tokens also represent search terms (see search fields).

## Toggles (`toggles`)
Web: yes
- Use for two opposing states of content or a view; for choosing from a list use a pop-up button.
- Make clear what is controlled, through context or a label.
- Make states differ in more than color: add or remove fill, shape, checkmark or dot.
- A toggle-style button uses an icon and changes its background by state.
- [iOS/iPadOS] Use the switch only inside a list row (row text is the label); default green is fine, a custom color needs enough contrast against the off state. Outside lists use a toggle button (blue highlight when active, e.g. Phone's filter) and skip an explanatory label.
- [macOS] Keep switches, checkboxes and radio buttons in the window body, not in toolbars or status bars.
- [macOS] Switch: for emphasized settings or groups of settings; a mini switch fits single rows in grouped forms (regular switch for the parent, mini for children). Do not swap existing checkboxes for switches.
- [macOS] Checkbox: on, off, mixed (dash); title on the trailing side; use for hierarchies (align on the leading edge, indent children) and show mixed when children differ; add a group label with its baseline aligned to the first checkbox if the relationship is unclear. Prefer one checkbox for a single on/off setting.
- [macOS] Radio buttons: groups of two to five mutually exclusive options; above about five, use a pop-up button; use checkboxes for multi-select; space horizontal buttons by the longest label.

## Toolbars (`toolbars`)
Web: yes   app bar / header action bar
- A toolbar holds the view title, navigation (back, forward, search) and actions (buttons, menus); a tab bar is for navigation between areas, not actions.
- Pick items deliberately; decide which move to overflow as width shrinks. The system adds the overflow menu in macOS/iPadOS automatically; do not add your own and avoid layouts that overflow by default. Put low-priority actions in a More menu only if needed.
- [iPadOS/macOS] Allow toolbar customization for apps with many or advanced items.
- Liquid Glass: keep toolbar backgrounds and tinted controls to a minimum so system effects show; let the content layer set color, and use a scroll edge effect (`ScrollEdgeEffectStyle`) to separate bar from content. Avoid label colors close to colorful content behind the bar (default is monochrome).
- Prefer standard components; custom ones need corner radii concentric with the bar's corners.
- Allow temporary hiding for distraction-free use, with reliable ways to restore.
- Titles: give each window a useful title (may be empty if redundant, like a single Notes window); never use the app name; under 15 characters.
- Use the standard Back and Close buttons with system symbols, not text labels reading "Back" or "Close".
- Actions: prioritize frequent or top-level-object commands; prefer clear symbols over text (except words like Edit); use borderless system symbols (the group container is the border). Mark the single key action (Done, Submit) with the `.prominent` style on the trailing side.
- Placement: leading edge has back/sidebar toggle, title, document menu (Duplicate, Rename, Move, Export), not customizable; center holds common controls, customizable and collapsible; trailing holds must-stay items, inspector buttons, search, More menu, and the primary action, always visible.
- Group by function and frequency, at most about three groups; keep navigation and Done/Close/Save in their own distinct sections; keep grouping consistent across platforms; separate text-labeled buttons with fixed space so they do not read as one.
- [iOS] Only essentials in the bar, rest in More; use a large title that shrinks on scroll (`prefersLargeTitles`).
- [iPadOS] A toolbar and tab bar can share the top row.
- [macOS] Every toolbar item must also exist as a menu bar command (toolbars can be hidden or customized), but not every menu item needs a toolbar item.
- [visionOS] Use the system bottom toolbar (variable blur behind it); no vertical toolbars (tab bars are vertical), no pull-down menus in it (they cover window controls); do not let windows shrink below toolbar width; swap in contextual controls in modal states and restore after.
- [watchOS] Toolbar buttons sit in the top corners or bottom; a scrolling toolbar button (hidden until scroll up) suits an important but non-primary action (Mail's New Message).

## Top Shelf (`top-shelf`)
Web: no   tvOS Home Screen feature
- [tvOS] Showcases content when the app sits in the Dock; carousel layouts give two buttons by default (primary play, More Info).
- Feature new, personalized content (resume playback, active game); skip already-watched or purchased items, and avoid ads; show prices only on interest.
- Prefer dynamic content with layered images; always provide a static fallback of 2320x720 pt (4640x1440 px @2x). Static images are not focusable, so do not imply interactivity.
- Carousel actions: full-screen video/images with a succinct title and optional subtitle. Carousel details: adds plot, cast and metadata; title identifies the playing item, optional "Featured on <App>" above.
- Sectioned content row: enough images to span the screen width plus at least one label. Sizes (actual / focused safe zone / unfocused, pt): poster 2:3 404x608 / 380x570 / 333x570; square 608x608 / 570x570 / 500x500; 16:9 908x512 / 852x479 / 782x440. Mixed sizes scale up to the tallest.
- Scrolling inset banner: 3 to 8 images, 1940x692 pt actual (1740x620 safe, 1740x560 unfocused); no labels shown, so burn text into the image (on its own layer) and add it to the accessibility label for VoiceOver.

## Virtual keyboards (`virtual-keyboards`)
Web: partly   input types and enterkeyhint map; custom keyboards do not
- Match the keyboard to the content: set `keyboardType` / `textContentType` (SwiftUI, UIKit equivalents `UIKeyboardType`, `UITextContentType`) so the system picks keys and tunes corrections. [web] use `inputmode`, `type`, `autocomplete`.
- Set the Return key label to the action (search key for search) via `submitLabel` / `UIReturnKeyType`. [web] `enterkeyhint`.
- Virtual keyboards have no keyboard shortcuts.
- Custom input view (replaces the system keyboard only inside your app, e.g. Numbers): use only when it clearly helps entry, and play the standard key click (`playInputClick()`).
- [iOS/iPadOS/tvOS] Custom keyboard (app extension) is for systemwide use or unsupported languages; it cannot be used in secure or phone-number fields. Provide an obvious switch-keyboard control, do not duplicate the system Globe/Emoji or Dictation keys, and teach setup in the app, not inside the keyboard.
- [iOS/iPadOS] Use `UIKeyboardLayoutGuide` so layout adapts to the keyboard and key content stays visible.
- Liquid Glass: [iOS/iPadOS] controls above the keyboard (`inputAccessoryView`, toolbar placement) should be task-relevant; a standard toolbar there gets glass automatically, a custom view should apply Liquid Glass if it looks out of place or other views use it.
- [tvOS] Linear keyboard with the Siri Remote, grid keyboard with other devices, separate digit-entry keyboard.
- [visionOS] The keyboard is a movable separate window; do not plan layout around it.
- [watchOS] Keyboard only on large screens, otherwise dictation or Scribble (or paired iPhone); keyboard type cannot be set, but set the content type for suggestions.

## Watch faces (`watch-faces`)
Web: no   watchOS face sharing
- [watchOS] Offer shareable faces that showcase several of your complications; the system prompts to install your app if missing.
- Show a preview with a device bezel (illustrated one from the Watch app, or high-fidelity hardware bezel from Apple Design Resources).
- Cover older hardware: faces like California, Chronograph Pro, Gradient, Infograph, Infograph Modular, Meridian, Modular Compact and Solar Dial need Series 4 or later; Explorer needs Series 3 with cellular or later. Provide an alternate on Series 3-compatible faces, label supported devices, and on an incompatibility error offer the alternative instead of failing.

## Web views (`web-views`)
Web: partly   embedded content is itself web; nav controls still apply
- Add back and forward navigation and controls when people may visit several pages; not on by default.
- Use for in-context access to a site or rich HTML (Mail messages); do not rebuild a browser, since Safari is the browsing surface.
- Unavailable on tvOS and watchOS.

## Windows (`windows`)
Web: partly   multi-window and resizing ideas; frame chrome is OS-level
- [iPadOS/macOS/visionOS] A primary window holds main navigation and content; an auxiliary window serves one task, allows no navigation elsewhere, and usually has a close button.
- Make windows adapt fluidly to any size for multitasking and multiwindow work.
- Open a new window only when it helps (Mail compose beside the original email); do not default to it, but offer "open in new window" in a context menu or File menu.
- Do not build custom window frames or controls; imperfect imitations feel broken. Say "window" in user-facing text, never "scene".
- [iPadOS] Full-screen or freely resizable windowed mode (size and position are remembered); keep leading toolbar buttons clear of the window controls that appear at the leading edge; consider a gesture (pinch) to open an item in its own window.
- [macOS] Three states: main (one per app), key (accepts input, one onscreen), inactive. The key window uses color in title-bar controls; inactive ones go gray and drop materials. Custom windows must reproduce these states (system components do it automatically). Panels like Fonts become key only when clicked.
- [macOS] Avoid critical info or actions in a bottom bar (windows get moved off-screen); use it only for small contextual info (Finder item count, free space), otherwise an inspector in a trailing split pane.
- [visionOS] Windows (default) and volumes (3D). Keep the glass background (removing it hurts legibility; opaque feels heavy). Default size 1280x720 pt, placed about 2 m away (about 3 m apparent width); choose an initial size and shape that fit content with minimal empty space, and set min and max sizes. Keep 3D depth shallow in a window (clipped otherwise); use a volume for deep 3D.
- [visionOS] Volumes: dynamic scaling by default advice (fixed scale for real-world objects); place 2D content so it reads from several angles (use attachments); rely on the baseplate glow unless content is full bleed; at most one extra ornament, not on the same edge as the toolbar or tab bar; choose floor-parallel baseplate for low interaction, tilting for reclined use.

## The menu bar (`the-menu-bar`)
Web: partly   desktop-style web apps can mirror menu order and naming
- [macOS/iPadOS] Standard order: App name, File, Edit, Format, View, app-specific menus, Window, Help (macOS adds the Apple menu leading and menu bar extras trailing). Keep this order and let the system supply standard item behavior.
- Always show the same items; disable unavailable ones rather than hiding them. Use system icons for standard actions (Copy, Share, Delete) and the standard shortcuts for standard items (Cut, Copy, Paste, Save, Print); add custom shortcuts only when needed.
- Prefer one-word menu titles (title-style caps if more).
- App menu: About first, alone in its group, short name of 16 characters or fewer with no version number; then Settings... (app-level only; document-level settings go in File); Services, Hide, Hide Others, Show All (macOS only); Quit (Option turns it into Quit and Keep Windows).
- File menu (drop it if the app has no files): New Item, Open (ellipsis if a chooser follows), Open Recent (recognizable names not paths, newest first, Clear Menu), Close (Option: Close All; Close Tab in tabbed windows), Save, Duplicate, Rename..., Move To..., Export As..., Revert To, Page Setup..., Print.... Autosave periodically; prefer Duplicate over Save As/Export/Copy To; use a format pop-up in the Save sheet for multiple formats; put global or frequently changed print options in the Print panel, document-specific in Page Setup.
- Edit menu: Undo/Redo name their target ("Undo Typing", "Undo Paste and Match Style"), Cut, Copy, Paste, Paste and Match Style, Delete (not Erase or Clear), Select All, Find, Spelling and Grammar, Substitutions, Transformations, Speech; the system appends Start Dictation and Emoji & Symbols. Put Find in File instead if the app searches files or objects.
- Format menu (Font, Text) only for rich text editing.
- View menu: always provide it, even with only Enter/Exit Full Screen; show/hide items must reflect current state ("Show Toolbar" when hidden). Items: Tab Bar, All Tabs overview, Toolbar, Customize Toolbar, Sidebar, Full Screen. It controls appearance, not window management.
- App-specific menus go between View and Window; list every custom command there even if available elsewhere (findable, shortcut-able, usable with Full Keyboard Access); mirror the app hierarchy (Mail: Mailbox, Message, Format); order from most to least general.
- Window menu: provide even for single-window apps (Minimize and Zoom for keyboard access); Zoom must not toggle full screen; list open windows alphabetically, not panels or modals; Bring All to Front (Option: Arrange in Front). Add panel show/hide items except for font and color panels (Format covers them).
- Help menu: "<App> Help", feedback item, a separator before extras (registration, release notes); keep the list short.
- Dynamic items (change with Control, Option, Shift or Command held): never the only route to a task, mainly in menu bar menus, reveal with a single modifier.
- [iPadOS] Menu bar is hidden until pointer to the top or swipe down, centered, no Apple menu, extras, or About/Services/hide items; everything must also be reachable through the UI (dynamic items need a hardware keyboard). Settings item opens the app's page in iPadOS Settings; link in-app preferences as a separate item below it. For tab navigation add each tab to View with shortcuts. Group items into submenus more often (rows are taller).
- [macOS] Menu bar is 24 pt tall; the system truncates titles and hides extras when crowded. Menu bar extra: use a symbol icon, show a menu not a popover (unless too complex), let people choose whether it appears (offer during setup), never rely on it being present, and also expose features in a Dock menu.

## Widgets (`widgets`)
Web: partly   content strategy and glanceability carry over; rendering modes do not
- Build around the app's main purpose with timely, glanceable content and useful actions or deep links; an app-icon copy is worthless. Prefer content that changes through the day.
- Offer several sizes only when each adds value; do not stretch a small widget's content to fill a bigger one. Small usually shows one thing; larger sizes add layers while staying on the same purpose (Calendar always centers on events).
- Balance density: sparse looks pointless, dense is not glanceable; use a larger size or graphics instead of more text. Use brand color, type or glyphs sparingly; a small logo top-right only if content comes from several sources.
- Decide whether the widget is configurable (Stocks) or auto-populated (Podcasts). Do not mimic the widget look inside the app. Say when sign-in unlocks more ("Sign in to view reservations").
- Updates are periodic, not real-time: match refresh rate to how often data changes and when people look, show a "last updated" note if they may look more often, let the system refresh dates and times, do not hide stale data behind placeholders, animate changes up to 2 seconds. For real-time progress use Live Activities.
- Interactivity: tap opens the app, deep-linked to the relevant item; buttons and toggles only for simple actions (Reminders checkbox); keep targets large enough and the layout uncluttered; inline accessory widgets have a single tap target.
- Layout: standard margin 16 pt, tighter 11 pt for grouped graphics, smaller on Mac desktop and Lock Screen; match content corner radius to the widget (`ContainerRelativeShape`).
- Text: system font, text styles and SF Symbols; custom font only sparingly (large text custom, small text SF Pro); keep text 11 pt or larger; never rasterize text (breaks scaling and VoiceOver); Dynamic Type from Large to AX5 on iOS, iPadOS, visionOS.
- Color: do not encode meaning by color alone (tinted, monochrome and watchOS inverted modes exist); use full-color images only for media such as album art, at smaller than widget size.
- Liquid Glass: [iOS/iPadOS] in the clear appearance the system desaturates the widget and adds translucency and a Liquid Glass background; in the tinted appearance it desaturates and applies the person's tint. Full-color images look out of place in these modes.
- Rendering modes: fullColor (support light and dark with semantic colors), accented (split views into an accent group and a primary group via `widgetAccentable`; primary and accent are white on iPhone/iPad/Mac, accent takes the face color on Watch), vibrant (Lock Screen; use opaque grayscale not white opacity, white or light gray for primary content; opacity of pixels sets blur strength).
- Gallery: realistic preview (simulated data if real is slow); placeholder built from static parts plus semi-opaque shapes; one description for all sizes, starting with a verb, sentence case, no "This widget shows"; group sizes together; optionally tint the Add button.
- [iOS/iPadOS] Lock Screen widgets (inline above clock, circular and rectangular below) follow complication principles and should inform, not just launch; support Always-On display with sufficient gray contrast. Sizes by screen: small 170x170, medium 364x170, large 364x382 on 430x932; circular 76x76, rectangular 172x76, inline 257x26 (smaller phones scale down).
- [iOS] StandBy and CarPlay show the small widget scaled up with background removed (mark the background removable); favor large text over rich images or color; low light turns widgets monochrome red.
- [visionOS] Widgets are persistent 3D objects at real-world scale (people can scale 75-125%); sizes: small 158x158, medium 338x158, large 338x354, extra large 450x338, extra large portrait 338x450 pt. Design two distance thresholds: simplified (fewer details, larger type, no buttons) and default (more detail); keep shared elements across both. Mounting: elevated (default, works on desk and wall) or recessed (wall only, ambient content like weather). Treatment: paper (print-like, reacts to light) or glass (foreground stays bright). Test every frame width, tint palette and lighting condition.
- [watchOS] Smart Stack widgets default to a black background; use a meaningful color (Stocks red or green); supply relevance info (RelevanceKit) so the system surfaces it. Smart Stack sizes run from 152x69.5 (40mm) to 198x81.5 pt (49mm Ultra 3, 4).
- Apple HomeView: the Modular face holds up to four small widgets shared by the household; each member gets a personal Home Screen.
