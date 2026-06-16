import gleam/io
import gleam/string

// gleam does not have native user input method, so we need to use from erlang
@external(erlang, "io", "get_line")
fn get_line(prompt: String) -> String

pub fn main() {
  // TODO: Uncomment the code below to pass the first stage
  io.print("$ ")

  let command = string.trim(get_line(""))

  io.println(command <> ": command not found")

  // so instead of a while loop, we simply do a recursion call
  main()
}
