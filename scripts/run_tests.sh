#!/bin/bash

# Run Flutter tests with coverage
flutter test --coverage ./lib

# Extract coverage details from lcov.info and display in terminal
echo "Coverage Summary:"
echo "==================="

# Initialize variables
currentFile=""
linesFound=0
linesHit=0
uncoveredLines=()

# Read coverage data
while IFS= read -r line; do
    if [[ $line =~ ^SF:(.*) ]]; then
        # New source file
        if [[ -n $currentFile ]]; then
            # Display results for previous file
            coverage=$(if (( linesFound > 0 )); then echo "scale=2; ($linesHit / $linesFound) * 100" | bc; else echo 0; fi)
            echo "File: $currentFile"
            echo "Lines Found: $linesFound, Lines Hit: $linesHit, Coverage: ${coverage}%"
            
            if [[ ${#uncoveredLines[@]} -gt 0 ]]; then
                echo "Uncovered Lines: ${uncoveredLines[*]}"
            else
                echo "All lines covered!"
            fi
        fi
        
        currentFile="${BASH_REMATCH[1]}"
        linesFound=0
        linesHit=0
        uncoveredLines=()
    elif [[ $line =~ ^DA:([0-9]+),([0-9]+) ]]; then
        # Line coverage data: DA:line_number,hit_count
        lineNumber="${BASH_REMATCH[1]}"
        hitCount="${BASH_REMATCH[2]}"
        ((linesFound++))
        
        if (( hitCount > 0 )); then
            ((linesHit++))
        else
            uncoveredLines+=("$lineNumber")
        fi
    fi
done < coverage/lcov.info

# Display results for the last file
if [[ -n $currentFile ]]; then
    coverage=$(if (( linesFound > 0 )); then echo "scale=2; ($linesHit / $linesFound) * 100" | bc; else echo 0; fi)
    echo "File: $currentFile"
    echo "Lines Found: $linesFound, Lines Hit: $linesHit, Coverage: ${coverage}%"
    
    if [[ ${#uncoveredLines[@]} -gt 0 ]]; then
        echo "Uncovered Lines: ${uncoveredLines[*]}"
    else
        echo "All lines covered!"
    fi
fi

echo "==================="