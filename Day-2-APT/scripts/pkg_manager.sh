#!/bin/bash

REPORT="../reports/pkg_report.txt"
ACTION="info"

while getopts "r:RP" opt; do
    case "$opt" in
        r) REPORT="$OPTARG" ;;
        R) ACTION="remove" ;;
        P) ACTION="purge" ;;
        *) echo "Invalid option"; exit 1 ;;
    esac
done

shift $((OPTIND - 1))

if [ $# -eq 0 ]; then
    set -- tree
fi

mkdir -p "$(dirname "$REPORT")"

{
    echo "PACKAGE MANAGEMENT REPORT"
    echo "Date: $(date)"
    echo "=============================="
} > "$REPORT"

ERRORS=0

for pkg in "$@"; do
    echo
    echo "Processing package: $pkg"

    if [[ ! "$pkg" =~ ^[a-z0-9][a-z0-9+.-]+$ ]]; then
        echo "Invalid package name: $pkg"
        echo "ERROR: Invalid package name: $pkg" >> "$REPORT"
        ERRORS=1
        continue
    fi

    if ! apt-cache show "$pkg" >/dev/null 2>&1; then
        echo "Package unavailable: $pkg"
        echo "ERROR: Package unavailable: $pkg" >> "$REPORT"
        ERRORS=1
        continue
    fi

    echo "Package: $pkg" >> "$REPORT"
    apt policy "$pkg" >> "$REPORT"

    if dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed"; then
        echo "Installed: Yes"

        echo "Executable files:" >> "$REPORT"
        while IFS= read -r file; do
            if [[ -f "$file" && -x "$file" ]]; then
                echo "$file" >> "$REPORT"
                dpkg -S "$file" >> "$REPORT" 2>/dev/null
            fi
        done < <(dpkg -L "$pkg" 2>/dev/null)
    else
        echo "Installed: No"
    fi

    if [[ "$ACTION" == "remove" || "$ACTION" == "purge" ]]; then
        read -r -p "Confirm $ACTION of $pkg? (y/n): " answer

        if [[ "$answer" == "y" || "$answer" == "Y" ]]; then
            if [[ "$ACTION" == "remove" ]]; then
                sudo apt remove "$pkg"
            else
                sudo apt purge "$pkg"
            fi
        else
            echo "Action cancelled for $pkg"
        fi
    fi

    echo "------------------------------" >> "$REPORT"
done

echo
echo "Report saved to: $REPORT"

if [[ $ERRORS -ne 0 ]]; then
    echo "Some packages had errors."
    exit 1
fi
