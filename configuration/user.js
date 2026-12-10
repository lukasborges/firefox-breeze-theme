/* Firefox Breeze Theme — user.js
 * Copied into the profile by scripts/install.sh. */

// Load userChrome.css / userContent.css
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// Normal density (the theme's metrics assume it)
user_pref("browser.uidensity", 0);

// Let our SVG icons follow the text colour
user_pref("svg.context-properties.content.enabled", true);

// Keep private windows on the Breeze palette
user_pref("browser.theme.dark-private-windows", false);

// Use the KWin (Breeze) title bar, like native KDE apps
user_pref("browser.tabs.inTitlebar", 0);
