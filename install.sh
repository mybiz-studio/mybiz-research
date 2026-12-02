#!/usr/bin/env bash
# ==============================================================================
#  MyBiz Research Universal Installer (macOS, Linux, WSL, Git Bash)
#  Organization: MyBiz Studio (https://github.com/mybiz-studio)
#  Repository:   https://github.com/mybiz-studio/mybiz-research
# ==============================================================================

set -e

REPO_URL="https://github.com/mybiz-studio/mybiz-research.git"
PLUGIN_NAME="mybiz-research"

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
GRAY='\033[0;90m'
NC='\033[0m'

clear 2>/dev/null || true
echo -e "${CYAN}============================================================${NC}"
echo -e "${CYAN}          MyBiz Research — Universal Installer              ${NC}"
echo -e "${CYAN}                 Part of MyBiz Studio                       ${NC}"
echo -e "${CYAN}============================================================${NC}"
echo -e "${GRAY}Evidence-first Business & Product Research Suite.\n${NC}"

if ! command -v git >/dev/null 2>&1; then
    echo -e "${RED}Error: Git tidak ditemukan. Silakan install Git terlebih dahulu.${NC}"
    exit 1
fi

SCOPE="${1:-}"
if [ -z "$SCOPE" ]; then
    echo -e "${YELLOW}Pilih mode instalasi:\n${NC}"
    echo -e "  [1] Global Installation (~/.gemini/config/plugins/${PLUGIN_NAME})"
    echo -e "  [2] Project-Scoped Installation (.agents/plugins/${PLUGIN_NAME})\n"
    read -p "Masukkan pilihan [1 atau 2] (Default: 1): " INPUT_CHOICE
    if [ "$INPUT_CHOICE" = "2" ]; then SCOPE="project"; else SCOPE="global"; fi
fi

if [ "$SCOPE" = "project" ]; then
    TARGET_DIR="$(pwd)/.agents/plugins/${PLUGIN_NAME}"
else
    TARGET_DIR="$HOME/.gemini/config/plugins/${PLUGIN_NAME}"
fi

mkdir -p "$(dirname "$TARGET_DIR")"

if [ -d "$TARGET_DIR/.git" ]; then
    echo -e "\n${YELLOW}Memperbarui ${PLUGIN_NAME} (git pull)...${NC}"
    git -C "$TARGET_DIR" pull --rebase || true
    echo -e "${GREEN}Berhasil diperbarui!${NC}"
elif [ ! -d "$TARGET_DIR" ]; then
    echo -e "\n${YELLOW}Mengunduh ${PLUGIN_NAME} dari GitHub...${NC}"
    git clone "$REPO_URL" "$TARGET_DIR"
    echo -e "${GREEN}Berhasil di-clone ke: $TARGET_DIR${NC}"
else
    echo -e "\n${YELLOW}Direktori $TARGET_DIR sudah ada (bukan git repo). Melewati clone.${NC}"
fi

echo -e "\n${GREEN}============================================================${NC}"
echo -e "${GREEN}  MyBiz Research Berhasil Terpasang!${NC}"
echo -e "${GREEN}============================================================${NC}"
echo -e "Silakan Restart / Reload Window Antigravity Anda."
echo -e "${GRAY}Repository: https://github.com/mybiz-studio/mybiz-research${NC}\n"
