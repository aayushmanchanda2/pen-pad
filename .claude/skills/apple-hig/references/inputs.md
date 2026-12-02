# Inputs

Distilled from Apple's Human Interface Guidelines, fetched 2026-12-02. Our own wording, not Apple's. For Apple's exact text, specs and images, run `python3 .claude/skills/apple-hig/scripts/hig.py <slug>`.

## Action button (`action-button`)
Web: no
- [iOS] Expose only your app's essential, frequently repeated functions as App Shortcuts; skip an "open the app" action, since the system already offers it.
- Label each action with at most 3 words: title-style caps, starts with a verb, present tense, no articles or prepositions ("Start Race", not "Started Race" or "Start the Race").
- Do not write your own how-to-configure content; the system shows setup guidance in Settings.
- [iOS] Run the action without opening the app where possible: use Live Activities or custom snippets (Set Timer prompts for a duration, then starts a Live Activity).
- [watchOS] Design a single, easy-to-remember secondary press for workout or dive apps that follows from the first press; more than one adds cognitive load, since people press without looking.
- [watchOS] Use later presses to add functions (mark a segment, next modality), not to stop the activity; put stop inside the UI.
- [watchOS] Pause the current activity when the Action button and side button are pressed together, except in dive apps where pausing can endanger the diver.

## Apple Pencil and Scribble (`apple-pencil-and-scribble`)
Web: partly   stylus and pointer-hover ideas carry over; Scribble and squeeze are native
- [iPadOS] Mark on first touch: no mode switch or button press before the Pencil can draw.
- [iPadOS] Make every control respond to Pencil as well as finger, so a control that ignores it does not look broken or low on battery.
- [iPadOS] Map tilt (altitude), pressure (force), azimuth and barrel roll to stroke behavior; tie pressure to continuous properties like opacity or brush size, and keep the mapping simple.
- [iPadOS] Keep both hands in mind: do not put controls where a left or right hand will cover them, or let people move them.
- [iPadOS] Hover preview shows the mark the current tool will make; do not animate it with height, and preview mid-range values (max pressure occludes, min is invisible).
- [iPadOS] Never trigger an action from hover. Show hover previews for Pencil only, not for a pointing device.
- [iPadOS] Double tap: honor the system setting (switch to eraser, previous tool, color picker, or none); a custom behavior needs a visible mode control and is off by default.
- [iPadOS] Keep double tap and squeeze (Apple Pencil Pro) nondestructive and easy to undo; they fire by accident. Squeeze is one quick, discrete action, with any menu shown near the Pencil tip.
- [iPadOS] Use barrel roll only to change the mark (such as the angle of a highlighter), never for navigation or controls.
- [iPadOS] Scribble: let people write in any text field with no tap first (not in password fields); also accept writing in blank areas where text feels natural (`UIIndirectScribbleInteraction`).
- [iPadOS] While someone writes: hide placeholder text on the first stroke, no autocompletion, no autoscrolling, no field moving or resizing. Enlarge the field beforehand or at a pause.
- [iPadOS] With PencilKit, turn off dynamic dark-mode color adjustment when drawing over a PDF or photo; in compact layouts add your own undo/redo buttons or support the 3-finger undo/redo gesture.

## Camera Control (`camera-control`)
Web: no
- [iOS] Pick controls as a slider (range) or a picker (discrete options); a few standard zoom and exposure controls are available.
- [iOS] Use SF Symbols for control icons (custom symbols are not supported) and keep names short, as labels scale with Dynamic Type and can cover the viewfinder.
- [iOS] Add units to slider values (EV, %) with `localizedValueFormat`, and set `prominentValues` for the common stops so the slider snaps to them.
- [iOS] Keep your own UI out of the overlay zone in both orientations, and do not duplicate the overlay's sliders or toggles in your UI while it is showing.
- [iOS] Controls cannot be added or removed at runtime; enable or disable them per camera mode (video controls off in photo mode). Put the most-used in the middle.
- [iOS] Offer a locked camera capture extension so the button launches your camera from the lock screen, Home Screen or other apps.

## Digital Crown (`digital-crown`)
Web: no
- [watchOS] Apps cannot read presses (the system owns them); only rotation is available.
- [watchOS] Make the crown the main way to move through vertical lists, tabs and scroll views (watchOS 10+), and always give the same action a touchscreen path.
- [watchOS] Where nothing needs navigating, use the crown to inspect data, such as scrubbing time of day in World Clock.
- [watchOS] Always show visual feedback for rotation; otherwise people assume it does nothing.
- [watchOS] Scale change rate to rotation speed, but not so fast that values cannot be picked.
- [watchOS] Keep default haptic detents unless they clash with your animation; turn them off if so. For tables with very different row heights, use linear rather than row-based detents.
- [visionOS] The crown handles volume, immersion level, recentering, Accessibility settings and exit; the app gets no direct crown data.

## Eyes (`eyes`)
Web: partly   hover-target spacing and rounded targets apply
- [visionOS] The system does not report where someone looks until they tap, for privacy; rely on standard components, which report taps for you.
- [visionOS] Offer more than one interaction route (see Accessibility); do not make eye-targeting the only way in.
- [visionOS] Place content at least 1 m away for long reading; avoid forcing quick eye jumps across a wide area or multiple depths.
- [visionOS] Space interactive items with at least 16 pt of margin or at least 60 pt between centers, so gaze does not slip to a neighbor.
- [visionOS] Reduce clutter and avoid revealing new content or motion beside the thing being looked at; peripheral movement steals gaze. Avoid full-field repeating patterns, which skew depth perception.
- [visionOS] Prefer rounded shapes, as eyes are pulled to corners. For a multi-part component (image plus label), define one containing shape so the whole thing highlights.
- [visionOS] Draw attention to a likely target with subtle cues (central placement, gentle motion, contrast, color or scale), not flashy ones.
- [visionOS] Custom hover effects run out of process: they cannot run code or perform actions, and you will not know when they fire. Build two appearances (with and without the effect).
- [visionOS] Use custom hover effects sparingly for special moments. Delay: none for subtle or inviting effects (a slider knob), short for quick-use effects (tab bar expansion), longer for extra info (tooltips).
- [visionOS] Keep at least one primary view unchanged between the two states for visual stability, and test on a real Apple Vision Pro.

## Focus and selection (`focus-and-selection`)
Web: partly   :focus-visible, tab order and focus-loss handling carry over
- Prefer system focus effects; custom ones only when truly needed.
- Do not move focus without user action. Exception: with a discrete-direction input (keyboard, remote, controller) when the focused item disappears, move focus to a neighbor; with other inputs, hide the indicator instead.
- [iPadOS] [macOS] Full keyboard access already reaches buttons, sliders and toggles; add focus support only for content (list items, text fields, search fields). [tvOS] Every element must be focusable by directional input.
- Use a focus ring for text and search fields, and a full-row highlight for list and collection items. [iPadOS] White text on an accent-color background for focused rows, gray background when unfocused.
- [iPadOS] Tab moves between focus groups in reading order (leading to trailing, top to bottom); arrows move inside a group. Mark a custom stack as one group (`focusGroupIdentifier`) and raise priority (`UIFocusGroupPriority`) to set the primary item that gets focus first.
- [iPadOS] The halo (focus ring) infers its shape from the item; refine it with a Bezier path or rounded corners and offset it if clipped (`UIFocusHaloEffect`).
- [tvOS] Do not show a pointer in menus and UI; use focus. In full-screen content, gestures act on the content, not focus.
- [tvOS] Design for five focus states: unfocused, focused, pressed, selected, unavailable. Supply sharp assets for the enlarged focused size and leave room so it does not crowd neighbors.
- [visionOS] Gaze uses the hover effect, not focus effects; focus applies only to keyboard or controller use.

## Game controls (`game-controls`)
Web: partly   touch-control sizing, key bindings and controller mapping apply
- Support each platform's default input (touch, keyboard/mouse, remote, hands) as well as game controllers; many players have none.
- [iOS] [iPadOS] Minimize virtual controls over gameplay; prefer direct touch on objects (tap to select) over a select button.
- [iOS] [iPadOS] Place thumb-reach buttons clear of the Home indicator and Dynamic Island, and away from the movement and camera zones; secondary controls like menus go at the top.
- [iOS] [iPadOS] Frequent controls at least 44x44 pt, less important (menus) at least 28x28 pt.
- [iOS] [iPadOS] Give every virtual control a visible press state (a glow still seen under the finger) plus sound and haptics.
- [iOS] [iPadOS] Use meaningful icons (a weapon for attack), not abstract shapes or button names like A, X, R1. Show and hide controls with context.
- [iOS] [iPadOS] Merge multi-button combos into one control using double tap or touch and hold. Movement on the left, camera on the right; floating thumbstick where the thumb lands, direct touch pan for camera.
- Detect paired controllers automatically; use the connected controller's own labels and symbols (SF Symbols are available), and match the active controller when several are connected.
- Controller UI mapping: A activates, B cancels or goes back, shoulders navigate left or right between sections, sticks and d-pad move selection, Menu opens settings or pauses, Home is system-reserved.
- [tvOS] [visionOS] If a controller is required, check for one and prompt gracefully to connect.
- Keyboard: favor single-key commands (I for Inventory, Space for the main action), place related bindings on nearby keys, test comfort on Apple keyboards (Command sits next to Space), and let players rebind keys.
- [visionOS] Spatial controllers: look at an object and press a trigger for indirect interaction, or reach out and press for direct, mirroring hand input.

## Gestures (`gestures`)
Web: yes
- Always offer more than one way to do a task (voice, keyboard, Switch Control); never make a gesture the only path.
- Keep standard gestures doing standard things: tap activates or selects, swipe scrolls or reveals. Do not give a familiar gesture an app-specific meaning or invent a gesture for a standard action.
- Respond immediately during a gesture, showing the extent of movement needed to finish it.
- Show when a gesture is unavailable (locked item, disabled button) so it does not look frozen.
- Custom gestures only for frequent specialized tasks (games, drawing): discoverable, easy to perform, distinct from others, and never the only way to do an important action. Teach them in context.
- Treat shortcut gestures as extras: keep the visible Back button alongside an edge-swipe back.
- Do not clash with system-reserved gestures (edge swipes in watchOS, palm and hand-roll in visionOS).
- [iOS] [iPadOS] Standard extras: 3-finger swipe left or right for undo or redo, 3-finger pinch to copy or paste, shake for undo, 4-finger swipe to switch apps (iPadOS). Allow simultaneous gestures mainly in games (joystick plus fire buttons).
- [macOS] Touch is secondary: keep layout and control size the same, enlarge tap targets instead of controls, offer a temporary enlarged control on tap if needed, and keep every function reachable by keyboard and pointer. Give touch equivalents for hover and modifier actions.
- [macOS] Touch vs trackpad: select = tap vs click; open = double tap vs double click; scroll = one finger vs two; context menu = touch and hold vs secondary click; drag = touch and hold then drag vs click and drag.
- [visionOS] Prefer indirect (look then pinch) for UI, direct touch for close-up objects used rarely (arm fatigue). Support tap, and avoid requiring specific body movements or one particular hand.
- [visionOS] Custom hand gestures need a Full Space and hand-data permission; test comfort, offer a simpler alternative to multi-finger or two-hand gestures, and avoid hand-roll motions and content anchored near the hand or wrist (reserved for system overlays; `persistentSystemOverlays(_:)` defers the Home indicator).
- [watchOS] Double tap (watchOS 11+) scrolls lists or advances tabs, or fires a primary action (`handGestureShortcut`, `primaryAction`). Pick the most common button as primary, and do not set one in views with lists, scroll views or vertical tabs.

## Gyroscope and accelerometer (`gyro-and-accelerometer`)
Web: partly   device-motion APIs need permission copy and a benefit
- Collect motion data only when it brings a clear benefit (fitness feedback, gameplay).
- Provide purpose copy for the permission prompt; the system shows it the first time you access motion data.
- Outside active gameplay, do not drive UI directly from motion (tilt-to-scroll); gestures are hard to repeat precisely, tiring for some people and cost battery.

## Keyboards (`keyboards`)
Web: yes
- Support Full Keyboard Access (iOS, iPadOS, macOS, visionOS) so every window, menu and control is reachable by keyboard alone; test with it on in Accessibility settings (`isFullKeyboardAccessEnabled`).
- [iPadOS] Add keyboard navigation for text fields, text views, sidebars and collection views, but not for buttons, segmented controls and switches; Full Keyboard Access covers those.
- Do not repurpose standard shortcuts (Cmd-C/V/X/Z/A/F/N/O/P/S/W/Q, Cmd-comma for settings, Cmd-period to cancel, Cmd-? for help, Esc to cancel, Tab/Shift-Tab to move focus), unless the command makes no sense in your app.
- Define custom shortcuts only for the most frequent app-specific commands.
- Modifiers: Command first choice, Shift as a related secondary, Option sparingly for power features, avoid Control (used system-wide). Write them in the order Control, Option, Shift, Command.
- With non-Command modifiers, use alphabetic keys only (punctuation is not on every layout); do not add Shift to the upper character of a two-character key (Cmd-? rather than Shift-Cmd-/).
- Do not add a modifier to a known shortcut for an unrelated command (Shift-Cmd-Z must not mean something other than redo).
- Keep standard modifier-drag behavior: Command-drag moves as a group, Shift-resize keeps aspect ratio, holding an arrow key nudges by the smallest unit.
- The system localizes shortcuts and mirrors them for right-to-left layouts; do not hand-localize.
- [visionOS] Holding Command lists app shortcuts in one flat view by category; give each shortcut a descriptive title (`discoverabilityTitle`) since submenu context is lost. A keyboard overlay with completion appears when a keyboard connects.

## Nearby interactions (`nearby-interactions`)
Web: no
- [iOS] [watchOS] Requires Ultra Wideband devices, the Nearby Interaction framework and user permission. iPhone reports distance and direction; Apple Watch only distance and must be foreground.
- Start from a physical-world action (bring devices together to hand off audio) and use distance, direction and context to inform suggestions.
- Give continuous feedback that changes with proximity (arrow to pulsing circle as an AirTag gets closer), mixing visual, sound and haptic: visual when looking at the screen, audio and haptic when moving through the environment.
- Never make it the only way to do a task; not everyone's device can.
- Encourage portrait orientation with implicit visual cues instead of explicit text (landscape lowers accuracy). Allow for the sensor's field of view (similar to the Ultra Wide camera), outside which only distance arrives.
- Warn in onboarding that people, animals or large objects between devices reduce accuracy.

## Pointing devices (`pointing-devices`)
Web: yes
- Keep mouse and trackpad behavior consistent with the system; never redefine system-wide trackpad gestures, even in games.
- Give the same experience across touch, eyes, pointer and keyboard, including modifier-key behavior (Option-drag duplicates the same way whichever input).
- Let the pointer reveal and hide auto-minimizing controls (collapsed toolbar, video playback controls).
- [iPadOS] Support band (rectangle) selection in custom views yourself (`UIBandSelectionInteraction`); only distinguish pointer from finger when it adds value, such as clicking a precise seek point on a scrubber.
- [iPadOS] Content effects: highlight (a Liquid Glass shape behind the pointer) for groups of controls in a Liquid Glass container; lift (scale up, shadow, specular highlight) for standalone Liquid Glass controls or small opaque elements; hover (custom scale, tint, shadow) for large elements.
- [iPadOS] Pad hit regions about 12 pt around bezeled elements and about 24 pt around unbezeled ones; make adjacent custom bar buttons' hit regions contiguous so the highlight does not flicker between them.
- [iPadOS] Use system pointer shapes for standard buttons and text areas (I-beam over text), keep custom shapes simple, and use system effects for custom elements that act like standard ones. Add pointer accessories (`UIPointerAccessory`) for state, e.g. plus to `circle.slash`.
- [iPadOS] No decorative effects and no instructional text on the pointer. Use scale only where neighbors will not be crowded (not table rows); shadow without scale does not read as elevation, so use tint only for tight layouts. Annotations like X/Y values or live width and height are fine.
- [macOS] Primary click selects or activates, secondary click opens context menu; follow standard pointer styles: arrow, open and closed hand for dragging, pointing hand for links, I-beam for text, crosshair for precise selection, resize cursors by direction, drag copy (Option), drag link (Option+Command), not-allowed.
- [macOS] Hidden hover controls need a touch route: reveal on tapping the general area, only those relevant to the content, hide after use or a few seconds; keep the selection intact when revealing; mirror essential ones in a short context menu (touch and hold). Do not keep them always visible just for touch.
- [macOS] Sidebar: tapping a section header or row does what a click does and reveals only that item's hidden controls (tap reveals without activating, a second tap acts). Tabbed window: tapping the window shows the selected tab's close button; after closing, show it on the new selected tab.
- [visionOS] Focus follows the pointer automatically, the pointer's context follows gaze between windows, and the pointer hides while hand gestures are in use.

## Remotes (`remotes`)
Web: partly   directional navigation and press/tap distinction apply to TV UIs
- [tvOS] Use standard remote gestures for standard actions; new gestures only inside gameplay.
- [tvOS] Move focus in the same direction as the swipe, consistent with the focus model.
- [tvOS] Show feedback that helps people predict a gesture, such as the resting-thumb cue for swipe-down info.
- [tvOS] Treat press (intentional: choose, confirm, act) differently from tap (navigate, show info); ignore taps during live video playback since resting a thumb triggers them. Use tap position (up, down, left, right) only if it is intuitive and discoverable.
- [tvOS] Back goes to the parent screen (Home Screen at top level), which is not always the previous screen. In active gameplay Back opens a pause menu, and pressing Back again closes it and resumes; press and hold goes Home.
- [tvOS] Play/Pause toggles media playback; in games it is a secondary button (and skips intro video).
- [tvOS] Swipe on the touch surface navigates (d-pad in games), press activates or goes deeper (primary button in games).
- [tvOS] Live TV apps with a guide (EPG) open it on guide/browse buttons and page it with page up/down; during playback page up/down changes channels. If there is no EPG, the system routes the buttons to the default guide app.
