app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stderr
import pf.File
import pf.OsStr
import pf.Path
import pf.Env

State := {
    pos : U32
    odometer : U32
}.{
    new = || State.{ pos: 0, odometer: 0 }

    next : State, U8 -> State
    next = |state, item| {
        waypoints = ['r', 'o', 'y', 'g', 'b', 'v']
        waypoints_len = 6
        letter = Str.from_utf8_lossy([item])
        item_pos = match waypoints.find_first_index(|i| i == item) {
            Ok(v) => v.to_u32_wrap()
            Err(_) if item == '\n' or item == '\r' => { return state }
            Err(_) => {
                dbg "invalid item: ${letter} (${item.to_str()})"
                return state
            }
        }
        distance =
            if item_pos > state.pos {
                item_pos - state.pos
            } else {
                (waypoints_len - state.pos) + item_pos
            }
        State.{ pos: item_pos, odometer: state.odometer + distance }
    }
}

Input : List(U8)

main! = |args| {
    program_name = Env.program_name!()?.to_str_try()?
    input_file =
        match args {
            [filename] => Path.from_os_str(filename)
            [..] => {
                Stderr.line!("Error: invalid command line arguments")?
                Stderr.line!("Usage: ${program_name} <filename>")?
                return Ok({})
            }
        }
    parsed = read!(input_file)?
    Stdout.line!("Part 1: ${part1(parsed).to_str()}")?
    Stdout.line!("Part 2: ${part2(parsed).to_str()}")?
    Ok({})
}

part1 : Input -> U32
part1 = |input| {
    var $state = State.new()
    for i in input {
        $state = $state.next(i)
    }
    $state.odometer
}

expect part1(['r', 'o', 'y', 'g', 'b', 'v']) == 11
expect part1(['v', 'b', 'g', 'y', 'o', 'r']) == 30
expect part1(['v', 'v', 'v', 'v', 'v', 'v']) == 35

part2 : Input -> U32
part2 = |_input| {
    0
}


read! : Path => Try(Input, _)
read! = |path|
    File.open_reader!(path)?
        .read_up_to!(4000)
