import ffi
import gleam/erlang/charlist
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import gleamyshell
import simplifile

type ShellErrors {
  ExecutionFail(reason: String)
}

type ShellExecutions {
  ExecutionSuccess(output: String)
}

fn run_command(
  command: String,
  args: List(String),
) -> Result(ShellExecutions, ShellErrors) {
  echo "running " <> command <> " with"
  echo args

  use path <- result.try(
    gleamyshell.which(command)
    |> result.map_error(fn(_) {
      ExecutionFail(reason: command <> ": not found")
    }),
  )

  case gleamyshell.execute(path, ".", args) {
    Ok(gleamyshell.CommandOutput(0, res)) -> {
      Ok(ExecutionSuccess(output: res))
    }
    Ok(gleamyshell.CommandOutput(exit_code, output)) -> {
      Error(ExecutionFail(
        reason: "Error ("
        <> int.to_string(exit_code)
        <> "): "
        <> string.trim(output),
      ))
    }
    Error(reason) -> {
      Error(ExecutionFail(reason: "Fatal: " <> reason))
    }
  }
}

pub fn main() {
  case gleamyshell.os() == gleamyshell.Windows {
    True -> panic as "Windows is not supported by this shell"
    False -> io.print("$ ")
  }

  let command = string.trim(ffi.get_line(""))

  echo "command: " <> command

  // gleam doesn't have if statements, instead it uses case
  case command {
    // simply don't continue if exit is given as a command, just exit the program
    "exit" -> Nil
    // this only checks if echo is the first part of the word, then automatically appends 
    // the rest of the text in the rest variable
    "echo" <> rest -> {
      io.println(string.trim(rest))

      main()
    }
    "type" <> rest -> {
      let cmd = string.trim(rest)

      case cmd {
        "exit" | "echo" | "type" -> {
          io.println(cmd <> " is a shell builtin")
        }
        command -> {
          case gleamyshell.which(command) {
            Ok(path) -> {
              io.println(cmd <> " is " <> path)
            }
            Error(_) -> io.println(cmd <> ": not found")
          }
        }
      }

      main()
    }
    cmd -> {
      let split_cmd = string.split(cmd, " ")

      echo "split command: "
      echo split_cmd

      case split_cmd {
        [exe, ..rest] -> {
          case run_command(exe, rest) {
            Ok(ExecutionSuccess(output)) -> {
              echo "output " <> output
              io.print(output)
            }
            Error(ExecutionFail(reason)) -> {
              echo "reason " <> reason
              io.println_error(reason)
            }
          }
        }
        _ -> {
          io.println_error("Error: Invalid arguments")
        }
      }

      echo "end of " <> cmd
      // so instead of a while loop, we simply do a recursion call
      main()
    }
  }
}
