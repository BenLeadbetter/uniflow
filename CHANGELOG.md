# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.5.1](https://github.com/BenLeadbetter/uniflow/compare/0.5.0...HEAD) - 2026-12-06

### Performance

- A zoom moves its part out of its copy of the whole

## [0.5.0](https://github.com/BenLeadbetter/uniflow/compare/0.4.0...0.5.0) - 2026-12-06

### Features

- Lens-based reader zoom by @BenLeadbetter in [#1](https://github.com/BenLeadbetter/uniflow/pull/1)

### Bug Fixes

- Clippy complex type warning by @BenLeadbetter

## [0.4.0](https://github.com/BenLeadbetter/uniflow/compare/0.3.2...0.4.0) - 2026-07-20

### Features

- Improve effect API
- Merge vector of reader nodes by @BenLeadbetter
- Mutable watch callbacks by @BenLeadbetter

### Documentation

- Update docs by @BenLeadbetter

## [0.3.1](https://github.com/BenLeadbetter/uniflow/compare/0.3.0...0.3.1) - 2026-07-01

### Bug Fixes

- Ensure effect tasks are executed inside the spawned task

### Documentation

- Add quick start example to the central readme
- Add feature code examples to main readme

## [0.3.0](https://github.com/BenLeadbetter/uniflow/compare/0.2.1...0.3.0) - 2026-06-30

### Features

- Lager style readers
- Mappable context object
- Store builder | allowing middleware patterns

### Bug Fixes

- Clippy warnings in todo example

### Documentation

- Update documentation

## [0.2.1](https://github.com/BenLeadbetter/uniflow/compare/0.2.0...0.2.1) - 2026-02-22

### Features

- Todo example has a tui

### Bug Fixes

- Dispatching to the store requires &mut self

## [0.2.0](https://github.com/BenLeadbetter/uniflow/compare/0.1.0...0.2.0) - 2026-02-22

### Features

- Disconnect watchers
- Asynchronous dispatch and implicit reducer task
- Reducer can return async side effects

### Bug Fixes

- Typo in crate metadata
- Ownership of reactive-graph resources
- Leptos assertions when use signals in non-leptos context
- Crash on teardown due to access into disposed signal
- Clippy warnings
- Allow uniflow to be used in multithreaded contexts

### Documentation

- Update design with idea for an internal reducers task spawn
- Adds todo - handle potential dispatch errors
- Adds todo example project
- Add some detail to the top level readme

## [0.1.0](https://github.com/BenLeadbetter/uniflow/releases/tag/0.1.0) - 2026-02-16

### Features

- Initial commit
- Adds commit hooks
- Simple synchronous store API
- Readers - zoom into the state and retrieve the current value
- **executor:** Forward the executor concept on from leptos libs
- Watch a reader
- Get and watch are generic interfaces implemented by the store and readers

### Documentation

- High level concept design
- Revise design : build on top of lepton reactive_graph
- Adds readme
- Name rationale
- Roadmap

### New Contributors

- @BenLeadbetter made their first contribution
