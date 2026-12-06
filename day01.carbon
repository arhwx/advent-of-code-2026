// Day 1: https://adventofcode.com/2026/day/1
import Core library "io";

class Entry {
  impl as Core.UnformedInit {}

  impl as Core.Copy {
    fn Op(self) -> Self {
      return {.id = self.id, .count = self.count};
    }
  }

  var id: u64;
  var count: i32;
}

alias Capacity = 1024;
alias Histogram = array(Entry, Capacity);

fn Byte(c: char) -> i32 {
  return (c as u8) as i32;
}

fn IsIdSeparator(byte: i32) -> bool {
  let ch: char = (byte as u8) as char;
  return ch == '\n' or ch == '\r' or ch == ' ' or ch == '\t';
}

fn CountId(ref entries: Histogram, ref used: i32, id: u64) -> bool {
  for (i: i32 in Core.Range(used)) {
    if (entries[i].id == id) {
      ++entries[i].count;
      return true;
    }
  }
  if (used == Capacity) {
    return false;
  }
  entries[used] = {.id = id, .count = 1};
  ++used;
  return true;
}

fn SortByFrequency(ref entries: Histogram, used: i32) {
  for (i: i32 in Core.Range(used)) {
    var entry: Entry = entries[i];
    var j: i32 = i;
    while (j > 0) {
      let prev: Entry = entries[j - 1];
      if (prev.count < entry.count or
          (prev.count == entry.count and prev.id <= entry.id)) {
        break;
      }
      entries[j] = prev;
      --j;
    }
    entries[j] = entry;
  }
}

fn Run() -> i32 {
  var entries: Histogram;
  var used: i32 = 0;
  var id: u64 = 0;
  var have_digits: bool = false;
  let zero: i32 = Byte('0');
  let nine: i32 = Byte('9');
  let eof: i32 = Core.EOF();

  while (true) {
    let byte: i32 = Core.ReadChar();
    if (byte >= zero and byte <= nine) {
      id = id * 10 + ((byte - zero) as u64);
      have_digits = true;
      continue;
    }
    if (byte != eof and not IsIdSeparator(byte)) {
      Core.PrintStr("Expected numeric IDs\n");
      return 1;
    }
    if (have_digits) {
      if (not CountId(ref entries, ref used, id)) {
        Core.PrintStr("Too many distinct IDs\n");
        return 1;
      }
      id = 0;
      have_digits = false;
    }
    if (byte == eof) {
      break;
    }
  }

  if (used < 3) {
    Core.PrintStr("Expected at least three distinct IDs\n");
    return 1;
  }
  SortByFrequency(ref entries, used);
  let most: u64 = entries[used - 1].id * entries[used - 2].id * entries[used - 3].id;
  let least: u64 = entries[0].id * entries[1].id * entries[2].id;
  let max_printable: u64 = 2_147_483_647;
  if (most > max_printable or least > max_printable) {
    Core.PrintStr("An answer exceeds the i32 range supported by Core.Print\n");
    return 1;
  }
  Core.PrintStr("Part 1: ");
  Core.Print(most as i32);
  Core.PrintStr("Part 2: ");
  Core.Print(least as i32);
  return 0;
}
