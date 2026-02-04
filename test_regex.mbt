///|
test "regex_cjk_check" {
  // Test range-based CJK check
  let re_range = @regexp.compile("^[\\u4E00-\\u9FFF]+$")
  inspect(re_range.execute("我").matched(), content="true")
  inspect(re_range.execute("A").matched(), content="false")

  // Test mixed content finding
  let re_cjk = @regexp.compile("[\\u4E00-\\u9FFF]+")
  let res = re_cjk.execute("Hello 世界")
  inspect(res.matched(), content="true")
  inspect(res.results()[0], content="Some(\"世界\")")
}
