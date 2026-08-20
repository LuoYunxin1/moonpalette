///|
/// A color represented by encoded sRGB channels in the inclusive range 0..255.
pub struct Color {
  r : Int
  g : Int
  b : Int
}

///|
pub fn Color::new(r : Int, g : Int, b : Int) -> Result[Color, String] {
  if r < 0 || r > 255 || g < 0 || g > 255 || b < 0 || b > 255 {
    Err("color.channel.range")
  } else {
    Ok({ r, g, b })
  }
}

///|
pub fn Color::r(self : Color) -> Int {
  self.r
}

///|
pub fn Color::g(self : Color) -> Int {
  self.g
}

///|
pub fn Color::b(self : Color) -> Int {
  self.b
}

///|
fn hex_digit(c : Char) -> Int? {
  if c >= '0' && c <= '9' {
    Some(c.to_int() - '0'.to_int())
  } else if c >= 'a' && c <= 'f' {
    Some(c.to_int() - 'a'.to_int() + 10)
  } else if c >= 'A' && c <= 'F' {
    Some(c.to_int() - 'A'.to_int() + 10)
  } else {
    None
  }
}

///|
pub fn parse_hex(value : String) -> Result[Color, String] {
  let s = if value.has_prefix("#") { value[1:] } else { value }
  if s.length() != 6 {
    return Err("color.hex.length")
  }
  let chars = s.to_array()
  let n : Array[Int] = []
  for c in chars {
    match hex_digit(c) {
      Some(v) => n.push(v)
      None => return Err("color.hex.digit")
    }
  }
  Color::new(n[0] * 16 + n[1], n[2] * 16 + n[3], n[4] * 16 + n[5])
}

///|
pub fn Color::to_hex(self : Color) -> String {
  let digits = "0123456789ABCDEF"
  let byte = fn(v : Int) -> String {
    digits[v / 16:v / 16 + 1].to_owned() + digits[v % 16:v % 16 + 1].to_owned()
  }
  "#" + byte(self.r) + byte(self.g) + byte(self.b)
}

///|
fn linear(v : Int) -> Double {
  let x = v.to_double() / 255.0
  if x <= 0.04045 {
    x / 12.92
  } else {
    let y = (x + 0.055) / 1.055
    y * y * y
  }
}

///|
pub fn Color::luminance(self : Color) -> Double {
  0.2126 * linear(self.r) + 0.7152 * linear(self.g) + 0.0722 * linear(self.b)
}

///|
pub fn contrast_ratio(a : Color, b : Color) -> Double {
  let la = a.luminance()
  let lb = b.luminance()
  let hi = if la > lb { la } else { lb }
  let lo = if la > lb { lb } else { la }
  (hi + 0.05) / (lo + 0.05)
}

///|
pub fn wcag_level(ratio : Double) -> String {
  if ratio >= 7.0 {
    "AAA"
  } else if ratio >= 4.5 {
    "AA"
  } else if ratio >= 3.0 {
    "AA-large"
  } else {
    "fail"
  }
}

///|
pub fn mix(a : Color, b : Color, steps : Int) -> Result[Array[Color], String] {
  if steps < 2 {
    return Err("ramp.steps")
  }
  let out : Array[Color] = []
  for i = 0; i < steps; i = i + 1 {
    let r = (a.r * (steps - 1 - i) + b.r * i) / (steps - 1)
    let g = (a.g * (steps - 1 - i) + b.g * i) / (steps - 1)
    let bch = (a.b * (steps - 1 - i) + b.b * i) / (steps - 1)
    out.push({ r, g, b: bch })
  }
  Ok(out)
}

///|
pub fn repair_foreground(
  fg : Color,
  bg : Color,
  minimum : Double,
) -> Result[Color, String] {
  if minimum < 1.0 || minimum > 21.0 {
    return Err("contrast.minimum")
  }
  if contrast_ratio(fg, bg) >= minimum {
    return Ok(fg)
  }
  let toward = if bg.luminance() > 0.5 { 0 } else { 255 }
  let mut best = fg
  for i = 1; i <= 100; i = i + 1 {
    let t = i.to_double() / 100.0
    let candidate = {
      r: (fg.r.to_double() * (1.0 - t) + toward.to_double() * t).to_int(),
      g: (fg.g.to_double() * (1.0 - t) + toward.to_double() * t).to_int(),
      b: (fg.b.to_double() * (1.0 - t) + toward.to_double() * t).to_int(),
    }
    best = candidate
    if contrast_ratio(candidate, bg) >= minimum {
      return Ok(candidate)
    }
  }
  Ok(best)
}
