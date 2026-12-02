# Foundations

Distilled from Apple's Human Interface Guidelines, fetched 2026-12-02. Our own wording, not Apple's. For Apple's exact text, specs and images, run `python3 .claude/skills/apple-hig/scripts/hig.py <slug>`.

## Accessibility (`accessibility`)
Web: yes
- Let text grow to at least 200% (140% on watchOS), through Dynamic Type or your own scaling UI. [web] Use rem units and test browser zoom.
- Default and minimum text sizes: iOS/iPadOS 17/11 pt, macOS 13/10, tvOS 29/23, visionOS 17/12, watchOS 16/12. For thin custom fonts, go above these.
- Contrast: 4.5:1 for text up to 17 pt, 3:1 at 18 pt and above or any bold text (WCAG AA). Check light and dark. Provide a higher-contrast scheme when Increase Contrast is on.
- Never signal state by color alone; add a shape, icon or label (red-green and blue-orange pairs fail for color-blind users).
- Control targets: iOS/iPadOS/watchOS 44x44 pt default (28x28 minimum), macOS 28x28 (20x20), tvOS 66x66 (56x56), visionOS 60x60 (28x28). Pad about 12 pt around bezeled controls and about 24 pt around unbezeled ones.
- Use the simplest gesture for frequent actions, and give every gesture-only action a visible button alternative (a swipe-to-dismiss also needs a close button).
- Pair audio cues with haptics and visual cues. Offer captions, subtitles, audio descriptions or transcripts for media.
- Avoid timed auto-dismiss UI; dismiss on explicit action. Never autoplay audio or video without start/stop controls.
- Under Reduce Motion: tighten springs, drop z-depth animation, swap x/y/z transitions for fades, skip blur transitions, cut zooming and scaling. [web] Honor `prefers-reduced-motion`.
- Support full keyboard navigation and do not override system shortcuts. Label every element for Voice Control, VoiceOver and Switch Control.
- [iOS] [iPadOS] Assistive Access: keep only core features, one task per screen, and confirm hard-to-undo actions twice.
- [visionOS] Keep content in the field of view, prefer horizontal layouts, avoid head-locked content, keep peripheral motion slow, and limit big repeated gestures.

## App icons (`app-icons`)
Web: partly. Only simplicity, contrast and icon-variant ideas carry over.
- Build icons from a full-bleed opaque background plus foreground layers, with clean edges and no feathering. Vary layer opacity for depth. Prefer vector (SVG/PDF) layers; use PNG for raster or mesh gradients.
- Prefer a layered Icon Composer file over a flat bitmap. A flat PNG gets auto-split into background and foreground, and Liquid Glass lands only on large simple shapes, not on text or thin lines.
- Ship unmasked square layers (rectangular for tvOS). The system applies the rounded or circular mask; pre-masked art breaks highlights and leaves jagged edges. Keep key content centered.
- Liquid Glass adds its own highlights, refraction and translucency to iOS/iPadOS/macOS/watchOS icons. Skip baked-in shadows, bevels, glows and blurs, or test them for conflicts.
- Use one simple idea with few shapes. No photos, UI replicas, screenshots, Apple hardware, extremely thin lines or sharp corners. Add text only if essential, never words like "Play".
- Keep the design the same across platforms and across default, dark, clear and tinted appearances. Base dark on the light icon, avoid very bright images, and use colored backgrounds for contrast.
- Specs: 1024x1024 px (iOS/iPadOS/macOS/visionOS), 1088x1088 px (watchOS), 800x480 px (tvOS). Color spaces: sRGB, Gray Gamma 2.2, Display P3 (not visionOS).
- [watchOS] Lighten a black icon background so it does not merge with the display. [visionOS] Do not draw a hole-like recess in the background layer. [tvOS] Leave a safe zone, since focus scaling crops the edges.
- Alternate app icons (iOS/iPadOS/tvOS) must each have dark, clear and tinted variants and must not look like another app.

## Branding (`branding`)
Web: yes
- Spend the brand color on primary actions and status markers (unread badges, selected tab), not on every control. Better, let it live in the content layer that scrolls beneath Liquid Glass controls.
- Use a custom font for headlines if it is the brand. Keep system fonts for body and captions at small sizes, and keep Dynamic Type and Bold Text support.
- Let branding defer to content: no logo on every screen, no dedicated brand banner that eats content space.
- Express the brand through standard components with familiar placement, symbols and navigation. If you restyle a component, keep its size, position and behavior.
- Do not use the launch screen for branding. Put brand moments in a welcome or onboarding screen.
- Match your brand voice and tone in all UI copy. Do not put Apple trademarks in the app name or images.

## Color (`color`)
Web: yes
- Use one color for one meaning. Do not tint non-interactive text with the same color that marks tappable text.
- Define every custom color with light, dark and increased-contrast variants, even if the app ships in one appearance (Liquid Glass needs both). [web] Use CSS variables with `prefers-color-scheme` and `prefers-contrast`.
- Use semantic system colors for their intended role; do not repurpose them (separator as text, secondary label as a background). Do not hard-code system color values, since they change between OS releases.
- Never rely on color alone for status or interactivity. Check colors for cultural meaning in each market.
- Test color in bright sun, dim light, on True Tone displays and in sRGB and P3.
- [iOS] [iPadOS] Backgrounds come in system and grouped sets, each with primary, secondary and tertiary levels: primary for the whole view, secondary for groups in it, tertiary for groups inside those. Use the grouped set with grouped lists.
- [iOS] [iPadOS] Foreground levels are label, secondaryLabel, tertiaryLabel, quaternaryLabel, placeholderText, separator, opaqueSeparator and link.
- Liquid Glass has no color of its own and picks up what is behind it. Tint it sparingly, only for a primary action or status. Put the color on the background (like the prominent Done button), not on the glyph or text, and not on several controls at once.
- Over colorful content, keep toolbars and tab bars monochrome or pick a clearly different accent. Make sure resting-state content (top of a scroll view) does not collide with control colors.
- Use Display P3 at 16 bits per channel, exported as PNG, for wide color. Add sRGB fallbacks in the asset catalog when P3 pairs or gradients clip.
- [macOS] The user's accent color overrides yours unless their setting is multicolor. Only fixed-color sidebar icons keep their color.
- [tvOS] Never show focus by color alone; use scale and motion. [watchOS] Avoid full-screen background color in long-lived views like workouts.
- [visionOS] Use color sparingly on glass, favor bold text and large areas, and avoid a bright object on a dark field in immersive scenes.

## Dark mode (`dark-mode`)
Web: yes
- Follow the system setting. Do not add an in-app appearance toggle, and handle Auto switching while the app runs. [web] Respect `prefers-color-scheme` by default.
- Use adaptive semantic colors (or a color set with light and dark variants). Never hard-code values.
- Keep contrast at 4.5:1 minimum; aim for 7:1 for custom small text. Check Dark Mode with Increase Contrast and Reduce Transparency on, separately and together.
- Dim white-background images slightly so they do not glow on dark surfaces.
- Prefer SF Symbols; if an icon only works in one appearance (a moon needing an outline on light), supply separate light and dark assets.
- Use system label colors and system text views so vibrancy applies.
- A permanently dark UI is acceptable for immersive media apps.
- [iOS] [iPadOS] Dark Mode has base (dimmer) and elevated (brighter) backgrounds, so popovers, sheets and multitasking windows read as in front. Use system backgrounds; custom ones hide this.
- [macOS] Custom component backgrounds can be slightly transparent for desktop tinting, but only in neutral states with a visible background or bezel.
- visionOS and watchOS have no Dark Mode.

## Icons (`icons`)
Web: yes
- Make interface icons simple, with familiar metaphors tied to the action. Keep size, detail, stroke weight and perspective the same across the set.
- Match icon weight to adjacent text unless you deliberately want emphasis.
- Pad asymmetric icons so they are optically centered, not just geometrically.
- Skip selected-state variants when the system component (toolbar, tab bar, button) already handles selection.
- Use gender-neutral figures and symbols that read across cultures. Put text in an icon only when essential; localize it, and flip abstract text-line icons for RTL.
- Ship custom icons as vectors (PDF or SVG) with an accessibility description. Avoid replicas of Apple hardware.
- Standard SF Symbol names for common actions: `scissors` (cut), `document.on.document` (copy), `document.on.clipboard` (paste), `checkmark` (done), `xmark` (cancel), `trash` (delete), `arrow.uturn.backward` / `arrow.uturn.forward` (undo/redo), `square.and.pencil` (compose), `plus` (add), `ellipsis` (more), `magnifyingglass` (search), `line.3.horizontal.decrease` (filter), `square.and.arrow.up` (share), `printer`, `person.crop.circle` (account), `hand.thumbsup` / `hand.thumbsdown`, `archivebox`, `calendar`, `alarm`. [web] Pick the same metaphors from your icon set.
- [macOS] Document icons: a background fill (512, 256, 128, 32, 16 px at 1x and 2x) plus an optional center image at half the canvas size. Keep about a 10% margin and nothing important in the top-right fold. Simplify details at 16x16.

## Images (`images`)
Web: partly. Format and resolution advice maps to srgb, srcset and SVG.
- Supply @2x and @3x for iOS, @2x for iPadOS and watchOS, @1x and @2x for macOS and tvOS, @2x or higher for visionOS. [web] Use `srcset` with 1x, 2x and 3x.
- Design at the lowest resolution and scale up. Align vector control points to whole values at 1x so they stay crisp at 2x and 3x.
- Formats: de-interlaced PNG for raster, 8-bit palette PNG when 24-bit color is not needed, JPEG or HEIC for photos, stereo HEIC for spatial photos, PDF or SVG for flat icons and artwork.
- Embed a color profile in every image and test on real devices for pixelation and stretching.
- [tvOS] Parallax images need two to five layers with an opaque background layer. Keep text in the foreground, keep depth subtle, leave a safe zone, and preview in Xcode or Parallax Previewer.
- [visionOS] Prefer vector art. If you need raster above @2x, balance sharpness against file size and performance (costly past @6x) and apply high-quality filtering.
- [visionOS] Put spatial photos and scenes in standalone views, not inline. Use the feathered glass background effect for text over them. Keep spatial scenes large and centered, and use them for specific moments since each takes seconds to generate.
- [watchOS] Avoid transparency in images except for template images (complications, menu icons). Use autoscaling PDFs designed for 40mm/42mm at 2x; scale runs from 90% (38mm) to 119% (45mm and 49mm).

## Immersive experiences (`immersive-experiences`)
Web: no
- [visionOS] Launch in the Shared Space or `mixed` immersion by default. Let people choose when to go `progressive` or `full`, and reserve immersion for meaningful content (for example, one photo opening up from an album window).
- [visionOS] Styles: dimmed or tinted passthrough, `mixed` (no boundary), `progressive` (Digital Crown range 120 to 360 degrees by default), `full` (360 degrees). Progressive and full set a boundary about 1.5 m from the head; past it the view fades and passthrough returns.
- [visionOS] Do not use progressive or full if people might need to move past 1.5 m. Avoid asking people to move at all; let them pull objects closer instead.
- [visionOS] Use subtle passthrough tints (visionOS 2+). In `mixed`, do not block too much of passthrough; switch to progressive or full if you must.
- [visionOS] Make entering and leaving immersion explicit and gradual. Provide your own exit control that states whether it goes back a level or quits the app, and offer pause or save before quitting.
- [visionOS] Virtual hands: match real hand size and gestures, and fade them out when tracking drops and back in when it returns.
- [visionOS] Environments: keep them expansive, include a ground plane, keep animation gentle and away from the edges, use meshes and shaders over a flat 360-degree image, vary assets, and avoid looping soundscapes (duck or stop them when other audio plays).
- [visionOS] ARKit access (hands, planes, scene reconstruction) needs permission.

## Inclusion (`inclusion`)
Web: yes
- Address people as "you." Avoid "the user" or "the player." Reserve "we" for the company.
- Write at plain reading level: define technical terms, drop colloquialisms and idioms (some have exclusionary origins), and use humor sparingly because it translates poorly.
- Drop gendered pronouns and nouns where they are not needed. Use "Subscribers can post" instead of "his or her". Use nongendered figures for generic people.
- Ask for gender only when required, and then offer nonbinary, self-identify and decline-to-state, plus optional pronouns.
- Show a range of people, ages, bodies and abilities, and avoid stereotyped roles. Avoid affluent or niche settings when they would feel out of touch.
- Avoid assumption-laden content such as narrow definitions of family or security questions that assume specific experiences. Use universal ones (name of your first friend).
- Use people-first language about disability and avoid disability as a negative metaphor. Treat disability as a spectrum, including temporary and situational cases.
- Plan for internationalization: language and region formats, culture-specific color meaning (white means grief in some places), and RTL support.

## Layout (`layout`)
Web: yes
- Put the most important content at the top and leading edge. Align related items, indent subordinates, and group with space, containers or separators.
- Use progressive disclosure (disclosure triangles, menus, nested views) instead of showing every option at once.
- Distinguish controls from content with Liquid Glass and a scroll edge effect, not a solid or semi-opaque background behind controls. Extend full-screen backgrounds under sidebars, toolbars and tab bars. A background extension effect can mirror and blur an image under them.
- Never branch layout on device type or orientation. [iOS] [iPadOS] Use size classes (compact or regular, per axis) and design for all four combinations. [web] Use container and viewport breakpoints.
- Keep the same functionality at every size; only change how much is visible. A tab bar can become a sidebar on wide windows.
- Respect safe areas and system margins. Handle Dynamic Island, resizable windows, Display Zoom, text-size changes and RTL.
- Under big text, stack horizontal items vertically and let rows grow instead of truncating.
- Scale background art to fill without changing its aspect ratio.
- Test the smallest and largest layouts first, across localizations and text sizes.
- [macOS] Keep controls and key info away from the bottom of a window and out from behind the camera housing.
- [tvOS] Safe area: inset 60 pt top and bottom, 80 pt sides. Leave room for focus scaling, space rows evenly, and show partly hidden offscreen items symmetrically.
- [visionOS] Support resizing, keep wide content centered, use 3D in windows sparingly, and open supplemental content in an adjacent window instead of an ornament. Buttons need centers at least 60 pt apart.
- [watchOS] Max three glyph buttons or two text buttons per row. Support autorotation for content people show others (QR codes).

## Materials (`materials`)
Web: partly. Translucency and blur ideas apply, Liquid Glass is native-only.
- Liquid Glass is for the controls and navigation layer floating over content (tab bars, sidebars, toolbars), never for content itself. Use standard materials for content-layer surfaces. Exception: transient interactive controls (sliders, toggles) take the glass look while active.
- Use Liquid Glass on custom controls sparingly, only for the most important functional elements. System components already adopt it.
- Regular variant: blurs and adjusts luminosity for legibility; use it for text-heavy surfaces such as alerts, sidebars, popovers. Clear variant: highly translucent; use it only over rich media backgrounds like photos or video.
- With clear glass over bright content, add a 35% dark dimming layer. Skip it for dark content or AVKit playback controls that already dim.
- Pick standard materials by semantic purpose, not by how the color looks. Put vibrant colors on top of them.
- Thicker materials give text more contrast. Thinner ones keep background context visible.
- [iOS] [iPadOS] Four standard materials: ultra-thin, thin, regular (default), thick. Vibrancy labels have four levels (label to quaternary) and fills have three; skip quaternary over thin and ultraThin.
- [macOS] Use `NSVisualEffectView.Material` for purpose-specific materials and choose behind-window or within-window blending.
- [tvOS] ultraThin for full-screen light views, thin and regular for overlays, thick for dark overlays.
- [visionOS] Windows use system glass; prefer translucency to opaque fills. thin for interactive items, regular for separating sections, thick for dark elements over regular. Vibrancy label, secondaryLabel (footnotes), tertiaryLabel (inactive only).
- [watchOS] Keep the default material behind full-screen modals.

## Motion (`motion`)
Web: yes
- Add motion only for a purpose: feedback, orientation, status. Gratuitous animation distracts and can cause discomfort.
- Never make motion the only carrier of important information. Back it up with haptics, audio or visual change.
- Make motion follow gestures and expectations: if a view slides in from the top, it should leave the same way, not sideways.
- Keep feedback animations brief and precise.
- Skip animation on high-frequency interactions with custom elements, and let people interrupt or cancel animations rather than wait.
- SF Symbols 5+ offer built-in symbol animations for feedback.
- Games: aim for 30 to 60 fps with good defaults per platform and let players trade visuals for performance or battery.
- [visionOS] Avoid motion in the periphery; if unavoidable, match brightness to surrounding content.
- [visionOS] For large moving objects, raise translucency or lower contrast. Fade out, relocate, then fade in when movement carries no meaning.
- [visionOS] Do not let people rotate the virtual world. Provide a stationary frame of reference and avoid sustained oscillation near 0.2 Hz.
- [watchOS] Layout and appearance animations always have built-in easing that cannot be changed.

## Privacy (`privacy`)
Web: yes
- Request only the data you need, as specifically as possible, and ask when the person reaches the feature that needs it, not at launch (unless the app plainly needs it, like location for navigation).
- Write permission purpose strings as one active, specific sentence in sentence case with a period, stating how and why the data is used ("The app records during the night to detect snoring sounds"). No vague or imperative strings.
- A pre-permission screen should have a single button labeled "Continue" or "Next" that leads to the system alert. No "Allow" label, no cancel or close, and no extra actions unless legal consent requires it.
- For tracking, never show a screen that could mislead: no incentives, no fake request look, no image of the alert, no annotations around it. Show the system alert before any tracking data is collected.
- [iOS] [iPadOS] [watchOS] Offer the Location button for one-time location sharing. You may customize its title, glyph fill, colors and corner radius only. If contrast is poor or it is too translucent, the system withholds location. Make text fit at all sizes and languages.
- Process on device where possible. Use passkeys over passwords, add two-factor and biometrics where passwords remain, and do not build custom auth (use Sign in with Apple, passkeys, Password AutoFill). [web] Use WebAuthn.
- Store secrets in a keychain, never in plain-text files. [web] Never keep secrets in localStorage.
- [macOS] Sign with Developer ID for outside distribution, sandbox the app, and do not assume one signed-in user.
- [visionOS] ARKit data (hands, planes, scene reconstruction) needs a Full Space and permission. The back camera gives blank input; drop or replace camera features with import.

## Right to left (`right-to-left`)
Web: yes
- System components mirror automatically; use them. [web] Use CSS logical properties and `dir="rtl"`.
- Mirror text alignment with the interface. Align paragraphs of three or more lines by their own language, but keep one- and two-line blocks following the interface direction. Flip alignment for every item in a list, even mixed scripts.
- Do not reverse digits inside a number (541, phone, card). Do reverse the order of numerals on progress, slider or rating scales.
- Flip sliders, progress bars and their start/end glyphs. Flip back/next controls (a back button points right). Keep controls that mean a real direction ("right") unflipped.
- Visually balance Arabic or Hebrew next to all-caps Latin by raising the RTL font about 2 pt.
- Do not flip photos, illustrations or art. Reverse the order of image sequences that have meaning (chronological, ranked).
- Flip icons that depict text direction or forward/backward motion (text-line icons, speaker waves). Do not flip logos, checkmarks and other universal marks, or real-world objects like clocks. Keep fixed parts like the prohibition slash, and flip a complex icon part by part.
- SF Symbols ship RTL and localized (Arabic, Hebrew) variants. Localize custom icons that contain letters, or redesign them without text.

## SF Symbols (`sf-symbols`)
Web: partly. Concepts apply, the symbol library itself is native-only.
- Four rendering modes: monochrome, hierarchical (one color, varying opacity per layer), palette (one color per layer; two colors on three layers repeat the second), multicolor (built-in colors). Check legibility in each context, since automatic may not be best.
- Use system colors so symbols adapt to Dark Mode, vibrancy and accessibility settings.
- SF Symbols 7 adds gradient rendering from one color; it looks best at large sizes.
- Variable color shows changing values (volume, signal) across thresholds between 0 and 100%. Use hierarchical mode, not variable color, for depth. Static layers can opt out.
- Nine weights match San Francisco weights; three scales (small, medium default, large) change emphasis without breaking weight alignment with text.
- Variants: outline (toolbars, lists), fill (iOS tab bars, swipe actions, selection), slash (unavailable), enclosed in circle, square or rectangle (small-size legibility). Containers often pick fill or outline for you.
- Animations: Appear, Disappear, Bounce, Scale, Pulse, Variable color, Replace (down-up, up-up, off-up), Magic Replace (default; falls back to down-up for unrelated symbols), Wiggle, Breathe, Rotate, Draw On/Off (SF Symbols 7). Use them for a clear purpose, sparingly, and in line with the app's tone.
- Custom symbols: start from an exported template, match system detail and weight, keep them simple and inclusive. Annotate layers for rendering modes and animation, test every animation preset, draw whole shapes instead of cutouts, and use the component library for badges and enclosures.
- Add negative side margins (named like `left-margin-Regular-M`) for optical alignment of wide symbols. Give custom symbols an accessibility label.
- Do not use symbols or lookalikes in app icons or logos. Apple-product symbols (marked with an info badge) cannot be customized.

## Spatial layout (`spatial-layout`)
Web: no
- [visionOS] Put important content in the middle of the field of view and keep bright, high-contrast or moving things out of the periphery. Anchor content in space, not to the head.
- [visionOS] Give accurate depth cues, because missing or conflicting ones cause discomfort. Use depth for hierarchy (a sheet pushes the window back), not on text, and not on small elements like button glyphs. Avoid many frequent depth changes.
- [visionOS] Dynamic scale keeps windows looking the same size at any distance (a point is an angle). Use fixed scale sparingly, for noninteractive life-size objects.
- [visionOS] Avoid many windows at once.
- [visionOS] Prefer indirect gestures (no hand raised). Use direct touch only for close, short interactions. Leave recentering to the Digital Crown.
- [visionOS] Space interactive items so hover effects do not crowd neighbors: button centers at least 60 pt apart with 16 pt or more between them. Do not overlap interactive elements.
- [visionOS] Let people use the app while staying still, and place floor-based immersive content on a plane aligned with the floor.

## Typography (`typography`)
Web: yes
- Minimum and default sizes: iOS/iPadOS 11/17 pt, macOS 10/13, tvOS 23/29, visionOS 12/17, watchOS 12/16. Avoid Ultralight, Thin and Light; prefer Regular, Medium, Semibold, Bold.
- Build hierarchy with weight, size and color, and keep it intact at larger text sizes. Use few typefaces.
- When people enlarge text, scale the content they care about, not every label (tab titles can stay).
- System fonts: SF (Pro, Compact, Arabic, Armenian, Georgian, Hebrew, Mono, plus rounded variants) and New York (serif). They are variable fonts with dynamic optical sizes. Do not embed them; use the system font constants (for example `Font.Design.default`, `.serif`).
- Use built-in text styles for automatic Dynamic Type. Modify with traits only if needed: loose leading for long or wide text, tight leading for constrained rows, but avoid tight leading at three or more lines.
- Custom fonts must stay legible at all sizes and implement Dynamic Type and Bold Text.
- Dynamic Type: let layout adapt at every size, grow icons with text, minimize truncation (use multiple lines or a detail view), stack elements and cut columns at large sizes, and keep primary items at the top. Test with Larger Accessibility Sizes. [web] Use relative units and test 200% zoom.
- [macOS] No Dynamic Type; use dynamic system font variants (`controlContentFont`, `menuFont`, `labelFont`, etc.). Text styles: Large Title 26/32 pt, Title 1 22/26, Title 2 17/22, Title 3 15/20, Headline 13/16 bold, Body 13/16, Callout 12/15, Subheadline 11/14, Footnote 10/13, Caption 10/13.
- [tvOS] Title 1 76/96 pt, Title 2 57/66, Title 3 48/56, Headline 38/46, Subtitle 38/46, Callout 31/38, Body 29/36, Caption 1 25/32, Caption 2 23/30 (all Medium except Subtitle).
- Tracking in mockups (system fonts auto-adjust in-app): 12 pt = 0, 13 pt = -6, 17 pt = -26, 20 pt = -23, 28 pt = +14 (units of 1/1000 em), reaching 0 again at 80 pt.
- [visionOS] Use 2D text, white default for contrast, bold text and no shadows when text has no backdrop, and billboard 3D labels to face the viewer. Bolder body and title styles plus Extra Large Title 1 and 2 exist.
- [watchOS] SF Compact (Rounded in complications).

## Writing (`writing`)
Web: yes
- Define a voice and a term list for the app. Shift tone with context (serious for payment errors, light for a goal reached).
- Be clear and short: cut words you do not need and read the copy aloud. Use plain language without jargon or gendered terms.
- Lead each screen with the most important information. Split multiple ideas across screens.
- Label buttons and links with verbs and avoid cleverness ("Send" over "Let's do it!"). Never use "Click here"; use descriptive link text. Say "tap" on touch devices, not "click".
- Pick a capitalization style per element type (title case is formal, sentence case casual) and apply it consistently.
- Use consistent step labels in multi-step flows: "Get Started" to begin, one of "Continue" or "Next" throughout, "Done" to finish.
- Use "my" and "your" sparingly ("Favorites", not "Your Favorites"), stay consistent, and avoid "we" in errors ("Unable to load content").
- Empty states should say what to do next and offer a button or link. Do not put critical info there, since it vanishes once content appears.
- Errors: place them next to the problem, do not blame, say how to fix it ("Choose a password with at least 8 characters"), and skip "oops". Avoid bare "Invalid name".
- Settings labels: describe what the setting does when on and let people infer off. Link straight to a setting instead of describing where it is.
- Text fields: label every field, show hint or example text (name@example.com), and give corrective error guidance.
- Pick the delivery channel (notification, alert, action sheet) by urgency and context.
