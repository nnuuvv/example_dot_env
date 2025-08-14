import filepath
import gleam/io
import gleam/list
import gleam/pair
import gleam/result
import gleam/string
import simplifile
import splitter

pub fn main() -> Nil {
  run_dir("./")
  Nil
}

fn run_dir(path: String) {
  let contents = simplifile.read_directory(path)

  case contents {
    Error(_) -> Nil
    Ok(contents) -> {
      list.map(contents, fn(item) {
        let path = filepath.join(path, item)
        case simplifile.is_directory(path) {
          Ok(True) -> run_dir(path)
          Ok(False) -> run_non_dir(path)
          _ -> Nil
        }
      })
      Nil
    }
  }
}

fn run_non_dir(path: String) {
  case simplifile.is_file(path) {
    Ok(True) -> {
      let filename = filepath.base_name(path)
      case filename {
        ".env" -> {
          let _ = write_example_dot_env(path)
          Nil
        }
        _ -> Nil
      }
    }
    _ -> Nil
  }
}

fn write_example_dot_env(path: String) {
  let split = splitter.new(["="])

  let target_path =
    filepath.directory_name(path)
    |> filepath.join("example.env")

  let _ = case simplifile.is_file(target_path) {
    Ok(True) -> simplifile.delete(target_path)
    _ -> Ok(Nil)
  }

  use content <- result.try(simplifile.read(path))

  content
  |> string.split("\n")
  |> list.map(fn(line) {
    let #(split, by, _) = splitter.split(split, line)
    split <> by
  })
  |> list.reduce(fn(x, y) { x <> "\n" <> y })
  |> result.replace_error(simplifile.Unknown("reduce failed"))
  |> result.try(simplifile.write(target_path, _))
}
