#!/bin/bash

# Colors
BLUE='\033[1;34m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RED='\033[1;31m'
NC='\033[0m'

clear

echo -e "${BLUE}"
echo "====================================================="
echo "              UNIVERSAL LINUX FINDER"
echo "====================================================="
echo -e "${NC}"
echo -e "${YELLOW}Fill only what you know. Leave everything else blank.${NC}"
echo

echo -e "${GREEN}━━━━━━━━━━ Basic Information ━━━━━━━━━━${NC}"

read -p " Name keyword                  : " NAME
read -p " Type [file/folder/both]       : " TYPE
read -p " File extension                : " EXT
read -p " Content keyword               : " CONTENT

echo
echo -e "${GREEN}━━━━━━━━━━ Advanced Filters ━━━━━━━━━━${NC}"

read -p " Approximate size (>1M,<500k)  : " SIZE
read -p " Modified in last days         : " DAYS
read -p " Owner username                : " OWNER
read -p " Permission (755,644,etc.)     : " PERM
read -p " Hidden files only? (y/n)      : " HIDDEN

echo
echo -e "${GREEN}━━━━━━━━━━ Search Settings ━━━━━━━━━━${NC}"

read -p " Search location [/]           : " LOCATION
read -p " Maximum depth                 : " DEPTH
read -p " Follow symbolic links? (y/n)  : " LINKS

echo

# Defaults
[ -z "$LOCATION" ] && LOCATION="/"

CMD="find"

# Follow symbolic links
if [[ "$LINKS" =~ ^[Yy]$ ]]; then
    CMD="$CMD -L"
fi

CMD="$CMD \"$LOCATION\""

# Maximum depth
if [ -n "$DEPTH" ]; then
    CMD="$CMD -maxdepth $DEPTH"
fi

# Type
case "$TYPE" in
    file|File)
        CMD="$CMD -type f"
        ;;
    folder|Folder|directory)
        CMD="$CMD -type d"
        ;;
esac

# Name
if [ -n "$NAME" ]; then
    CMD="$CMD -iname '*$NAME*'"
fi

# Extension
if [ -n "$EXT" ]; then
    CMD="$CMD -iname '*.$EXT'"
fi

# Size
if [ -n "$SIZE" ]; then
    CMD="$CMD -size $SIZE"
fi

# Modified days
if [ -n "$DAYS" ]; then
    CMD="$CMD -mtime -$DAYS"
fi

# Owner
if [ -n "$OWNER" ]; then
    CMD="$CMD -user $OWNER"
fi

# Permissions
if [ -n "$PERM" ]; then
    CMD="$CMD -perm $PERM"
fi

# Hidden files
if [[ "$HIDDEN" =~ ^[Yy]$ ]]; then
    CMD="$CMD -name '.*'"
fi

echo -e "${BLUE}=====================================================${NC}"
echo -e "${YELLOW}Searching... Please wait.${NC}"
echo -e "${BLUE}=====================================================${NC}"

eval "$CMD" 2>/dev/null > /tmp/linuxfinder_results.txt

echo

# Search file contents if requested
if [ -n "$CONTENT" ]; then
    while IFS= read -r FILE
    do
        if [ -f "$FILE" ]; then
            grep -qi "$CONTENT" "$FILE" 2>/dev/null && echo "$FILE"
        fi
    done < /tmp/linuxfinder_results.txt
else
    cat /tmp/linuxfinder_results.txt
fi

COUNT=$(wc -l < /tmp/linuxfinder_results.txt)

echo
echo -e "${GREEN}=====================================================${NC}"
echo -e "${GREEN}Search completed.${NC}"
echo -e "${GREEN}Total matches found: $COUNT${NC}"
echo -e "${GREEN}=====================================================${NC}"

rm -f /tmp/linuxfinder_results.txt
