# Technologies

Distilled from Apple's Human Interface Guidelines, fetched 2026-12-02. Our own wording, not Apple's. For Apple's exact text, specs and images, run `python3 .claude/skills/apple-hig/scripts/hig.py <slug>`.

## AirPlay (`airplay`)
Web: partly   media-player and icon-usage rules only
- Use the system media player (`AVPlayerViewController`) before building a custom one; it brings chapters, subtitles, captions and AirPlay for free.
- Offer the full HLS resolution ladder; otherwise 720p content looks soft when AirPlayed to a 4K TV.
- Stream only content people expect to cast; keep background loops and short in-app clips local (`usesExternalPlaybackWhileExternalScreenIsActive`).
- Support both streaming and mirroring, plus remote command center events (lock screen, Siri, HomePod controls).
- Keep playback running when the app backgrounds or the device locks; never auto-mirror in that case. Do not interrupt another app's audio unless starting immersive content.
- Keep the app usable during AirPlay; do not start other in-app videos that would interrupt the stream.
- In a custom player, use Apple-provided symbols for the AirPlay control, with distinct states for starting, playing and unavailable, in the lower-right corner (iOS/iPadOS 16+).
- Show the AirPlay icon and name only as non-interactive branding (never inside a custom button); write "AirPlay" as one word, as a noun, and keep it less prominent than your own app name.

## Always On (`always-on`)
Web: no
- [iOS] [watchOS] Redact sensitive data (balances, health) on the Always On display, including in notifications.
- Keep glanceable, wanted info visible (workout pace, flight arrival, ride arrival); people can switch Always On off.
- Dim secondary text, images and color fills; drop rich images and large color areas in favor of dimmed colors so the key item stands out.
- Keep layout stable when Always On starts or ends; show interactive controls as unavailable instead of removing them.
- Update rarely and subtly (for example, only on score changes); motion is visible on a face-up iPhone even when nobody is looking.
- Ease motion to a resting state rather than stopping it instantly.

## App Clips (`app-clips`)
Web: partly   lightweight-flow and checkout advice transfers to web
- Let people finish the task or demo inside the clip; never force a full-app install to complete it.
- Strip to essentials: linear flow, no tab bar, settings or complex navigation; open straight to the context-relevant screen; no splash screen; keep the binary small and avoid extra downloads.
- Do not use a clip as an ad, show ads, or embed web views (link to the site instead).
- Offer Apple Pay for payment and defer account creation until after the task; if an account is required, offer Sign in with Apple.
- Make clip links shareable to specific points; handle several businesses or locations (switch recent ones, verify location) and keep the business's branding front and center.
- Do not rely on stored data: the system may delete the clip and its data between launches. Background work is not allowed.
- Recommend the full app politely with `SKOverlay` at a natural pause, not repeatedly, not mid-task, not by push. Let a demo play out fully first. The full app must open without re-login.
- Notifications last 8 hours after launch; ask for extended permission only if the task spans more than a day, and keep them task-related, never promotional.
- Card: 1800x1200 px PNG or JPEG with no transparency, photo or graphic rather than a UI screenshot, little or no text; title at most 30 characters, subtitle at most 56. Action verb: View (media/info), Play (games), Open (everything else).
- App Clip Codes: use only generated codes, unmodified, upright, unobstructed, never animated or dimmed. Minimums: 3/4 in (1.9 cm) printed, 256x256 px digital; keep distance-to-size ratio at most 20:1 (prefer 10:1). NFC-integrated: tag at least 35 mm, Type 5. Use NFC variant where touchable, scan-only otherwise; add a plain call to action.
- Printing: matte non-reflective materials, at least 300 dpi (rasterize SVG at 600 ppi+), convert sRGB to CMYK with relative colorimetric intent, test before distributing.

## Apple In-App Purchase (`apple-in-app-purchase`)
Web: no
- Use In-App Purchase for digital goods; use Apple Pay for physical goods, services and donations.
- Four types: consumable, non-consumable, auto-renewable subscription, non-renewing subscription.
- Let people try the app before paying; make the store look like the rest of the app; use short product names that do not wrap or truncate.
- Show the total billing price for every item. Hide or explain the store when payments are disallowed (`canMakePayments`). Never modify or copy the system confirmation sheet.
- Subscription sign-up screen must show: name, duration, what each period includes, localized billing amount, a restore/sign-in path for existing subscribers, and Terms and Privacy links. Spell out intro price, its duration and the standard price after.
- Explain free trials: state the trial length and the amount charged automatically when it ends. Ask only for needed info at sign-up; put a subscribe entry in settings too.
- Show a subscription prompt only to non-subscribers; offer sign-in where the same subscription exists on web or in other apps.
- Offer in-app subscription management (`showManageSubscriptions(in:)`), show the renewal date, and always make cancel easy to find; retention offers are fine but must not block cancelling.
- Refund help: title the action "Refund" or "Request a Refund", show the purchase with image, name and date, do not bury the button behind scrolling or extra screens, and do not speak for Apple's refund policy.
- Offer codes: custom codes are ASCII alphanumeric only; custom codes cannot be entered in App Store settings, so tell people to use the link or in-app redeem button; trigger the system redeem sheet (`presentOfferCodeRedeemSheet`) from a "Redeem Code" button on paywall, onboarding or settings.
- Mention Family Sharing (up to 5 more family members) in item names and sign-up screens, and word welcome copy to suit both purchaser and family member.
- [watchOS] Present full subscription info in a modal sheet with Close; show options as one button each or a one-per-row list with a button that reflects the selection.

## Apple Pay (`apple-pay`)
Web: yes
- Use Apple Pay for physical goods, services and donations; use In-App Purchase for digital content. Show it only on devices and browsers that support it.
- If you check for an active Wallet card, make Apple Pay the primary (not necessarily only) option everywhere, in the same step; pre-selecting, listing first, or making it larger are fine.
- Use API-generated buttons (`PKPaymentButtonType`, `PKPaymentButtonStyle`, `WKInterfacePaymentButton`, `ApplePayButtonStyle` on web); never redraw the button. A custom button must not carry the Apple Pay name or logo; the mark graphic only signals acceptance and is never a button.
- Button styles: black on light backgrounds, white with outline on light backgrounds with weak contrast, white on dark. Use `automatic` to follow the system. Match the corner radius to neighboring buttons.
- Minimum button size: 100x30 pt for the plain Apple Pay button, 140x30 pt for captioned types (Book, Buy, Check Out, Donate, Set Up, Subscribe); margin 1/10 of button height. If the caption does not fit, the system falls back to the plain button.
- Place the button at least as large as other pay buttons, above the fold; beside Add to Cart it goes to the right, stacked it goes above. Do not hide it or grey it out; if options are missing, explain after the tap.
- "Set Up Apple Pay" button only in settings, profile or an interstitial, when the device supports Apple Pay but has no card.
- Mark graphic: height at least equal to other payment marks, clear space 1/10 of its height, no alteration, no animation. Text-only mention allowed only when all payment options are text-only. Write "Apple Pay" as two words, never translated, never plural or possessive.
- Speed checkout: Apple Pay on product pages for single items (excluding the cart), express checkout for carts, coupon entry inside the sheet, no forced account creation (offer it on the confirmation page), no new windows.
- Collect size, color, gift messages, delivery notes, per-item shipping and pickup location before the sheet; the sheet takes one shipping method and destination per order. Prefer fresh contact and shipping data from Apple Pay.
- Sheet content: request only essential fields (no shipping address for e-gift cards); line items for fees, discounts, pending or recurring amounts, not product lists; keep each on one line; "Pay [Business]" must match the card statement name; for marketplaces, "Pay [Merchant (via You)]"; mark unknown totals as Amount Pending.
- Do not add your own spinners during payment; the sheet shows progress. Cancel any in-flight payment when the sheet dismisses (`oncancel` on web).
- Errors: pre-authorization you only see card type and a redacted address, so validate early. Be lenient (accept Zip+4, varied phone formats), report with `PKPaymentError` or web status codes, name the field ("Zip code doesn't match city"), noun phrase, sentence case, no final period, at most 128 characters.
- Subscriptions: explain billing frequency before the sheet; use line items for frequency, discounts, upfront fees, trial amount (including $0), regular amount and start date; show the sheet again only when a change raises cost. Keep the billing agreement field short or empty.
- Donations (approved nonprofits only): "Donation $50.00" line item; preset amounts (for example $25, $50, $100) plus Other Amount.
- Show a thank-you page with ship date and status link; if mentioning Apple Pay, write "1234 (Apple Pay)" or "Paid with Apple Pay". [web] Provide a 60x60 pt site icon (120 px @2x, 180 px @3x), a privacy statement, and list Apple Pay in product markup.

## Augmented reality (`augmented-reality`)
Web: partly   WebXR-style AR; ARKit specifics do not apply
- [iOS] [iPadOS] Offer AR features only on capable devices; hide the feature rather than show an error. An AR-first app should restrict itself to ARKit devices.
- Give the camera view the whole screen; keep controls minimal, in screen space (translucent where they overlap the scene), reachable without changing how the device is held. Minimize text placed in the 3D scene; keep critical text in screen space, or facing the viewer at constant size.
- Make virtual objects believable: correct scale, placement on detected surfaces, environment lighting, camera grain, soft top-down shadows, and 60 fps updates so nothing jumps or flickers. Prefer small or coarse reflective surfaces since reflections are approximate.
- Add audio and haptics for contact feedback.
- Tell people up front what space they need (room to move, flat surfaces); consider feature sets per environment. Limit fatigue (place objects so people need not move closer, keep game levels short) and avoid prompting sudden or sweeping movement; introduce motion gradually.
- Use the system coaching view (`ARCoachingOverlayView`) for initialization and relocalization, and hide unrelated UI while it shows. Give a reset option so people can restart or cancel relocalization.
- Placement: show an indicator aligned to the detected plane when placing is possible; place immediately and refine position afterward (`ARTrackedRaycast`); do not align to surface edges; use plane classification (floor, table) to restrict placement; cue offscreen objects with edge indicators.
- Prefer direct manipulation with familiar gestures (one-finger drag to move, two-finger rotate); accept touches near small or distant objects; offer scaling only when real-world size is not the point, and never scale to simulate distance; test pinch against rotate conflicts; keep moved objects attached and visible.
- Multiuser: let people occlude objects, and allow late joiners (implicit map merging, `isCollaborationEnabled`).
- Image detection: wait up to 1 second before removing content when a detected image disappears; keep active reference images at 100 or fewer; track positions only for images that move or when attached content is small.
- Copy: use plain language ("Try turning on more lights and moving around", not "Insufficient features"); prefer 3D hints (a rotation ring) over text overlays.
- AR glyph: only for launching ARKit experiences, change only size and color, clear space 10% of its height. AR badges (collapsed or expanded, prefer over glyph-only): use only when some items are AR-capable, same corner of the photo each time, 10% clear space.
- [visionOS] ARKit provides surface detection and hand tracking for custom gestures and immersive experiences.

## CareKit (`carekit`)
Web: partly   task, chart and notification patterns carry over
- [iOS] [iPadOS] Provide a privacy policy URL at submission; get permission before reading any device data (HealthKit, motion, camera and photos).
- Ask for health data access at the moment it is needed (weight when logging weight), not at launch, and re-ask when needed since permissions can change. Add a short purpose message to the system permission screen; do not build look-alike permission screens or in-app screens that control health data flow (use Settings > Privacy).
- Pick the CareKit task style by job: simple (one step), instructions (one step plus notes), log (record events with timestamps), checklist (multi-step with descriptions), grid (compact multi-step, custom UI possible).
- A task needs a title and schedule; instructions and group ID are optional. Use short, accurate wording (marketing drug name, drop repeated verbs); add video or images to complex tasks.
- Use color to distinguish task types or care team members but never as the only signal.
- Charts (bar, scatter, line): clear short labels (put units like BPM on the axis), distinct colors with enough contrast, a legend when colors are not obvious, explicit time units, consolidate big data sets, offset tiny values next to huge ones, highlight trends that show progress.
- Keep notifications few and combine items; offer a notification detail view so tasks can be completed in place.
- Branding stays subtle (color, tone); no ads. Prefer SF Symbols and the built-in CareKit symbols; custom symbols must relate to health.

## CarPlay (`carplay`)
Web: no
- [iOS] Build with system templates; the UI must work for glanceable, low-interaction driving use.
- Do not need the phone: no interactions on iPhone while CarPlay is active, never lock people out pending phone input, work while iPhone is locked, and show errors in CarPlay (never "pick up your iPhone").
- Audio: do not auto-start playback (except single-source apps or resuming); start the audio session only when ready, since it silences the car radio. Start playing once loaded and show Now Playing without waiting for metadata. Resume only after resumable interruptions (a call, not Siri-started music). Adjust relative mix levels, never the master volume.
- Layout: screens range 800x480 up to 1920x720; put the most important, largest content and controls in the upper half; keep it sparse and consistent.
- Color: limited palette tied to the logo; interactive and noninteractive elements must differ in color; check in a real car at night and in sun glare; support light and dark.
- Artwork at @2x and @3x; icon 120x120 px (@2x) and 180x180 px (@3x), reuse the iPhone icon, no pure black background (lighten or add a border).

## Game Center (`game-center`)
Web: no
- Check at launch whether the player is signed in to Game Center and initialize them if not; this feeds discovery (Top Played chart, friend recommendations).
- Access point: show it in menu or settings screens, not during gameplay, splash, cinematics or tutorials. Put it in one fixed corner, keep controls clear of both its collapsed and expanded sizes, and consider pausing the game while the Game Overlay (iOS, iPadOS, macOS) or dashboard (visionOS, tvOS) is open.
- Custom links into Game Center use official artwork unmodified and exact terms: Game Center, Game Center Profile, Achievements, Leaderboards, Challenges, Add Friends (not Trophies, Rankings, Competitions, etc.).
- Achievements: map to the four states locked, in-progress, hidden, completed; upload in the display order you want; title and description at most two lines each (title case title, sentence case description); use progressive achievements for progress messages; one unique image per achievement, centered because the system applies a circular mask.
- Leaderboards: classic (all-time best, never resets) or recurring (resets per day or week, for rotating puzzles and events); group with leaderboard sets (difficulty, activity, genre); add a distinct image each (one image on iOS, iPadOS, macOS; layered focus images on tvOS); keep key content clear of cropping.
- Challenges: 1 to 5 minute, skill-based, solo-playable activities scored by most recent attempt, not personal best or total progress. Deep-link straight to the challenge level or mode (run any needed tutorial first, then jump in).
- Challenge and activity art: JPEG or PNG, sRGB or P3, 72 dpi minimum, 1920x1080 pt (3840x2160 px @2x), safe crop 1465x767 pt; keep key content out of where title and description overlay; localize any text in the image.
- Multiplayer: party codes (about 8 characters like "2MP4-9CMF") must allow late join, early leave and return, show the current code in game, and accept manual entry; surface invites through the overlay or dashboard.
- [tvOS] Optional dashboard image 600x180 pt (1200x360 px @2x); use a logo or word mark, not the app icon. [watchOS] No Game Center UI on the watch; content appears on the paired iPhone.

## Generative AI (`generative-ai`)
Web: yes
- Keep people in control: let them dismiss, revert or retry generated content; do what they asked when in scope; label clearly where AI is used and never pass AI output off as human-authored. Check regional disclosure rules.
- Offer generative features only where they bring clear value (time saved, better communication, creativity), and keep the app useful without them (a non-AI fallback) when the feature is unavailable or declined.
- Set expectations: state what the feature can and cannot do, say why weak results happen, and seed open prompts with curated example inputs.
- Warn that output may be wrong; scope requests to avoid factual claims unless the model has verified, current data; avoid AI content where a hallucination could harm.
- Ask for confirmation before irreversible or consequential actions (deleting photos, purchases); never automate those silently.
- Put Edit, Undo, Retry or Adjust controls next to generated results and show that a correction took effect. Consider offering several meaningfully different results.
- When a request is blocked or poor, coach the person with example requests that work, in plain language.
- Show specific progress text during generation ("Summarizing key themes from your notes", not "Processing..."); design for latency by loading states or background generation; on failure, say what happened and the next step.
- Privacy: prefer on-device models (private, fast, offline), go to server models only for needed power; process locally first, share minimum, show what leaves the device and whether it trains models; get permission for personal or usage data and offer an opt-out. Kids' apps have stricter limits.
- Inclusion: ask people for attributes needed rather than inferring gender, culture or relationships; test across diverse people and sensitive, vague, off-scope and adversarial prompts.
- Reduce copyright risk with curated or pre-approved prompts and instructions that avoid mimicking works or styles; check dataset licenses and provenance.
- Keep feedback voluntary and unobtrusive (thumbs up/down plus optional detail). Decouple the model from the UX so it can be swapped; retest on every model change. `Foundation Models` needs a compatible device with Apple Intelligence on.

## HealthKit (`healthkit`)
Web: partly   privacy and permission principles carry over
- [iOS] [iPadOS] [watchOS] Do not request health data if the app has no health or fitness function. Provide a privacy policy URL at submission.
- Request each health data type at the moment it is needed (weight when logging weight), and request again whenever access is needed since people can change it. Add a short, specific purpose message to the system permission screen; no look-alike custom screens; manage sharing only via Settings > Privacy.
- Activity rings: only for Move, Exercise and Stand, for one person (label whose), never decorative, in the app icon, or in marketing. Do not recolor, filter, change opacity or crop; keep an outer margin at least the gap between rings; to put them in a circle, round the enclosing view rather than masking. Separate other ring graphics clearly. Never show rings in your notifications, and do not repeat system Activity updates.
- Apple Health icon: use only the Apple file, keep it next to the name "Apple Health", at least as large as neighboring app icons, never a button, no masking, borders or effects, clear space 1/10 of its height. Do not show Health app screenshots.
- Text: say "Apple Health" (two words, system-localized "Health"), never "HealthKit".

## HomeKit (`homekit`)
Web: no
- [iOS] [tvOS] [watchOS] Use HomeKit's model and vocabulary: home, room, zone, accessory, service, characteristic, service group, scene, automation. Never show the words "service", "characteristic" or "action set" in UI; say "scene" and describe the thing ("ceiling fan light", "brightness").
- Make an accessory's room and zone easy to find in its detail view, handle several homes, and never ask people to re-enter home setup or show duplicate settings; defer to what they set in the Home app.
- Use the system setup flow (`performAccessorySetup`), then offer a custom post-setup experience. Give a purpose string for Home data access. Do not require an account or personal info; make any cloud account optional and later; do not force other platforms' setup inside the HomeKit flow.
- Service names: only alphanumerics, spaces and apostrophes; start and end with a letter or digit; no emoji. Suggest voice-friendly names, never company or model names; strip room or zone words from names ("kitchen light") and assign the room instead.
- Teach Siri use: show example commands with the person's service name after setup; suggest zones and service groups; offer Shortcuts only for functionality HomeKit lacks, and explain the difference from HomeKit voice control.
- Defer to HomeKit data when it conflicts with yours (show both names side by side to confirm); ask before writing to the HomeKit database and never overwrite settings without explicit direction.
- Cameras: do not cover the image; show a microphone button only if the camera supports two-way audio.
- Icons: Apple-provided only, black, white or matching custom color, non-interactive, never in text or as a word replacement. Keep HomeKit references less prominent than your brand; Apple names are singular, untranslated, not possessive, no implied endorsement.

## iCloud (`icloud`)
Web: yes
- Make sync automatic: if a choice is needed, ask once on first launch (all data in iCloud or none); do not ask per document which ones to keep in the cloud.
- Keep content current, but for very large documents let people control downloads; flag when a newer version exists and show subtle feedback if a download takes more than a few seconds.
- Store only user-created content; never regenerable resources. iCloud backups include each app's Documents folder, so be picky about what goes there.
- When iCloud is off or offline, skip alerts; at most quietly note that changes will not reach other devices until it returns.
- Sync app state and cross-device settings (last page read), not settings that differ by place (work versus home).
- Warn and confirm before deleting a document, since it deletes everywhere.
- Resolve version conflicts automatically when possible; otherwise show an unobtrusive, easy-to-compare choice as early as possible.
- Include iCloud content in search results. For games, save progress with the GameSave framework (it ships sync alerts for offline and conflict cases).

## ID Verifier (`id-verifier`)
Web: no
- [iOS] Request the least data: for an age gate use `ageAtLeast(_:)` rather than birth date or age.
- Prefer a Display Only request (data stays in system UI, not sent to your app); use a Data Transfer request only for a legal need to store or process data, which needs an extra entitlement.
- Register with Apple Business Register so the system shows your verified organization name and logo.
- Start verification with a button labeled "Verify Age" or "Verify Identity"; no NFC or QR symbols and no Apple logo in the label. In Display Only flows, give the checker Matches Person and Doesn't Match Person buttons to record the visual check.

## iMessage apps and stickers (`imessage-apps-and-stickers`)
Web: no
- [iOS] [iPadOS] Offer one primary experience per iMessage app (use separate apps for other functions); surface shareable content from the main app (lists, itineraries, simple group decisions).
- Put the most-used items in the compact view (about the keyboard's height); allow text editing only in the expanded view so content stays visible.
- Stickers: expressive, readable on any background and when rotated or scaled; use transparency. Pick one size per pack: small 300x300, regular 408x408 or large 618x618 px (@3x); file at most 500 KB. Formats: PNG (8-bit alpha), APNG (alpha, animated), GIF (single-color alpha, animated), JPEG (no alpha, no animation). Give each a localized alt description for VoiceOver.
- Icons are square-cornered (system rounds them): Messages and notifications from 148x110 down to 54x40 (@2x), Settings 58x58, App Store 1024x1024 px.

## Live Photos (`live-photos`)
Web: partly   badge and fallback ideas apply; LivePhotosKit JS exists
- [iOS] Apply edits to every frame, or offer conversion to a still photo.
- Keep the Live Photo whole; do not present its frames or audio separately.
- When sharing, preview the full content and always offer to share as a still.
- Show download progress and when it becomes playable.
- Where playback is unsupported, show a normal still; do not imitate the effect.
- Signal "live" with a custom hint of motion, or a consistent system badge in the same corner; never a play button that reads as video.

## Mac Catalyst (`mac-catalyst`)
Web: partly   desktop-adaptation rules (menus, columns, toolbar) carry over
- [macOS] Good Catalyst candidates already support drag and drop, keyboard navigation and shortcuts, Split View/Slide Over resizing, and multiple scenes. Apps that depend on gyroscope, accelerometer, rear camera, HealthKit, ARKit, handwriting, marking or navigation likely do not fit.
- Idiom choice: the iPad idiom scales the UI to 77% (17 pt text becomes 13 pt); the Mac idiom renders at 100%, sharper but needs a layout audit, text styles instead of fixed sizes, and ideally a separate asset catalog. Limit appearance customizations to ones macOS controls also support.
- Do more than put the iPad layout in a window: replace tab bars with a sidebar split view (or a segmented control for flat hierarchies) and list the top-level items in the View menu.
- Offer Next and Previous buttons beside swipe gestures for paging.
- Gestures map automatically (tap to click, touch-and-hold to click-and-hold, pan to drag; pinch and rotate go to the view under the pointer).
- Layout: use multiple columns, regular size classes, side-by-side reflow on resize, and an inspector instead of a popover; follow top-down flow, move edge-anchored buttons into the window toolbar, and mirror toolbar commands in the menu bar.
- Provide all commands in the menu bar (`UIMenuBuilder`, `UIKeyCommand`) and a context menu on every object. Ship a macOS-style app icon.

## Machine learning (`machine-learning`)
Web: yes
- Classify each ML feature before designing: critical (app fails without it) or complementary; sensitive or benign data; proactive (unrequested) or reactive; visible or invisible; static or dynamic. Critical, sensitive and proactive features need the highest accuracy and the most careful mistake handling.
- Explicit feedback: ask only when needed and keep it optional; label options by consequence ("Suggest less pop music", "Mute politics for a week"), not "dislike"; icons only alongside text; offer several increasingly specific options; apply the change immediately and persist it. Favorites and social reactions count as implicit, not explicit, feedback.
- Implicit feedback: secure it, tell people what is collected and shared and let them restrict it; avoid reinforcing past behavior so people can still explore; combine several signals; withhold suggestions from private or sensitive topics (shared devices); weight recent behavior; refresh at a pace matching expectation (typing suggestions instantly, song picks slowly); expect signal shifts after UI changes; beware confirmation bias.
- Calibration (only if the feature cannot work without it): ask early, once, and for the minimum; explain what the feature does for them; give a clear goal with visible progress, help right away if progress stalls without blaming, confirm success, allow cancelling anytime without judgment, and let people edit or remove their data afterward.
- Mistakes: match remedies to consequence (wrong keyboard suggestion versus a route that misses a flight); make frequent errors easy to fix; be extra careful with proactive features; do not add UI (like a wrong attribution) that magnifies an error; fixing one area can degrade another.
- Corrections: reuse familiar controls and show the steps the automation took; show corrected result immediately and persist it; allow re-correction; prefer guided (suggested alternatives) over freeform where sensible; never use corrections to cover for poor output; learn from them only when it raises quality.
- Multiple options: diverse choices (like route alternatives), few enough to fit one screen, most likely first (preselected if sensible), clearly distinguishable with short descriptions, grouped when many; learn from selections.
- Confidence: show it only if you verified it tracks quality. Translate to something meaningful (an attribution, ranking, "high chance"/"low chance", or an action like "Consider waiting") instead of "97% match"; use raw numbers only where numbers are expected (weather, polls). Vary presentation by threshold (ask to confirm at low confidence) and suppress low-confidence proactive results.
- Attribution: factual, balanced specificity, no emotion ("Because you've read nonfiction", not "you love"), no statistical jargon.
- Limitations: set expectations before use, show how to get good results (placeholder hints, live tips like "move closer"), explain why a result is poor, suggest alternatives instead of an empty result, and announce when a limitation is lifted.

## Maps (`maps`)
Web: yes
- Keep maps interactive (zoom, pan, rotate); avoid fixed overlays that block gestures. Choose default (saturated, matches Apple Maps) or muted (desaturated, so rich custom content stands out) emphasis (`MKStandardMapConfiguration.EmphasisStyle`).
- Offer search plus category filters; style the selected item distinctly (outline and color change); cluster nearby points into one pin that expands on zoom.
- Keep the Apple logo and legal link visible: about 7 pt side and 10 pt top/bottom padding, fixed to the map not your UI; if a card slides over the map, position them 10 pt above its lowest resting position. They are hidden on maps under 200x100 px.
- Annotations: match your app's tint (default is red with a white pin), icon text of 2 to 3 characters; make custom info on Apple features selectable separately (`MKMapFeatureOptions`).
- Overlays: "above roads" (default, shows what is beneath) or "above labels" (hides everything under it). Give custom map controls enough contrast, using a thin stroke, light shadow or blend mode.
- Place cards: pick style by map size and context: automatic, callout (full or compact), caption ("Open in Apple Maps" link), or sheet. Full callout is a popover on iPadOS and macOS, a sheet on iOS. Avoid repeating info you already show, set a minimum width, and offset the card so the pin stays visible. Outside a map view the card must include a map; hint tappability with place names, addresses or a pin icon.
- Indoor maps: add detail progressively with zoom (rooms and buildings always, shops and restrooms when zoomed in); use color plus icons; floor picker with numbers rather than names; dimmed, noninteractive surroundings; routing to nearby transit and parking, with a handoff to Apple Maps; limit scrolling away from the venue; style it like your app, not Apple Maps.
- [watchOS] Maps are static, non-interactive snapshots (tap opens Maps) with up to 5 annotations; fit the element on screen without scrolling and show the smallest region that holds the key points.

## NFC (`nfc`)
Web: no
- [iOS] [iPadOS] Say "scan" or "hold near", not "tap" or "touch"; contact is not needed.
- Avoid terms like NFC, Core NFC or "tag" in UI; write "Scan the [object name]" and "Hold your iPhone near the [object name] to learn more about it."
- Scanning-sheet text: one complete sentence, sentence case, ending punctuation, short enough not to truncate; name the object, and rephrase for later scans ("Now hold your iPhone near another [object name].").
- Support both background tag reading (system looks for tags whenever the screen is lit and shows a notification) and in-app scanning for devices without it. Background reading is off while a scanning sheet, Wallet or Apple Pay, or the camera is active, in Airplane Mode, or after restart until unlock.

## Photo editing (`photo-editing`)
Web: partly   confirm-cancel and preview rules carry over
- [iOS] [iPadOS] [macOS] Photos saves edits as new files, so originals stay safe.
- Confirm before discarding edits on Cancel (only if edits exist) and say they will be lost.
- Do not add your own top toolbar; the extension's modal already has one.
- Let people preview the result before closing; use your app icon as the extension icon.

## ResearchKit (`researchkit`)
Web: partly   onboarding, consent and survey patterns carry over
- [iOS] [iPadOS] Onboarding order: introduction (purpose, call to action, quick login for returning participants), eligibility as early as possible with only necessary criteria, informed consent, then data and notification permissions.
- Consent: break into short sections (data gathering, use, benefits, risks, time, how to withdraw) with Learn More detail, show the full form before agreeing, optionally add a comprehension quiz, collect signature and contact info, and email a PDF copy. Meet App Store consent requirements and any ethics-board rules.
- Request only data access critical to the study, with a clear reason for each (location, Health, notifications).
- Surveys: state question count and duration, one question per screen, show progress, keep short (several short beat one long), explanatory text slightly smaller than the question, signal completion.
- Active tasks: plain-language instructions, any timing or condition requirements, and a clear completion signal.
- Keep a profile screen (editable study data, upcoming activities, leave the study, consent and privacy documents) and a dashboard (daily progress, weekly results, optionally comparisons with the group) reachable at all times.

## SharePlay (`shareplay`)
Web: partly   real-time shared-session design carries over
- Use it for same-moment activities; give a share or save path afterward for asynchronous follow-up.
- Pick shared view (watching, browsing) or role-based views (each player's own perspective); build for cross-platform participants.
- Start with a clear control using the SharePlay symbol (also via share sheet; in visionOS the Share button by the window bar).
- Joining: go straight to the shared content; any sign-in, download or subscription step is a view that dismisses itself; offer provisional access for nonsubscribers or Family Sharing; defer profile setup until connected.
- Invitation text: brief (title, short summary, poster for a movie), no truncation.
- Show who changed what (media sync, initials beside edits, as in Freeform).
- Terminology: "SharePlay" as noun or verb, no adjectives (no "spatial SharePlay"), no variants like "SharePlayed".
- [iOS] [iPadOS] [macOS] Support Picture in Picture so shared video continues while multitasking.
- [visionOS] Start from a window when possible; resolve conflicts by speaking or gesturing, not by UI to grab control (last change wins); keep views and immersion in sync, with per-person settings (volume, subtitles); let people mid-task opt in to immersion changes; make leaving and rejoining easy; support people without spatial Personas.
- [visionOS] Templates: side-by-side for watching, surround for tabletop and 3D content, conversational when people matter more than content. Split complex activities into stages with a template each; change templates only on explicit user action, fade and cue for reorientation.
- [visionOS] Custom templates: up to 5 spatial Personas, define all 5 seats up front and keep seats after someone leaves, seats at least 1 meter apart (closer turns Persona into a contact photo), order seat filling for balance, tie roles to people not seats, add spectator seats for capped games, use position markers for co-located people.

## ShazamKit (`shazamkit`)
Web: no
- Explain why microphone access is needed, and stop recording as soon as you have enough audio for the match.
- Let people opt in before saving recognized songs to their iCloud library.

## Sign in with Apple (`sign-in-with-apple`)
Web: yes
- Ask for sign-in only in exchange for value (personalization, sync, extra features) and as late as possible; let people explore first. If an account is mandatory, explain why and set it up before offering sign-in methods.
- Support linking an existing account (suggest it when the shared email matches, or from account settings). In commerce, offer account creation after purchase (for example, on the Apple Pay confirmation page), prefilled with data already given.
- Welcome people immediately after sign-in without extra required questions; show "Using Sign in with Apple" in account or settings.
- Collect minimal data. Mark each extra field as required (legal or contractual) or optional with its benefit; never ask for a password; do not ask for a personal email when the person chose a private relay address (instead show the relay address, point to Settings > Apple Account > Password & Security > Apps using Apple Account, or use an order or phone number); ask for optional data later and never block features without it; display the name or email you received.
- Show the button as large as other sign-in buttons, no scrolling needed. Prefer system buttons (`ASAuthorizationAppleIDButton`, `WKInterfaceAuthorizationAppleIDButton`, web JS buttons) for correct look, localization, VoiceOver text and corner radius control; use one title variant consistently (Sign in with Apple, Sign up with Apple, Continue with Apple; watchOS "Sign in").
- Styles: white on dark backgrounds, white with outline on light or low-contrast backgrounds (not on dark or saturated), black on light backgrounds (not dark). watchOS black is dark gray.
- Minimum size 140x30 pt, margin 1/10 of button height.
- Custom button (App Review checks it): must be instantly recognizable; use Apple's logo files unmodified and uncropped, logo height equals button height, no vertical padding; titles limited to the three approved phrases; logo and title both black or both white; rectangular (logo-only may be circular or rectangular via mask, always 1:1, no extra horizontal padding). You may change font, weight, size, all-caps, corner radius, subtle texture, bezel and shadow. PNG art only for 44 pt tall (44x44 for logo-only); otherwise SVG or PDF. Title size is 43% of button height (height 233% of font size); keep at least 8% of button width between title and right edge.

## Siri (`siri`)
Web: partly   voice-response and naming writing rules carry over
- Expose actions and content to Siri, Spotlight and Shortcuts through App Intents (intents = actions, entities = content); use App schema domains (email, music, photos...) where they fit and App Shortcuts for custom actions.
- Share context: annotate onscreen content with app entities, donate entities to the on-device Spotlight index, and donate user actions as intents.
- Prioritize your most popular actions and the contexts they occur in (hands-free, specific device). Name intents and entities with terms people use. Expose personally relevant content (recent, favorites, wishlist), not the whole catalog, except for email or messaging.
- No ads, marketing or purchase pitches in Siri content. Customize responses only when built-in ones fall short.
- Dialogue: specific and short ("Which soup?" not "Which one?"), no humor or filler (it grates when repeated), must work spoken alone and shown on screen, gender-neutral ("Who should I send it to?"), device-independent, no app name (the system attributes it), appropriate language that respects parental controls.
- If the option list is too long to read, ask an open question ("What kind of shoes are you interested in?"). Make errors specific ("Sorry, we're out of chicken noodle soup").
- Write "Siri" by name, never "she" or "her"; never imitate Siri or use reserved phrases such as "Call 911" or "Hey Siri"; when localizing "Hey Siri", translate only "Hey" (for example "Dis Siri" in fr_FR, "Oye Siri" in es_ES), never "Siri".

## Tap to Pay on iPhone (`tap-to-pay-on-iphone`)
Web: no
- [iOS] Needs a supported PSP, the entitlement and `ProximityReader`. Merchants must accept terms before device configuration: let an administrator accept (in-app messaging, onboarding, or via web or another app); non-admins see a message that admin access is required; require OS updates first if the PSP needs them.
- Give merchants a tutorial (Learn More, after accepting terms, for new users, and in help or settings): checkout per payment type, positioning card or wallet, PIN entry including accessibility mode. Use Apple's assets or `ProximityReaderDiscovery`.
- Always show a Tap to Pay option in checkout, even before enabling or during configuration; call `prepare(using:)` at app start and each foreground to avoid waiting; show indeterminate progress during configuration (determinate if the API reports progress). Keep it easy to find among other methods, and let merchants switch between it and hardware readers in checkout. If it is the only method, open it automatically.
- Button label "Tap to Pay on iPhone" (or "Tap to Pay" when space is tight) for payments only; with a Charge or Checkout button if it is the only method; icon `wave.3.right.circle` or `.fill`; never the Apple logo; style to match your buttons.
- Settle the final amount (tip, options, payment type) before opening the Tap to Pay screen.
- Results: use `returnReadResultImmediately` to start processing early; show an authorization progress indicator after the animation ends; clearly show declined or approved plus digital receipt options (QR, text).
- On failure, offer cash, other hardware, a payment link or a retry with another card; handle SCA PIN prompts and offline-PIN markets with your PSP. For fixable errors, explain and give a resolution (for example an alert to update iOS); provide a support path.
- For reads with no amount, use generic labels ("Look Up", "Store Card", "Verify", "Refund"), never "Tap to Pay". Give loyalty card reads a separate button without payment wording.

## VoiceOver (`voiceover`)
Web: yes
- Give every key control and custom element a descriptive hidden label (accessibility modifiers); keep labels current as the UI changes. [web] Equivalent: accessible names via `aria-label` or visible text.
- Describe meaningful images by what the image itself conveys (not what nearby captions already say); hide purely decorative ones (`accessibilityHidden`, `isAccessibilityElement`; [web] empty alt).
- Give charts and infographics a short description of their message, and expose any interactions so VoiceOver users can use them too.
- Give each screen a unique, concise title (first thing announced) and accurate section headings.
- Encode visual-only relationships (grouping, order, links) for assistive tech, for example group an image with its caption (`shouldGroupAccessibilityChildren`); reading order follows the locale (top-to-bottom, left-to-right in US English).
- Announce content or layout changes (`AccessibilityNotification`; [web] live regions) so the person's mental map stays correct.
- Register headings, links and other types with the rotor (`AccessibilityRotorEntry`, `UIAccessibilityCustomRotor`, `NSAccessibilityCustomRotor`).
- [visionOS] With VoiceOver on, apps with custom gestures get no hand input by default unless the person enables Direct Gesture mode; provide non-gesture alternatives.

## Wallet (`wallet`)
Web: partly   Add to Wallet and order tracking web hooks
- Passes: offer to add right after the triggering action (`PKAddPassesViewController`); for predictable repeats (check-in) use one-time background authorization (`backgroundAddPasses`). Suggest adding externally created passes once, never re-ask after a decline, add related passes as one group, and keep an Add to Apple Wallet button (`PKAddPassButton`) plus a "View in Wallet" link wherever the pass appears.
- Set expiration, relevant date and voided so Wallet can hide or surface passes; supply relevance (time and place) for Lock Screen suggestions and Live Activities; keep passes updated; use change messages only for time-critical changes (a gate change, not a phone number or marketing). Get permission before deleting any pass.
- Fields: logo and header stay visible when collapsed (put the key datum, like date or balance, in the header), primary for the most important content, secondary and auxiliary for the rest, footer for category, back for rarely needed legal text. Poster event and semantic boarding passes require semantic tags (plus fields for older iOS).
- Design for brand recognition, strong text contrast over backgrounds, wording that works on every device (not "Slide to view"), and watch cropping (little info on Apple Watch; watchOS crops strip images and some white space). Use Pass Designer to preview.
- Images are PNG at @2x and @3x, kept small, only for visuals (no text, no barcodes baked in). Sizes in pt: logo 50 tall by 50-160 wide; primary logo 30 tall by 30-126; secondary logo 12 tall by 12-135; icon 38x38 (system rounds it); strip 375x144; thumbnail 90 tall by 60-90 wide; non-poster background 343x503; poster artwork 358x448 (keep content in the safe area above the bottom material strip); footer 268x15 (airline boarding only). No inner drop shadows on logos.
- Order tracking: auto-add after Apple Pay (`PKPaymentOrderDetails`, `ApplePayPaymentOrderDetails`) or use the Track with Apple Wallet button (`AddOrderToWalletButton`, iOS 17+); show order data immediately (with "Check back later" if sparse); keep fulfillment status current (Order Placed through Delivered, Issue, Canceled) and explain problems and next steps; logo and product images 300x300 px PNG or JPEG on opaque backgrounds; short, localized text with prices matching the final charge.
- Orders also need: a universal link to order management, itemized line items, a prioritized app list, no duplicate notifications when your app is installed, several contact methods (website required), carrier name and specific shipping status values (`onTheWay`, `outForDelivery`, `delivered`, else `shipped`) with tracking links, and a pickup barcode and instructions. Keep the fulfillment screen focused on tracking, not promotion.
- Identity (Verify with Wallet, iOS 16+): show only when the device supports it and keep a fallback; ask at the moment of need, not at account creation; write a one-sentence purpose string (sentence case, active voice, final period); request minimum data (age threshold via `age(atLeast:)`); state retention (`PKIdentityIntentToStore`). Choose the button label for your flow (Verify Age, Verify Identity, Continue, or a neutral one); always white on black (optional outline for dark backgrounds), adjustable corner radius.
