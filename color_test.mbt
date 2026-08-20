///|
test "parse and round trip" {
  let c = parse_hex("#3366CC").unwrap()
  assert_eq(c.to_hex(), "#3366CC")
}

///|
test "invalid hex diagnostics" {
  assert_true(parse_hex("#12") is Err(_))
  assert_true(parse_hex("#GG0000") is Err(_))
}

///|
test "contrast levels" {
  let white = parse_hex("#FFFFFF").unwrap()
  let black = parse_hex("#000000").unwrap()
  assert_true(contrast_ratio(white, black) > 20.0)
  assert_eq(wcag_level(contrast_ratio(white, black)), "AAA")
}

///|
test "ramp and repair" {
  let a = parse_hex("#777777").unwrap()
  let b = parse_hex("#FFFFFF").unwrap()
  assert_eq(mix(a, b, 3).unwrap().length(), 3)
  let fixed = repair_foreground(a, b, 4.5).unwrap()
  assert_true(contrast_ratio(fixed, b) >= 4.5)
}
