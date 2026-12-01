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

  rm -rf -- "${mock_dir}"
}
