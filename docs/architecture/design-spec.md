# Koulfdar design spec

## Product feeling
Warm, appetizing, trustworthy, and contemporary. Moroccan craft appears as a quiet
signature through geometry, arches, warm materials, and carefully chosen details.
Food photography remains the visual focus.

## Color roles
- Primary Majorelle blue: #2B3FA8
- Saffron accent: #F2A900
- Terracotta food emphasis: #C4572F
- Herb green success: #2E8B6E
- Light background: #FBF6EC
- Light surface: #F1E8D8
- Warm text: #2A2420
- Dark background: #14161F

Dark mode uses dedicated surface and text colors; it is not a simple inversion.

## Type
- Cairo for Arabic and Latin interface text.
- Fraunces for large Latin display headings only.
- Arabic display headings use Cairo Bold.
- Prices use tabular numerals where supported.

## Layout and motion
- 4dp base spacing scale.
- Cards use 20–28dp corner radii.
- Interactive targets are at least 48dp.
- Standard transitions are 150–300ms and respect reduced-motion settings.
- RTL layouts use directional padding, alignment, and navigation.

## Architecture
Presentation code depends on domain contracts. Repository interfaces live in feature
domain layers; mock implementations live in feature data layers. No Firebase SDK or
Firebase project configuration is part of the frontend foundation.

## Image handling
Remote food photography is cached. Every image surface must have a branded color/pattern
fallback and a designed loading state. Image URLs are data, not widget-level constants.
