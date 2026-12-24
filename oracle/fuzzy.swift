// Fuzzy oracle. match() is ../../MarkEditMac/Modules/Sources/QuickSearchCore/FuzzyMatcher.swift with only the
// SPEC changes: ASCII case folding, one element = one Unicode scalar, byte ranges, every scalar >= 0x80 is a letter,
// matchFileStem false. Cancellation checks are gone.
//   fuzzy QUERY FILE        SPEC output
//   fuzzy --batch           stdin: repeated [u32le len, query][u32le len, text]; stdout: repeated [u32le len, output]
//   Build: swiftc -O fuzzy.swift -o fuzzy
import Foundation

struct Range { var location: Int; var length: Int; var end: Int { location + length } }
struct Match { let rank: Int; let penalty: Int; let ranges: [Range] }

@inline(__always) func fold(_ c: UInt32) -> UInt32 { c >= 65 && c <= 90 ? c + 32 : c }
@inline(__always) func isWord(_ c: UInt32) -> Bool {
  c >= 0x80 || (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122)
}

func match(_ needle: [UInt32], _ text: [UInt8]) -> Match? {
  guard !needle.isEmpty else { return Match(rank: 0, penalty: 0, ranges: []) }
  var characters: [UInt32] = []
  var ranges: [Range] = []
  var offset = 0
  for scalar in String(decoding: text, as: UTF8.self).unicodeScalars {
    let length = UTF8.width(scalar)
    characters.append(fold(scalar.value))
    ranges.append(Range(location: offset, length: length))
    offset += length
  }

  let isExact = needle == characters
  var indices = Array(repeating: 0, count: needle.count)
  var best: Match?

  for start in characters.indices {
    guard characters[start] == needle[0] else { continue }
    indices[0] = start

    for position in needle.indices.dropFirst() {
      var index = max(indices[position], indices[position - 1] + 1)
      while index < characters.count, characters[index] != needle[position] { index += 1 }
      guard index < characters.count else { return best }
      indices[position] = index
    }

    let gaps = indices[needle.count - 1] - start + 1 - needle.count
    let rank: Int
    if isExact { rank = 0 } else if gaps == 0 && start == 0 { rank = 1 } else if gaps == 0 { rank = 2 } else { rank = 3 }

    let boundaries = indices.filter { $0 == 0 || !isWord(characters[$0 - 1]) }.count
    let boundaryBonus = rank == 3 ? 20 : 1
    let startPenalty = rank == 3 ? start * 10 : start
    let penalty = gaps * 10 + startPenalty - boundaries * boundaryBonus
    if let best, best.rank < rank || best.rank == rank && best.penalty <= penalty { continue }

    var highlights: [Range] = []
    for index in indices {
      let range = ranges[index]
      if let previous = highlights.last, previous.end >= range.location {
        let end = max(previous.end, range.end), location = min(previous.location, range.location)
        highlights[highlights.count - 1] = Range(location: location, length: end - location)
      } else {
        highlights.append(range)
      }
    }
    best = Match(rank: rank, penalty: penalty, ranges: highlights)
  }
  return best
}

func normalize(_ bytes: [UInt8]) -> [UInt8] {
  var out: [UInt8] = []
  out.reserveCapacity(bytes.count)
  var i = 0
  while i < bytes.count {
    if bytes[i] == 13 {
      out.append(10)
      if i + 1 < bytes.count, bytes[i + 1] == 10 { i += 1 }
    } else {
      out.append(bytes[i])
    }
    i += 1
  }
  return out
}

func run(_ query: [UInt8], _ raw: [UInt8]) -> String {
  let needle = String(decoding: query, as: UTF8.self).unicodeScalars.map { fold($0.value) }
  if needle.isEmpty { return "" }
  let text = normalize(raw)
  var out = "", number = 0, at = 0
  while at < text.count { // a final empty line does not count
    number += 1
    let end = text[at...].firstIndex(of: 10) ?? text.count
    if let m = match(needle, Array(text[at..<end])) {
      out += "\(number)\t\(m.rank)\t\(m.penalty)\t" + m.ranges.map { "\($0.location)-\($0.end)" }.joined(separator: ",") + "\n"
    }
    at = end + 1
  }
  return out
}

func readExactly(_ count: Int) -> [UInt8]? {
  var buffer = [UInt8](repeating: 0, count: count), got = 0
  while got < count {
    let n = buffer.withUnsafeMutableBytes { read(0, $0.baseAddress! + got, count - got) }
    if n <= 0 { return nil }
    got += n
  }
  return buffer
}
func readFrame() -> [UInt8]? {
  guard let h = readExactly(4) else { return nil }
  let n = Int(h[0]) | Int(h[1]) << 8 | Int(h[2]) << 16 | Int(h[3]) << 24
  return n == 0 ? [] : readExactly(n)
}
func fail(_ message: String) -> Never {
  FileHandle.standardError.write(Data((message + "\n").utf8))
  exit(2)
}

let args = CommandLine.arguments
if args.count == 2, args[1] == "--batch" {
  while let query = readFrame(), let text = readFrame() {
    let out = Data(run(query, text).utf8)
    var n = UInt32(out.count).littleEndian
    FileHandle.standardOutput.write(Data(bytes: &n, count: 4) + out)
  }
} else if args.count == 3 {
  guard let data = FileManager.default.contents(atPath: args[2]) else { fail("fuzzy: cannot read \(args[2])") }
  guard String(data: data, encoding: .utf8) != nil else { fail("fuzzy: invalid UTF-8") }
  FileHandle.standardOutput.write(Data(run(Array(args[1].utf8), [UInt8](data)).utf8))
} else {
  fail("usage: fuzzy QUERY FILE | fuzzy --batch")
}
