function _colorize -d "Colorize command output via grc"
    # See: $HOMEBREW_PREFIX/etc/grc.bashrc
    grc -es --colour=auto $argv
end
