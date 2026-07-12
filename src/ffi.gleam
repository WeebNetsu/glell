// gleam does not have native user input method, so we need to use from erlang
@external(erlang, "io", "get_line")
pub fn get_line(prompt: String) -> String

// gleam does not have native user input method, so we need to use from erlang
@external(erlang, "file", "set_cwd")
pub fn cd(path: String) -> Result(Nil, String)
