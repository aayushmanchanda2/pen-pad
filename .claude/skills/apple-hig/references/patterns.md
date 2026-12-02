# Patterns

Distilled from Apple's Human Interface Guidelines, fetched 2026-12-02. Our own wording, not Apple's. For Apple's exact text, specs and images, run `python3 .claude/skills/apple-hig/scripts/hig.py <slug>`.

## Charting data (`charting-data`)
Web: yes
- Use a chart only when the point is to show something about the data; if people just need to look values up, give them a list or table they can scroll, search and sort.
- Keep the default view simple and let people reveal more detail (subsets, zoom levels) on request, rather than packing every series in.
- Prefer common chart types (bar, line); if a chart is novel, teach how to read it (Activity rings animate one ring at a time).
- Add a title, subtitle or annotation that states the takeaway; a text summary does not replace accessibility labels.
- Give every chart accessibility labels for values and components, plus accessible elements for interaction.
- Size a chart to its job: large enough for labels and exploration, small for a glanceable preview of a bigger chart.
- Keep type, color, marks and annotations consistent across charts of the same dataset, and across similar charts; vary style only to signal a real difference.

## Collaboration and sharing (`collaboration-and-sharing`)
Web: partly; Messages and share sheet are Apple-only, the UX rules carry
- Put the Share button in a toolbar or other obvious spot; use the system share sheet (`ShareLink` in SwiftUI) instead of a custom one where possible.
- Summarize sharing permissions in one short phrase ("Only invited people can edit") and keep the set of sharing options small and grouped.
- Show a Collaboration button next to Share as soon as a document is shared, so people know it is shared and with whom.
- In the collaboration popover, show collaborators first, your own custom items in the middle (only the essentials), and a manage button last (default title "Manage Shared File").
- [iOS] Custom collaboration backends need universal links so Messages notifications can open the right view; post events (edits, joins, mentions) with `SWHighlightEvent`.
- [visionOS] Screen sharing in the Shared Space streams the window and pauses when someone enters a Full Space.

## Drag and drop (`drag-and-drop`)
Web: partly; interaction rules carry, system APIs do not
- Support drag and drop wherever content can move, and always offer a non-drag route too (menu commands such as copy and move) for accessibility.
- Default to move inside one container and copy across containers; between apps it is always a copy. Prefer whichever default is least likely to lose data.
- Show a drag image once the pointer or finger has moved about 3 pt; make it translucent so destinations stay visible, and keep it until drop.
- Highlight a drop target only while the item is over it and only if it can accept the item; otherwise show nothing or a "not allowed" cue (`circle.slash`).
- On a failed or invalid drop, animate the item back to its source or scale up and fade out.
- Offer dragged content in several formats from richest to simplest (PDF, then PNG, then JPEG); when accepting, take the richest one you support.
- Auto-scroll the destination while dragging near its edge; show a placeholder or progress while a slow transfer completes.
- After a drop, keep the dropped content selected; deselect the source when it was a cross-container drag.
- Let drops be undone, or confirm first when they cannot be.
- [iPadOS] Let people add more items to a drag already in progress.
- [macOS] Holding Option at drop time forces a copy within one container; show a count badge for multi-item drags.
- [macOS] Allow dragging from an inactive window without activating it or clearing its selection.

## Entering data (`entering-data`)
Web: yes
- Fill what you can from the system, prior input or permissions instead of asking; prefill sensible defaults.
- Label every field or give a prompt example ("username@company.com").
- Use a secure field that masks sensitive input; never prefill a password field.
- Prefer pickers, menus and other choices over free text; accept drag-and-drop and paste.
- Validate as people type and flag problems right away; use number formatters for numeric fields (decimals, percent, currency).
- Keep Next or Continue disabled until required fields are filled.
- [macOS] Show an expansion tooltip with the full value when field text is clipped.

## Feedback (`feedback`)
Web: yes
- Match the intrusiveness of feedback to its importance: passive inline status for routine info, interrupting alerts only for critical, ideally actionable, news.
- Deliver feedback through more than one channel (color, text, sound, haptics) so it still works with VoiceOver, silent mode or averted eyes.
- Put status next to the thing it describes (for example unread count in the mailbox toolbar).
- Warn before unexpected, irreversible data loss; do not warn when loss is the expected result (emptying trash).
- Confirm success only for significant tasks such as payments; people expect ordinary actions to work, so tell them when something fails.
- When a command cannot run, say so and explain why.
- [watchOS] Avoid indeterminate spinners; tell people they will be notified when it finishes.

## File management (`file-management`)
Web: partly; autosave and file-browser ideas carry
- Give a New/Open path through menus and shortcuts, plus a visible Add (+) button.
- Custom file browser: open at a relevant location (Documents, iCloud, last used) but let people navigate the whole file system.
- Autosave periodically and on close or app switch; do not make saving an explicit chore.
- Hide file extensions by default, let people show them, and reflect that choice in every open/save UI.
- Use Quick Look to preview files your app cannot open; write a Quick Look generator for your custom file types.
- [iOS 18, iPadOS 18] Document launcher: title card buttons map to the top two actions (primary usually creates a document); keep the background plain and distinct from accessories; keep app name and buttons visible; use only gentle, sparse animation.
- [iOS, iPadOS] File provider extension: list only files relevant to the calling app, let people choose a destination on export or move, and do not add a second toolbar.
- [macOS] Use the default open/save panels unless there is a strong reason; new documents are named "Untitled"; offer a format choice if you save several formats.
- [macOS] With autosave off, show a dot on the close button and in the Window menu; "Edited" in the title must clear as soon as a save happens.

## Going full screen (`going-full-screen`)
Web: partly; Fullscreen API covers some
- Offer full screen for games, media viewing and focused, long tasks; never trigger it automatically, and let people exit when they choose.
- Adjust layout subtly in full screen; do not resize the window yourself.
- Keep essential controls reachable (media players need persistent or easily revealed playback controls).
- Pause games and slideshows when people leave full screen, and resume where they left off.
- To focus on content you may hide toolbars and navigation; restore them with a familiar gesture (tap, swipe down, pointer to top), and keep controls visible when they are needed for the task.
- [iPadOS, macOS] Keep the Dock reachable, except in games; games may defer the first bottom-edge swipe.
- [iOS, iPadOS] Home indicator hides by default; if accidental exits happen, require two swipes via `preferredScreenEdgesDeferringSystemGestures`.
- [macOS] Use the system full-screen (`toggleFullScreen(_:)`), let people enter via the green button, View menu or Control-Command-F, and do not change a game's display mode.

## Launching (`launching`)
Web: partly; instant load and state restore carry
- Launch fast; the first screen should be usable within a couple of seconds.
- Restore previous state in detail (scroll position, open windows) so people do not retrace steps.
- [iOS, iPadOS, tvOS] Launch screen must look almost identical to the first screen (same solid color, orientation, appearance mode), contain no text and no logos, and not advertise.
- Splash screen, if you need one, goes at the start of onboarding, not in the launch screen.
- [iOS, iPadOS] Launch in the device's current orientation if both are supported.
- [tvOS] In a live-viewing app, start playback automatically after a few seconds of inactivity.
- [visionOS] Open a Shared Space window first even for a fully immersive app, with a control to enter the immersive space.

## Live-viewing apps (`live-viewing-apps`)
Web: partly; applies to any live-stream product
- Put live content first (first tab) and reach playback in one tap or none (a Watch Now button).
- Mark live items visibly (a "Live" row, badge or sash) so they are distinct from on-demand.
- Show progress of an in-progress live item so people know where they will land.
- Keep playback as the primary action, with others (Start Over, Record, Favorite) in the same order everywhere; show other airtimes.
- Channel footer: subtle darkening for legibility, badge the current item, mirror the guide's categories, and make invoke and dismiss gestures opposites.
- Give instant visual feedback on channel change; stop live audio when people leave the live tab.
- Guide (EPG): highlight current program and time, allow quick jump back to playback, group by familiar categories (Movies, Sports, Kids), offer a Favorites group, and keep playing in PiP or background while browsing.
- Cloud DVR: start/stop recording from the info panel, choose single episode or all future ones, and offer automatic storage cleanup of old or watched recordings.

## Loading (`loading`)
Web: yes
- Show something immediately (placeholders, skeletons) rather than a blank wait.
- Let people do other things while content loads; load in the background where possible.
- For unavoidable long waits, show tips or hints, sized to the real remaining time.
- Use determinate progress when duration is known, indeterminate when not.
- [iOS, iPadOS] Fetch large assets in the background with the Background Assets framework (after install or update).
- [watchOS] Avoid loading indicators; if content needs a second or two, an indicator beats a blank screen.

## Managing accounts (`managing-accounts`)
Web: yes
- Require an account only when core function needs it; delay sign-in until the person has seen value (browse first, sign in at purchase).
- Explain on the sign-in screen why and what the benefits are.
- Prefer Sign in with Apple, or passkeys, over passwords; if passwords remain, add two-factor authentication.
- Name the real method on buttons ("Sign In with Face ID"), and only mention methods the device has (`LABiometryType`). Do not add an in-app biometric opt-in, and do not call it a "passcode".
- If people can create an account in-app, they must be able to delete it (not just deactivate) from the app, or via a prominent link to a web page; keep both flows equally short.
- Account deletion: offer scheduled and immediate options, say when it will finish and notify on completion, and revoke Sign in with Apple tokens.
- Explain what happens to subscriptions on deletion (billing continues until cancelled).
- [tvOS] Ask for minimum input and let another device handle sign-in; do not show sign-out when signed in at system level.

## Managing notifications (`managing-notifications`)
Web: partly; permission and urgency rules carry
- Get permission before sending any notification.
- Use four levels honestly: Passive, Active (default), Time Sensitive, Critical (needs an entitlement; rare, health and safety).
- Time Sensitive only for events happening now or within an hour; never for marketing.
- Marketing notifications need explicit opt-in with a clear explanation, and an in-app settings screen to change the choice.
- Use communication notifications (SiriKit intents) for calls and messages, noncommunication otherwise.
- A Focus may delay the alert, but the notification is still delivered and visible.

## Modality (`modality`)
Web: yes
- Use a modal only when it helps focus or a choice affecting content; keep modal tasks short and simple.
- Do not make a modal into an app within an app; if it has subviews, give one linear path and avoid buttons that look like dismiss.
- Always show an obvious dismiss control in the platform's usual place (top toolbar or swipe down on iOS; in-content button on macOS and tvOS).
- Confirm before dismissal if user-created content would be lost (for example an action sheet with Save).
- Title the modal with its task name.
- Show one modal at a time; never stack more than one alert.
- Use full-screen modals for media or multistep editing.

## Multitasking (`multitasking`)
Web: partly; save/restore and pause rules carry
- Always be ready to save and restore context, since switching can happen anytime.
- Pause game or media activity when the person switches away and resume seamlessly; finish user-started tasks (downloads, exports) in the background.
- Audio interruptions: pause indefinitely for primary audio (music, podcasts); duck or pause briefly for short ones (GPS prompts) and resume afterwards.
- Notify about completion only for important or time-sensitive tasks.
- [iPadOS] Support resizing to any window size; apps cannot see which multitasking layout is active.
- [visionOS] Do not pause video when people look at another window; expect audio to duck when not Now Playing; do not restyle window edges.

## Offering help (`offering-help`)
Web: yes
- Match help to the task: inline hint for one or two steps, a tutorial for multistep work; make it dismissible.
- Use platform-correct wording (no "click" on iPhone, no controller art for a remote).
- Do not explain standard controls; explain what they do in your app, and use animation or images for unusual controls.
- Tips (`TipKit`): popover to keep content flowing, inline to keep surroundings visible; for simple features only (three actions or fewer), one or two sentences, no promotion.
- Gate tips with eligibility rules and a cadence (for example once every 24 hours); prefer filled symbols; add a button to settings or learn-more.
- [macOS, visionOS] Tooltips: 60 to 75 characters max, sentence fragment starting with a verb, sentence case, never repeat the control's name, describe only that control, optionally vary by state.

## Onboarding (`onboarding`)
Web: yes
- Make it fast, optional and interactive; teach by letting people try the action.
- Prefer contextual tips shown in place over a single upfront flow.
- Keep any required flow short, focused on your app, not on the device or OS.
- Optional tutorial: if skipped, do not show it again, but keep it findable in help or settings.
- Include enough assets in the package so downloads do not block first use.
- No licensing text in the flow (App Store shows it).
- Defer nonessential setup and use good defaults; ask for permissions in onboarding only when needed to function, with reasons, else at first use.
- Hold rating and purchase prompts until after engagement.
- Splash screen: brief, only as long as needed to read at a glance.

## Playing audio (`playing-audio`)
Web: partly; interruption and volume etiquette carry
- Respect silent mode: only play audio the person starts (media, alarms); mute incidental sounds, effects and game music.
- System volume governs final output; adjust only relative mix levels, never overall volume.
- Headphones: reroute smoothly when connected, pause immediately when unplugged.
- Allow output rerouting; use `MPVolumeView` for the system volume and route control.
- Pick an audio category that fits (mix, background, silent behavior) and avoid stopping other apps' music needlessly.
- Respond to external controls (Control Center, headphones) only when relevant; never repurpose their meaning.
- Handle interruptions: decide resumable (a phone call) versus nonresumable (new playlist); signal others when you finish via `notifyOthersOnDeactivation`.
- [watchOS] Encode audio at 64 kbps HE-AAC; consider a Now Playing view.
- [visionOS] Prefer playing sound, use Spatial Audio (ambient, audio sources), vary repetitive sounds, and never carry key info by sound alone.

## Playing haptics (`playing-haptics`)
Web: no; Vibration API is far more limited
- Use system patterns only for their documented meanings; use generic or custom ones otherwise.
- Tie each haptic to a clear cause; match intensity and sharpness to the accompanying animation and sound.
- Do not overuse; keep haptics short and tied to discrete events; long-running ones belong mostly in games.
- Make haptics optional and ensure the app works without them; avoid disturbing camera, gyroscope or microphone use.
- [iOS] Feedback generators: notification (task outcomes), impact (snap or collision), selection (values changing). Standard toggles, sliders and pickers already play haptics.
- [iOS] Custom haptics (Core Haptics) combine transient (tap) and continuous events, each with sharpness and intensity.
- [macOS] Magic Trackpad patterns via `NSHapticFeedbackPerformer`: alignment, level change, generic.
- [iPadOS] Apple Pencil Pro: avoid continuous haptics that muddy writing.
- [watchOS] Digital Crown gives detents by default; watchOS has meaning-specific haptics.

## Playing video (`playing-video`)
Web: partly; aspect ratio, resume and loading rules carry
- Use the system player; a custom one should mimic its behavior.
- Never bake letterbox or pillarbox padding into the video; keep the original aspect ratio. Defaults: aspect-fill for 2:1 to 2.40:1, aspect-fit otherwise.
- Support Space for play/pause on any keyboard; do not let audio from different sources mix when switching between full screen and PiP.
- Resume automatically at the last position without asking; autostart immediately from TV app handoff with a black screen, no splash or detail screen.
- Loading: avoid loading screens; beyond 2 seconds show black with a centered spinner; start playback as soon as enough has loaded.
- After exit, land on the item's detail view with a resume option; prepare it early for instant exits.
- [tvOS] Keep overlays small and brief; pause at least 0.5 s before interactive overlays and make dismissal clear.
- [visionOS] Let people start video themselves, use a small resizable window, keep surroundings visible, never autostart fully immersive video, keep content from blocking controls, and supply 160 px-wide scrubbing thumbnails.
- [watchOS] Clips 30 seconds or less, 160 kbps at up to 30 fps, 208x260 px portrait or 320x180 px landscape, 64 kbps HE-AAC; poster image should represent the content and not look like a control.

## Printing (`printing`)
Web: partly; discoverability and availability rules carry
- Put Print where people expect it: File menu on Mac; a toolbar button opening an action sheet on iOS and iPadOS.
- Hide or dim Print when there is nothing to print or no printer.
- Use the system print view for options such as page range, copies and duplex, offered only if the printer supports them.
- [macOS] Add a custom print-panel category named for your app for unique options; put advanced options behind a disclosure labeled Advanced Options.
- [macOS] Make option dependencies obvious (duplex disables transparencies), preview setting effects, and keep print settings with the document at least until it closes.
- [macOS] Add a page setup dialog only for rarely changed per-document settings; do not duplicate system ones.

## Ratings and reviews (`ratings-and-reviews`)
Web: yes
- Ask only after demonstrated engagement (finished level or significant task), never on first launch or during onboarding.
- Do not interrupt tasks; pick natural stopping points.
- Leave at least a week or two between requests.
- Use the system prompt on iOS, iPadOS and macOS; it checks prior feedback itself.
- Resetting the summary rating on a new version reflects the current build but shows fewer ratings.

## Searching (`searching`)
Web: yes
- If search is core, give it a primary spot (a bottom toolbar field or a dedicated tab).
- One clear place to search everything; local filter-style search within sections is fine.
- Show the current scope through placeholder text, scope bars and tokens, or a title.
- Offer recent searches and live suggestions to reduce typing; protect privacy by letting people clear history.
- Index content for Spotlight with metadata; provide a `CSImportExtension` for custom file types, and a Quick Look generator for previews.
- Prefer system open and save views, which include search.

## Settings (`settings`)
Web: yes
- Default to what works for most people; minimize the number of settings.
- Put only general, rarely changed options in the app's settings; keep task-specific options (filters, ordering, visibility) on the screens they affect.
- Detect instead of asking (connected controller, Dark Mode); do not duplicate system-wide options like accessibility or scrolling.
- Open settings with Command-Comma on a keyboard (Esc in games).
- Put only the rarest options in the system Settings app, and link to it from your UI.
- [macOS] Put Settings in the App menu, not a toolbar; use a stable noncustomizable toolbar of panes; title the window with the active pane (or "App Name Settings"); dim minimize and zoom; reopen at the last pane.
- [watchOS] No custom settings in system Settings; use the bottom of the main view or a More menu.

## Undo and redo (`undo-and-redo`)
Web: yes
- Make results predictable: name the action in menu items or alerts ("Undo Typing").
- Show the effect of each undo or redo, scrolling to or highlighting affected content that is off-screen.
- Allow many levels, back to the last open or save, and consider batch revert for related changes.
- Add dedicated undo and redo buttons only when needed, using system symbols in a toolbar.
- [iOS, iPadOS] Do not redefine shake or three-finger swipe; the alert gets "Undo " or "Redo " added automatically, so supply a word or two ("Undo Name").
- [macOS] Undo and redo at top of Edit menu with Command-Z and Shift-Command-Z.

## Workouts (`workouts`)
Web: no
- [watchOS] Use workout sessions; show the most relevant metrics (elapsed time, calories, distance) and only workout-relevant controls.
- Make an active session look distinct (live metrics page with its own layout) and keep pause, resume and stop easy to hit, with clear start and stop feedback.
- Use large, high-contrast text readable while moving.
- Explain gaps when sensors are unavailable (heart rate in water); still record distance and calories.
- Show an end-of-session summary, optionally with Activity rings (use them only as documented); discard or confirm sessions lasting only seconds.
