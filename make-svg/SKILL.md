---
name: make-svg
description: Draw or revise editable SVGs. Use when the user asks for an SVG, wants vector artwork from a brief or reference, or requests changes to an existing SVG.
---

# Make SVG

Start with where the graphic will appear. Use the dimensions, theme and style of its destination if available. Otherwise pick a reasonable size and proceed. For an edit, render the original first and preserve unrelated artwork and behavior, including IDs used by styles or animation.

**Choose the input.** Draw directly when the brief gives you enough direction. If the user supplies a reference, identify what the new SVG should carry over—its layout, geometry, lettering, or visual style. For original art where a visual direction is still undecided, offer to generate a reference with an available image tool. A reference is optional; the deliverable is vector artwork, not a bitmap inside an SVG.

**Draw for the destination.** Work at the intended size: establish the main shapes, the space between them, and what sits in front before adding fine detail. If the graphic belongs to a set, match its line weight and apparent scale to its neighbors. Use native SVG geometry and a `viewBox`. Group elements that belong together; a single path is fine when it describes the whole shape.

**Check the saved artwork.** Open the saved SVG in its intended viewer or render it with an available SVG renderer. Open the render at delivery size against the intended background. For reference-driven work, compare the two at similar scale: is anything missing, merged or out of proportion? Fix the most conspicuous mismatch, then render the saved revision again. Check both backgrounds if the asset must work in light and dark themes. If you cannot inspect a render, say so instead of claiming visual verification.

Return the editable SVG and the PNG preview when available. Mention any unresolved issue that will be visible in use.
