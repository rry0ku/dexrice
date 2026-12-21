user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("browser.tabs.allow_transparent_browser", true);
user_pref("svg.context-properties.content.enabled", true);
user_pref("browser.newtabpage.activity-stream.showSearch", false);
// Firefox only draws the home-page logo (with search hidden) when a section is enabled
user_pref("browser.newtabpage.activity-stream.feeds.topsites", true);

// Dark mode for websites that support prefers-color-scheme (0 = dark)
user_pref("layout.css.prefers-color-scheme.content-override", 0);

// Smooth scrolling + make sure animations are on
user_pref("general.smoothScroll", true);
user_pref("general.smoothScroll.msdPhysics.enabled", true);
user_pref("toolkit.cosmeticAnimations.enabled", true);
user_pref("ui.prefersReducedMotion", 0);
