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

SCOPE=""
NON_INTERACTIVE=false

while [ $# -gt 0 ]; do
    case "$1" in
        global|project)
            SCOPE="$1"
            ;;
        --scope)
            shift
            SCOPE="${1:-}"
            ;;
        --non-interactive|-y)
            NON_INTERACTIVE=true
            ;;
        -h|--help)
            echo "Usage: $0 [global|project] [--non-interactive|-y]"
            exit 0
            ;;
        *)
            echo -e "${RED}Error: Argumen tidak dikenali: '$1'. Gunakan 'global' atau 'project'.${NC}"
            exit 1
            ;;
    esac
    shift
done

if [ -n "$SCOPE" ] && [ "$SCOPE" != "global" ] && [ "$SCOPE" != "project" ]; then
    echo -e "${RED}Error: Scope tidak valid: '$SCOPE'. Gunakan 'global' atau 'project'.${NC}"
    exit 1
fi

if [ -z "$SCOPE" ]; then
    if [ "$NON_INTERACTIVE" = true ] || [ ! -r /dev/tty ]; then
        SCOPE="global"
        echo -e "${YELLOW}Mode non-interaktif terdeteksi — menggunakan default: Global Installation.${NC}"
    else
        echo -e "${YELLOW}Pilih mode instalasi yang Anda inginkan:\n${NC}"
        echo -e "  [1] Global Installation (Rekomendasi — install 1x untuk SEMUA project)"
        echo -e "${GRAY}      -> Lokasi: $HOME/.gemini/config/plugins/${PLUGIN_NAME}${NC}"
        echo -e "${GRAY}      -> Otomatis aktif di semua workspace/project di komputer ini.\n${NC}"
        echo -e "  [2] Project-Scoped Installation (Khusus 1 project / repo tim)"
        echo -e "${GRAY}      -> Lokasi: $(pwd)/.agents/plugins/${PLUGIN_NAME}${NC}"
        echo -e "${GRAY}      -> Hanya aktif di folder project saat ini: $(pwd)\n${NC}"
        if read -r -p "Masukkan pilihan [1 atau 2] (Default: 1): " INPUT_CHOICE </dev/tty; then
            if [ "$INPUT_CHOICE" = "2" ]; then SCOPE="project"; else SCOPE="global"; fi
        else
            SCOPE="global"
        fi
    fi
fi

if [ "$SCOPE" = "project" ]; then
    TARGET_DIR="$(pwd)/.agents/plugins/${PLUGIN_NAME}"
    SCOPE_LABEL="Project-Scoped (khusus project: $(pwd))"
else
    TARGET_DIR="$HOME/.gemini/config/plugins/${PLUGIN_NAME}"
    SCOPE_LABEL="Global (aktif di semua project)"
fi

echo -e "\n${CYAN}Mode   :${NC} $SCOPE_LABEL"
echo -e "${CYAN}Target :${NC} $TARGET_DIR"

mkdir -p "$(dirname "$TARGET_DIR")"

if [ -d "$TARGET_DIR/.git" ]; then
    echo -e "\n${YELLOW}Memperbarui ${PLUGIN_NAME} (git pull)...${NC}"
    if git -C "$TARGET_DIR" pull --rebase; then
        echo -e "${GREEN}Berhasil diperbarui!${NC}"
    else
        echo -e "${YELLOW}Peringatan: git pull gagal (mungkin offline atau ada perubahan lokal). Menggunakan versi lokal saat ini.${NC}"
    fi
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
echo -e "Mode   : $SCOPE_LABEL"
echo -e "Lokasi : $TARGET_DIR"
echo -e "\nLangkah selanjutnya:"
echo -e "  1. Reload / Restart Antigravity jika plugin belum langsung muncul."
echo -e "  2. Cek Customizations -> Plugins (MyBiz Research) & MCP Servers (mybiz-research-core)."
echo -e "${GRAY}Repository: https://github.com/mybiz-studio/mybiz-research${NC}\n"
