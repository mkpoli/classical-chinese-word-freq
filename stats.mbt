///|
pub struct Stats {
  total_chars : Int
  counts : Map[Char, Int]
  sorted_freqs : Array[(Char, Int)]
}

///|
pub fn compute_stats(cleaned : String) -> Stats {
  let counts : Map[Char, Int] = {}
  let mut total_chars = 0
  for c in cleaned {
    if is_cjk(c) {
      let count = match counts.get(c) {
        Some(v) => v
        None => 0
      }
      counts[c] = count + 1
      total_chars += 1
    }
  }
  let freqs : Array[(Char, Int)] = []
  for c, count in counts {
    freqs.push((c, count))
  }
  freqs.sort_by(fn(a, b) { b.1 - a.1 })
  { total_chars, counts, sorted_freqs: freqs }
}

///|
pub fn report_coverage(stats : Stats) -> Unit {
  let total_chars = stats.total_chars
  let freqs = stats.sorted_freqs
  println("Total CJK characters (cleaned): \{total_chars}")
  let threshold = total_chars / 2
  let mut current_sum = 0
  let mut char_count = 0
  let essential_chars = []
  for pair in freqs {
    let (c, count) = pair
    current_sum += count
    essential_chars.push(c)
    char_count += 1
    if current_sum > threshold {
      break
    }
  }
  println("Number of characters to reach 50%: \{char_count}")
  println(
    "Percentage: \{(current_sum.to_double() / total_chars.to_double() * 100.0)}%",
  )
  println("Essential characters:")
  let sb = StringBuilder::new()
  for i, c in essential_chars {
    if i > 0 && i % 20 == 0 {
      sb.write_char('\n')
    }
    sb.write_string("\{c} ")
  }
  println(sb.to_string())

  // Confucian 60 essential characters
  let confucian_chars = "之也而以於于者所其矣乎哉與焉則若如不無未非曰言謂為行有知見聞學思問告答使仁義禮智信德道天命性心君子小人善惡大小中正父臣友民"
  let confucian_set : Map[Char, Bool] = {}
  for c in confucian_chars {
    confucian_set[c] = true
  }
  let mut confucian_hit_count = 0
  for c, count in stats.counts {
    if confucian_set.contains(c) {
      confucian_hit_count += count
    }
  }

  // Report Confucian coverage
  println("\nCoverage by Confucian 60 essential characters:")
  println("Hit Count: \{confucian_hit_count}")
  println(
    "Percentage: \{(confucian_hit_count.to_double() / total_chars.to_double() * 100.0)}%",
  )
}

///|
pub fn analyze(content : String) -> Unit {
  let cleaned = clean_text(content)
  println("Cleaned length: \{cleaned.length()}")
  let stats = compute_stats(cleaned)
  report_coverage(stats)
  print_top_frequencies(stats.sorted_freqs, 100, 20)
}

///|
pub fn print_top_frequencies(
  freqs : Array[(Char, Int)],
  limit : Int,
  page_size : Int,
) -> Unit {
  println("\nTop \{limit} Most Frequent Characters (Paged):")
  let mut i = 0
  let mut page = 1
  while i < limit && i < freqs.length() {
    println("\n--- Page \{page} ---")
    println("Rank\tChar\tCount")
    println("----\t----\t-----")
    let end = min(i + page_size, limit)
    // Adjust end if larger than freq length
    let actual_end = min(end, freqs.length())
    while i < actual_end {
      let (c, count) = freqs[i]
      println("\{i + 1}\t\{c}\t\{count}")
      i += 1
    }
    page += 1
  }
}

///|
fn min(a : Int, b : Int) -> Int {
  if a < b {
    a
  } else {
    b
  }
}
