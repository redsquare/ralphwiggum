#!/bin/bash
# Ralph Loop for GitHub Copilot
# Usage: ./ralph.sh [plan_name] [max_iterations] [--no-push] [--ready]
# Example: ./ralph.sh user-auth 10
#          ./ralph.sh user-auth 10 --ready  (create ready PR, not draft)
#          ./ralph.sh user-auth 10 --no-push  (don't push or create PR)
#          ./ralph.sh  (picks first plan from queue)

set -e

# Parse arguments
PLAN_NAME=""
MAX_ITERATIONS=10
NO_PUSH=false
READY_PR=false

while [[ $# -gt 0 ]]; do
  case $1 in
    --no-push)
      NO_PUSH=true
      shift
      ;;
    --ready)
      READY_PR=true
      shift
      ;;
    *)
      if [ -z "$PLAN_NAME" ]; then
        PLAN_NAME="$1"
      elif [[ $1 =~ ^[0-9]+$ ]]; then
        MAX_ITERATIONS="$1"
      fi
      shift
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
PLANS_DIR="$PROJECT_ROOT/plans"
QUEUE_DIR="$PLANS_DIR/queue"
COMPLETED_DIR="$PLANS_DIR/completed"
PROMPT_FILE="$SCRIPT_DIR/prompt.md"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check for Copilot CLI
if ! command -v copilot &> /dev/null; then
    echo -e "${RED}Error: GitHub Copilot CLI is not installed${NC}"
    echo "Install: https://docs.github.com/en/copilot/how-tos/set-up/install-copilot-cli"
    exit 1
fi

cd "$PROJECT_ROOT"

# Check for uncommitted changes
if ! git diff-index --quiet HEAD --; then
    echo -e "${RED}Error: You have uncommitted changes${NC}"
    echo "Please commit or stash your changes before starting Ralph."
    git status --short
    exit 1
fi

# Ensure queue and completed directories exist
mkdir -p "$QUEUE_DIR"
mkdir -p "$COMPLETED_DIR"

# Select plan
if [ -z "$PLAN_NAME" ]; then
  # No plan specified, pick first from queue
  PLAN_NAME=$(ls "$QUEUE_DIR" 2>/dev/null | head -n 1)
  if [ -z "$PLAN_NAME" ]; then
    echo -e "${RED}Error: No plans found in plans/queue/${NC}"
    echo "Create a plan first using the prd-generator and prd-converter skills."
    exit 1
  fi
  echo -e "${BLUE}No plan specified, picking first from queue: $PLAN_NAME${NC}"
fi

PLAN_DIR="$QUEUE_DIR/$PLAN_NAME"
PRD_FILE="$PLAN_DIR/prd.json"
PROGRESS_FILE="$PLAN_DIR/progress.txt"
SESSION_FILE="$PLAN_DIR/session.txt"

# Validate plan exists
if [ ! -d "$PLAN_DIR" ]; then
  echo -e "${RED}Error: Plan '$PLAN_NAME' not found in plans/queue/${NC}"
  echo "Available plans:"
  ls "$QUEUE_DIR" 2>/dev/null | sed 's/^/  - /'
  exit 1
fi

if [ ! -f "$PRD_FILE" ]; then
  echo -e "${RED}Error: No prd.json found in plans/queue/$PLAN_NAME/${NC}"
  exit 1
fi

# Get branch name from PRD
BRANCH_NAME=$(jq -r '.branchName // empty' "$PRD_FILE" 2>/dev/null)
if [ -z "$BRANCH_NAME" ]; then
  echo -e "${RED}Error: No branchName specified in prd.json${NC}"
  exit 1
fi

# Create and checkout feature branch
if git rev-parse --verify "$BRANCH_NAME" >/dev/null 2>&1; then
  echo -e "${YELLOW}Branch $BRANCH_NAME already exists, checking out...${NC}"
  git checkout "$BRANCH_NAME"
else
  echo -e "${GREEN}Creating feature branch: $BRANCH_NAME${NC}"
  git checkout -b "$BRANCH_NAME"
fi

# Initialize progress file if needed
if [ ! -f "$PROGRESS_FILE" ]; then
  echo "# Ralph Progress Log" > "$PROGRESS_FILE"
  echo "Started: $(date)" >> "$PROGRESS_FILE"
  echo "" >> "$PROGRESS_FILE"
  echo "## Codebase Patterns" >> "$PROGRESS_FILE"
  echo "_(Reusable patterns discovered during development)_" >> "$PROGRESS_FILE"
  echo "" >> "$PROGRESS_FILE"
  echo "---" >> "$PROGRESS_FILE"
fi

# Initialize session log
if [ ! -f "$SESSION_FILE" ]; then
  echo "# Ralph Session Log" > "$SESSION_FILE"
  echo "Plan: $PLAN_NAME" >> "$SESSION_FILE"
  echo "Branch: $BRANCH_NAME" >> "$SESSION_FILE"
  echo "Started: $(date)" >> "$SESSION_FILE"
  echo "" >> "$SESSION_FILE"
  echo "---" >> "$SESSION_FILE"
  echo "" >> "$SESSION_FILE"
fi

echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}  Ralph Loop Starting${NC}"
echo -e "${BLUE}  Plan: $PLAN_NAME${NC}"
echo -e "${BLUE}  Branch: $BRANCH_NAME${NC}"
echo -e "${BLUE}  Max iterations: $MAX_ITERATIONS${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
echo ""

for i in $(seq 1 $MAX_ITERATIONS); do
  echo ""
  echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
  echo -e "${BLUE}  Ralph Iteration $i of $MAX_ITERATIONS${NC}"
  echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
  echo ""
  
  # Read prompt and execute with Copilot CLI in programmatic mode
  PROMPT=$(cat "$PROMPT_FILE")
  echo -e "${YELLOW}Executing Copilot iteration...${NC}"
  
  # Log iteration start
  echo "" >> "$SESSION_FILE"
  echo "## Iteration $i - $(date)" >> "$SESSION_FILE"
  echo "" >> "$SESSION_FILE"
  
  # Use copilot in programmatic mode with auto-approval
  # Allow git and file operations, deny dangerous commands
  # Capture output to session log
  copilot -p "$PROMPT" \
    --allow-tool 'write' \
    --allow-tool 'shell(git)' \
    --allow-tool 'shell(npm)' \
    --allow-tool 'shell(node)' \
    --allow-tool 'shell(jq)' \
    --deny-tool 'shell(rm)' \
    --deny-tool 'shell(git push)' \
    2>&1 | tee -a "$SESSION_FILE" || {
      echo "" >> "$SESSION_FILE"
      echo "**ERROR: Iteration $i failed**" >> "$SESSION_FILE"
      echo "Exit code: $?" >> "$SESSION_FILE"
      echo "" >> "$SESSION_FILE"
      true
    }
  
  # Check for completion by examining PRD
  if [ -f "$PRD_FILE" ]; then
    INCOMPLETE=$(jq -r '.tasks[] | select(.passes == false) | .id' "$PRD_FILE" 2>/dev/null || echo "")
    
    if [ -z "$INCOMPLETE" ]; then
      echo ""
      echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
      echo -e "${GREEN}  ✓ Ralph completed all tasks!${NC}"
      echo -e "${GREEN}  Completed at iteration $i of $MAX_ITERATIONS${NC}"
      echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
      
      # Push and create PR
      if [ "$NO_PUSH" = false ]; then
        echo ""
        echo -e "${BLUE}Pushing branch: $BRANCH_NAME${NC}"
        git push -u origin "$BRANCH_NAME" || {
          echo -e "${RED}Failed to push branch. Create PR manually.${NC}"
        }
        
        # Create PR with gh CLI
        if command -v gh &> /dev/null; then
          echo -e "${BLUE}Creating pull request...${NC}"
          
          PROJECT_NAME=$(jq -r '.project // ""' "$PRD_FILE")
          DESCRIPTION=$(jq -r '.description // ""' "$PRD_FILE")
          BASE_BRANCH=$(git remote show origin | grep 'HEAD branch' | cut -d' ' -f5)
          
          # Check for PR template
          PR_TEMPLATE=""
          if [ -f "$PROJECT_ROOT/.github/pull_request_template.md" ]; then
            PR_TEMPLATE=$(cat "$PROJECT_ROOT/.github/pull_request_template.md")
          fi
          
          # Build PR body
          PR_BODY="## ${DESCRIPTION}\n\n"
          if [ -n "$PR_TEMPLATE" ]; then
            PR_BODY="${PR_BODY}${PR_TEMPLATE}\n\n"
          fi
          PR_BODY="${PR_BODY}---\n\n**Plan:** \`plans/completed/${PLAN_NAME}\`"
          
          # Create PR
          PR_FLAGS="--base $BASE_BRANCH --head $BRANCH_NAME --title '[Ralph] $PROJECT_NAME'"
          if [ "$READY_PR" = false ]; then
            PR_FLAGS="$PR_FLAGS --draft"
          fi
          
          gh pr create $PR_FLAGS --body "$PR_BODY" && {
            echo -e "${GREEN}✓ Pull request created${NC}"
            if [ "$READY_PR" = false ]; then
              echo -e "${YELLOW}  (Created as draft - mark as ready when reviewed)${NC}"
            fi
          } || {
            echo -e "${YELLOW}Could not create PR automatically. Create manually:${NC}"
            echo -e "  gh pr create --base $BASE_BRANCH --head $BRANCH_NAME --draft"
          }
        else
          echo -e "${YELLOW}GitHub CLI not found. Create PR manually:${NC}"
          echo -e "  gh pr create --base main --head $BRANCH_NAME --draft"
          echo -e "  Or visit: https://github.com/$(git remote get-url origin | sed 's|.*github.com[:/]\(.*\)\.git|\1|')/compare/$BRANCH_NAME"
        fi
      else
        echo -e "${YELLOW}Skipping push and PR creation (--no-push flag)${NC}"
      fi
      
      # Move plan to completed
      echo ""
      COMPLETED_PLAN_DIR="$COMPLETED_DIR/$PLAN_NAME"
      echo -e "${YELLOW}Moving plan to completed: $COMPLETED_PLAN_DIR${NC}"
      mv "$PLAN_DIR" "$COMPLETED_PLAN_DIR"
      
      echo -e "${GREEN}✓ Plan archived to plans/completed/$PLAN_NAME${NC}"
      exit 0
    fi
  fi
  
  echo -e "${GREEN}Iteration $i complete. Continuing...${NC}"
  sleep 3
done

echo ""
echo -e "${YELLOW}═══════════════════════════════════════════════════════${NC}"
echo -e "${YELLOW}  Ralph reached max iterations ($MAX_ITERATIONS)${NC}"
echo -e "${YELLOW}  Check $PROGRESS_FILE for status${NC}"
echo -e "${YELLOW}═══════════════════════════════════════════════════════${NC}"
exit 1
