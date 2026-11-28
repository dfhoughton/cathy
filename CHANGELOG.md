## [0.2.0] - 2026-11-28

### Changed

- `Cathy#add` now locates existing items in O(1) via an internal hash index instead of a linear scan, making repeated adds of known items dramatically faster (roughly 30x in benchmarks with thousands of distinct items)
- `Cathy#pick` uses an iterative tree walk and no longer allocates temporary arrays when memoizing child lookups
- Minimum supported Ruby version is now 3.1
- Items are now identified by hash semantics (`eql?`/`hash`), consistent with the existing behavior of `Cathy#counts`

### Added

- GitHub Actions CI running the test suite across supported Ruby versions and Standard linting
- Expanded test coverage: empty distributions, single-item distributions, on-the-fly updates, non-symbol items (including `nil`), and continued adds after deserialization
- RBS type signatures for the public API

## [0.1.0] - 2022-10-01

- Initial release
