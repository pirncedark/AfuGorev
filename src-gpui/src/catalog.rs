//! The desktop registers its existing catalogs with the shared translation API
//! (`afugorev_view_logic::catalog`, which embeds them).
pub use afugorev_view_logic::catalog::register;

/// Sets the language of all text. The component library keeps a catalog of
/// its own for what it draws itself (accessibility labels, the touch edit
/// menu): it follows the same tag, and falls back to English for the
/// languages it lacks.
pub fn set_locale(locale: afugorev_core::i18n::Locale) {
    afugorev_core::i18n::set_locale(locale);
    gpui_kit::component::set_locale(locale.tag());
    use afugorev_core::i18n::Locale;
    gpui_kit::gpui::set_right_to_left_interface(matches!(locale, Locale::HeIl | Locale::ArSa));
}
