app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stderr
import pf.File
import pf.OsStr
import pf.Path
import pf.Env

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
    parsed = parse_input!(input_file)
    Stdout.line!(Str.inspect(parsed))
}


parse_line : Str -> List(Str)
parse_line = |line|
    Str.split_on(line, " ")


help_parse_input! : File.Reader, (Str -> a), List(a) => Try(List(a), _)
help_parse_input! = |input, line_parser, lines|
    match input.read_line!() {
        Err(EndOfInput) => Ok(lines)
        Err(err) => Err(err)
        Ok(line) => help_parse_input!(input, line_parser, lines.append(line_parser(line)))
    }

parse_input! : Path => Try(List(List(Str)), _)
parse_input! = |path|
    help_parse_input!(File.open_reader!(path)?, parse_line, [])
