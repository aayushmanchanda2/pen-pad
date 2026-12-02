# Principles and platforms

Distilled from Apple's Human Interface Guidelines, fetched 2026-12-02. Our own wording, not Apple's. For Apple's exact text, specs and images, run `python3 .claude/skills/apple-hig/scripts/hig.py <slug>`.

## Design principles (`design-principles`)
Web: yes
- Use the eight principles as a tiebreaker when priorities clash: purpose, agency, responsibility, familiarity, flexibility, simplicity, craft, delight. None is absolute.
- Purpose: name what the product is for, put the few most important features first, and make those excellent instead of adding more.
- Agency: take people straight to the task or content. Guided flows must be skippable or escapable, and no feature should sit behind a forced mode.
- Agency: make every action reversible or recoverable (undo, back, restore). A mistake must never cost the person their time or work.
- Responsibility: collect only the data the product needs. Give a clear reason whenever you ask for a permission, and say what you collect and why.
- Responsibility: anticipate misuse and harm, and add protections before shipping.
- Familiarity: reuse patterns people know from the physical world and other software. Once an element has a look or behavior, keep it identical everywhere.
- Familiarity: give clear feedback. Show when a control is available, show when content changes, and use system patterns for alerts and choices.
- Flexibility: treat accessibility as a starting requirement. Support several input methods (touch, keyboard, voice, pointer) and keep content and controls in predictable positions as layouts adapt.
- Simplicity: include only what is necessary, which is not the same as minimalism. Use the fewest words that work, and build a clear hierarchy so the next step is obvious.
- Craft: prototype early, test in real conditions, discard what fails, and keep raising the quality bar after launch.
- Delight: pick the emotion the product should evoke, such as calm or energy. Add character at defining moments like button presses and error messages, and never let decoration get in the way of the task.

## Designing for iOS (`designing-for-ios`)
Web: partly. Mobile ergonomics apply, system features do not.
- [iOS] Plan for a medium-size screen held in one or both hands at a distance of 1 to 2 feet, in portrait or landscape. Sessions range from under 2 minutes to over an hour, and people switch apps often.
- Keep the number of visible controls low. Make secondary actions and details reachable with minimal interaction.
- Adapt to orientation, Dark Mode and Dynamic Type, and let people choose which one they use.
- Put frequent controls in the middle or bottom of the screen, where thumbs reach. Support swipe-back navigation and swipe actions on list rows.
- With permission, use platform data instead of asking people to type it: payments, biometric auth, location.
- [iOS] Expect these system surfaces: widgets, Home Screen quick actions, Spotlight, Shortcuts, activity (share) views.
- [iOS] Liquid Glass is the current system design language. The page points to the "Meet Liquid Glass" session instead of giving rules.

## Designing for iPadOS (`designing-for-ipados`)
Web: partly. Large-canvas and multi-input guidance carries over.
- [iPadOS] Use the large display to show content, not chrome. Minimize modal interfaces and full-screen transitions, and place controls where they are reachable but out of the way.
- Choose content size and density from viewing distance (usually within about 3 feet, the device may be on a stand) and from the active input mode.
- Support touch, hardware keyboard, trackpad or mouse, and Apple Pencil, and consider interactions that combine inputs.
- Adapt to orientation, multitasking modes (several apps on screen), Dark Mode and Dynamic Type. Do not assume full screen.
- [iPadOS] Support drag and drop between apps.
- [iPadOS] The app should also run well when it moves to macOS.
- [iPadOS] The page recommends the "Meet Liquid Glass" session for the current system look.

## Designing for macOS (`designing-for-macos`)
Web: partly. Desktop expectations carry over to web apps used on desktop.
- [macOS] Use big displays to show more content in fewer nested levels with less modality. Keep information density comfortable.
- [macOS] Let people resize, hide, show and move windows, and support full-screen mode.
- [macOS] Put every command in the menu bar, and handle keyboard shortcuts so people can work without a pointer.
- Support precise pointer selection and editing (pixel-level accuracy).
- [macOS] Touch is now supported on Mac displays, but only for brief, intentional use. Use larger tap targets and controls that expand on touch, and keep overall control size and density tuned for keyboard and pointer.
- [macOS] Allow personalization: customizable toolbars, saved window layouts, user-chosen colors and fonts.
- [macOS] Apps are used alongside others, so transitions between active and inactive states must be smooth.
- [macOS] Liquid Glass applies here too. See the "Meet Liquid Glass" session.

## Designing for tvOS (`designing-for-tvos`)
Web: no
- [tvOS] Design for viewing from 8 feet or more away, with a remote, game controller or voice. Interaction is by moving focus, not pointing.
- [tvOS] Use the focus system: let it highlight and enlarge the focused item so people always know where they are.
- [tvOS] Use edge-to-edge artwork, subtle animation and rich audio that read clearly from across the room.
- [tvOS] Support multiple users: make sign-in easy and rare, handle shared sign-in, and switch profiles when the viewer changes.
- [tvOS] Integrate with the TV app, SharePlay, Top Shelf and TV provider accounts.

## Designing for visionOS (`designing-for-visionos`)
Web: no
- [visionOS] Start in the Shared Space (apps side by side). Move to a Full Space only for moments that need it. Use the least immersion that fits each moment.
- [visionOS] Use standard windows for contained, UI-centric tasks. The system scales window content to stay legible at any distance.
- [visionOS] Input is eyes to target plus an indirect tap, or a direct touch on nearby content. Support gestures that work with hands resting in the lap.
- [visionOS] Keep content inside the field of view, placed relative to the head, so nobody has to turn or move to reach it.
- [visionOS] Avoid motion that is jarring, too fast, or lacks a stationary frame of reference. Do not push people to move a lot in full immersion.
- [visionOS] Do not keep people interacting with distant direct-touch content for long periods.
- [visionOS] The Digital Crown controls how much passthrough shows. Use SharePlay for spatial Personas in shared activities.
- [visionOS] Safety: the device is not for use while driving, near stairs or balconies, or for under-13s.

## Designing for watchOS (`designing-for-watchos`)
Web: no
- [watchOS] Design single-screen, glanceable interactions that last under a minute. Show critical information first and allow targeted actions with one or two gestures.
- [watchOS] Keep navigation hierarchy shallow. Use the Digital Crown for vertical scrolling or switching between screens.
- [watchOS] Put key data in complications (on the watch face, tap opens the app) and in notifications that allow actions without opening the app. People use these more than the app itself.
- [watchOS] Support the Always On display, the Action button and shortcuts.
- [watchOS] Personalize from on-device data to show what is relevant now or soon. Use color to carry supporting information and materials to show hierarchy.
- [watchOS] The app must work independently and add detail beyond what notifications and complications give.

## Designing for games (`designing-for-games`)
Web: partly. Onboarding, legibility and accessibility rules carry over.
- Let people play right after install. Keep the first download at or under 30 minutes and fetch more content in the background.
- Choose smart defaults from the device: resolution, paired controllers, accessibility settings. Teach through a playable tutorial, and offer any written tutorial as optional reference.
- Ask for permissions at the moment of need (for example hand tracking after a cutscene), and wait until people have played for a while before asking for a rating.
- Minimum text sizes (default / minimum): iOS and iPadOS 17 / 11 pt, macOS 13 / 10 pt, tvOS 29 / 23 pt, visionOS 17 / 12 pt, watchOS 16 / 12 pt.
- Button sizes (default / minimum): iOS and iPadOS 44x44 / 28x28 pt, macOS 28x28 / 20x20 pt, tvOS 66x66 / 56x56 pt, visionOS 60x60 / 28x28 pt, watchOS 44x44 / 28x28 pt.
- Use resolution-independent art (vector on visionOS). Respect safe areas for rounded corners and camera housings.
- Make in-game menus adapt to aspect ratios such as 16:10, 19.5:9 and 4:3, and to both orientations. Prefer relative constraints over fixed layouts.
- Default input: touch on iPhone, iPad and watchOS, keyboard and pointer on Mac, remote on tvOS. Support controllers but always offer a non-controller route. Port pointer UI carefully to touch (control size, menus).
- Never rely on color alone. Provide subtitles for cutscenes. Let players adjust type size, control mapping, motion intensity and sound balance. Offer inclusive avatar and name options, and avoid stereotyped characters.
- Adopt Game Center (leaderboards, challenges), GameSave for cross-device resume, Core Haptics (iOS, iPadOS, tvOS, visionOS and many controllers) and multichannel Spatial Audio.

## Designing for iPhone Duo (`designing-for-iphone-duo`)
Web: partly. Responsive-layout rules apply, hardware ones do not.
- [iOS] iPhone Duo has two displays and a hinge. It is still iPhone, so iOS patterns apply. Standard system components adapt on their own.
- Build to resize: use size classes, layout margins and safe area insets, and avoid fixed widths or display-specific logic. Use compact width for the outer display and regular width for the inner one. Do not design a separate layout per pose.
- Keep function and state identical across displays and poses. Show an extra hierarchy level on the larger inner display, as Mail does by showing list and message side by side.
- When folding, move only what must move. Prefer an even number of grid columns, avoid dramatic control shifts, and use `ReservedRegion` for custom components to keep clear of the outer camera, inner camera and fold.
- Use a split view, which expands on the inner display and collapses on the outer one (`NavigationSplitView`, `UISplitViewController`). Use an arrangement view (`ArrangementView`, split or overlay) for two-view layouts like HStack, VStack or ZStack, and keep navigation containers outside it.
- [iOS] Toolbars, tab bars and navigation controls sit on the side on the outer display and on the inner display in landscape. Inner portrait keeps standard horizontal bars. Do not override the default placement.
- [iOS] Toolbar order on the vertical axis: Back or Close at the top, then prominent actions such as Done. Set overflow order with visibility priority (`ToolbarItemVisibilityPriority`) so frequent actions such as Compose stay and badged items last longest.
- [iOS] Group toolbar items with `ToolbarItemGroup` instead of manual spacing. Give every non-text item both a title and a symbol, because the title shows in overflow menus. Prefer symbols over text buttons.
- [iOS] Use the system overflow menu (`ToolbarOverflowMenu`) and reserve the ellipsis symbol for overflow. Keep controls near the content they affect.
- [iOS] When space is tight, move toolbar items to overflow in navigation-focused views. In task-focused views, minimize the tab bar to keep toolbar actions (`ToolbarVerticalCompressionBehavior`).
- Games must fill the screen in every pose. Prefer changing aspect ratio over letterboxing, and keep text and control sizes consistent.
