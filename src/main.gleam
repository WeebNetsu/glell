import gleam/io
import gleam/list
import gleam/string

// gleam does not have native user input method, so we need to use from erlang
@external(erlang, "io", "get_line")
fn get_line(prompt: String) -> String

const shell_builtins = ["exit", "echo", "type"]

pub fn main() {
  io.print("$ ")

  let command = string.trim(get_line(""))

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

      case list.contains(shell_builtins, cmd) {
        True -> {
          io.println(cmd <> " is a shell builtin")
        }
        _ -> {
          io.println(cmd <> ": not found")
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
