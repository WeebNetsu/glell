import ffi
import gleam/erlang/charlist
import gleam/io
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import simplifile

type ShellErrors {
  CouldNotFindPathError
  CouldNotListDirError
  NoCommandFoundError
  CouldNotGetFileType
}

fn find_command_in_path(
  path: String,
  command: String,
) -> Result(Bool, ShellErrors) {
  use val <- result.try(
    simplifile.read_directory(path)
    |> result.map_error(fn(_) { CouldNotListDirError }),
  )

  case list.find(val, fn(it) { it == command }) {
    Ok(_) -> Ok(True)
    Error(_) -> Ok(False)
  }
}

fn check_file_is_executable(exe_path: String) -> Result(Bool, ShellErrors) {
  use info <- result.try(
    simplifile.file_info(exe_path)
    |> result.map_error(fn(_) { CouldNotGetFileType }),
  )

  let file_perms = simplifile.file_info_permissions(info)

  Ok(set.contains(file_perms.user, simplifile.Execute))
}

fn get_command_path(command: String) -> Result(String, ShellErrors) {
  use path <- result.try(
    list.find(ffi.get_env(), fn(env_item) {
      let item = charlist.to_string(env_item)

      case string.split(item, "=") {
        [key, ..] -> key == "PATH"
        _ -> False
      }
    })
    |> result.map_error(fn(_) { CouldNotFindPathError }),
  )

  let paths =
    string.split(string.replace(charlist.to_string(path), "PATH=", ""), ":")

  list.find(paths, fn(path_item) {
    case simplifile.is_directory(path_item) {
      Ok(True) -> {
        case find_command_in_path(path_item, command) {
          Ok(found) -> {
            case found {
              True -> {
                case check_file_is_executable(path_item <> "/" <> command) {
                  Ok(True) -> True
                  _ -> False
                }
              }
              False -> False
            }
          }
          Error(_) -> False
        }
      }
      _ -> False
    }
  })
  |> result.map_error(fn(_) { NoCommandFoundError })
}

pub fn main() {
  io.print("$ ")

  let command = string.trim(ffi.get_line(""))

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
          case get_command_path(command) {
            Ok(path) -> {
              io.println(cmd <> " is " <> path <> "/" <> command)
            }
            Error(_) -> io.println(cmd <> ": not found")
          }
        }
      }

      main()
    }
    _ -> {
      // fallback error message and program continuation
      io.println(command <> ": command not found")

      // so instead of a while loop, we simply do a recursion call
      main()
    }
  }
}
