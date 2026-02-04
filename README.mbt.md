# Classical Chinese Word Frequency Analysis

A MoonBit tool which checks the character frequency of the *Tao Te Ching* (道德經) to verify if a small set of characters covers >50% of the text.

## Usage

### Coverage Analysis
Checks 50% coverage hypothesis and comparison with Confucian essential characters.

```bash
moon run cmd/coverage
# OR analyze specific file
moon run cmd/coverage -- texts/taoteching.wikitext
```

### Frequency List
Lists the most frequent characters.

```bash
moon run cmd/frequency
```

## Data Source
The default text provided is `texts/taoteching.wikitext`.
**Source**: Wikisource. [老子 (匯校版)](https://zh.wikisource.org/wiki/老子_(匯校版))