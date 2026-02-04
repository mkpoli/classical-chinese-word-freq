///|
fn main {
  let args = @sys.get_cli_args()
  let filename = if args.length() > 1 { args[1] } else { "taoteching.wikitext" }
  let path = "texts/\{filename}"
  println("Analyzing: \{path}")
  try {
    let content = @fs.read_file_to_string(path)
    let cleaned = @analysis.clean_text(content)
    let stats = @analysis.compute_stats(cleaned)
    @analysis.print_top_frequencies(stats.sorted_freqs, 100, 25)
  } catch {
    e => println("Error reading file: \{e}")
  }
}
