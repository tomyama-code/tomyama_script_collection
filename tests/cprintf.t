#!/usr/bin/env perl
################################################################################
## - $Revision: 1.3 $
################################################################################

use strict;                         # first released with perl 5
use warnings;                       # first released with perl v5.6.0
use POSIX qw();                     # first released with perl 5

#use lib '.';
use FindBin;                        # first released with perl 5.00307
use lib File::Spec->catdir( $FindBin::Bin, '..' );
use tests::Tester;

subtest 'In-Proc Test' => sub{
    require './cprintf';

    if( defined( $ENV{WITH_PERL_COVERAGE} ) ){
        my %def_val = ();
        $def_val{def_timeout} = 3.0;
        FTCalc::set_default_value( %def_val );
        note( qq{change: def_timeout=$def_val{def_timeout}\n} );
    }

    my $t;
    my $status;

    subtest 'BASIC-TEST' => sub{

        $t = tests::Tester->run_blk( sub{
            $status = pl_main();
        } );
        $t->has_no_exception( q{./cprintf} );
        isnt( $status, 0, qq{引数無しで呼び出す} );
        $t->stdout_is( qq{} );
        $t->stderr_is( qq{error: FORMAT is not specified.\nUsage: cprintf [<OPTIONS...>] <FORMAT> <FORMULAS...>\n} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '%.2f\n' );
        } );
        $t->has_no_exception( q{./cprintf '%.2f\n'} );
        isnt( $status, 0, qq{FORMATだけ指定} );
        $t->stdout_is( qq{} );
        $t->stderr_is( qq{error: FORMULA is not specified.\nUsage: cprintf [<OPTIONS...>] <FORMAT> <FORMULAS...>\n} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '%.2f\n', 'pi' );
        } );
        $t->has_no_exception( q{./cprintf '%.2f\n' 'pi'} );
        is( $status, 0, qq{正しい方法で呼び出す（数値が一つ）} );
        $t->stdout_is( qq{3.14\n} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '%.2f\n', '-pi' );
        } );
        $t->has_exception( q{./cprintf '%.2f\n' '-pi'} );
        $t->exception_is( qq{parse_arg(): error: Failed to parse option switches.\n}, qq{負の値を渡しているつもり} );
        $t->stdout_is( qq{} );
        $t->stderr_is( qq{Unknown option: p\nUnknown option: i\n} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '--', '%.2f\n', '-pi' );
        } );
        $t->has_no_exception( q{./cprintf -- '%.2f\n' '-pi'} );
        is( $status, 0, qq{正しい方法で呼び出す（負数値を正しい方法で渡す【正攻法】）} );
        $t->stdout_is( qq{-3.14\n} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '%.2f\n', '( -pi )' );
        } );
        $t->has_no_exception( q{./cprintf '%.2f\n' '( -pi )'} );
        is( $status, 0, qq{正しい方法で呼び出す（負数値を正しい方法で渡す【トリック】）} );
        $t->stdout_is( qq{-3.14\n} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '%04d-%02d-%02d %02d:%02d:%02d\n', 'epoch2local( 1796927878 )' );
        } );
        $t->has_no_exception( q{./cprintf '%04d-%02d-%02d %02d:%02d:%02d\n' 'epoch2local( 1796927878 )'} );
        is( $status, 0, qq{正しい方法で呼び出す（複数の数値）} );
        $t->stdout_is( qq{2026-12-11 03:37:58\n} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '%d\n', 'non_existent_function()' );
        } );
        $t->has_exception( q{./cprintf '%d\n' 'non_existent_function()'} );
        $t->exception_is( qq{FORMULA error: "non_existent_function()"\n}, qq{cスクリプトの計算が失敗} );
        $t->stdout_is( qq{} );
        $t->stderr_like( qr/^c: lexer: error: "non_existent_function\(\)": unknown function\.\n/ );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '%02\n', '( 1, 2 )' );
        } );
        $t->has_no_exception( q{./cprintf '%02\n' '( 1, 2 )'} );
        isnt( $status, 0, qq{FORMATの指定に不備がある【use warnings FATAL => qw(printf);】} );
        $t->stdout_is( qq{} );
        $t->stderr_like( qr/^FORMAT or FORMULA error: Invalid conversion in sprintf: "%02\\012" at / );
        $t->stderr_like( qr/\nUsage: cprintf \[<OPTIONS\.\.\.>\] <FORMAT> <FORMULAS\.\.\.>\n/ );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '%02d\n', '( 1, 2 )' );
        } );
        $t->has_no_exception( q{./cprintf '%02d\n' '( 1, 2 )'} );
        isnt( $status, 0, qq{書式指定詞が不足【use warnings FATAL => qw(redundant);】} );
        $t->stdout_is( qq{} );
        $t->stderr_like( qr/^FORMAT or FORMULA error: Redundant argument in sprintf at / );
        $t->stderr_like( qr/\nUsage: cprintf \[<OPTIONS\.\.\.>\] <FORMAT> <FORMULAS\.\.\.>\n/ );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '%02d:%02d\n', '1' );
        } );
        $t->has_no_exception( q{./cprintf '%02d:%02d\n' '1'} );
        isnt( $status, 0, qq{数値が不足【use warnings FATAL => qw(missing);】} );
        $t->stdout_is( qq{} );
        $t->stderr_like( qr/^FORMAT or FORMULA error: Missing argument in sprintf at / );
        $t->stderr_like( qr/\nUsage: cprintf \[<OPTIONS\.\.\.>\] <FORMAT> <FORMULAS\.\.\.>\n/ );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '%02d:%02d\n', '( 1, 2 )' );
        } );
        $t->has_no_exception( q{./cprintf '%02d:%02d\n' '( 1, 2 )'} );
        is( $status, 0, qq{正しい方法で呼び出す（複数の数値）} );
        $t->stdout_is( qq{01:02\n} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '%02d:%02d:%02d\n', '( 1, 2 )', '3' );
        } );
        $t->has_no_exception( q{./cprintf '%02d:%02d:%02d\n' '( 1, 2 )' '3'} );
        is( $status, 0, qq{正しい方法で呼び出す（複数の数値・計算式）} );
        $t->stdout_is( qq{01:02:03\n} );
        $t->stderr_is( qq{} );

    };

    subtest q{Option Switch Test} => sub{

        subtest q{Option Switch: --banner, -b} => sub{

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '--banner' );
            } );
            $t->has_no_exception( q{./cprintf --banner} );
            isnt( $status, 0, 'ロング形式' );
            $t->stdout_like( qr/^--------------------------------------------------\n/, q{バナー表示} );
            $t->stdout_like( qr/\n--------------------------------------------------\n$/, q{バナー表示} );
            $t->stderr_is( qq{error: FORMAT is not specified.\nUsage: cprintf [<OPTIONS...>] <FORMAT> <FORMULAS...>\n} );

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '-b' );
            } );
            $t->has_no_exception( q{./cprintf -b} );
            isnt( $status, 0, 'ショート形式' );
            $t->stdout_like( qr/^--------------------------------------------------\n/, q{バナー表示} );
            $t->stdout_like( qr/\n--------------------------------------------------\n$/, q{バナー表示} );
            $t->stderr_is( qq{error: FORMAT is not specified.\nUsage: cprintf [<OPTIONS...>] <FORMAT> <FORMULAS...>\n} );

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '--banner', '%.2f\n', 'pi' );
            } );
            $t->has_no_exception( q{./cprintf --banner '%.2f\n' 'pi'} );
            is( $status, 0, '計算式を与える' );
            $t->stdout_like( qr/^--------------------------------------------------\n/, q{バナー表示} );
            $t->stdout_like( qr/\n--------------------------------------------------\n/, q{バナー表示} );
            $t->stdout_like( qr/\n3\.14\n/, q{計算結果が出力できていること} );
            $t->stderr_like( qr/\nC -- The Flat-Text Calculator \(Perl Script\)\n/, q{cスクリプトのバナー} );

        };

        subtest q{Option Switch: --force-color, -c} => sub{

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '\t\a\e[%dm%.2f\e[0m - \e[%dm%.2f\e[0m\n', '( 33, -pi, 34, pi )' );
            } );
            $t->has_no_exception( q{./cprintf '\t\a\e[%dm%.2f\e[0m - \e[%dm%.2f\e[0m\n' '( 33, -pi, 34, pi )'} );
            is( $status, 0, 'オプション指定無し' );
            $t->stdout_is( qq{\t\a-3.14 - 3.14\n}, q{ANSIエスケープシーケンスが除去されていること} );
            $t->stderr_is( qq{} );

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '--force-color', '\t\a\e[%dm%.2f\e[0m - \e[%dm%.2f\e[0m\n', '( 33, -pi, 34, pi )' );
            } );
            $t->has_no_exception( q{./cprintf -c '\t\a\e[%dm%.2f\e[0m - \e[%dm%.2f\e[0m\n' '( 33, -pi, 34, pi )'} );
            is( $status, 0, 'ロング形式' );
            $t->stdout_is( qq{\t\a\e[33m-3.14\e[0m - \e[34m3.14\e[0m\n}, q{ANSIエスケープシーケンスが出力されていること} );
            $t->stderr_is( qq{} );

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '--force-color', '\t\a\e[%dm%.2f\e[0m - \e[%dm%.2f\e[0m\n', '( 33, -pi, 34, pi )' );
            } );
            $t->has_no_exception( q{./cprintf -c '\t\a\e[%dm%.2f\e[0m - \e[%dm%.2f\e[0m\n' '( 33, -pi, 34, pi )'} );
            is( $status, 0, 'ショート形式' );
            $t->stdout_is( qq{\t\a\e[33m-3.14\e[0m - \e[34m3.14\e[0m\n}, q{ANSIエスケープシーケンスが出力されていること} );
            $t->stderr_is( qq{} );

        };

        subtest q{Option Switch: --debug, -d} => sub{

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '--debug', '%.2f\n', 'pi' );
            } );
            $t->has_no_exception( q{./cprintf --debug '%.2f\n' 'pi'} );
            is( $status, 0, 'ロング形式' );
            $t->stdout_like( qr/^dbg: Parameter Print\n/, qq{デバッグ出力} );
            $t->stdout_like( qr/\n     \$main::debug = 1\n/, qq{デバッグ出力} );
            $t->stdout_like( qr/\n3\.14\n/, q{計算結果が出力できていること} );
            $t->stderr_is( qq{} );

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '-d', '%.2f\n', 'pi' );
            } );
            $t->has_no_exception( q{./cprintf -d '%.2f\n' 'pi'} );
            is( $status, 0, 'ショート形式' );
            $t->stdout_like( qr/^dbg: Parameter Print\n/, qq{デバッグ出力} );
            $t->stdout_like( qr/\n     \$main::debug = 1\n/, qq{デバッグ出力} );
            $t->stdout_like( qr/\n3\.14\n/, q{計算結果が出力できていること} );
            $t->stderr_is( qq{} );

        };

        subtest q{Option Switch: --help, -h} => sub{

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '--help' );
            } );
            $t->has_no_exception( q{./cprintf --help} );
            is( $status, 0, 'ロング形式' );
            $t->stdout_like( qr/^Usage: cprintf \[<OPTIONS\.\.\.>\] <FORMAT> <FORMULAS\.\.\.>\n/, qq{最初の行} );
            $t->stdout_like( qr/ for more information\.\n/, qq{最後の行} );
            $t->stderr_is( qq{} );

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '-h' );
            } );
            $t->has_no_exception( q{./cprintf -h} );
            is( $status, 0, 'ショート形式' );
            $t->stdout_like( qr/^Usage: cprintf \[<OPTIONS\.\.\.>\] <FORMAT> <FORMULAS\.\.\.>\n/, qq{最初の行} );
            $t->stdout_like( qr/ for more information\.\n/, qq{最後の行} );
            $t->stderr_is( qq{} );

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '--help', '%.2f\n', 'pi' );
            } );
            $t->has_no_exception( q{./cprintf --help '%.2f\n' 'pi'} );
            is( $status, 0, 'ヘルプのみを出力' );
            $t->stdout_like( qr/^Usage: cprintf \[<OPTIONS\.\.\.>\] <FORMAT> <FORMULAS\.\.\.>\n/, qq{最初の行} );
            $t->stdout_like( qr/ for more information\.\n/, qq{最後の行} );
            $t->stdout_unlike( qr/\n3\.14\n/, q{計算結果は出力されないこと} );
            $t->stderr_is( qq{} );

        };

        subtest q{Option Switch: --version} => sub{

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '--version' );
            } );
            $t->has_no_exception( q{./cprintf --version} );
            is( $status, 0, 'ロング形式' );
            $t->stdout_like( qr/^Version: \d/ );
            $t->stderr_is( qq{} );

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '-v' );
            } );
            $t->has_no_exception( q{./cprintf -v} );
            is( $status, 0, 'ショート形式' );
            $t->stdout_like( qr/^Version: \d/ );
            $t->stderr_is( qq{} );

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '--version', '%.2f\n', 'pi' );
            } );
            $t->has_no_exception( q{./cprintf --version '%.2f\n' 'pi'} );
            is( $status, 0, 'バージョンのみを出力' );
            $t->stdout_like( qr/^Version: \d/ );
            $t->stdout_unlike( qr/\n3\.14\n/, q{計算結果は出力されないこと} );
            $t->stderr_is( qq{} );

        };

        subtest q{Option Switch: composite} => sub{

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '--debug', '--version', '--help' );
            } );
            $t->has_no_exception( q{./cprintf --debug --version --help} );
            is( $status, 0, 'ロング形式' );
            $t->stdout_like( qr/^dbg: Parameter Print\n/, qq{デバッグ出力} );
            $t->stdout_like( qr/\n     \$main::debug = 1\n/, qq{デバッグ出力} );
            $t->stdout_like( qr/\nUsage: cprintf \[<OPTIONS\.\.\.>\] <FORMAT> <FORMULAS\.\.\.>\n/, qq{ヘルプを表示} );
            $t->stdout_like( qr/\nVersion: \d/, qq{バージョンを表示} );
            $t->stderr_is( qq{} );

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '-dvh' );
            } );
            $t->has_no_exception( q{./cprintf -dvh} );
            is( $status, 0, 'ショート形式' );
            $t->stdout_like( qr/^dbg: Parameter Print\n/, qq{デバッグ出力} );
            $t->stdout_like( qr/\n     \$main::debug = 1\n/, qq{デバッグ出力} );
            $t->stdout_like( qr/\nUsage: cprintf \[<OPTIONS\.\.\.>\] <FORMAT> <FORMULAS\.\.\.>\n/, qq{ヘルプを表示} );
            $t->stdout_like( qr/\nVersion: \d/, qq{バージョンを表示} );
            $t->stderr_is( qq{} );

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '--unknown-option' );
            } );
            $t->has_exception( q{./cprintf --unknown-option} );
            $t->exception_is( qq{parse_arg(): error: Failed to parse option switches.\n}, '存在しないオプション（ロング形式）' );
            $t->stdout_is( qq{} );
            $t->stderr_is( qq{Unknown option: unknown-option\n} );

            $t = tests::Tester->run_blk( sub{
                $status = pl_main( '-z' );
            } );
            $t->has_exception( q{./cprintf -z} );
            $t->exception_is( qq{parse_arg(): error: Failed to parse option switches.\n}, '存在しないオプション（ショート形式）' );
            $t->stdout_is( qq{} );
            $t->stderr_is( qq{Unknown option: z\n} );

        };

    };

};

done_testing();
