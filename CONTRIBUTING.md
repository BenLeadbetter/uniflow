# Contributing to uniflow

[DESIGN.md](DESIGN.md) describes the architecture and [ROADMAP.md](ROADMAP.md) what is
done and what is planned.

## Setting up

The repo has a Nix flake whose dev shell has everything you need: the stable Rust
toolchain (with `rust-src` and `rust-analyzer`), [`just`](https://github.com/casey/just),
[pre-commit](https://pre-commit.com) for the git hooks and
[git-cliff](https://git-cliff.org) for the changelog, all pinned by `flake.lock`.

```sh
nix develop
```

If you use [direnv](https://direnv.net/), the `.envrc` enters that shell for you whenever
you `cd` into the repo. Approve it once:

```sh
direnv allow
```

[nix-direnv](https://github.com/nix-community/nix-direnv) is optional, but it caches the
shell so entering the directory stays fast. Put any personal settings in `.envrc.local`,
which git ignores.

You don't need Nix. A stable Rust toolchain and `just` are enough to build and test. For
the hooks, also install pre-commit (`brew install pre-commit`).

`just` with no arguments lists the development commands.

## Git hooks

The repo uses [pre-commit](https://pre-commit.com) to run checks on every commit. The
configuration is in [.pre-commit-config.yaml](.pre-commit-config.yaml). The Nix dev shell
installs the hooks when you enter it, if they are missing. The first commit afterwards
takes a minute while pre-commit builds the hook environments.

To manage the hooks yourself, set `UNIFLOW_SKIP_HOOKS=1` (for example in `.envrc.local`)
and use `just install-hooks` and `just uninstall-hooks`. Without Nix, run
`just install-hooks` once.

There are two hooks:

- **On commit**, the hooks check the staged files:
  - the standard [pre-commit-hooks](https://github.com/pre-commit/pre-commit-hooks)
    checks: merge conflict markers, large files, private keys, case conflicts, symlinks,
    shebangs, valid TOML and YAML, line endings, trailing whitespace and final newlines;
  - `cargo fmt` for Rust;
  - [Prettier](https://prettier.io) for Markdown;
  - [taplo](https://taplo.tamasfe.dev) for TOML, configured in [.taplo.toml](.taplo.toml);
  - [codespell](https://github.com/codespell-project/codespell) for spelling. It fixes
    what it finds. Add any word it gets wrong for this repo to
    [codespell-ignore](codespell-ignore), one per line, in lowercase.
- **On the commit message**, a hook checks that it follows
  [Conventional Commits](https://www.conventionalcommits.org): `type(scope): description`,
  for example `feat(reader): adds lens zoom`. codespell also fixes typos in the
  message. [COMMIT_MESSAGE_TEMPLATE](COMMIT_MESSAGE_TEMPLATE) lists the types. The Nix dev
  shell makes it this clone's commit template (`commit.template` in `.git/config`), so git
  opens your editor with it. It leaves a template you have already set for this clone
  alone. Without Nix, run `git config commit.template COMMIT_MESSAGE_TEMPLATE` once.

The formatters rewrite files in place. When a hook changes something, the commit stops:
look at the changes, stage them and commit again. `just check` runs every hook over the
whole repo, and `just uninstall-hooks` removes them.

## Continuous integration

[The Rust workflow](.github/workflows/rust.yml) runs on every push to `main` and every pull
request. It runs `cargo test` on the latest Ubuntu, macOS and Windows runners, and checks
`cargo fmt` and `cargo clippy` (with warnings as errors) on Ubuntu. `just test` and
`just lint` run the same checks locally.

[pre-commit.ci](https://pre-commit.ci) runs the commit-time hooks over every pull request,
except `cargo fmt`, which the Rust workflow covers. When a hook changes something, it
pushes a `style:` commit with the fixes to the pull request's branch. Once a month it also
opens a pull request that updates the hooks' versions.

## Changelog

[CHANGELOG.md](CHANGELOG.md) is generated from the commit messages by
[git-cliff](https://git-cliff.org), configured in [cliff.toml](cliff.toml). It lists
`feat`, `fix`, `perf` and `docs` commits, grouped by release, plus each release's new
contributors. Other commit types are left out, so pick the type with the changelog in
mind.

Before tagging a release, run `update-changelog <version>` in the Nix dev shell (for
example `update-changelog 0.5.0`). It adds the commits since the last tag to the top of
the changelog as that version. It doesn't create the tag or change `Cargo.toml`. Review
the result and commit it with the version bump. Release tags have no `v` prefix.

git-cliff asks the GitHub API for usernames and first-time contributors. That works
without a token but is rate limited, so `update-changelog` uses `GITHUB_TOKEN` (set it in
`.envrc.local`, say) or, failing that, the token of a logged-in `gh` CLI.
