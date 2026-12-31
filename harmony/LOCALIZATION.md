# Interface languages

ArkUI resolves strings through the native HarmonyOS resource manager. English
fallbacks live in entry/src/main/resources/base/element/string.json; Russian
translations live in resources/ru/element/string.json. Missing translations
fall back to base. Keyboard layout language is a separate setting.

To add an interface language:

1. Add resources/<language>/element/string.json using the HarmonyOS resource
   qualifier for that language, or a language/region qualifier when necessary.
2. Translate the named entries from base. Preserve format arguments such as
   %d and %s, and literal percent signs written as %%. Do not translate IDs.
3. Add its BCP 47 ID and native name to core/InterfaceLanguages.ts to offer
   explicit selection. System-language matching works through native resources.
4. Extend tests/localization.test.mjs for the new catalogue and translation.
5. Run npm run check. Check wrapping, large system fonts, accessibility labels
   and RTL layout on a device before calling the translation complete.

Use $r('app.string.name') in ArkUI, including accessibility and menu labels.
Use the host resourceManager for APIs that require a string rather than a
Resource. Do not introduce a second translation dictionary in ArkTS.

App language is selected with i18n.System.setAppPreferredLanguage; 'default'
restores system-language selection. Reopen the app to apply the choice to all
existing windows. Changing UI language never changes a keyboard subtype.

The Android strings and settings screens are the naming/reference source.
Do not copy entire Android translation files: unsupported Android features
must not appear as working preferences in this port.
