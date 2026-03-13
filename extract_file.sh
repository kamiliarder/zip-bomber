#!/bin/bash

# Script to recursively detect file type and extract until non-compressed file is found
# Tracks extracted files and removes them after 10 extractions

declare -a EXTRACTED_FILES
EXTRACTION_COUNT=0
MAX_EXTRACTIONS=10

extract_file() {
    local FILE="$1"
    
    if [ ! -f "$FILE" ]; then
        echo "Error: File '$FILE' not found"
        return 1
    fi
    
    # Detect file type using 'file' command
    FILETYPE=$(file -b "$FILE")
    echo "Processing: $FILE"
    echo "Detected file type: $FILETYPE"
    
    # Check if it's a compressed file type
    case "$FILETYPE" in
        *"Zip archive"*)
            echo "Extracting with unzip..."
            unzip -q "$FILE"
            EXTRACTED=$(unzip -Z1 "$FILE" | head -1)
            EXTRACTION_COUNT=$((EXTRACTION_COUNT + 1))
            EXTRACTED_FILES+=("$FILE")
            ;;
        *"gzip compressed"*)
            echo "Extracting with gunzip..."
            EXTRACTED="${FILE%.gz}"
            gunzip -k "$FILE"
            EXTRACTION_COUNT=$((EXTRACTION_COUNT + 1))
            EXTRACTED_FILES+=("$FILE")
            ;;
        *"bzip2 compressed"*)
            echo "Extracting with bunzip2..."
            EXTRACTED="${FILE%.bz2}"
            bunzip2 -k "$FILE"
            EXTRACTION_COUNT=$((EXTRACTION_COUNT + 1))
            EXTRACTED_FILES+=("$FILE")
            ;;
        *"XZ compressed"*)
            echo "Extracting with unxz..."
            EXTRACTED="${FILE%.xz}"
            unxz -k "$FILE"
            EXTRACTION_COUNT=$((EXTRACTION_COUNT + 1))
            EXTRACTED_FILES+=("$FILE")
            ;;
        *"POSIX tar archive"*|*"tar archive"*)
            echo "Extracting with tar..."
            tar -xf "$FILE"
            EXTRACTED=$(tar -tf "$FILE" | head -1)
            EXTRACTION_COUNT=$((EXTRACTION_COUNT + 1))
            EXTRACTED_FILES+=("$FILE")
            ;;
        *"gzip compressed data"*".tar"*|*"tar.gz"*)
            echo "Extracting tar.gz with tar..."
            tar -xzf "$FILE"
            EXTRACTED=$(tar -tzf "$FILE" | head -1)
            EXTRACTION_COUNT=$((EXTRACTION_COUNT + 1))
            EXTRACTED_FILES+=("$FILE")
            ;;
        *"bzip2 compressed data"*".tar"*|*"tar.bz2"*)
            echo "Extracting tar.bz2 with tar..."
            tar -xjf "$FILE"
            EXTRACTED=$(tar -tjf "$FILE" | head -1)
            EXTRACTION_COUNT=$((EXTRACTION_COUNT + 1))
            EXTRACTED_FILES+=("$FILE")
            ;;
        *"XZ compressed data"*".tar"*|*"tar.xz"*)
            echo "Extracting tar.xz with tar..."
            tar -xJf "$FILE"
            EXTRACTED=$(tar -tJf "$FILE" | head -1)
            EXTRACTION_COUNT=$((EXTRACTION_COUNT + 1))
            EXTRACTED_FILES+=("$FILE")
            ;;
        *"RAR archive"*)
            echo "Extracting with unrar..."
            unrar x -inul "$FILE"
            EXTRACTED=$(unrar lb "$FILE" | head -1)
            EXTRACTION_COUNT=$((EXTRACTION_COUNT + 1))
            EXTRACTED_FILES+=("$FILE")
            ;;
        *"7-zip archive"*)
            echo "Extracting with 7z..."
            7z x -y "$FILE" > /dev/null
            EXTRACTED=$(7z l -slt "$FILE" | grep "^Path = " | sed -n '2p' | cut -d'=' -f2 | xargs)
            EXTRACTION_COUNT=$((EXTRACTION_COUNT + 1))
            EXTRACTED_FILES+=("$FILE")
            ;;
        *)
            echo "Not a compressed file. Final file: $FILE"
            echo "File type: $FILETYPE"
            echo ""
            echo "Total extractions: $EXTRACTION_COUNT"
            
            # Clean up if we've extracted 10 or more times
            if [ $EXTRACTION_COUNT -ge $MAX_EXTRACTIONS ]; then
                echo "Cleaning up intermediate files (extracted $EXTRACTION_COUNT times)..."
                for old_file in "${EXTRACTED_FILES[@]}"; do
                    if [ -f "$old_file" ] && [ "$old_file" != "$FILE" ]; then
                        echo "Removing: $old_file"
                        rm -f "$old_file"
                    fi
                done
            fi
            return 0
            ;;
    esac
    
    echo "Extracted: $EXTRACTED (Count: $EXTRACTION_COUNT)"
    echo ""
    
    # Recursively process the extracted file
    if [ -n "$EXTRACTED" ] && [ -f "$EXTRACTED" ]; then
        extract_file "$EXTRACTED"
    else
        echo "Extraction complete!"
    fi
}

# Main script
if [ $# -eq 0 ]; then
    echo "Usage: $0 <file>"
    exit 1
fi

extract_file "$1"
