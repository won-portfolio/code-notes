#!/bin/bash

# =============================================
#  code-notes.sh — A command & note tracker
#  #  Description: Save, search, and manage coding
#               notes and Linux commands from the terminal.
# =============================================

NOTES_FILE="$HOME/.code_notes.txt"

# Create the notes file if it doesn't exist
if [ ! -f "$NOTES_FILE" ]; then
    touch "$NOTES_FILE"
fi

# ---- Color added for output -----
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color (reset)

# ---- user help menu ------
show_help() {
    echo -e "${CYAN}"
    echo "========================================="
    echo "   code-notes — Command & Notes"
    echo "=========================================${NC}"
    echo ""
    echo "Usage: ./notes.sh [option]"
    echo ""
    echo -e "  ${GREEN}add${NC}           Add a new note or command"
    echo -e "  ${GREEN}list${NC}          List all saved notes"
    echo -e "  ${GREEN}search${NC}        Search notes by keyword"
    echo -e "  ${GREEN}delete${NC}        Delete a note by number"
    echo -e "  ${GREEN}clear${NC}         Delete ALL notes (asks for confirmation)"
    echo -e "  ${GREEN}help${NC}          Show this help message"
    echo ""
}

# ---- Add notes ----
add_note() {
    echo -e "${CYAN}Enter a tag/category (e.g. bash, git, python):${NC}"
    read -r tag

    echo -e "${CYAN}Enter notes or command:${NC}"
    read -r note

    if [ -z "$tag" ] || [ -z "$note" ]; then
        echo -e "${RED}Error: Tag and note cannot be empty.${NC}"
        exit 1
    fi

    timestamp=$(date "+%Y-%m-%d %H:%M")
    echo "[$timestamp] [${tag}] ${note}" >> "$NOTES_FILE"
    echo -e "${GREEN}✔ Note saved!${NC}"
}

# ---- saved notes ----
list_notes() {
    if [ ! -s "$NOTES_FILE" ]; then
        echo -e "${YELLOW}No notes saved yet. Use './notes.sh add' to add one!${NC}"
        exit 0
    fi

    echo -e "${CYAN}"
    echo "========================================="
    echo "          Saved Notes"
    echo "=========================================${NC}"

    line_num=1
    while IFS= read -r line; do
        echo -e "  ${YELLOW}${line_num}.${NC} ${line}"
        ((line_num++))
    done < "$NOTES_FILE"

    echo ""
}

# ---- Search notes via keyword ----
search_notes() {
    echo -e "${CYAN}Enter keyword to search for:${NC}"
    read -r keyword

    if [ -z "$keyword" ]; then
        echo -e "${RED}Error: Please enter a keyword.${NC}"
        exit 1
    fi

    results=$(grep -i "$keyword" "$NOTES_FILE")

    if [ -z "$results" ]; then
        echo -e "${YELLOW}No notes found matching '${keyword}'.${NC}"
    else
        echo -e "${CYAN}"
        echo "========================================="
        echo "   Results for: '$keyword'"
        echo "=========================================${NC}"
        echo "$results" | while IFS= read -r line; do
            # Highlight the keyword in the result
            echo -e "  $(echo "$line" | sed "s/$keyword/${GREEN}&${NC}/gI")"
        done
        echo ""
    fi
}

# ---- Delete a note by line number ----
delete_note() {
    if [ ! -s "$NOTES_FILE" ]; then
        echo -e "${YELLOW}No notes to delete.${NC}"
        exit 0
    fi

    list_notes

    echo -e "${CYAN}Enter the number of the note to delete:${NC}"
    read -r num

    total=$(wc -l < "$NOTES_FILE")

    if ! [[ "$num" =~ ^[0-9]+$ ]] || [ "$num" -lt 1 ] || [ "$num" -gt "$total" ]; then
        echo -e "${RED}Invalid number. Please enter a number between 1 and ${total}.${NC}"
        exit 1
    fi

    deleted=$(sed -n "${num}p" "$NOTES_FILE")
    sed -i "${num}d" "$NOTES_FILE"
    echo -e "${GREEN}✔ Deleted:${NC} ${deleted}"
}

# ---- Clear all notes ----
clear_notes() {
    echo -e "${RED}Confirm to delete ALL notes? (yes/no):${NC}"
    read -r confirm
    if [ "$confirm" == "yes" ]; then
        > "$NOTES_FILE"
        echo -e "${GREEN}✔ All notes cleared.${NC}"
    else
        echo "Cancelled."
    fi
}

# ---- Main: Route to the right command ----
case "$1" in
    add)     add_note ;;
    list)    list_notes ;;
    search)  search_notes ;;
    delete)  delete_note ;;
    clear)   clear_notes ;;
    help|"") show_help ;;
    *)
        echo -e "${RED}Unknown option: $1${NC}"
        show_help
        ;;
esac
