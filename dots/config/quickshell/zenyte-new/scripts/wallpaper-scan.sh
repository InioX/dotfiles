#!/usr/bin/env bash
dir="$1"
cache="$2"
mkdir -p "$cache"

mk() {
    magick "$1[0]" -auto-orient -thumbnail '384x216^' -gravity center -extent 384x216 -quality 82 "$2"
}

find -L "$dir" -type f -print0 | sort -z | while IFS= read -r -d '' f; do
    case "${f,,}" in
        *.png|*.jpg|*.jpeg|*.webp|*.avif|*.bmp|*.gif|*.tif|*.tiff) ;;
        *) continue ;;
    esac

    h=$(printf '%s' "$f" | md5sum | cut -d' ' -f1)
    t="$cache/$h.jpg"

    if [ ! -s "$t" ] || [ "$f" -nt "$t" ]; then
        tmp="$cache/$h.$$.part.jpg"
        mk "$f" "$tmp" 2>/dev/null && mv "$tmp" "$t" || { rm -f "$tmp"; continue; }
    fi

    printf '%s\t%s\n' "$h" "$f"
done
