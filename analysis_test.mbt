///|
test "clean_text_comments" {
  let content = "Text <!-- Comment --> End"
  let cleaned = clean_text(content)
  inspect(cleaned, content="Text  End")
}
