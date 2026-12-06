{
  description = "uniflow — a unidirectional data flow state management library";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, rust-overlay, ... }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f (
            import nixpkgs {
              inherit system;
              overlays = [ rust-overlay.overlays.default ];
            }
          )
        );
    in
    {
      devShells = forAllSystems (
        pkgs:
        let
          # `update-changelog <version>`: prepend the commits since the last tag to
          # CHANGELOG.md as release <version> (see cliff.toml).
          updateChangelog = pkgs.writeShellApplication {
            name = "update-changelog";
            runtimeInputs = [
              pkgs.git
              pkgs.git-cliff
            ];
            text = ''
              if [ "$#" -ne 1 ]; then
                echo "usage: update-changelog <version>   e.g. update-changelog 0.5.0" >&2
                exit 1
              fi
              version="$1"

              cd "$(git rev-parse --show-toplevel)"

              if [ ! -f CHANGELOG.md ]; then
                echo "update-changelog: CHANGELOG.md not found" >&2
                exit 1
              fi
              if git rev-parse -q --verify "refs/tags/$version" >/dev/null; then
                echo "update-changelog: tag $version already exists" >&2
                exit 1
              fi

              # NOTE: the GitHub API (for usernames and new contributors) works without a
              # token but is rate limited, so borrow the gh CLI's token when there is one.
              if [ -z "''${GITHUB_TOKEN:-}" ] && command -v gh >/dev/null; then
                GITHUB_TOKEN="$(gh auth token 2>/dev/null || true)"
                export GITHUB_TOKEN
              fi

              git cliff --unreleased --tag "$version" --prepend CHANGELOG.md
            '';
          };
        in
        {
          default = pkgs.mkShell {
            packages = [
              # Latest stable toolchain; `nix flake update` moves it forward.
              (pkgs.rust-bin.stable.latest.default.override {
                extensions = [
                  "rust-src"
                  "rust-analyzer"
                ];
              })
              # Runs the development commands in the justfile.
              pkgs.just
              # Manages the Python environment for the git hooks (pyproject.toml).
              pkgs.uv
              pkgs.python3
              # Generates CHANGELOG.md (cliff.toml); `update-changelog` wraps it.
              pkgs.git-cliff
              updateChangelog
            ];

            # NOTE: uv uses the Nix-provided Python rather than downloading its own,
            # so the whole toolchain stays pinned by flake.lock.
            env = {
              UV_PYTHON = "${pkgs.python3}/bin/python3";
              UV_PYTHON_DOWNLOADS = "never";
            };

            shellHook = ''
              # Create or update .venv from uv.lock, and put its tools (pre-commit) on PATH.
              uv sync --frozen --quiet
              export PATH="$PWD/.venv/bin:$PATH"

              # Use the repo's commit message template. NOTE: only when none is set
              # for this clone, so a personal template set with `git config --local` wins.
              git config --local --get commit.template >/dev/null \
                || git config --local commit.template COMMIT_MESSAGE_TEMPLATE

              # Install the git hooks if they are missing, so a clone is checked from its
              # first commit. NOTE: the hook environments are built on first use, not here,
              # to keep entering the shell fast. Set UNIFLOW_SKIP_HOOKS=1 (in .envrc.local,
              # say) to manage the hooks yourself with `just install-hooks`.
              if [ -z "''${UNIFLOW_SKIP_HOOKS:-}" ]; then
                for hook in pre-commit commit-msg; do
                  [ -f "$(git rev-parse --git-path hooks/$hook)" ] \
                    || pre-commit install --hook-type "$hook" >/dev/null
                done
              fi
            '';
          };
        }
      );

      formatter = forAllSystems (pkgs: pkgs.nixfmt-rfc-style);
    };
}
