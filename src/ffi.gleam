import gleam/erlang/charlist

@external(erlang, "os", "getenv")
pub fn get_env() -> List(charlist.Charlist)

// gleam does not have native user input method, so we need to use from erlang
@external(erlang, "io", "get_line")
pub fn get_line(prompt: String) -> String
