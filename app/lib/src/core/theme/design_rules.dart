/// # Margalia Design Rules
///
/// ## "Calm outside, magical inside books"
///
/// This is the foundational UX principle for every screen in the app.
///
/// ### Outside books (calm zone)
/// Screens: home dashboard, book clubs list, settings, profile, login.
/// - Muted, warm palette ([AppColors.background], [AppColors.surface]).
/// - Clean sans-serif body text (Manrope).
/// - Low information density — generous whitespace.
/// - No animation beyond subtle transitions.
/// - Goal: low cognitive load, restful, paper-like.
///
/// ### Inside books (magical zone)
/// Screens: constellation journey, chapter view, thought composer.
/// - Deeper saturations, luminous accents (to be added in Batch 5+).
/// - Serif display text (Cormorant Garamond) for literary warmth.
/// - Animated travel paths, star activations, particle effects.
/// - Rich media: highlights, voice notes, images.
/// - Goal: immersive, emotionally expressive, journey-like.
///
/// ### Transition moment
/// The shift from calm → magical happens when the user enters a book.
/// This is a critical UX moment — the "start journey" action should
/// feel like stepping through a doorway into a richer world.
///
/// ## Typography contract
/// - Display/headline styles → Cormorant Garamond (literary serif).
/// - Body/label/title styles → Manrope (clean geometric sans).
/// - The serif is reserved for emotional, book-related, or brand contexts.
/// - The sans is for functional UI: buttons, labels, body copy.
///
/// ## Color contract
/// - [AppColors.deepSea] — primary actions, brand.
/// - [AppColors.copper] — warmth accent, premium hints.
/// - [AppColors.moss] — tertiary, calm indicators.
/// - [AppColors.blush] — emotional accents (future: thought reactions).
/// - Backgrounds are always warm-neutral, never stark white.
library;
