app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stderr
import pf.File
import pf.OsStr
import pf.Path
import pf.Env

Counter(a) := {
    data : Dict(U32, U32)
}.{
    new = || Counter.{ data: Dict.empty() }

    add : Counter, U32 -> Counter
    add = |counter, item| {
        new_data = counter.data.update(item, |value| {
            match value {
                Ok(count) => Ok(count + 1)
                Err(Missing) => Ok(1)
            }
        })
        Counter.{ data: new_data }
    }
}

Input : U32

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
    parsed = parse_input!(input_file)?
    var $counter = Counter.new()
    for num in parsed {
        $counter = $counter.add(num)
    }
    Stdout.line!(Str.inspect($counter))?
    Stdout.line!("Part 1: ${part1($counter).to_str()}")?
    Stdout.line!("Part 2: ${part2($counter).to_str()}")?
    Ok({})
}

part1 : Counter -> U32
part1 = |counter| {
    most_common = counter.data
        .to_list()
        .sort_by(|(_num, count)| count)
        .take_last(3)

    most_common
        .map(|(num, _count)| num)
        .fold(1, |accum, item| accum * item)
}

part2 : Counter -> U32
part2 = |counter| {
    least_common = counter.data
        .to_list()
        .sort_by(|(_num, count)| count)
        .take_first(3)

    least_common
        .map(|(num, _count)| num)
        .fold(1, |accum, item| accum * item)
}


parse_line : Str -> Try(Input, _)
parse_line = |line|
    U32.from_str(line)

help_parse_input! : List(Input), File.Reader, (Str -> Try(Input, _)) => Try(List(Input), _)
help_parse_input! = |lines, reader, line_parser|
    match reader.read_line!() {
        Err(EndOfInput) => Ok(lines)
        Err(err) => Err(err)
        Ok(line) =>
            line_parser(line)?
            |> lines.append()
            |> help_parse_input!(reader, line_parser)
    }

parse_input! : Path => Try(List(Input), _)
parse_input! = |path|
    help_parse_input!([], File.open_reader!(path)?, parse_line)
