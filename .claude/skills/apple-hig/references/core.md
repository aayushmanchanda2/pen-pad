# Core rules: apply to every screen we build

The rules from Apple's Human Interface Guidelines that hold on any platform: native iPad and iPhone apps, web apps, kiosk pages. Distilled 2026-12-02, in our own words. Each rule names the page it comes from; the full digest of that page is in the other files in this folder, and `scripts/hig.py <slug>` prints Apple's current text.

The owner's `DESIGN.md` wins over every rule here.

## 1. Deciding what goes on the screen

- Name what the screen is for and put the one or two most important things first, at the top and leading edge. Make those excellent before adding more. (`design-principles`, `layout`)
- Show only what is needed now. Put the rest behind progressive disclosure: a menu, a disclosure control, a detail view. Fewer controls is the default. (`layout`, `designing-for-ios`)
- Keep the same features at every screen size; change how much is visible, not what exists. (`layout`)
- Branding defers to content: brand colour on the primary action and status markers, not on every control; no logo on every screen. (`branding`)

## 2. Layout and sizing

- Lay out by available width, never by device type or orientation. Design the smallest and largest layouts first, then check large text and a long-word language. On the web, use container and viewport breakpoints. (`layout`)
- Touch targets: 44x44 pt by default, 28x28 pt at the very least. Leave about 12 pt around bordered controls and 24 pt around borderless ones. (`accessibility`)
- When text gets big, stack side-by-side items and let rows grow. Do not truncate what people came to read. (`layout`, `typography`)
- Respect safe areas and system margins. (`layout`)

## 3. Type, colour and dark mode

- Body text defaults to 17 pt on iPhone and iPad (11 pt minimum); avoid Ultralight, Thin and Light weights. Build hierarchy with weight, size and colour, and use few typefaces. (`typography`)
- Let text scale to 200%. On the web, use rem units and test browser zoom at 200%. (`accessibility`, `typography`)
- Contrast 4.5:1 for text up to 17 pt, 3:1 for 18 pt or bold. Aim for 7:1 for small custom text in dark mode. (`accessibility`, `dark-mode`)
- Never show state with colour alone: add a label, icon or shape. One colour means one thing. (`accessibility`, `color`)
- Define every colour with light, dark and higher-contrast values as semantic tokens, never hard-coded. Follow the system appearance by default. On the web: CSS variables with `prefers-color-scheme` and `prefers-contrast`. (`color`, `dark-mode`)

## 4. Glass and translucency (Liquid Glass)

- Glass belongs to the layer of controls and navigation that floats over content: toolbars, tab bars, sidebars. Content itself sits on solid or standard materials. Sliders and toggles may turn glassy only while being dragged. (`materials`)
- Use glass sparingly, on the few most important controls. System components already adopt it. (`materials`)
- Regular glass (blurred) for anything with text. Clear glass only over photos or video; over bright content, add a dark dimming layer of about 35%. (`materials`)
- Glass has no colour of its own. Tint only a primary action or a status, and put the tint on the background, not the glyph. Over colourful content, keep bar labels monochrome. (`color`, `toolbars`)
- Separate controls from content with glass and a scroll edge effect, not a solid bar behind the controls. (`layout`)
- Provide a fallback when people ask for reduced transparency or more contrast (`prefers-reduced-transparency`, `prefers-contrast` on the web). (`color`, `dark-mode`)

## 5. Motion

- Animate only to give feedback, show where something went, or show status. Keep it brief, and let people interrupt it. (`motion`)
- Things leave the way they came in. (`motion`)
- Never carry important information by motion alone. (`motion`)
- Respect Reduce Motion: swap slides and zooms for fades, drop blur and depth transitions. On the web, `prefers-reduced-motion`. (`accessibility`)

## 6. Feedback, alerts and errors

- Match how loud feedback is to how much it matters: quiet status next to the item for routine things, an interrupting alert only for critical news people can act on. (`feedback`, `alerts`)
- No alert for common actions that can be undone, even destructive ones: offer undo instead. Warn only before uncommon, irreversible loss. (`alerts`, `feedback`)
- Buttons in alerts and dialogs say what they do ("Delete", "Send"), never "OK", "Yes" or "No" for a choice. "Cancel" cancels. (`alerts`)
- Tell people when something fails and why; ordinary success needs no confirmation, significant success (a payment, a send) may get one. (`feedback`)
- Error text sits next to the problem, does not blame, and says how to fix it. No bare codes, no "oops". (`writing`)
- No alert at launch. (`alerts`)

## 7. Loading, empty and waiting

- Show something at once: placeholders or skeletons, never a blank screen. Let people keep working while things load. (`loading`)
- Determinate progress when you know how long, indeterminate when you do not. (`loading`, `progress-indicators`)
- An empty state says what to do next and offers the button to do it. (`writing`)

## 8. Undo, modals and safety

- Every action is reversible or recoverable. Name the action in undo ("Undo Delete") and show its effect. (`design-principles`, `undo-and-redo`)
- A modal is for a short, focused task. One at a time, an obvious way out, and a check before closing if unsaved work would be lost. (`modality`)
- Save and restore state constantly; people switch away at any moment. (`multitasking`, `launching`)

## 9. Words

- Short, plain, specific. Verbs on buttons and links, never "Click here". Address people as "you". Avoid "we" in errors. (`writing`, `inclusion`)
- One step-label set per flow: "Continue" or "Next" throughout, "Done" to finish. (`writing`)
- Pick title or sentence case per element type and keep it. (`writing`)

## 10. Asking for things

- Let people see what the product does before they make an account (browse, a sample, a demo). Require sign-in only when a feature truly needs it, and say why on the sign-in screen. Offer passkeys or single sign-on over a new password. (`managing-accounts`)
- Ask for data and permissions only when the person reaches the feature that needs them, with a one-sentence reason. (`privacy`)
- Prefill what you already know; prefer choices over free text; validate as people type. (`entering-data`)
- Onboarding is short and skippable; teach in place with tips instead of an upfront tour. Ask for ratings only after real use. (`onboarding`, `ratings-and-reviews`)
- Keep settings few, with good defaults; task options live on the screen they affect. (`settings`)

## 11. Input

- Every gesture-only action also has a visible control. Every drag-and-drop has a menu alternative. (`accessibility`, `drag-and-drop`)
- Support the keyboard fully and do not override system shortcuts. (`accessibility`, `keyboards`)
