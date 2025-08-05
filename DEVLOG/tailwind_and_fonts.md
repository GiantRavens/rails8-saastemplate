# Tailwind CSS and Custom Fonts Setup

This document outlines the working configuration for using Tailwind CSS with custom fonts in this Rails 8 application, ensuring compatibility with modern browsers, including Safari.

## File Structure

- **Custom Fonts**: Font files (e.g., `.woff2`) are stored in `app/assets/fonts/`.
- **Tailwind CSS Entry Point**: The main Tailwind CSS file is `app/assets/tailwind/application.css`. This file includes `@import` rules for Tailwind's base styles, plugins, and custom `@font-face` declarations.
- **Tailwind Configuration**: The Tailwind configuration file, `tailwind.config.js`, is located in the `storage/` directory. However, for this setup, most of the font-related configuration is handled directly within the CSS.

## `@font-face` Declarations

Custom fonts are defined using `@font-face` rules in `app/assets/tailwind/application.css`. Each font variation (e.g., different weights) requires its own `@font-face` block.

**Example for 'Outfit' font:**

```css
@font-face {
  font-family: 'Outfit';
  src: url('outfit-regular.woff2') format('woff2');
  font-weight: 400;
  font-style: normal;
  font-display: swap;
}

@font-face {
  font-family: 'Outfit';
  src: url('outfit-500.woff2') format('woff2');
  font-weight: 500;
  font-style: normal;
  font-display: swap;
}
```

## Tailwind CSS Integration

Instead of extending the theme in `tailwind.config.js`, we use the `@theme` directive in `app/assets/tailwind/application.css` to create CSS custom properties for our font families. This approach works well with Propshaft and is compatible with Safari.

```css
@theme {
  --font-family-sans: "SFProDisplay", "SFProText", sans-serif;
  --font-family-outfit: "Outfit", sans-serif;
}
```

To make these fonts easily accessible, we can also add them to the `theme.extend.fontFamily` in `tailwind.config.js` if we want to use utility classes like `font-outfit`.

## Usage in Views

You can apply the custom fonts in your `.html.erb` files using either inline styles with the custom properties or by creating utility classes.

**Inline Style Example:**

```html
<p style="font-family: var(--font-family-outfit);">This text uses the Outfit font.</p>
```

## Safari Compatibility

This setup has been tested and confirmed to work correctly in Safari. The use of `@font-face` with `url()` paths relative to the CSS file, combined with the `@theme` directive, ensures that fonts are loaded and applied as expected.
