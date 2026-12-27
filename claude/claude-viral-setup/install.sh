#!/usr/bin/env bash
# Cài các plugin / skill Claude Code nổi tiếng theo nhóm, cấp người dùng.
# Không cần sudo, không dùng "curl | bash". Đọc README.md trước khi chạy.
set -euo pipefail

CONFIG_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
STATE_FILE="$CONFIG_DIR/viral-setup-installed.txt"
OFFICIAL=claude-plugins-official

# Tên marketplace -> repo GitHub.
declare -A MARKETPLACES=(
  [$OFFICIAL]=anthropics/claude-plugins-official
  [claude-hud]=jarrodwatts/claude-hud
  [caveman]=JuliusBrussee/caveman
  [thedotmack]=thedotmack/claude-mem
  [anthropic-agent-skills]=anthropics/skills
  [ui-ux-pro-max-skill]=nextlevelbuilder/ui-ux-pro-max-skill
  [gstack]=garrytan/gstack
  [bmad]=bmad-code-org/bmad-plugins
  [ecc]=affaan-m/ECC
)

# Mỗi nhóm là danh sách plugin@marketplace.
declare -A GROUPS_MAP=(
  [core]="superpowers@$OFFICIAL mattpocock-skills@$OFFICIAL frontend-design@$OFFICIAL commit-commands@$OFFICIAL claude-md-management@$OFFICIAL skill-creator@$OFFICIAL"
  [review]="code-review@$OFFICIAL pr-review-toolkit@$OFFICIAL code-simplifier@$OFFICIAL security-guidance@$OFFICIAL feature-dev@$OFFICIAL"
  [mcp]="context7@$OFFICIAL playwright@$OFFICIAL chrome-devtools-mcp@$OFFICIAL"
  [design]="ui-ux-pro-max@ui-ux-pro-max-skill document-skills@anthropic-agent-skills"
  [hud]="claude-hud@claude-hud"
  [loop]="ralph-loop@$OFFICIAL hookify@$OFFICIAL"
  [caveman]="caveman@caveman"
  [memory]="claude-mem@thedotmack"
  [gstack]="gstack@gstack"
  [bmad]="bmad-core-tools@bmad bmad-method@bmad"
  [ecc]="ecc@ecc"
)
ORDER=(core review mcp design hud loop caveman memory gstack bmad ecc)
ALL=(core review mcp design hud loop)

usage() {
  cat <<'EOF'
Dùng: bash install.sh [nhóm...] [tùy chọn]

Nhóm (không ghi nhóm nào = --core):
  --core      superpowers, mattpocock-skills, frontend-design, commit-commands,
              claude-md-management, skill-creator
  --review    code-review, pr-review-toolkit, code-simplifier, security-guidance, feature-dev
  --mcp       context7, playwright, chrome-devtools-mcp
  --design    ui-ux-pro-max, document-skills (docx, pdf, pptx, xlsx)
  --hud       claude-hud (thanh trạng thái)
  --loop      ralph-loop, hookify
  --all       tất cả nhóm trên

Phải gọi đích danh, --all không kèm theo:
  --caveman   nén câu trả lời
  --memory    claude-mem (ghi nhớ xuyên phiên, có dịch vụ chạy nền)
  --gstack | --bmad | --ecc
              bộ quy trình lớn, chỉ chọn MỘT

Tùy chọn:
  --dry-run          in việc sẽ làm, không thay đổi gì
  --enable-disabled  cài cả plugin đang bị tắt trong settings.json
  --list             liệt kê nhóm và plugin rồi thoát
  --uninstall        gỡ những plugin do script này cài
  -h, --help
EOF
}

log()  { printf '\n==> %s\n' "$*"; }
note() { printf '    %s\n' "$*"; }
die()  { printf 'lỗi: %s\n' "$*" >&2; exit 1; }

# In "installed <id>" và "disabled <id>" theo cấu hình cấp người dùng.
plugin_state() {
  python3 -I - "$CONFIG_DIR" <<'PY'
import json, os, sys
root = sys.argv[1]
def load(path):
    if not os.path.exists(path):
        return {}
    with open(path, encoding="utf-8") as f:
        return json.load(f)
installed = load(os.path.join(root, "plugins", "installed_plugins.json")).get("plugins", {})
for pid, entries in installed.items():
    if any(e.get("scope") == "user" for e in entries):
        print("installed", pid)
for pid, on in (load(os.path.join(root, "settings.json")).get("enabledPlugins") or {}).items():
    if on is False:
        print("disabled", pid)
PY
}

known_marketplaces() {
  python3 -I - "$CONFIG_DIR/plugins/known_marketplaces.json" <<'PY'
import json, os, sys
if os.path.exists(sys.argv[1]):
    with open(sys.argv[1], encoding="utf-8") as f:
        print("\n".join(json.load(f)))
PY
}

has_line() { grep -Fxq -- "$2" <<<"$1"; }

DRY=0; ENABLE_DISABLED=0; UNINSTALL=0
declare -A WANT=()
for arg in "$@"; do
  case "$arg" in
    --core|--review|--mcp|--design|--hud|--loop|--caveman|--memory|--gstack|--bmad|--ecc)
      WANT[${arg#--}]=1 ;;
    --all) for g in "${ALL[@]}"; do WANT[$g]=1; done ;;
    --dry-run) DRY=1 ;;
    --enable-disabled) ENABLE_DISABLED=1 ;;
    --uninstall) UNINSTALL=1 ;;
    --list)
      for g in "${ORDER[@]}"; do printf '%-8s %s\n' "$g" "${GROUPS_MAP[$g]}"; done
      exit 0 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; die "không hiểu tùy chọn: $arg" ;;
  esac
done

[[ $EUID -ne 0 ]] || die "chạy bằng user thường, không dùng sudo"
for cmd in claude git python3; do
  command -v "$cmd" >/dev/null || die "thiếu lệnh '$cmd'"
done

if (( UNINSTALL )); then
  (( ${#WANT[@]} == 0 )) || die "--uninstall không đi kèm nhóm; nó gỡ mọi plugin script đã cài"
  [[ -s $STATE_FILE ]] || { echo "Không có plugin nào do script này cài."; exit 0; }
  mapfile -t ids < "$STATE_FILE"
  state=$(plugin_state)
  left=()
  for id in "${ids[@]}"; do
    if ! has_line "$state" "installed $id"; then note "đã gỡ từ trước: $id"; continue; fi
    if (( DRY )); then note "sẽ gỡ: $id"; continue; fi
    if claude plugin uninstall "$id" </dev/null; then :; else left+=("$id"); fi
  done
  (( DRY )) && exit 0
  if (( ${#left[@]} )); then
    printf '%s\n' "${left[@]}" > "$STATE_FILE"
    die "chưa gỡ được: ${left[*]}"
  fi
  rm -f -- "$STATE_FILE"
  echo "Xong. Marketplace vẫn giữ lại; xem: claude plugin marketplace list"
  exit 0
fi

(( ${#WANT[@]} )) || WANT[core]=1

heavy=()
for g in gstack bmad ecc; do [[ -n ${WANT[$g]:-} ]] && heavy+=("$g"); done
(( ${#heavy[@]} <= 1 )) || die "chỉ chọn một bộ quy trình lớn, đang chọn: ${heavy[*]}"

state=$(plugin_state) || die "không đọc được cấu hình trong $CONFIG_DIR"
todo=(); enable=()
log "Kiểm tra (cấu hình: $CONFIG_DIR)"
for g in "${ORDER[@]}"; do
  [[ -n ${WANT[$g]:-} ]] || continue
  read -ra ids <<<"${GROUPS_MAP[$g]}"
  for id in "${ids[@]}"; do
    if has_line "$state" "disabled $id" && (( ! ENABLE_DISABLED )); then
      note "bỏ qua (bạn đang tắt): $id"
    elif has_line "$state" "installed $id" && has_line "$state" "disabled $id"; then
      note "sẽ bật lại: $id"
      enable+=("$id")
    elif has_line "$state" "installed $id"; then
      note "đã có: $id"
    else
      note "sẽ cài: $id"
      todo+=("$id")
    fi
  done
done

failed=()
if (( ! DRY )); then
  for id in "${enable[@]}"; do
    claude plugin enable "$id" --scope user </dev/null || failed+=("$id")
  done
fi

if (( ${#todo[@]} == 0 )); then
  (( ${#failed[@]} == 0 )) || die "không bật lại được: ${failed[*]}"
  echo; echo "Không có gì để cài."
  exit 0
fi

known=$(known_marketplaces)
declare -A seen=()
log "Marketplace"
for id in "${todo[@]}"; do
  m=${id##*@}
  [[ -z ${seen[$m]:-} ]] || continue
  seen[$m]=1
  if has_line "$known" "$m"; then
    if (( DRY )); then note "sẽ cập nhật: $m"; else claude plugin marketplace update "$m" </dev/null; fi
  else
    if (( DRY )); then note "sẽ thêm: $m (${MARKETPLACES[$m]})"; else claude plugin marketplace add "${MARKETPLACES[$m]}" </dev/null; fi
  fi
done

if (( DRY )); then echo; echo "Dry-run: chưa thay đổi gì."; exit 0; fi

log "Cài ${#todo[@]} plugin"
for id in "${todo[@]}"; do
  if claude plugin install "$id" --scope user </dev/null; then
    touch "$STATE_FILE"
    grep -Fxq -- "$id" "$STATE_FILE" || printf '%s\n' "$id" >> "$STATE_FILE"
  else
    failed+=("$id")
  fi
done

log "Bước tiếp theo"
note "Mở phiên Claude Code mới để nạp plugin."
[[ -n ${WANT[hud]:-} ]]    && note "claude-hud: làm theo mục 'Sau khi cài' trong README để gắn thanh trạng thái."
[[ -n ${WANT[gstack]:-} ]] && note "gstack: gõ /gstack:gstack-setup (cần Bun; lệnh này thêm hook vào settings.json)."
[[ -n ${WANT[memory]:-} ]] && note "claude-mem: thống kê ẩn danh bật sẵn; tắt bằng: npx claude-mem telemetry disable"
note "Xem token từng plugin: claude plugin details <plugin@marketplace>"
note "Gỡ những gì script đã cài: bash install.sh --uninstall"

(( ${#failed[@]} == 0 )) || die "cài lỗi: ${failed[*]}"
