# Changelog

## [4.1.0](https://github.com/voxpupuli/openvox-editor-services/tree/4.1.0) (2026-11-30)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/v4.0.1...4.1.0)

**Implemented enhancements:**

- Add documentation for neovim and emacs [\#108](https://github.com/voxpupuli/openvox-editor-services/pull/108) ([sebastianrakel](https://github.com/sebastianrakel))

**Fixed bugs:**

- Add files from root \(openvox-languageserver, openvox-languageserver-sidecar, ...\) also to the resulting gem [\#107](https://github.com/voxpupuli/openvox-editor-services/pull/107) ([sebastianrakel](https://github.com/sebastianrakel))
- ﻿Report parser validation errors as diagnostics and stop linter failures erasing files [\#93](https://github.com/voxpupuli/openvox-editor-services/pull/93) ([jay7x](https://github.com/jay7x))
- fix: update compile command [\#91](https://github.com/voxpupuli/openvox-editor-services/pull/91) ([rwaffen](https://github.com/rwaffen))

**Merged pull requests:**

- ci: --merge, --rebase, or --squash required when not running interactively [\#103](https://github.com/voxpupuli/openvox-editor-services/pull/103) ([rwaffen](https://github.com/rwaffen))

## [v4.0.1](https://github.com/voxpupuli/openvox-editor-services/tree/v4.0.1) (2026-11-09)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/v4.0.0...v4.0.1)

**Fixed bugs:**

- fix: repair/extend attributes completion [\#88](https://github.com/voxpupuli/openvox-editor-services/pull/88) ([jay7x](https://github.com/jay7x))

## [v4.0.0](https://github.com/voxpupuli/openvox-editor-services/tree/v4.0.0) (2026-11-06)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/v3.1.2...v4.0.0)

**Breaking changes:**

- Use `openvox` namespace for settings [\#80](https://github.com/voxpupuli/openvox-editor-services/pull/80) ([jay7x](https://github.com/jay7x))

**Implemented enhancements:**

- honor client editor settings for formatting and folding [\#81](https://github.com/voxpupuli/openvox-editor-services/pull/81) ([jay7x](https://github.com/jay7x))

**Fixed bugs:**

- fix: prevent puppet-lint failures from crashing the language server [\#83](https://github.com/voxpupuli/openvox-editor-services/pull/83) ([jay7x](https://github.com/jay7x))

## [v3.1.2](https://github.com/voxpupuli/openvox-editor-services/tree/v3.1.2) (2026-10-31)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/v3.1.1...v3.1.2)

**Fixed bugs:**

- fix: recognize packaged OpenVox Agent Ruby on Windows [\#71](https://github.com/voxpupuli/openvox-editor-services/pull/71) ([rwaffen](https://github.com/rwaffen))
- fix: Rubocop Lint/\* Offences  [\#50](https://github.com/voxpupuli/openvox-editor-services/pull/50) ([rwaffen](https://github.com/rwaffen))
- fix: Incomplete string escaping or encoding [\#49](https://github.com/voxpupuli/openvox-editor-services/pull/49) ([rwaffen](https://github.com/rwaffen))
- fix: handle security/code-scanning/1 by using File instead of IO [\#47](https://github.com/voxpupuli/openvox-editor-services/pull/47) ([rwaffen](https://github.com/rwaffen))

**Merged pull requests:**

- docs: update readme to reflect the state of the gem [\#74](https://github.com/voxpupuli/openvox-editor-services/pull/74) ([rwaffen](https://github.com/rwaffen))
- ci: merge method is set by merge\_group automatically [\#46](https://github.com/voxpupuli/openvox-editor-services/pull/46) ([rwaffen](https://github.com/rwaffen))
- test: try merge queue [\#45](https://github.com/voxpupuli/openvox-editor-services/pull/45) ([rwaffen](https://github.com/rwaffen))
- add some meta updates: switch to renovate, remove pr template, extend release docs [\#17](https://github.com/voxpupuli/openvox-editor-services/pull/17) ([rwaffen](https://github.com/rwaffen))

## [v3.1.1](https://github.com/voxpupuli/openvox-editor-services/tree/v3.1.1) (2026-07-18)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/v3.1.0...v3.1.1)

**Fixed bugs:**

- fix: use relative flag to fix autoload layout bug [\#14](https://github.com/voxpupuli/openvox-editor-services/pull/14) ([rwaffen](https://github.com/rwaffen))
- fix: patch autoload behavior [\#13](https://github.com/voxpupuli/openvox-editor-services/pull/13) ([rwaffen](https://github.com/rwaffen))

## [v3.1.0](https://github.com/voxpupuli/openvox-editor-services/tree/v3.1.0) (2026-07-03)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/v3.0.0...v3.1.0)

**Implemented enhancements:**

- feat: add document formatter [\#6](https://github.com/voxpupuli/openvox-editor-services/pull/6) ([rwaffen](https://github.com/rwaffen))

**Fixed bugs:**

- fix: patch startup problems with rvm rubies vs agent ruby [\#7](https://github.com/voxpupuli/openvox-editor-services/pull/7) ([rwaffen](https://github.com/rwaffen))

**Merged pull requests:**

- ci: add test suite verfication step, move markdownlint into ci [\#12](https://github.com/voxpupuli/openvox-editor-services/pull/12) ([rwaffen](https://github.com/rwaffen))
- feat: add markdown lint, labeler, release docu, update markdown files [\#11](https://github.com/voxpupuli/openvox-editor-services/pull/11) ([rwaffen](https://github.com/rwaffen))
- CI: pin external workflows [\#5](https://github.com/voxpupuli/openvox-editor-services/pull/5) ([bastelfreak](https://github.com/bastelfreak))

## [v3.0.0](https://github.com/voxpupuli/openvox-editor-services/tree/v3.0.0) (2026-07-02)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/v2.0.4...v3.0.0)

**Implemented enhancements:**

- fix: apply rubocop & fix tests [\#3](https://github.com/voxpupuli/openvox-editor-services/pull/3) ([rwaffen](https://github.com/rwaffen))
- feat: add CI workflow, update CODEOWNERS, and enhance release process [\#2](https://github.com/voxpupuli/openvox-editor-services/pull/2) ([rwaffen](https://github.com/rwaffen))
- feat: update perfoce fork to OpenVox [\#1](https://github.com/voxpupuli/openvox-editor-services/pull/1) ([rwaffen](https://github.com/rwaffen))

## [v2.0.4](https://github.com/voxpupuli/openvox-editor-services/tree/v2.0.4) (2024-04-24)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/v2.0.3...v2.0.4)

## [v2.0.3](https://github.com/voxpupuli/openvox-editor-services/tree/v2.0.3) (2024-04-17)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/v2.0.2...v2.0.3)

## [v2.0.2](https://github.com/voxpupuli/openvox-editor-services/tree/v2.0.2) (2024-04-15)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/v2.0.1...v2.0.2)

## [v2.0.1](https://github.com/voxpupuli/openvox-editor-services/tree/v2.0.1) (2024-02-14)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/v2.0.0...v2.0.1)

## [v2.0.0](https://github.com/voxpupuli/openvox-editor-services/tree/v2.0.0) (2023-11-27)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/v1.3.1...v2.0.0)

## [v1.3.1](https://github.com/voxpupuli/openvox-editor-services/tree/v1.3.1) (2023-03-15)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/1.3.0...v1.3.1)

## [1.3.0](https://github.com/voxpupuli/openvox-editor-services/tree/1.3.0) (2021-09-30)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/1.2.0...1.3.0)

## [1.2.0](https://github.com/voxpupuli/openvox-editor-services/tree/1.2.0) (2021-05-27)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/1.1.0...1.2.0)

## [1.1.0](https://github.com/voxpupuli/openvox-editor-services/tree/1.1.0) (2021-01-26)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/1.0.1...1.1.0)

## [1.0.1](https://github.com/voxpupuli/openvox-editor-services/tree/1.0.1) (2020-10-13)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/1.0.0...1.0.1)

## [1.0.0](https://github.com/voxpupuli/openvox-editor-services/tree/1.0.0) (2020-07-23)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.26.1...1.0.0)

## [0.26.1](https://github.com/voxpupuli/openvox-editor-services/tree/0.26.1) (2020-06-05)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.26.0...0.26.1)

## [0.26.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.26.0) (2020-04-30)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.25.0...0.26.0)

## [0.25.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.25.0) (2020-03-26)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.24.0...0.25.0)

## [0.24.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.24.0) (2020-01-27)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.23.0...0.24.0)

## [0.23.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.23.0) (2019-12-04)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.22.0...0.23.0)

## [0.22.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.22.0) (2019-09-23)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.21.0...0.22.0)

## [0.21.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.21.0) (2019-08-23)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.20.0...0.21.0)

## [0.20.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.20.0) (2019-07-12)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.19.1...0.20.0)

## [0.19.1](https://github.com/voxpupuli/openvox-editor-services/tree/0.19.1) (2019-05-29)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.19.0...0.19.1)

## [0.19.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.19.0) (2019-03-24)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.18.0...0.19.0)

## [0.18.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.18.0) (2019-02-05)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.17.0...0.18.0)

## [0.17.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.17.0) (2018-12-14)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.16.0...0.17.0)

## [0.16.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.16.0) (2018-11-30)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.15.1...0.16.0)

## [0.15.1](https://github.com/voxpupuli/openvox-editor-services/tree/0.15.1) (2018-10-30)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.15.0...0.15.1)

## [0.15.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.15.0) (2018-10-17)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.14.0...0.15.0)

## [0.14.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.14.0) (2018-08-16)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.13.0...0.14.0)

## [0.13.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.13.0) (2018-07-20)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.12.0...0.13.0)

## [0.12.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.12.0) (2018-06-01)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.11.0...0.12.0)

## [0.11.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.11.0) (2018-04-25)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.10.0...0.11.0)

## [0.10.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.10.0) (2018-03-28)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.9.0...0.10.0)

## [0.9.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.9.0) (2018-01-26)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.8.0...0.9.0)

## [0.8.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.8.0) (2017-11-18)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.7.2...0.8.0)

## [0.7.2](https://github.com/voxpupuli/openvox-editor-services/tree/0.7.2) (2017-10-27)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.7.0...0.7.2)

## [0.7.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.7.0) (2017-09-20)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.7.1...0.7.0)

## [0.7.1](https://github.com/voxpupuli/openvox-editor-services/tree/0.7.1) (2017-09-20)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.5.0...0.7.1)

## [0.5.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.5.0) (2017-07-21)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.6.0...0.5.0)

## [0.6.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.6.0) (2017-07-21)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.4.0...0.6.0)

## [0.4.0](https://github.com/voxpupuli/openvox-editor-services/tree/0.4.0) (2017-06-16)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.4.2...0.4.0)

## [0.4.2](https://github.com/voxpupuli/openvox-editor-services/tree/0.4.2) (2017-06-16)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.4.5...0.4.2)

## [0.4.5](https://github.com/voxpupuli/openvox-editor-services/tree/0.4.5) (2017-06-16)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/0.4.6...0.4.5)

## [0.4.6](https://github.com/voxpupuli/openvox-editor-services/tree/0.4.6) (2017-06-16)

[Full Changelog](https://github.com/voxpupuli/openvox-editor-services/compare/804559931cdefe5364e463ee904f68c1a8d7ed39...0.4.6)



\* *This Changelog was automatically generated by [github_changelog_generator](https://github.com/github-changelog-generator/github-changelog-generator)*
