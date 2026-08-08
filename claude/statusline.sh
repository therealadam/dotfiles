#!/bin/bash

# Read JSON input from stdin
input=$(cat)

# Extract current directory from JSON
cwd=$(echo "$input" | jq -r '.workspace.current_dir')

# Extract token usage from JSON (if available)
tokens_used=$(echo "$input" | jq -r '.usage.input_tokens // 0')
tokens_total=$(echo "$input" | jq -r '.limits.max_input_tokens // 0')

# Extract session ID for cost calculation
session_id=$(echo "$input" | jq -r '.session_id // ""')

# Extract model display name and reasoning effort
model_name=$(echo "$input" | jq -r '.model.display_name // ""')
effort_level=$(echo "$input" | jq -r '.effort.level // ""')

# Change to the working directory
cd "$cwd" 2>/dev/null || cd ~ 2>/dev/null

# Get git branch (skip locks for performance)
if git rev-parse --git-dir >/dev/null 2>&1; then
    branch=$(git -c core.fileMode=false branch --show-current 2>/dev/null || echo "detached")

    # Get uncommitted changes stats
    # Use --no-optional-locks to avoid lock contention
    stats=$(git -c core.fileMode=false diff --shortstat 2>/dev/null)

    if [ -n "$stats" ]; then
        # Parse +/- from git diff output
        additions=$(echo "$stats" | grep -o '[0-9]\+ insertion' | grep -o '[0-9]\+' || echo "0")
        deletions=$(echo "$stats" | grep -o '[0-9]\+ deletion' | grep -o '[0-9]\+' || echo "0")
        git_stats=" +${additions}/-${deletions}"
    else
        git_stats=""
    fi

    git_info="$branch$git_stats"
else
    git_info="no git"
fi

# Build token info
if [ "$tokens_used" != "0" ] && [ "$tokens_total" != "0" ]; then
    token_info=" ${tokens_used}/${tokens_total}"
else
    token_info=""
fi

# Calculate session cost and token totals from transcript
# Pricing for claude-sonnet-4-6: input $3/MTok, output $15/MTok, cache_read $0.30/MTok, cache_write $3.75/MTok
cost_info=""
totals_info=""
if [ -n "$session_id" ]; then
    transcript=$(find /Users/adam/.claude/projects -name "${session_id}.jsonl" 2>/dev/null | head -1)
    if [ -n "$transcript" ] && [ -f "$transcript" ]; then
        usage_lines=$(grep '"type":"assistant"' "$transcript" | \
            jq -r 'select(.isSidechain == false) | .message.usage |
                "\(.input_tokens // 0) \(.output_tokens // 0) \(.cache_read_input_tokens // 0) \(.cache_creation_input_tokens // 0)"' 2>/dev/null)

        cost=$(echo "$usage_lines" | \
            awk '{sum += $1*3.0 + $2*15.0 + $3*0.30 + $4*3.75} END {if (sum > 0) printf "$%.4f", sum/1000000}')
        if [ -n "$cost" ]; then
            cost_info=" ${cost}"
        fi

        totals=$(echo "$usage_lines" | \
            awk '{in_sum += $1; out_sum += $2} END {if (in_sum > 0 || out_sum > 0) printf "in:%d out:%d", in_sum, out_sum}')
        if [ -n "$totals" ]; then
            totals_info=" ${totals}"
        fi
    fi
fi

# Build model info: abbreviate model family to 2 letters, effort in brackets
if [ -n "$model_name" ]; then
    model_abbrev=$(echo "$model_name" | cut -c1-2)
    model_abbrev="$(echo "${model_abbrev:0:1}" | tr '[:lower:]' '[:upper:]')$(echo "${model_abbrev:1:1}" | tr '[:upper:]' '[:lower:]')"

    case "$effort_level" in
        low) effort_abbrev="lo" ;;
        medium) effort_abbrev="med" ;;
        high) effort_abbrev="hi" ;;
        xhigh) effort_abbrev="xhi" ;;
        max) effort_abbrev="max" ;;
        *) effort_abbrev="" ;;
    esac

    if [ -n "$effort_abbrev" ]; then
        model_info=" ${model_abbrev}[${effort_abbrev}]"
    else
        model_info=" ${model_abbrev}"
    fi
else
    model_info=""
fi

# Output the status line
printf "🍔%s %s%s%s%s" "$model_info" "$git_info" "$token_info" "$totals_info" "$cost_info"