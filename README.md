# MoonPalette

MoonPalette is a deterministic MoonBit library for accessible color work. It parses `#RRGGBB` values, calculates relative luminance and WCAG contrast, creates reproducible RGB ramps, and proposes a bounded foreground repair when a contrast threshold is not met.

## Scope

Supported: six-digit hexadecimal sRGB, channel validation, luminance, contrast ratios, AA/AAA labels, linear RGB interpolation, and deterministic repair. Deliberately unsupported: alpha compositing, device profiles, ICC files, image processing, and automatic design decisions.

```moonbit
let ink = @moonpalette.parse_hex("#334155").unwrap()
let paper = @moonpalette.parse_hex("#FFFFFF").unwrap()
let ratio = @moonpalette.contrast_ratio(ink, paper)
println(ratio.to_string() + " " + @moonpalette.wcag_level(ratio))
let ramp = @moonpalette.mix(ink, paper, 5).unwrap()
```

Run `moon test --target wasm-gc` and the strict target checks from CI. The implementation has no external runtime dependencies.
