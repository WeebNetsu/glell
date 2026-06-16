import gleam/io
import gleam/string

// gleam does not have native user input method, so we need to use from erlang
@external(erlang, "io", "get_line")
fn get_line(prompt: String) -> String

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
    _ -> {
      // fallback error message and program continuation
      io.println(command <> ": command not found")

      // so instead of a while loop, we simply do a recursion call
      main()
    }
  }
}
