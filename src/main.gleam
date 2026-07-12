import child_process
import ffi
import gleam/io
import gleam/result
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
  use _path <- result.try(
    gleamyshell.which(command)
    |> result.map_error(fn(_) {
      ExecutionFail(reason: command <> ": not found")
    }),
  )

  let assert Ok(output) =
    child_process.shell(command <> " " <> string.join(args, " "))

  Ok(ExecutionSuccess(output:))
  //   case gleamyshell.execute(path, ".", args) {
  //     Ok(gleamyshell.CommandOutput(0, res)) -> {
  //       Ok(ExecutionSuccess(output: res))
  //     }
  //     Ok(gleamyshell.CommandOutput(exit_code, output)) -> {
  //       Error(ExecutionFail(
  //         reason: "Error ("
  //         <> int.to_string(exit_code)
  //         <> "): "
  //         <> string.trim(output),
  //       ))
  //     }
  //     Error(reason) -> {
  //       Error(ExecutionFail(reason: "Fatal: " <> reason))
  //     }
  //   }
}

pub fn main() {
  case gleamyshell.os() == gleamyshell.Windows {
    True -> panic as "Windows is not supported by this shell"
    False -> io.print("$ ")
  }

  let command = string.trim(ffi.get_line(""))

  case command {
    // simply don't continue if exit is given as a command, just exit the program
    "exit" -> Nil
    // this only checks if echo is the first part of the word, then automatically appends 
    // the rest of the text in the rest variable
    "echo" <> rest -> {
      io.println(string.trim(rest))

      main()
    }
    "pwd" -> {
      case gleamyshell.cwd() {
        Ok(cwd) -> io.println(cwd)
        Error(_) -> io.println_error("Error: Could not get working directory")
      }

      main()
    }
    "cd" <> path -> {
      let cleaned_path = case string.trim(path) {
        "~" | "" -> {
          case gleamyshell.home_directory() {
            Ok(home_dir) -> home_dir
            Error(_) -> ""
          }
        }
        p -> p
      }

      case simplifile.is_directory(cleaned_path) {
        Ok(True) -> {
          case ffi.cd(cleaned_path) {
            Error(reason) -> io.print_error(reason)
            _ -> io.print("")
          }
        }
        _ -> {
          io.println_error(
            "cd: " <> cleaned_path <> ": No such file or directory",
          )
        }
      }

      main()
    }
    "type" <> rest -> {
      let cmd = string.trim(rest)

      case cmd {
        "exit" | "echo" | "type" | "pwd" | "cd" -> {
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

      case split_cmd {
        [exe, ..rest] -> {
          case run_command(exe, rest) {
            Ok(ExecutionSuccess(output)) -> {
              io.print(output)
            }
            Error(ExecutionFail(reason)) -> {
              io.println_error(reason)
            }
          }
        }
        _ -> {
          io.println_error("Error: Invalid arguments")
        }
      }

      main()
    }
  }
}
