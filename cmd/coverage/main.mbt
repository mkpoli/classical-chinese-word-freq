///|
fn main {
  let args = @sys.get_cli_args()
  let filename = if args.length() > 1 { args[1] } else { "taoteching.wikitext" }
  let path = "texts/\{filename}"
  println("Analyzing: \{path}")
  try {
    let content = @fs.read_file_to_string(path)
    let cleaned = @analysis.clean_text(content)
    println("Cleaned length: \{cleaned.length()}")
    let stats = @analysis.compute_stats(cleaned)
    @analysis.report_coverage(stats)
  } catch {
    e => println("Error reading file: \{e}")
  }
}
