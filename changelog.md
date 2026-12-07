# Change Log
This file contains all the notable changes done to the Ballerina time package through the releases.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.9.0] - 2026-12-05

### Changed

- [[#9872] For out-of-range `time:Utc` values, APIs that cannot return an error (e.g. `time:utcToString`, `time:utcToCivil`, `time:utcToEmailString`) now panic with a `time:FormatError` naming the supported range instead of a raw `DateTimeException`](https://github.com/ballerina-platform/ballerina-library/issues/9872)
- [[#9873] Civil values whose local time falls in a DST fall-back overlap now carry `which` (0 for the earlier, 1 for the later occurrence); outside an overlap the record is unchanged](https://github.com/ballerina-platform/ballerina-library/issues/9873)
- [[#9873] When a civil value has both a region `timeAbbrev` and a `utcOffset` that is valid for its local time, the offset selects the occurrence in a DST overlap (`which` is used only without such an offset)](https://github.com/ballerina-platform/ballerina-library/issues/9873)
- [[#9875] `time:civilFromString` now always returns `utcOffset`, including `{hours: 0, minutes: 0}` for a `Z` timestamp with or without seconds or a fraction (previously omitted for `...T10:15Z` and `...T10:15:30.52Z`)](https://github.com/ballerina-platform/ballerina-library/issues/9875)
- [[#9876] `time:civilFromEmailString` now returns a `time:FormatError` for impossible dates such as `Fri, 30 Feb 2025 10:15:30 GMT`, which were previously adjusted to the last day of the month](https://github.com/ballerina-platform/ballerina-library/issues/9876)

### Fixed

- [[#9860] Fix `time:getZone` and `new time:TimeZone(id)` panicking on an invalid zone ID](https://github.com/ballerina-platform/ballerina-library/issues/9860)
- [[#9869] Fix `time:Zone.utcFromCivil` panicking on an invalid `timeAbbrev` or date](https://github.com/ballerina-platform/ballerina-library/issues/9869)
- [[#9870] Fix `time:dateValidate` panicking when a date field is outside the 32-bit integer range](https://github.com/ballerina-platform/ballerina-library/issues/9870)
- [[#9871] Fix time APIs silently truncating out-of-range civil and duration fields, and rejecting seconds that round up to the next second](https://github.com/ballerina-platform/ballerina-library/issues/9871)
- [[#9872] Fix `time:Utc` values with large seconds or out-of-range fractions panicking or producing wrong results](https://github.com/ballerina-platform/ballerina-library/issues/9872)
- [[#9873] Fix `time:Zone.utcToCivil` results resolving to the wrong instant during a DST fall-back overlap. `time:utcFromCivil` and `time:civilToEmailString` with `PREFER_ZONE_OFFSET` still require `utcOffset`, which `Zone.utcToCivil` results do not carry](https://github.com/ballerina-platform/ballerina-library/issues/9873)
- [[#9874] Make `time:Zone.utcFromCivil` use the zone itself when the civil value has no `timeAbbrev`](https://github.com/ballerina-platform/ballerina-library/issues/9874)
- [[#9875] Fix `time:civilFromString` dropping seconds for lowercase input and setting `utcOffset` inconsistently for `Z`](https://github.com/ballerina-platform/ballerina-library/issues/9875)
- [[#9876] Fix `time:civilFromEmailString` rejecting valid RFC 5322 date-times, including `utcToEmailString` output, and `time:civilToEmailString` using the JVM default locale for day and month names](https://github.com/ballerina-platform/ballerina-library/issues/9876)
- [[#9881] Fix `time:civilAddDuration` and `time:Zone.civilAddDuration` ignoring `Duration.weeks`](https://github.com/ballerina-platform/ballerina-library/issues/9881)
- [[#9956] Fix concurrent first calls to `time:utcNow()` intermittently failing with `InvalidUpdate` or `TypeCastError`](https://github.com/ballerina-platform/ballerina-library/issues/9956)

## [2.8.4] - 2026-10-16

### Changed

- [[#9301] Regroup standard library packages under new Area categories](https://github.com/ballerina-platform/ballerina-library/issues/9301)

## [2.8.2] - 2026-10-02
### Changed

[[#9111] Updated Keywords and Reformat README for Connector Store Discoverability](https://github.com/ballerina-platform/ballerina-library/issues/9111)

## [2.7.0] - 2025-03-12
### Added

- [Add support for custom time duration calculations](https://github.com/ballerina-platform/ballerina-library/issues/6840)

## [2.5.0] - 2024-09-12
### Fixed
- [When converting a `time:Civil` with time-zone information to a string using `time:civilToString` API error is thrown](https://github.com/ballerina-platform/ballerina-library/issues/6986)

## [2.3.0] - 2023-06-30
### changed
- [Mark Standard Libraries as GraalVM Compatible](https://github.com/ballerina-platform/ballerina-standard-library/issues/4568)
- [Add support for inferring utc offset for zulu time(Z) in utcFromCivil and civilToString APIs](https://github.com/ballerina-platform/module-ballerina-time/pull/459) 

## [2.2.4]
### changed
- [Update error message for unsupported input strings in UtcFromString](https://github.com/ballerina-platform/ballerina-standard-library/issues/3808) 

## [2.2.3]
### Changed
- [API docs updated](https://github.com/ballerina-platform/ballerina-standard-library/issues/3463)

## [2.2.1] - 2022-03-01
### Fixed
- [Remove unnecessary condition when Civil to Email string conversion with time:PREFER_TIME_ABBREV](https://github.com/ballerina-platform/ballerina-standard-library/issues/2626)

## [2.1.0] - 2021-04-02 
### Added 
- [Add time zone handling APIs](https://github.com/ballerina-platform/ballerina-standard-library/issues/1059)

## [2.0.0-alpha6] - 2021-04-02
### Added
- [Enable APIs to use email typed date time strings](https://github.com/ballerina-platform/ballerina-standard-library/issues/1117)
    - convert a given UTC to an email string
    - convert a given Civil to an email string
    - convert a given email string to Civil
