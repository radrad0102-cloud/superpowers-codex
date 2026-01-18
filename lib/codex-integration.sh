#!/usr/bin/env bash
# Codex Integration Library for superpowers-codex
# Provides functions to interact with codex-agent CLI
#
# Usage:
#   source codex-integration.sh
#   codex_is_available
#   codex_run_planning "Create a REST API for user management"
#   codex_run_review "Review this code for security issues"

set -euo pipefail

# Configuration
# Ensure bun is in PATH (required for codex-agent)
export PATH="${HOME}/.bun/bin:${PATH}"

CODEX_AGENT_PATH="${CODEX_AGENT_PATH:-${HOME}/codex-orchestrator/bin/codex-agent}"
CODEX_DEFAULT_REASONING="${CODEX_DEFAULT_REASONING:-high}"
CODEX_PLANNING_TIMEOUT="${CODEX_PLANNING_TIMEOUT:-300}"
CODEX_REVIEW_TIMEOUT="${CODEX_REVIEW_TIMEOUT:-180}"

# Check if codex-agent is available
# Returns: "available" or "unavailable"
# Exit code: 0 if available, 1 if not
codex_is_available() {
    if [[ -x "$CODEX_AGENT_PATH" ]]; then
        echo "available"
        return 0
    else
        echo "unavailable"
        return 1
    fi
}

# Start a planning task with codex-agent
# Usage: codex_start_planning "task description" [working_dir]
# Returns: job_id or empty string on failure
codex_start_planning() {
    local task="$1"
    local workdir="${2:-$(pwd)}"

    if [[ -z "$task" ]]; then
        echo ""
        return 1
    fi

    "$CODEX_AGENT_PATH" start "$task" \
        -r "$CODEX_DEFAULT_REASONING" \
        --map \
        -d "$workdir" 2>&1 | grep "Job started:" | awk '{print $3}'
}

# Start a code review task with codex-agent
# Usage: codex_start_review "review prompt" [working_dir]
# Returns: job_id or empty string on failure
codex_start_review() {
    local prompt="$1"
    local workdir="${2:-$(pwd)}"

    if [[ -z "$prompt" ]]; then
        echo ""
        return 1
    fi

    "$CODEX_AGENT_PATH" start "$prompt" \
        -r "$CODEX_DEFAULT_REASONING" \
        -f "*.py" -f "*.js" -f "*.ts" \
        -d "$workdir" 2>&1 | grep "Job started:" | awk '{print $3}'
}

# Wait for a codex job to complete
# Usage: codex_wait_for_job "job_id" [timeout_seconds]
# Returns: "completed" or "timeout"
# Exit code: 0 on completion, 1 on timeout
codex_wait_for_job() {
    local job_id="$1"
    local timeout="${2:-$CODEX_PLANNING_TIMEOUT}"
    local elapsed=0
    local interval=5

    if [[ -z "$job_id" ]]; then
        echo "error"
        return 1
    fi

    while [[ $elapsed -lt $timeout ]]; do
        local status
        status=$("$CODEX_AGENT_PATH" status "$job_id" 2>/dev/null || echo "error")

        # Check if job is no longer running
        if [[ "$status" != *"running"* && "$status" != "error" ]]; then
            echo "completed"
            return 0
        fi

        # Handle status command error (job may have finished)
        if [[ "$status" == "error" ]]; then
            # Double-check by trying to get output
            if "$CODEX_AGENT_PATH" output "$job_id" &>/dev/null; then
                echo "completed"
                return 0
            fi
        fi

        sleep $interval
        elapsed=$((elapsed + interval))
    done

    echo "timeout"
    return 1
}

# Get output from a completed codex job
# Usage: codex_get_output "job_id" [strip_ansi]
# Returns: job output text
codex_get_output() {
    local job_id="$1"
    local strip_ansi="${2:-true}"

    if [[ -z "$job_id" ]]; then
        echo "ERROR: No job_id provided"
        return 1
    fi

    if [[ "$strip_ansi" == "true" ]]; then
        "$CODEX_AGENT_PATH" output "$job_id" --strip-ansi
    else
        "$CODEX_AGENT_PATH" output "$job_id"
    fi
}

# Kill a running codex job
# Usage: codex_kill_job "job_id"
# Returns: nothing
codex_kill_job() {
    local job_id="$1"

    if [[ -z "$job_id" ]]; then
        return 1
    fi

    "$CODEX_AGENT_PATH" kill "$job_id" 2>/dev/null || true
}

# Run a complete planning workflow
# Usage: codex_run_planning "task" [workdir]
# Returns: job output or error message
codex_run_planning() {
    local task="$1"
    local workdir="${2:-$(pwd)}"

    if ! codex_is_available >/dev/null; then
        echo "ERROR: codex-agent not available at $CODEX_AGENT_PATH"
        return 1
    fi

    if [[ -z "$task" ]]; then
        echo "ERROR: No task description provided"
        return 1
    fi

    local job_id
    job_id=$(codex_start_planning "$task" "$workdir")

    if [[ -z "$job_id" ]]; then
        echo "ERROR: Failed to start planning job"
        return 1
    fi

    local wait_result
    wait_result=$(codex_wait_for_job "$job_id" "$CODEX_PLANNING_TIMEOUT")

    if [[ "$wait_result" == "timeout" ]]; then
        codex_kill_job "$job_id"
        echo "ERROR: Planning job timed out after ${CODEX_PLANNING_TIMEOUT}s"
        return 1
    fi

    codex_get_output "$job_id"
}

# Run a complete review workflow
# Usage: codex_run_review "prompt" [workdir]
# Returns: job output or error message
codex_run_review() {
    local prompt="$1"
    local workdir="${2:-$(pwd)}"

    if ! codex_is_available >/dev/null; then
        echo "ERROR: codex-agent not available at $CODEX_AGENT_PATH"
        return 1
    fi

    if [[ -z "$prompt" ]]; then
        echo "ERROR: No review prompt provided"
        return 1
    fi

    local job_id
    job_id=$(codex_start_review "$prompt" "$workdir")

    if [[ -z "$job_id" ]]; then
        echo "ERROR: Failed to start review job"
        return 1
    fi

    local wait_result
    wait_result=$(codex_wait_for_job "$job_id" "$CODEX_REVIEW_TIMEOUT")

    if [[ "$wait_result" == "timeout" ]]; then
        codex_kill_job "$job_id"
        echo "ERROR: Review job timed out after ${CODEX_REVIEW_TIMEOUT}s"
        return 1
    fi

    codex_get_output "$job_id"
}

# Get job status
# Usage: codex_get_status "job_id"
# Returns: status string from codex-agent
codex_get_status() {
    local job_id="$1"

    if [[ -z "$job_id" ]]; then
        echo "ERROR: No job_id provided"
        return 1
    fi

    "$CODEX_AGENT_PATH" status "$job_id" 2>/dev/null || echo "unknown"
}

# List all jobs
# Usage: codex_list_jobs
# Returns: list of jobs
codex_list_jobs() {
    "$CODEX_AGENT_PATH" list 2>/dev/null || echo "ERROR: Failed to list jobs"
}
