#!/usr/bin/env bats

setup() {
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/.." && pwd)"
}

@test "bash scripts pass syntax check" {
  run bash -n \
    "${REPO_ROOT}/install.sh" \
    "${REPO_ROOT}/update.sh" \
    "${REPO_ROOT}/uninstall.sh" \
    "${REPO_ROOT}/github/dpkg-github.sh"
  [ "$status" -eq 0 ]
}

@test "zsh/.zshrc passes syntax check" {
  run zsh -n "${REPO_ROOT}/zsh/.zshrc"
  [ "$status" -eq 0 ]
}

@test "zsh/.zshrc has no nocorrect aliases and uses setopt CORRECT" {
  run grep -nE '^[^#]*nocorrect' "${REPO_ROOT}/zsh/.zshrc"
  [ "$status" -ne 0 ]

  run grep -nE '^[^#]*ENABLE_CORRECTION="true"' "${REPO_ROOT}/zsh/.zshrc"
  [ "$status" -ne 0 ]

  grep -q '^setopt CORRECT$' "${REPO_ROOT}/zsh/.zshrc"
  grep -q "^alias sudo='sudo '\$" "${REPO_ROOT}/zsh/.zshrc"
}

@test "free_space clears previous FREE_SPACE_* variables" {
  run zsh -c "
    $(sed -n '/^function free_space()/,/^}/p' "${REPO_ROOT}/zsh/.zshrc")
    export FREE_SPACE_RED='99%'
    export FREE_SPACE_YELLOW='92%'
    export FREE_SPACE_GREEN='10%'
    free_space
    env | grep -c '^FREE_SPACE_'
  "
  [ "$status" -eq 0 ]
  [ "$output" = "1" ]
}

@test "dpkg-github.sh -h prints usage and exits 0" {
  run bash "${REPO_ROOT}/github/dpkg-github.sh" -h
  [ "$status" -eq 0 ]
  [[ "$output" == *"Usage:"* ]]
}

@test "dpkg-github.sh rejects invalid option" {
  run bash "${REPO_ROOT}/github/dpkg-github.sh" -Z
  [ "$status" -ne 0 ]
}

@test "dpkg-github.sh -u and -v parse mocked GitHub release JSON" {
  local mock_dir
  mock_dir="$(mktemp -d)"

  cat >"${mock_dir}/curl" <<'EOF'
#!/usr/bin/env bash
cat <<'JSON'
{
  "assets": [
    { "browser_download_url": "https://github.com/lsd-rs/lsd/releases/download/v1.2.0/lsd-musl_1.2.0_amd64.deb" },
    { "browser_download_url": "https://github.com/lsd-rs/lsd/releases/download/v1.2.0/lsd_1.2.0_amd64.deb" },
    { "browser_download_url": "https://github.com/lsd-rs/lsd/releases/download/v1.2.0/lsd_1.2.0_amd64_xz.deb" }
  ]
}
JSON
EOF
  chmod +x "${mock_dir}/curl"

  run env PATH="${mock_dir}:${PATH}" bash "${REPO_ROOT}/github/dpkg-github.sh" -a amd64 -u lsd-rs/lsd
  [ "$status" -eq 0 ]
  [ "$output" = "https://github.com/lsd-rs/lsd/releases/download/v1.2.0/lsd_1.2.0_amd64.deb" ]

  run env PATH="${mock_dir}:${PATH}" bash "${REPO_ROOT}/github/dpkg-github.sh" -a amd64 -v lsd-rs/lsd
  [ "$status" -eq 0 ]
  [ "$output" = "1.2.0" ]

  cat >"${mock_dir}/dpkg-deb" <<'EOF'
#!/usr/bin/env bash
echo "Allowed types: gzip, xz, none."
EOF
  chmod +x "${mock_dir}/dpkg-deb"

  run env PATH="${mock_dir}:${PATH}" bash "${REPO_ROOT}/github/dpkg-github.sh" -a amd64 -u lsd-rs/lsd
  [ "$status" -eq 0 ]
  [ "$output" = "https://github.com/lsd-rs/lsd/releases/download/v1.2.0/lsd_1.2.0_amd64_xz.deb" ]

  run env PATH="${mock_dir}:${PATH}" bash "${REPO_ROOT}/github/dpkg-github.sh" -a amd64 -v lsd-rs/lsd
  [ "$status" -eq 0 ]
  [ "$output" = "1.2.0" ]

  rm -rf -- "${mock_dir}"
}

@test "starship.toml is modernized and free of legacy NFv2 glyphs" {
  local cfg="${REPO_ROOT}/starship/starship.toml"
  grep -q '^\$schema' "$cfg" || grep -q '^"\$schema"' "$cfg"
  grep -q '^\[os\]$' "$cfg"
  grep -q '^\[line_break\]$' "$cfg"

  ! grep -q 'command_timeout = 60000' "$cfg"
  ! grep -q 'python_binary = "python"' "$cfg"
  ! grep -q 'STARSHIP_DISTRO' "$cfg"
  ! grep -q '' "$cfg"
  ! grep -q 'ﴣ' "$cfg"
}

@test "zsh/.zshrc keeps alias uos and drops STARSHIP_DISTRO" {
  grep -q 'alias uos=' "${REPO_ROOT}/zsh/.zshrc"
  ! grep -q 'STARSHIP_DISTRO' "${REPO_ROOT}/zsh/.zshrc"
  ! grep -q 'ﴣ' "${REPO_ROOT}/zsh/.zshrc"
}

@test "starship print-config and prompt succeed without warnings" {
  if ! command -v starship >/dev/null 2>&1; then
    skip "starship is not installed"
  fi

  local err_file
  err_file="$(mktemp)"

  run env TERM=xterm-256color STARSHIP_CONFIG="${REPO_ROOT}/starship/starship.toml" bash -c 'starship print-config >/dev/null 2>"$1"' _ "$err_file"
  [ "$status" -eq 0 ]
  [ ! -s "$err_file" ]

  run env TERM=xterm-256color STARSHIP_CONFIG="${REPO_ROOT}/starship/starship.toml" bash -c 'starship prompt --status=0 --path="$1" 2>"$2"' _ "${REPO_ROOT}" "$err_file"
  [ "$status" -eq 0 ]
  [ ! -s "$err_file" ]
  [[ "$output" == *"╭┤"* ]]
  [[ "$output" == *"│"* ]]
  [[ "$output" == *"╰─"* ]]

  rm -f -- "$err_file"
}
