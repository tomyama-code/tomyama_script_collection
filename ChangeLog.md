# Change Log

## [Unreleased]
### Added
- xxx

## [0.3.42] - 2026-12-15
### Changed
- Added documentation regarding time conversion.
  - `c` [1.05.038]
  - `cprintf` [1.01.008]
  - `timezone_id` [1.01.023]

## [0.3.41] - 2026-12-14
### Changed
- `cprintf` [1.01.007]
  - Changes to documents only.
- `tests/cprintf.t` [r1.3]
  - Added a step to extend the FTCalc module timeout to 3 seconds when performing coverage measurement.
- `FTCalc.pm` [1.01.027]
  - Modified the timeout message to include the timeout duration.
- `tests/FTCalc.pm.t` [r1.8]
  - Added code to ensure that the timeout is changed from 1 second to 3 seconds only when performing coverage measurement.
  - Patched the generated template script during testing.
    - Updated it so that the modules being 'use'd refer to their pre-distribution paths rather than their installation locations.
    - Changed the timeout to 3 seconds during coverage measurement.

## [0.3.40] - 2026-12-12
### Changed
- Added the '--force-color' and '-c' options.
  - `cprintf` [1.01.006]

## [0.3.39] - 2026-12-11
### Added
- New script
  - `cprintf` [1.01.004]

### Changed
- Added a section introducing `cprintf`.
  - `c` [1.05.037]

## [0.3.38] - 2026-12-09
### Added
- `c` [1.05.036]
  - Add a function
    - geo_angular_distance()
    - moon_angular_distance()

### Changed
- `c` [1.05.036]
  - Add angular distance to the return value
    - geo_all_m()
    - geo_all_km()
    - moon_all_m()
    - moon_all_km()

## [0.3.37] - 2026-10-14
### Changed
- Aligned the coding style with that of other scripts.
  - `cl` [1.02.043]
  - `fill` [1.01.015]
  - `mark` [1.02.029]
  - `timezone_id` [1.01.022]

## [0.3.36] - 2026-09-25
### Changed
- `mark` [1.02.027]
  - Added support for correctly handling wide-character boundaries (character count) (`use utf8;`).
  - There was an issue with the logic for returning arguments to `@ARGV` after parsing the arguments for `-f` and determining that a specific argument did not belong to `-f`.
    Because the arguments were being returned to the end of the list instead of the beginning, a bug occurred where the order of the arguments was altered.

## [0.3.35] - 2026-09-24
### Changed
- `mark` [1.02.025]
  - Fixed an issue where certain variables required initialization each time an input file was opened.
    - Resolved a problem where extra lines were sometimes output when processing multiple files.
- `tools/build_script.sh` [1.10]
  - Changed the variable name because it was odd.

## [0.3.34] - 2026-09-22
### Changed
- Minor changes to the document.
  - `tools/gen_autotools_input.pl` [1.16]
    - Stopped using Text::Diff (a non-core Perl module)
  - `tools/create_CATALOG.sh` [1.20]
    - Modified to embed the revision number of `create_CATALOG.sh` into `CATALOG.md`.
    - Modified to generate links when `*.md` files are found in the `--help` output.

## [0.3.33] - 2026-09-21
### Changed
- `tools/create_CATALOG.sh` [1.18]
  - Added a check to distinguish between directories cloned via Git and those created by extracting a tarball.
  - Refactored the logic of the `sh_is_it_under_development` subroutine.
- Rename the file.
  - [2.118] `tools/GenAutotoolsAcAm_UserFile.pl` -> `tools/GenAutotoolsInput_UserFile.pl`
  - [1.15]  `tools/gen_autotools_acam.pl`        -> `tools/gen_autotools_input.pl`

## [0.3.32] - 2026-09-20
### Added
- `FTCalc.pm` [1.01.026]
  - Added a template generation feature.

### Changed
- `tools/create_CATALOG.sh` [1.16]
  - Added `under_development_flag`.
  - Changed the logic so that document updates are determined based on the modification timestamp during development,
    but by checking revision numbers otherwise.
    - This change should prevent unnecessary updates in repositories like Git that do not preserve file timestamps.

## [0.3.31] - 2026-09-19
### Changed
- Modified to embed the script version in the document.
  - `c`               [1.05.034]
  - `cl`              [1.02.042]
  - `domsort`         [1.01.013]
  - `fill`            [1.01.014]
  - `FTCalc.pm`       [1.01.025]
  - `holiday`         [1.01.013]
  - `mark`            [1.02.024]
  - `timezone_id`     [1.01.021]
  - `tsc_bin_path.pl` [1.01.010]
  - `tools/build_script.sh` [1.8]
  - `tools/create_CATALOG.sh` [1.15]
  - `tools/gen_autotools_acam.pl` [1.14]
  - `tools/GenAutotoolsAcAm_UserFile.pm` [2.116]

## [0.3.30] - 2026-09-18
### Changed
- Minor changes to the test script.

## [0.3.29] - 2026-09-17
### Changed
- `timezone_id` [1.01.020]:
  - Minor changes to locale files.
  - Rename the existing Japanese locale data file.
    - timezone_id.tab.ja_JP -> timezone_id.tab.ja

## [0.3.28] - 2026-09-16
### Changed
- `timezone_id` [1.01.019]:
  - Fixed the implementation around set_locale(), as it was behaving strangely.

## [0.3.27] - 2026-09-15
### Changed
- `timezone_id` [1.01.018]:
  - Bug fix for the set_locale() function.

## [0.3.26] - 2026-09-15
### Changed
- Minor changes to the test environment.

## [0.3.25] - 2026-09-14
### Changed
- Minor changes to the test environment.

## [0.3.24] - 2026-09-13
### Changed
- `FTCalc.pm` [1.23]
  - Changed to use a locally prepared handle instead of STDOUT or STDERR when outputting wide strings.
- `tsc_bin_path.pl` [1.8]
  - To account for the possibility of wide characters being output, I added the `use bytes;` declaration and modified the code to use `syswrite()`, which bypasses the `:utf8` output layer.

## [0.3.23] - 2026-09-11
### Changed
- Added minimum Perl version requirements.
  - FTCalc.pm       : use 5.022_000;
  - c               : use 5.022_000;
  - cl              : use 5.008_009;
  - domsort         : use 5.014_000;
  - fill            : use 5.014_000;
  - holiday         : use 5.014_000;
  - mark            : use 5.014_000;
  - timezone_id     : use 5.014_000;
  - tsc_bin_path.pl : use 5.014_000;
- `FTCalc.pm` [1.19]:
  - Fixed an issue where calculations could not be performed when `use utf8` was enabled in the calling code and a formula containing full-width characters was passed.
- Note: The Perl version in the Cygwin environment has been updated from v5.40.3 to v5.44.0.
  - Consequently, Perl v5.44 has been added to the test environment starting with this release.

### Added
- `tests/perlbrew_interactive`:
  - A wrapper script for invoking frequently used perlbrew patterns.

## [0.3.22] - 2026-09-07
### Changed
- Made it compatible with older Perl environments.
  - Test environments where operation was verified
    (* indicates environments added this time)
    - Windows 10 Cygwin  perl: v5.40.3
    - CentOS 9 Stream    perl: v5.32.1
    - Android Termux     perl: v5.42.0
    - KNOPPIX V9.1       perl: v5.32.1
    - KNOPPIX V8.6.1     perl: v5.28.1 *
    - KNOPPIX V7.6.1     perl: v5.22.1 *
    - FreeBSD 15.1       perl: v5.42.3
- Only the test cases were modified.
  - tests/c.t [1.61]:
    - Changed the expected values ​​for some test cases on versions of Perl older than v5.30.0.

## [0.3.21] - 2026-09-06
### Changed
- `c` [1.05.030]:
  - Since `head()`, `tail()`, `sample()`, and `uniq()` in `List::Util` are relatively new functions,
    I switched to using custom implementations.
    - List::Util::head  : 1.50  Perl 5.28.0 (2018-05-20)
    - List::Util::tail  : 1.50  Perl 5.28.0 (2018-05-20)
    - List::Util::sample: 1.54  Perl 5.32.0 (2020-05-20)
    - List::Util::uniq  : 1.45  Perl 5.26.0 (2017-05-30)

## [0.3.20] - 2026-09-05
### Changed
- Added support for building packages in FreeBSD environments.
  - Modified the first line (shebang) of the script.
    - FreeBSD uses a specific path for invoking Perl (`/usr/local/bin/perl`).
    - Changed `#!/usr/bin/perl` to `#!/usr/bin/env perl`.

## [0.3.19] - 2026-09-04
### Changed
- `mark` [1.02.021]:
  - Changed the specifications for the `*** skip ***` output.
    - Changed the label: `*** skip ***` -> `*** (filtered) ***`
    - Changed the timing of the output.
      - Before: When outputting a matching line.
      - After : When a sequence of non-matching lines confirms that skipping is taking place.
    - `*** (filtered) ***` is now displayed even if there are no matching lines at all.

## [0.3.18] - 2026-09-03
### Added
- `c` [1.05.028]:
  - Added unit conversion functions:
    - ft2meter( FT ) --Convert-to--> METER
    - meter2ft( METER ) --Convert-to--> FT

### Changed
- `mark` [1.02.018]:
  - Fixed a bug where, when using the `--head-tail` option,
    if the first line matched a keyword,
    the `head` line count took precedence,
    resulting in one less line being output.

## [0.3.17] - 2026-09-02
### Changed
- `mark` [1.02.017]:
  - Fixed a script that was no longer operating on a line-by-line basis (likely since it was rewritten in Perl).
    - I was aware of this issue, but since my current role doesn't involve checking logs, I had left it unaddressed.
    - It should be able to handle input like `tail -f` as well.

## [0.3.16] - 2026-08-30
### Added
- `mark` [1.02.013]:
  - Added the '--head-tail' options.

### Changed
- `mark` [1.02.013]:
  - Introduced the 'Getopt::Long' module and rewrote the argument parsing logic.

## [0.3.15] - 2026-08-29
### Added
- `timezone_id` [1.01.011]:
  - Added the '--sort-order-by' options.

## [0.3.14] - 2026-08-28
### Added
- `timezone_id.tab.ja_JP`:
  - Added a file for the Japanese locale.
- `timezone_id` [1.01.009]:
  - Enabled filtering using Japanese keywords.
  - Added a 'type' column to the data.

## [0.3.13] - 2026-08-26
### Added
- `timezone_id` [1.01.005]:
  - Added the '--banner' and '-b' options.

## [0.3.12] - 2026-08-25
### Added
- `timezone_id` [1.01.003]:
  - Added the '--ignorecase' and '-i' options.

## [0.3.11] - 2026-08-24
### Added
- Added a script.
  - `timezone_id` [1.01.001]: List IANA timezone IDs.

## [0.3.10] - 2026-08-19
### Changed
- `c` [1.05.026]:
  - Removed the use of `Pos` when processing `+` as a unary operator.
  - Modified the `the_solar_system()` function to accept multiple celestial bodies.
  - Enabled the specification of '0-' (indicating no upper limit) in the `O_ARGC` column of `%TableProvider::operators`.
    - While existing variable-argument (VA) definitions also lack an upper limit, their lower limit is fixed at 1; consequently, a notation allowing the specification of a lower limit became necessary.

## [0.3.9] - 2026-08-18
### Added
- `c` [1.05.024]
  - Added functions:
    - local2gmt()
    - gmt2local()

### Changed
- `c` [1.05.024]
  - Modified the "-" operator to function not only as a binary operator but also as a sign indicating positive or negative values ​​(unary operator).
    - "-pi" => "-3.14159265359"

## [0.3.8] - 2026-08-17
### Changed
- `c` [1.05.022]:
  - Modified GetToken().
    - Added support for scientific notation for operands.
      - '1.2e-3' => '0.0012'

## [0.3.7] - 2026-08-16
### Changed
- `c` [1.05.020]
  - Modified the specification for `NumberToString()`.
    - Improved precision when converting to scientific notation.
- Updated `the_solar_system()` and `km_h_to()` to display tooltips even when returning a scalar value.

## [0.3.6] - 2026-08-15
### Added
- `c` [1.05.019]: Cleaning up the code.

## [0.3.5] - 2026-08-14
### Added
- `c` [1.05.014]:
  - Added a GIS function.
    - the_solar_system( [ COLUMN, CELESTIAL_BODY ] ):

## [0.3.4] - 2026-08-12
### Added
- `c` [1.05.012]
  - Added a function for velocity conversion.
    - km_per_h( I<VALUE> [, I<TARGET_UNIT> ] )
    - mph( I<VALUE> [, I<TARGET_UNIT> ] )
    - kn( I<VALUE> [, I<TARGET_UNIT> ] )
    - m_per_s( I<VALUE> [, I<TARGET_UNIT> ] )
    - Mach( I<VALUE> [, I<TARGET_UNIT> ] )
    - speed_of_light( I<VALUE> [, I<TARGET_UNIT> ] )

### Changed
- `c` [1.05.012]
  - Rename function.
    - kgf_cm2() -> kgf_per_cm2()

## [0.3.3] - 2026-08-10
### Added
- `c` [1.05.009]:
  - Added a GIS function.
    - gis_mercator_y( LAT_RAD ):
      - return log( tan( ( pi / 4 ) + ( LAT_RAD / 2 ) ) );
    - gis_miller_y( LAT_RAD ):
      - return gis_mercator_y( LAT_RAD * 0.8 ) * 1.25;

## [0.3.2] - 2026-08-08
### Added
- `c` [1.05.008]:
  - Added a unit conversion function.
    - kPa( KILO_PASCAL [, TARGET_UNIT ] )
    - kgf_cm2( KGF_CM2 [, TARGET_UNIT ] )
    - PSI( PSI [, TARGET_UNIT ] )
    - bar( BAR [, TARGET_UNIT ] )
    - au2km( AU ) --Convert-to--> KILOMETER
    - km2au( KILOMETER ) --Convert-to--> AU

### Changed
- `c` [1.05.008]:
  - Merged the mechanism for replacing constants such as SAKUBOU and CHIJIKU into the user-defined constant mechanism.

## [0.3.1] - 2026-08-07
### Changed
- Changed the mechanism to execute tests in-process.
  - `domsort` [1.01.008]
  - `tests/domsort.t` [1.3]
- `tests/Tester.pm` [1.10]
  - Added the get_stdout() method.

## [0.2.91] - 2026-08-06
### Changed
- Changed the mechanism to execute tests in-process.
  - `mark` [1.02.009]
  - `tests/mark.t` [1.2]
- `c` [1.05.003]: Minor edits to the document.

## [0.2.90] - 2026-08-04
### Changed
- `c` [1.05.002]:
  - Changed the specification for outputting Reverse Polish Notation.
    - Output now occurs only when the `--rpn` or `--debug` option switch is specified.
- `fill` [1.01.009]:
  - Added the --force-color option switch.
- Changed the mechanism to execute tests in-process.
  - `tests/fill.t` [1.2]

## [0.2.89] - 2026-08-03
### Changed
- `c` [1.04.208]:
  - Added the version number to the banner message.
  - Renamed function
    - radius_of_lat() -> geo_radius_of_lat_circle()

### Added
- `c` [1.04.208]:
  - Added a function to measure the moon.
    - moon2xyz()
    - moon_radius_of_lat_circle()

## [0.2.88] - 2026-08-02
### Added
- `c` [1.04.206]:
  - Added a function to measure the moon.
    - great-circle (shortest path)
      - moon_distance_m( A_LAT, A_LON, B_LAT, B_LON ): Returns distance (in meters) from A to B.
      - moon_distance_km( A_LAT, A_LON, B_LAT, B_LON ): Returns the distance (in kilometers) from A to B.
      - moon_azimuth( A_LAT, A_LON, B_LAT, B_LON ): Returns the azimuth (in degrees) of the from A to B.
      - moon_dist_m_and_azimuth( A_LAT, A_LON, B_LAT, B_LON ): Returns the distance (in meters) and azimuth (in degrees) from A to B.
      - moon_dist_km_and_azimuth( A_LAT, A_LON, B_LAT, B_LON ): Returns the distance (in kilometers) and azimuth (in degrees) from A to B.
    - rhumb line
      - moon_rl_distance_m( A_LAT, A_LON, B_LAT, B_LON ): Returns the distance (in meters) from A to B.
      - moon_rl_distance_km( A_LAT, A_LON, B_LAT, B_LON ): Returns the distance (in kilometers) from A to B.
      - moon_rl_azimuth( A_LAT, A_LON, B_LAT, B_LON ): Returns the azimuth (in degrees) from A to B.
      - moon_rl_dist_m_and_azimuth( A_LAT, A_LON, B_LAT, B_LON ): Returns the distance (in meters) and azimuth (in degrees) from A to B.
      - moon_rl_dist_km_and_azimuth( A_LAT, A_LON, B_LAT, B_LON ): Returns the distance (in kilometers) and azimuth (in degrees) from A to B.
    - great-circle (shortest path) and rhumb line
      - moon_all_m( A_LAT, A_LON, B_LAT, B_LON ): Returns the distance (in meters) and azimuth (in degrees) from A to B.
      - moon_all_km( A_LAT, A_LON, B_LAT, B_LON ): Returns the distance (in kilometers) and azimuth (in degrees) from A to B.

## [0.2.87] - 2026-08-01
### Changed
- `c` [1.04.203]:
  - Enabled the use of "_" between numbers.

## [0.2.86] - 2026-07-31
### Changed
- `c` [1.04.201]:
  - Added an optional COUNT argument. Enabled the generation of multiple random numbers.
    - rand( RAND_MAX [, COUNT ] ):
      - Returns a list of COUNT random floating-point numbers greater than or equal to 0 and less than RAND_MAX.

## [0.2.85] - 2026-07-30
### Added
- `c` [1.04.199]:
  - Added a function.
    - sample(): Randomly select one from the set.

## [0.2.84] - 2026-07-29
### Added
- `c` [1.04.196]:
  - Added a function.
    - head(): Returns the first LENGTH elements from the set.
    - tail(): Returns the last LENGTH elements from the set.
    - simplify_ratio(): Reduce the ratio to the lowest integers.
    - normalize_ratio(): Scale the ratio so the minimum non-zero absolute value becomes 1 or -1.

## [0.2.83] - 2026-07-28
### Added
- `c` [1.04.195]:
  - Added a function.
    - div_each( NUMBER1,.. , DIVISOR ). Divide each number.

## [0.2.82] - 2026-07-27
### Changed
- `c` [1.04.193]:
  - Added a "category" attribute to operators and functions.
  - Grouped operators and functions by category in the help display and POD.

## [0.2.81] - 2026-07-26
### Changed
- `c` [1.04.189]:
  - Increased the width of the moon ASCII art (by two characters).

## [0.2.80] - 2026-07-25
### Changed
- `c` [1.04.186]:
  - Added logic to the moon-age calculation functions to display the moon's phase using ASCII art when the `--verbose` flag is used.
  - Renamed function:
    - age_of_moon() -> moon_age()
    - age_of_moon_instant() -> moon_age_instant()
- `FTCalc.pm`:
  - Fixed a bug where STDERR could be lost when returning a list from the formula method.

## [0.2.79] - 2026-07-23
### Added
- `c` [1.04.182]:
  - Added a function.
    - get_next_moon_age_epoch( MOON_AGE [, REF_DATE_EPOCH ] ) --Convert-to--> EPOCH.

## [0.2.78] - 2026-07-22
### Changed
- `c` [1.04.182]:
  - Add an alias.
- `cl` [1.02.037]:
  - The display of the moon's age has been changed from a rounded value to a truncated one.

## [0.2.77] - 2026-07-21
### Changed
- `FTCalc.pm`
  - Changes to the `formula` method:
    - Modified to return a numeric value even for complex formatting (e.g., `3 [ = 0x3 ]` -> `3`).
    - Added support for capturing STDERR.
- `tests/c.t`
  - Adjustments made in response to changes in `FTCalc.pm`.

## [0.2.76] - 2026-07-20
### Changed
- `tests/c.t`
  - Transition to in-process testing to the extent possible within the current system.

## [0.2.75] - 2026-07-18
### Changed
- `cl` [1.02.035]:
  - Changed the moon age display to update continuously (displayed to three decimal places).
- `tests/c.t`
  - Implemented a mechanism to execute tests in-process.

## [0.2.74] - 2026-07-16
### Changed
- `c` [1.04.178]:
  - Modified to avoid using `Class::Struct`, `Math::BigInt`, and `Math::Trig`.

## [0.2.73] - 2026-07-14
### Changed
- `c` [1.04.172]:
  - waitEnter(): Changed to use low-level sysread() for reading standard input.
- Refactoring the test environment.
  - Split `tests/Command.pm` into two files.
    - `tests/Runner.pm`
    - `tests/Tester.pm`
  - Separated test cases into a separate file.
    - `tests/FTCalc.pm.test.pl` -> `tests/FTCalc.pm.t`
    - `tests/c.test.pl`         -> `tests/c.t`
    - `tests/domsort.test.pl`   -> `tests/domsort.t`
    - `tests/fill.test.pl`      -> `tests/fill.t`
    - `tests/holiday.test.pl`   -> `tests/holiday.t`
    - `tests/mark.test.pl`      -> `tests/mark.t`

## [0.2.72] - 2026-07-10
### Changed
- `tests/Command.pm`: Supports testing of Perl modules.
- Removed the use of `Test::Command` and updated the test code to align with the specifications of `tests/Command.pm`.
  - `tests/FTCalc.pm.test.pl`
  - `tests/c.test.pl`
  - `tests/domsort.test.pl`
  - `tests/fill.test.pl`
  - `tests/holiday.test.pl`
  - `tests/mark.test.pl`

## [0.2.71] - 2026-07-09
### Added
- Created a test module that does not use `Test::Command`.
  - `tests/Command.pm`: tests::Command module
- Created tests for the tests::Command module specification.
  - `tests/tsc_bin_path.pl.test.pl`

### Changed
- Rename file: `tcs_bin_path.pl` -> `tsc_bin_path.pl`

## [0.2.70] - 2026-07-08
### Changed
- `FTCalc.pm`: Added support for the `$SELECTION` argument in the `formula()` method.
- `create_CATALOG.sh`: Added code to ensure that documentation can be correctly generated for Perl modules as well.
- `c` [1.04.171]: Changes to the documentation only.

## [0.2.69] - 2026-07-07
### Added
- `FTCalc.pm`: Perl interface for The Flat-Text Calculator
- `FTCalc_sample.pl`: A sample script using the FTCalc module.
- `tcs_bin_path.pl`: A script that returns the installation path of the "tomyama_script_collection" scripts.

### Changed
- `c` [1.04.170]: Changes to the documentation only.

## [0.2.68] - 2026-07-03
### Changed
- `c` [1.04.169]:
  - Changed the code to avoid using "Chained Comparisons".
    - `c [1.04.168]` contained code that did not work correctly in environments with Perl versions earlier than 5.32.
- Changed the variable scope to prevent file descriptor exhaustion caused by `Test::Command`.
- I directly patched the `Test::Command` module in my environment to ensure the tests complete successfully; details are documented in `tests/c.test.pl`.
  - This is a temporary measure. The root cause lies within `Test::Command` itself, but since the tool is no longer being updated, there is no possibility of getting this patch accepted.
    - Therefore, migrating to a different tool is the only option.
    - Despite being a testing tool, `Test::Command` contains a critical bug that risks exhausting system resources.
  - `tests/c.test.pl`
  - `tests/domsort.test.pl`
  - `tests/fill.test.pl`
  - `tests/holiday.test.pl`
  - `tests/mark.test.pl`

## [0.2.67] - 2026-07-02
### Added
- `c` [1.04.168]:
  - Added a function.
    - Modulo arithmetic.
      - fmod( X, Y ): fmod( 10, -1.2 ) -> "0.4". Same as "10 % -1.2".
      - math_mod( X, Y ): math_mod( 10, -1.2 ) -> "-0.8". alias: mmod().
    - Length and distance conversion.
      - inch2mm( INCH ) --Convert-to--> MM.
      - mm2inch( MM ) --Convert-to--> INCH.
    - Conversion of force, weight, and torque.
      - kgf2newton( KGF ) -->Convert-to--> NEWTON.
      - newton2kgf( NEWTON ) -->Convert-to--> KGF.

### Changed
- `c` [1.04.168]:
  - Changed the algorithms used for geospatial functions.
  - Fixed a bug where the rhumb line distance could equal the great-circle distance.

## [0.2.66] - 2026-06-30
### Added
- `c` [1.04.159]:
  - Added a function.
    - age_of_moon_instant( EPOCH ).
      - Returns the moon age for the specified the epoch.

### Changed
- `c` [1.04.159]:
  - Changed to return the moon age at 12:00 local time instead of 00:00 UTC.
    - age_of_moon( Y, m, d ).
      - Returns the moon age at "noon (12:00)" on the specified local date.

## [0.2.65] - 2026-06-29
### Added
- `c` [1.04.156]:
  - Added a function.
    - vector_angle( X1, Y1, X2, Y2 [, IS_RADIAN ] ) or
    - vector_angle( X1, Y1, Z1, X2, Y2, Z2 [, IS_RADIAN ] ).
      - Returns the angle between two vectors as viewed from the origin.

## [0.2.64] - 2026-06-28
### Added
- `c` [1.04.155]:
  - Added a function.
    - geo2xyz( LAT_RAD, LON_RAD [, HEIGHT_M ] ). Returns 3D Cartesian coordinates (in meters) with the origin at the center of the Earth.

## [0.2.63] - 2026-06-26
### Added
- `c` [1.04.154]:
  - Added a function.
    - dhms2dhms( D [, H, M, S, DECIMAL_PLACES ] ) -->Convert-to--> ( D, H, M, S ). Returns the normalized value

### Changed
- `c` [1.04.154]:
  - Modified the output of calculation results to use 12 significant digits for numbers with decimal points.
  - Modified the code to flush the output when displaying calculation results.
  - Changed the operation performed by the % operator from the native Perl % operator to the POSIX version.
  - Modified to allow the temperature to be specified.
    - telemeter( SECOND [, TEMPERATURE ] )
    - telemeter_m( SECOND [, TEMPERATURE ] )
    - telemeter_km( SECOND [, TEMPERATURE ] )
  - I fixed an issue where normalization was not possible in some cases.
    - dms2dms()
  - Added an alias.
    - d2s(): dhms2sec()
    - s2d(): sec2dhms()
  - Updated the documentation.

## [0.2.62] - 2026-06-17
### Changed
- `c` [1.04.145]:
  - Changed the system to use POSIX::fmod() instead of Perl's % operator when the % operator is specified.
  - Fixed a bug where the sec2dhms() function truncated decimal values.

## [0.2.61] - 2026-06-15
### Changed
- `c` [1.04.137]: Only the document has been edited.

## [0.2.60] - 2026-06-15
### Added
- `c` [1.04.136]: Add a function.
  - age( BIRTHDAY_EPOCH [, REF_DATE_EPOCH ] )
    - Returns a list of ( age, days )

## [0.2.59] - 2026-06-14
### Added
- `c` [1.04.132]:
  - Added the "-b, --banner" option.
    - Display a script banner in STDERR.
    - example)
        $ c --banner '18 * 3'
        --------------------------------------------------
        C - The Flat-Text Calculator (Perl Script)
        - Turn your formulas into reusable data.
        - https://github.com/tomyama-code/tomyama_script_collection/blob/main/docs/c.md
        --------------------------------------------------
        54

## [0.2.58] - 2026-06-04
### Change
- `c` [1.04.131]:
  - The logic for the age_of_moon function has been changed.
  - Add constant
    - CHIJIKU => 23.436
    - SAKUBOU => 29.530588853

## [0.2.57] - 2026-03-27
### Added
- `cl.holiday` [2026.2]: Added Japanese public holidays for 2027.

## [0.2.56] - 2026-03-12
### Change
- `c` [1.04.130]: support: 2026-03-11 16:00:01 -> 2026, 3, 11, 16, 0, 1.

## [0.2.55] - 2026-01-17
### Added
- `c` [1.04.129]: Add a function.
  - geo_rl_distance_m(): alias: gd_rl_m()
  - geo_rl_distance_km(): alias: gd_rl_km()
  - geo_rl_azimuth(): alias: gazm_rl()
  - geo_rl_dist_m_and_azimuth(): alias: gd_rl_m_azm()
  - geo_rl_dist_km_and_azimuth(): alias: gd_rl_km_azm()
  - geo_all_m()
  - geo_all_km()

### Change
- `c` [1.04.126]: Fixed mathematical angles to not become negative when converted to azimuth angles.
  - angle_between_points()
  - geo_azimuth()

## [0.2.54] - 2026-01-15
### Removed
- `c` [1.04.125]: delete function: geo_distance(). Deleted as it is the same as geo_distance_m().

### Change
- `c` [1.04.124]: geo_distance_m(): Added distance calculation algorithm.

## [0.2.53] - 2026-01-13
### Added
- `c` [1.04.117]: Add a function.
  - ri2meter( RI ) --Convert-to--> METER.
  - meter2ri( METER ) --Convert-to--> RI.
  - mile2meter( MILE ) --Convert-to--> METER.
  - meter2mile( METER ) --Convert-to--> MILE.
  - nautical_mile2meter( NAUTICAL_MILE ) --Convert-to--> METER.
  - meter2nautical_mile( METER ) --Convert-to--> NAUTICAL_MILE.
  - pound2gram( POUND ) --Convert-to--> GRAM.
  - gram2pound( GRAM ) --Convert-to--> POUND.
  - ounce2gram( OUNCE ) -->Convert-to--> GRAM.
  - gram2ounce( GRAM ) -->Convert-to--> OUNCE.

### Change
- `c` [1.04.119]: Changed the function name.
  - old: g_dist_m_and_azimuth()  , g_dist_km_and_azimuth()
  - new: geo_dist_m_and_azimuth(), geo_dist_km_and_azimuth()
- `c` [1.04.117]: geo_distance_m():
  - Changed the radius of the Earth used in calculations
    to use the mean radius as per the formula,
    instead of the equatorial radius.

## [0.2.52] - 2026-01-12
### Change
- `c` [1.04.116]:
  - angle_between_points(): When Z1 and Z2 are specified,
    it now returns two angles, horizontal and vertical.
  - angle_between_points(), angle_deg():
    Added optional argument "IS_AZIMUTH". When set to true,
    north is 0 degrees and the direction is returned clockwise.

## [0.2.51] - 2026-01-11
### Added
- Add a script.
  - `domsort` [1.01.006]: Sort by domain or IP address hierarchy.

### Change
- Code cleanup. Behavior remains the same.
  - `c`       [1.04.115]
  - `cl`      [1.02.032]
  - `fill`    [1.01.007]
  - `holiday` [1.01.006]
  - `mark`    [1.02.006]

## [0.2.50] - 2026-01-10
### Change
- Code cleanup. Behavior remains the same.
  - `c`       [1.04.113]
  - `cl`      [1.02.031]
  - `fill`    [1.01.006]
  - `holiday` [1.01.005]
  - `mark`    [1.02.005]
- `cl.holiday` [2026.1]: Added Japanese holiday data from 1949 to 1954.

## [0.2.49] - 2026-01-09
### Added
- `c` [1.04.111]: Add a function.
  - geo_azimuth( A_LAT, A_LON, B_LAT, B_LON ). alias: gazm().
  - g_dist_m_and_azimuth( A_LAT, A_LON, B_LAT, B_LON ). alias: gd_m_azm().
  - g_dist_km_and_azimuth( A_LAT, A_LON, B_LAT, B_LON ). alias: gd_km_azm().

### Change
- `c` [1.04.112]: Rename the function.
  - slope_deg() -> angle_deg()

## [0.2.48] - 2026-01-08
### Added
- Add a script.
  - `cl` [1.02.028]: Simple clock script
  - `holiday` [1.01.004]: Displaying holiday data in the pager

### Changed
- Edit documentation (POD, Markdown).
  - `c` [1.04.110]
  - `fill` [1.01.005]
  - `mark` [1.02.004]

## [0.2.47] - 2025-12-29
### Changed
- `c` [1.04.106]: Edit the POD.
- `c` [1.04.105]: paper_size(): Changed so that the area is not output since it can be calculated.
- `c` [1.04.104]: Add an alias to an existing function.
  - l2e() -> local2epoch()
  - g2e() -> gmt2epoch()
  - e2l() -> epoch2local()
  - e2g() -> epoch2gmt()
- `c` [1.04.103]: waitEnter(): The auto flash setting is now written back at the end.

## [0.2.46] - 2025-12-28
### Changed
- `c` [1.04.102]: timer(): Changed to ring a bell when it reaches or passes through 0.
- `c` [1.04.101]: timer(): Fixed the reference time when specifying seconds to be accurate to less than a second.

## [0.2.45] - 2025-12-27
### Added
- `c` [1.04.100]: Add a function.
  - timer( I<SECOND> ).
    If you specify a value less than 31536000 (365 days x 86400 seconds) for I<SECOND>,
    the countdown will begin and end when it reaches zero.
    If you specify a value greater than this,
    it will be recognized as an epoch second,
    and the countdown or countup will begin with that date and time as zero.
    In this case, the countup will continue without stopping at zero.
    In either mode, press Enter to end.

## [0.2.44] - 2025-12-26
### Changed
- `c` [1.04.099]: Argument specifications changed.
  - stopwatch()          <= stopwatch( B_PRINT )
  - bpm( COUNT, SECOND ) <= bpm( B_PRINT, COUNT )
  - bpm15()              <= bpm15( B_PRINT )
  - bpm30()              <= bpm30( B_PRINT )
  - tachymeter( SECOND ) <= tachymeter( B_PRINT )
- `c` [1.04.098]: FormulaLexer: GetFormula(), GetHere(): Minor output corrections.
  - after : "c: evaluator: info: sqrt( pow( 2, 100 ) + pow( 2100 )"
            "c: evaluator: info:                       ^^^^ HERE"
  - before: "c: evaluator: info: sqrt( pow( 2 , 100 ) + pow( 2100 )"
            "c: evaluator: info:                        ^^^^ HERE"

## [0.2.43] - 2025-12-25
### Added
- `c` [1.04.092]: Add a function.
  - mul_growth( START, FACTOR, LENGTH ).
    Starting from START, we multiply the value by FACTOR and add it to the sequence.
    Returns the sequence of numbers starting at START and of size LENGTH.
    LENGTH is an integer greater than or equal to 1.

### Changed
- `c` [1.04.097]: Changed to handle multiple numbers.
  - is_leap( I<YEAR1> [,.. ] ).
  - is_prime( I<NUM1> [,.. ] ).
- `c` [1.04.092]: The length specification for functions that return sequences has been unified to LENGTH.
  - linspace( START, END, LENGTH [, DECIMAL_PLACES] ).
    LENGTH is an integer greater than or equal to 2.
  - linstep( START, STEP, LENGTH ).
    LENGTH is an integer greater than or equal to 1.
  - gen_fibo_seq( A, B, LENGTH ).
    LENGTH is an integer greater than or equal to 2.

## [0.2.42] - 2025-12-24
### Added
- `c` [1.04.088]: Add a function.
  - exp2( N1 [,.. ] ). Returns the base 2 raised to the power N.
  - log2( N1 [,.. ] ). Returns the common logarithm to the base 2.
  - exp10( N1 [,.. ] ). Returns the base 10 raised to the power N.

### Changed
- `c` [1.04.088]: Changed to handle multiple numbers.
  - exp( N1 [,.. ] ). Returns e (the natural logarithm base) to the power of N.

## [0.2.41] - 2025-12-23
### Added
- `c` [1.04.086]: Add a function.
  - log10( N1 [,.. ] ). Returns the common logarithm to the base 10.

### Changed
- `c` [1.04.086]: Changed to handle multiple numbers.
  - log( N1 [,.. ] ). Returns the natural logarithm (base e) of N.
  - sqrt( N1 [,.. ] ). Return the positive square root of N.
                       Works only for non-negative operands.

## [0.2.40] - 2025-12-22
### Changed
- `c` [1.04.083]: Changed to handle multiple numbers.
  - abs( N1 [,.. ] ). Returns the absolute value of its argument.
  - int( N1 [,.. ] ). Returns the integer portion of N.
  - floor( N1 [,.. ] ).
    Returning the largest integer value less than or equal to the numerical argument.
  - ceil( N1 [,.. ] ).
    Returning the smallest integer value greater than or equal to the given numerical argument.

## [0.2.39] - 2025-12-21
### Added
- `c` [1.04.079]: Add a function.
  - add_each( NUMBER1,.. , OFFSET ). Add each number.
  - mul_each( NUMBER1,.. , FACTOR ). Multiply each number.

### Changed
- `c` [1.04.080]: Changed to handle multiple numbers.
  - rounddown( NUMBER1 [,..], DECIMAL_PLACES ).
    Returns the value of NUMBER1
  - round( NUMBER1 [,..], DECIMAL_PLACES ).
    Returns the value of NUMBER1 rounded to DECIMAL_PLACES.
  - roundup( NUMBER1 [,..], DECIMAL_PLACES ).
    Returns the value of NUMBER1 rounded up to DECIMAL_PLACES.

## [0.2.36] - 2025-12-17
### Added
- `c` [1.04.072]: Add a function.
  - paper_size( SIZE [, TYPE ] ).
    Returns the following information in this order:
    length of short side, length of long side (in mm), area (in mm2).
    SIZE is a positive integer.
    If TYPE is omitted or 0 is specified, it will be A size.
    If TYPE is specified, it will be B size.
  - gen_fibo_seq( A, B, COUNT ).
    Generates the Generalized Fibonacci Sequence.
    COUNT is a positive integer.
    Returns an array starting at A and B, with size COUNT + 2.
  - slice( NUMBER1,.., OFFSET, LENGTH ).
    Extracts elements specified by OFFSET and LENGTH from a set.

### Changed
- `c` [1.04.073]: Edit the POD.
- `c` [1.04.068]: The fourth argument of linspace() has been changed from ROUND(Bool) to DECIMAL_PLACES.

## [0.2.35] - 2025-12-15
### Added
- `c` [1.04.065]: Add a function.
  - laptimer( LAPS ). alias: lt().
  - stopwatch( B_PRINT ). alias: sw().
  - bpm( B_PRINT, COUNT )
  - bpm15( B_PRINT )
  - bpm30( B_PRINT )
  - tachymeter( B_PRINT )
  - telemeter( SECOND )
  - telemeter_m( SECOND )
  - telemeter_km( SECOND )

### Changed
- `c` [1.04.066]: rename: pct() -> percentage(). pct() is an alias for percentage().

## [0.2.34] - 2025-12-14
### Added
- `c` [1.04.064]: Add a function.
  - exp( N ). Returns e (the natural logarithm base) to the power of N. [Perl Native]
  - age_of_moon( Y, m, d ). Simple calculation of the age of the moon. Maximum deviation of about 2 days.
  - nCr( N, R ). N Choose R. A combination of R items selected from N items. N and R are positive integers.
  - is_leap( YEAR ). Leap year test: Returns 1 if YEAR is a leap year, 0 otherwise.

## [0.2.33] - 2025-12-12
### Added
- `c` [1.04.059]: Add a function.
  - dms2dms( <DEG>, <MIN>, <SEC> [, <DEG>, <MIN>, <SEC> ..] ) -> ( <DEG>, <MIN>, <SEC> [, <DEG>, <MIN>, <SEC> ..] ).

### Changed
- `c` [1.04.060]: Slightly corrected the notation of POD.

## [0.2.32] - 2025-12-11
### Changed
- `c` [1.04.057]: The arguments of dms2deg() have been made variable so that they can be processed together.
- `c` [1.04.056]: The arguments of rad2deg() and deg2dms() have been made variable so that they can be processed together.
- `c` [1.04.054]: When it is judged as "Could not interpret", the user-defined value is also output.
- `c` [1.04.053]: Added -u, --user-defined option to help display and POD.

## [0.2.31] - 2025-12-10
### Added
- Added "--version" option.
  - `fill` [1.01.002]
  - `mark` [1.02.002]

### Changed
- `c` [1.04.052]: The latitude and longitude format conversion section has been enhanced.
- `c` [1.04.051]: "TIME", which indicates the current time, was difficult to understand, so it was changed to use "NOW".
- Added "--version" option to help display and POD.
  - `c` [1.04.049]
  - `fill` [1.01.003]
  - `mark` [1.02.003]

## [0.2.30] - 2025-12-09
### Added
- `c` [1.04.047]: Add a function.
  - slope_deg( X, Y ). Returns the straight line distance from (0,0) to (X,Y).
  - dist_between_points( X1, Y1, X2, Y2 ) or dist_between_points( X1, Y1, Z1, X2, Y2, Z2 ). Returns the straight-line distance from (X1,Y1) to (X2,Y2) or from (X1,Y1,Z1) to (X2,Y2,Z2). alias: dist().
  - midpt_between_points( X1, Y1, X2, Y2 ) or midpt_between_points( X1, Y1, Z1, X2, Y2, Z2 ). Returns the coordinates of the midpoint between (X1,Y1) and (X2,Y2), or (X1,Y1,Z1) and (X2,Y2,Z2). alias: midpt().
  - angle_between_points( X1, Y1, X2, Y2 ) or angle_between_points( X1, Y1, Z1, X2, Y2, Z2 ). Returns the angle (in degrees) from (X1,Y1) to (X2,Y2) or from (X1,Y1,Z1) to (X2,Y2,Z2). alias: angle().

## [0.2.29] - 2025-12-08
### Changed
- `c` [1.04.046]: Added latitude and longitude rules to full-width character to half-width character conversion.
- `tests/tests.sh`: Fixed issue where file sizes were not being linked to coverage results table in other development directories.

## [0.2.28] - 2025-12-06
### Added
- `c` [1.04.044]: Added "--version" option.

### Changed
- `c` [1.04.043]: Updated POD.
- `tests/c.test.pl`: "./c 'get_prime( 32 )|0'": The regular expression for the expected value has been corrected since it can sometimes result in a negative value in a 32-bit environment (Termux).

## [0.2.27] - 2025-12-05
### Changed
- `tests/tests.sh`:
  - Added file size ratio to the coverage measurement result table.
  - Execution time is also output.
  - It is now also output to the file "test_summary.txt".

## [0.2.26] - 2025-12-03
### Added
- `c` [1.04.041]: "-u", "--user-defined": Added options to output values ​​defined in the ".c.rc" file.
- `c` [1.04.039]: Added the ability to use abbreviations (aliases) for some functions.
  - rs() -> ratio_scaling()
  - pf() -> prime_factorize()
  - gd_m() -> geo_distance_m()
  - gd_km() -> geo_distance_km()

### Changed
- `c` [1.04.042]: Added examples of POD usage using abbreviations (alias).
- `c` [1.04.040]: Shortened function name: radius_of_lat_circle() -> radius_of_lat()

## [0.2.25] - 2025-12-01
### Changed
- `c` [1.04.038]:
  - GetToken() of FormulaLexer: Changed error message to be more understandable.
    - Before: 'c: lexer: error: "t": unknown operator.'
    - After : 'c: lexer: error: "tokyo_st_coord, osaka_st_coord )=": Could not interpret.'
  - Change the name of the user-defined file: ".c.constant" -> ".c.rc"
  - Updated POD.

## [0.2.24] - 2025-11-30
### Added
- `c`: prime_factorize(), get_prime(), prod().

## [0.2.23] - 2025-11-28
### Added
- `c`:
  - left shift "<<" and right shift ">>" operators.
  - is_prime(): Primality test function.

## [0.2.22] - 2025-11-27
### Added
- `c`: Added the ability to load .c.constant files, allowing users to define constants.

### Changed
- `c`: "dhms2sec( D, H, M, S )" -> "dhms2sec( D [, H, M, S ] )". Changed so that arguments can be omitted.

### Removed
- `cover_db`: Stopped committing coverage html. Deleted the cover_db directory.

## [0.2.21] - 2025-11-25
### Added
- `c`: ratio_scaling(), dhms2sec(), local2epoch(), gmt2epoch(), epoch2local(), epoch2gmt(), sec2dhms(), time .

## [0.2.18] - 2025-11-24
### Added
- `c`:
  - Instead of hanging OutputFunc on each module instance, now it is inherited whenever possible (using use base qq{OutputFunc};).
  - Added CAppConfig, which stops passing configuration information individually and instead aggregates it at a higher level before passing it.

### Changed
- `c`: Changed the method for determining negative values.

## [0.2.16] - 2025-11-23
### Changed
- `c`:
  - Changed the version output format: "$Revision: 4.20 $" -> "Version 1.04.020".
  - When displaying the results of a set, conversion of hexadecimal numbers, negative values, exponential notation, etc. was not fully supported, so this has been fixed.

## [0.2.15] - 2025-11-22
### Added
- `c`: linstep() .
- `cover_db`: decided to commit the test coverage result file (HTML).

### Changed
- `c`: Fixed so that negative values ​​can be determined even in systems where the minimum numerical unit is 32 bits.
- `tests/tests.sh`: Edited the path of "Database:" in html to be a relative path.

## [0.2.14] - 2025-11-21
### Added
- `c`: geo_distance_km(), geo_distance_m()

### Changed
- `c`: Created GetTerminalWidth() to obtain the terminal width using the stty command or environment variables, while avoiding the need to install the Term::ReadKey::GetTerminalSize() module.
- `GenAutotoolsAcAm_UserFile.pm`: Removed hello.pl, hello.sh.

### Removed
- `hello.pl`, `hello.sh`

## [0.2.12] - 2025-11-20
### Changed
- `c`:
  - Stopped using Term::ReadKey::GetTerminalSize() and decided to format help display at a fixed width. Reason: Term::ReadKey is a non-core module, and some environments require a C compiler to install. We don't want to increase build requirements just for "help formatting."
  - The text formatting process in the --help display is now performed according to the terminal width obtained by Term::ReadKey::GetTerminalSize().
  - Added a list of modules used to POD.

## [0.2.9] - 2025-11-19
### Added
- `c`: first(), deg2dms() .

### Changed
- `c`:
  - Function name change
    - distance_between_points() -> geo_distance()
    - radius_of_latitude_circle() -> radius_of_lat_circle()
    - geocentric_radius() -> geo_radius()
    - dms() -> dms2deg()
  - In addition to VA, the definition of variable arguments has been expanded to include range specification '3-4' and multiple of N '3M'.

## [0.2.7] - 2025-11-18
### Added
- `c`: Added pow_inv() and linspace().

### Changed
- `c`: Now fully supports returning sets. Previously, a warning was displayed when the expression (1, 2 + 1) was input, but now no warning is displayed. Only the result (1, 3) is output to STDOUT.

## [0.2.7] - 2025-11-17
### Added
- `c`: Added qniq() and shuffle() to List::Util, which return a set. This allows handling of functions that return a set.

### Changed
- `c`: Modified deg2rad() and dms2rad() to accept multiple inputs (deg, dms respectively) and produce multiple outputs.

## [0.2.6] - 2025-11-16
### Added
- `c`: Command Line Calculator Script.

## [0.2.5] - 2025-10-18
### Added
- `tests/tests.sh`:

### Changed
- `tests/tests.sh`:
  - Changed to get perl coverage by default.
  - The path displayed in coverage.html is an absolute path and difficult to read, so I changed the execution directory from tests to projecttop.
- `tests/prt`: support -e option.

## [0.2.4] - 2025-10-05
### Changed
- The comment headers of *.ac and *.am files now state that they are automatically generated and the revision of the file they are based on.

## [0.2.3] - 2025-10-04
### Added
- Add distribution script.
  - `mark`: emphasizes part matching a pattern
- The build procedure was scripted.
  - `tools/build_script.sh`: A script that describes the build steps

### Changed
- Change the location of the image.
  - `docs` -> `docs/img`
- If you prepare an image for each script, you can paste it into the document, such as a screen capture.
  - change: `tools/create_CATALOG.sh`
  - Images will also be used in `README.md`.
- I put together a wrapper script for measuring perl coverage using "Devel::Cover".
  - add: `tests/cmd_wrapper`
  - delete: `tests/fill_wrapper.pl`
  - delete: `tests/mark_wrapper.pl`

## [0.2.0] - 2025-10-01
### Added
- Add the first script.
  - `fill`: Generates data row-wise according to a pattern, similar to Excel's AutoFill.

### Changed
- The process of generating svg images from dot files has been changed from using a script to being done by a Makefile.
  - remove: `tools/create_graph.sh`
- Fixed so that the file timestamp is not changed if there are no changes to the file being updated.
  - change: `tools/gen_autotools_acam.pl`
  - change: `tools/create_CATALOG.sh`

## [0.1.0] - 2025-09-29
### Added
- First commit. Just the framework, no scripts yet.
- The committed files are as follows:
  - `ChangeLog.md`
  - `LICENSE`
  - `Makefile.am`
  - `Makefile.in`
  - `README.md`
  - `aclocal.m4`
  - `configure`
  - `configure.ac`
  - `docs/CATALOG.md`
  - `docs/GenAutotoolsAcAm_UserFile.pm.md`
  - `docs/README_dir_struct.dot`
  - `docs/README_dir_struct.svg`
  - `docs/create_CATALOG.sh.md`
  - `docs/create_graph.sh.md`
  - `docs/gen_autotools_acam.pl.md`
  - `docs/hello.pl.md`
  - `docs/hello.sh.md`
  - `docs/index.md`
  - `hello.pl`
  - `hello.sh`
  - `install-sh`
  - `missing`
  - `test-driver`
  - `tests/Makefile.am`
  - `tests/Makefile.in`
  - `tests/hello.pl.test.pl`
  - `tests/hello.sh.test.pl`
  - `tools/GenAutotoolsAcAm_UserFile.pm`
  - `tools/create_CATALOG.sh`
  - `tools/create_graph.sh`
  - `tools/gen_autotools_acam.pl`
