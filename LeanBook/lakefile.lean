import Lake
open Lake DSL

package "LeanBook" where
  version := v!"0.1.0"

lean_lib Basic where
  srcDir := ".."

@[default_target]
lean_lib «LeanBook»
