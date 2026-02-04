///|
pub fn clean_text(s : String) -> String {
  let buf = StringBuilder::new()
  let len = s.length()
  let mut i = 0
  let mut is_start_of_line = true
  while i < len {
    let c = s[i]
    if c == '\n' {
      is_start_of_line = true
      buf.write_char('\n')
      i += 1
      continue
    }
    if is_start_of_line &&
      (
        c == '=' ||
        starts_with(s, i, "{{header") ||
        starts_with(s, i, "__TOC__") ||
        starts_with(s, i, "__NOTOC__") ||
        starts_with(s, i, "----")
      ) {
      // Skip entire line
      while i < len && s[i] != '\n' {
        i += 1
      }
      continue
    }
    is_start_of_line = false
    if starts_with(s, i, "<!--") {
      i += 4
      while i < len {
        if starts_with(s, i, "-->") {
          i += 3
          break
        }
        i += 1
      }
    } else if starts_with(s, i, "{{") {
      i += 2
      if starts_with(s, i, "参|") ||
        starts_with(s, i, "參|") ||
        starts_with(s, i, "另|") {
        i += 2
        let start = i
        while i < len {
          if s[i].to_int() == '|'.to_int() {
            append_slice(buf, s, start, i)
            i = skip_template_rest(s, i, len, 1)
            break
          } else if starts_with(s, i, "}}") {
            append_slice(buf, s, start, i)
            i += 2
            break
          } else if starts_with(s, i, "{{") {
            i = skip_template_rest(s, i, len, 0)
          } else {
            i += 1
          }
        }
      } else {
        i = skip_template_rest(s, i - 2, len, 0)
      }
    } else if starts_with(s, i, "[[") {
      i += 2
      let start = i
      let mut pipe_pos = -1
      while i < len {
        if starts_with(s, i, "]]") {
          let end = i
          i += 2
          if pipe_pos != -1 {
            append_slice(buf, s, pipe_pos + 1, end)
          } else {
            append_slice(buf, s, start, end)
          }
          break
        } else if s[i].to_int() == '|'.to_int() && pipe_pos == -1 {
          pipe_pos = i
        }
        i += 1
      }
    } else {
      let code = s[i].to_int()
      let ch = code.unsafe_to_char()
      buf.write_char(ch)
      i += 1
    }
  }
  buf.to_string()
}

///|
fn skip_template_rest(
  s : String,
  start_idx : Int,
  len : Int,
  initial_depth : Int,
) -> Int {
  let mut i = start_idx
  let mut depth = initial_depth
  while i < len {
    if starts_with(s, i, "{{") {
      depth += 1
      i += 2
    } else if starts_with(s, i, "}}") {
      depth -= 1
      i += 2
      if depth == 0 {
        break
      }
    } else {
      i += 1
    }
  }
  i
}

///|
fn starts_with(s : String, idx : Int, prefix : String) -> Bool {
  let plen = prefix.length()
  if idx + plen > s.length() {
    false
  } else {
    let mut j = 0
    let mut match_found = true
    while j < plen {
      if s[idx + j] != prefix[j] {
        match_found = false
        break
      }
      j += 1
    }
    match_found
  }
}

///|
fn append_slice(sb : StringBuilder, s : String, start : Int, end : Int) -> Unit {
  let mut i = start
  while i < end {
    let c = s[i].to_int().unsafe_to_char()
    sb.write_char(c)
    i += 1
  }
}

///|
pub fn iter_cjk(s : String, f : (Char) -> Unit) -> Unit {
  let re = @regexp.compile("[\\u4E00-\\u9FFF]+") catch {
    _ => abort("Invalid regex")
  }
  let mut current = s[:]
  while current.length() > 0 {
    let res = re.execute(current)
    if res.matched() {
      let matched_view = res.get(0).unwrap()
      let str = matched_view.to_string()
      for c in str {
        f(c)
      }
      current = res.after()
    } else {
      break
    }
  }
}
