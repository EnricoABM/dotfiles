#!/bin/sh
# Lista os atalhos do sxhkd agrupados por seção.
# Uso: atalhos.sh [filtro]   (o filtro é opcional e ignora maiúsculas/minúsculas)

CONF="${SXHKD_CONFIG:-$HOME/.config/sxhkd/sxhkdrc}"
FILTRO="$1"

awk -v filtro="$FILTRO" '
BEGIN {
    bold = "\033[1m"; cyan = "\033[36m"; dim = "\033[2m"; reset = "\033[0m"
    filtro = tolower(filtro)
}
# Linhas de moldura das seções: "# ====="
/^#[[:space:]]*=+[[:space:]]*$/ { header = !header; next }
# Título da seção (entre as molduras)
header && /^#/ { sub(/^#[[:space:]]*/, ""); secao = $0; next }
# Comentário comum: descrição do próximo atalho
/^#/ { sub(/^#[[:space:]]*/, ""); desc = $0; next }
# Linha vazia ou comando (indentado): ignora
/^[[:space:]]*$/ || /^[[:space:]]/ { next }
# Linha de atalho
{
    tecla = $0
    if (filtro != "" && index(tolower(tecla " " desc " " secao), filtro) == 0) { desc = ""; next }
    if (secao != impressa) {
        printf "%s%s%s%s\n", (impressa == "" ? "" : "\n"), bold, secao, reset
        impressa = secao
    }
    printf "  %s%-42s%s %s%s%s\n", cyan, tecla, reset, dim, desc, reset
    desc = ""
}
' "$CONF"
