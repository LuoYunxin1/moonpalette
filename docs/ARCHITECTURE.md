# Architecture

`color.mbt` owns the immutable `Color` value and parsing/serialization. Transfer functions convert encoded sRGB channels to linear light for relative luminance. `contrast_ratio` applies the WCAG 2.x ratio formula. `mix` performs integer, endpoint-inclusive interpolation. `repair_foreground` searches a fixed 100-step path toward black or white, so output is reproducible and bounded.

The package is pure and offline. It does not inspect documents, routes, queues, ledgers, repository changes, or external color databases.
