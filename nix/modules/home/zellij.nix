{ ... }:

{
  # ============================================================================
  # Zellij - Modern Terminal Workspace
  # ============================================================================

  programs.zellij = {
    enable = true;

    settings = {
      # UI Configuration
      theme = "catppuccin-mocha";
      default_mode = "normal";
      default_shell = "fish";

      # Behavior
      simplified_ui = false;
      mouse_mode = true;
      pane_frames = true;
      auto_layout = true;

      # Session management
      mirror_session = false;
      on_force_close = "detach";
      session_serialization = true;
      serialize_pane_viewport = false;

      # Display
      show_startup_tips = false;
      styled_underlines = true;

      # Performance
      scroll_buffer_size = 10000;
      serialization_interval = 10000;

      # Keyboard support
      support_kitty_keyboard_protocol = true;
    };
  };
}
