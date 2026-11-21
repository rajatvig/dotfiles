_:

{
  # ============================================================================
  # EditorConfig - Fallback Editor Settings
  # ============================================================================
  # Written to ~/.editorconfig (with `root = true` added by the module), so it
  # applies to any project without its own .editorconfig. Sections are emitted
  # in alphabetical order, which keeps "*" ahead of the overrides below.

  editorconfig = {
    enable = true;

    settings = {
      # Unix-style newlines with a newline ending every file
      "*" = {
        end_of_line = "lf";
        insert_final_newline = true;
        indent_style = "space";
        indent_size = 2;
        trim_trailing_whitespace = true;
        charset = "utf-8";
      };

      "*.py".indent_size = 4;

      "Makefile".indent_style = "tab";
      "Makefile.in".indent_style = "tab";
    };
  };
}
