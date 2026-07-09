import gleam/dynamic
import gleam/erlang/charlist

// we need to borrow quite a few things directly from erlang, as such, I've created my own module for it
// for some reason gleam/os seems to not be an available package? So we are directly borrowing from erlang

@external(erlang, "erlang", "binary_to_atom")
fn string_to_atom(s: String) -> a

// @external(erlang, "filelib", "is_dir")
// pub fn is_directory(path: String) -> Bool

@external(erlang, "file", "list_dir")
pub fn list_directory(path: String) -> String

// take note of the name, because we later define our own find_executable to fix this
// may be false if not found
@external(erlang, "os", "find_executable")
fn erl_find_executable(name: a) -> dynamic.Dynamic

@external(erlang, "os", "getenv")
pub fn get_env() -> List(charlist.Charlist)

// gleam does not have native user input method, so we need to use from erlang
@external(erlang, "io", "get_line")
pub fn get_line(prompt: String) -> String

@external(erlang, "erlang", "list_to_binary")
fn force_string(value: a) -> String

@external(erlang, "gleam@dynamic", "from")
pub fn force_boolean(value: a) -> Bool

/// Find an executable in the user PATH
pub fn find_executable(name: String) -> Result(String, Nil) {
  //   so this is really interesting, "piping" pretty much does this, but way cleaner
  //   let name_res = name
  //   let sta_res = string_to_atom(name_res)
  //   let find_exe = erl_find_executable(sta_res)
  //   find_exe

  // dynamic.Dynamic
  let res =
    name
    |> string_to_atom
    |> erl_find_executable

  // either false or a string based on erlang
  case force_boolean(res) {
    False -> {
      Error(Nil)
    }
    _ -> {
      Ok(force_string(res))
    }
  }
  // this doesn't work because dynamic.string EXPECTS a string and returns a dynamic?
  //   dynamic.string(exe)
  // some AI recommend dynamic.from but dynamic does not have a from property

  // in typescript it will look similar to this
  // String(exe) // converts any type to string
  // but gleam does not support string(value)

  //   case dynamic.string(exe) {
  //     Ok(val) -> Ok(val)
  //     Error(_) -> Error(Nil)
  //   }
}
