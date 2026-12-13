source /usr/share/cachyos-fish-config/cachyos-config.fish

# Generate Matugen colors manually from an image
function matugen-wallpaper
    if test (count $argv) -eq 0
        echo "Usage: matugen-wallpaper <image-path>"
        return 1
    end

    set -l mode (cat ~/.config/matugen/mode)
    matugen image --mode $mode --source-color-index 0 "$argv[1]"
end