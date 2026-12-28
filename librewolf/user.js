user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("browser.tabs.allow_transparent_browser", true);
user_pref("svg.context-properties.content.enabled", true);
user_pref("browser.newtabpage.activity-stream.showSearch", false);
// Firefox only draws the home-page logo (with search hidden) when a section is enabled
user_pref("browser.newtabpage.activity-stream.feeds.topsites", true);
user_pref("browser.toolbars.bookmarks.visibility", "never");

// Smooth scrolling + make sure animations are on
user_pref("general.smoothScroll", true);
user_pref("general.smoothScroll.msdPhysics.enabled", true);
user_pref("toolkit.cosmeticAnimations.enabled", true);
user_pref("ui.prefersReducedMotion", 0);

// Report dark mode to websites while keeping all other fingerprinting protections
user_pref("privacy.resistFingerprinting", false);
user_pref("privacy.fingerprintingProtection", true);
user_pref("privacy.fingerprintingProtection.overrides", "+AllTargets,-CSSPrefersColorScheme");
user_pref("layout.css.prefers-color-scheme.content-override", 0);
