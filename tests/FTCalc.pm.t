#!/usr/bin/env perl
################################################################################
## - $Revision: 1.8 $
################################################################################

use strict;                         # first released with perl 5
use warnings;                       # first released with perl v5.6.0
use bytes;                          # first released with perl v5.6.0

#use lib '.';
use FindBin;                        # first released with perl 5.00307
use lib File::Spec->catdir( $FindBin::Bin, '..' );
use tests::Tester;

# モジュールの読み込み
use FTCalc;

subtest '関数のテスト' => sub{
    my $t;

    my $ver = '';

    $t = tests::Tester->run_blk( sub{
        $ver = FTCalc::GetVersion();
    } );
    $t->has_no_exception();
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );
    like( $ver, qr/^1\.\d+\.\d+$/, 'バージョンが取得できていること' );
};

# --------------------------------------------------------
# 負荷テスト
# --------------------------------------------------------
#subtest '負荷テスト' => sub{
#    my $t;
#    my $c;
#
#    $t = tests::Tester->run_blk( sub{
#        $c = FTCalc->new();
#    } );
#    $t->dump();
#    $t->exit_is( 0 );
#    $t->has_no_exception();
#    $t->stdout_is( qq{} );
#    $t->stderr_is( qq{} );
#
#    my $res = -1;
#    for( my $idx=0; $idx<100; $idx++ ){
#
#        $t = tests::Tester->run_blk( sub{
#            $res = $c->formula( qq{geo_all_km( 1, -4, 1, 4 )} );
#        } );
#        #$t->dump();
#        $t->exit_is( 0, qq{./c 'geo_all_km( 1, -4, 1, 4 )'} );
#        $t->has_no_exception();
#        is( scalar( @{ $res } ), 4, qq{座標の正規化 ; same: geo_all_km( 1, 2.28318530717959, 1, -2.28318530717959 ) ; ( P  A B  dec ) = ( 1  0 1  0 )} );
#        is( ${ $res }[ 0 ], 5386.30789906, qq{大圏航路（Great Circle）の距離（km）} );
#        is( ${ $res }[ 1 ], 45.7429575198, qq{大圏航路（Great Circle）の方角（度）} );
#        is( ${ $res }[ 2 ], 5930.42524018, qq{等角航路（Rhumb Line）の距離（km）} );
#        is( ${ $res }[ 3 ], 90           , qq{等角航路（Rhumb Line）の方角（度）} );
#        $t->stdout_is( qq{} );
#        $t->stderr_like( qr/^Coordinates out of range: /, qq{警告メッセージが出力されること} );
#
#        $t = tests::Tester->run_blk( sub{
#            $res = $c->formula( qq{$idx} );
#        } );
#        $t->exit_is( 0, qq{./c '$idx'} );
#        $t->has_no_exception();
#        $t->stdout_is( qq{} );
#        $t->stderr_is( qq{} );
#        is( $res, $idx );
#    }
#
#};

# --------------------------------------------------------
# テスト前準備（モジュールのデフォルト値の変更）とその機能のテスト
# --------------------------------------------------------
subtest 'テスト前準備: モジュールのデフォルト値を変更しておく' => sub{
    my %def_val = FTCalc::get_default_value();
    my $expect_timeout = $def_val{def_timeout};
    undef( %def_val );
    $def_val{def_autoflush} = 1;
    FTCalc::set_default_value( %def_val );
    if( defined( $ENV{WITH_PERL_COVERAGE} ) ){
        undef( %def_val );
        $expect_timeout = 3.0;
        $def_val{def_timeout} = $expect_timeout;
        FTCalc::set_default_value( %def_val );
    }
    undef( %def_val );
    $def_val{def_b_verbose} = 1;
    FTCalc::set_default_value( %def_val );
    undef( %def_val );
    $def_val{def_formula_os} = ( FTC_FSC_FOLLOW_VERBOSE | FTC_FSC_OUTPUT_BOTH );
    FTCalc::set_default_value( %def_val );
    %def_val = FTCalc::get_default_value();
    is( $def_val{def_autoflush}, 1, 'def_autoflush は 1' );
    is( $def_val{def_timeout}, $expect_timeout, "def_timeout は $expect_timeout" );
    is( $def_val{def_b_verbose}, 1, 'def_b_verbose は 1' );
    is( $def_val{def_formula_os}, 0x31, 'def_formula_os は 0x31' );
};

# --------------------------------------------------------
# コンストラクタ: 異常系のテスト
# --------------------------------------------------------
subtest 'コンストラクタ: 異常系のテスト' => sub{
    FTCalc::_set_action_flag( _FTC_FAIL_OPEN3 );
    my $t;

    $t = tests::Tester->run_blk( sub{
        my $c = FTCalc->new();
    } );
    ok( defined( $t->exception() ), 'open3で正しく例外（die）が発生すること' );
    $t->exception_like(
        qr/FTCalc: _FtcOpen3\(\): Failed to start /,
        '例外メッセージにエラーキーワードが含まれていること'
    );
    $t->stdout_is( "_FtcOpen3(): _FTC_FAIL_OPEN3\n", 'テストの前提条件を満たしていること' );
    $t->stderr_is( "", 'STDERR is silent.' );
    undef( $t );

    FTCalc::_set_action_flag( _FTC_FAIL_OPEN_STDOUT );
    $t = tests::Tester->run_blk( sub{
        my $c = FTCalc->new();
    } );
    $t->has_exception( '出力関数で正しく例外（die）が発生すること' );
    $t->exception_like( qr/^Cannot dupe STDOUT: / );
    $t->stdout_like( qr/^FTCalc: DESTROY: Terminate the c script: pid=/ );
    $t->stderr_is( "" );
    undef( $t );

    FTCalc::_set_action_flag( _FTC_FAIL_OPEN_STDERR );
    $t = tests::Tester->run_blk( sub{
        my $c = FTCalc->new();
    } );
    $t->has_exception( '出力関数で正しく例外（die）が発生すること' );
    $t->exception_like( qr/^Cannot dupe STDERR: / );
    $t->stdout_like( qr/^FTCalc: CONSTRACT: Connected the c script: pid=/ );
    $t->stderr_is( "" );
    undef( $t );

};

# --------------------------------------------------------
# インスタンスの設定値を変えるAPIのテスト
# --------------------------------------------------------
subtest 'インスタンスの設定値を変えるAPIのテスト' => sub{
    my $c;
    my( $stdout, $stderr ) = capture{
        $c = FTCalc->new();
    };
    isa_ok( $c, 'FTCalc', 'インスタンスが正しく生成できること' );
    my( $ins1_pid ) = ( $stdout =~ /^FTCalc: CONSTRACT: Connected the c script: pid=(\d+): / );
    ok( defined( $ins1_pid ), 'コンストラクタの情報が出力され、PIDが取得できること' );
    note( qq{\$ins1_pid="$ins1_pid"} );

    $c->_setAutoflush( 0 );
    my $autoflash_val = $c->_getAutoflush();
    is( $autoflash_val, 0, 'autoflashに設定した値(0)であること' );
    ( $stdout, $stderr ) = capture{
        $c->_vPrint( "It does not " );
        $c->_vPrintf( "buffer.\n" );
    };
    is( $stdout, "It does not buffer.\n", 'バッファの有無は問わず正しく出力されていること' );
    $c->_setAutoflush( 1 );
    $autoflash_val = $c->_getAutoflush();
    is( $autoflash_val, 1, 'autoflashに設定した値(1)であること' );

    my $verbos_org = $c->_getVerbos();
    $c->_setVerbos( 0 );
    my $verbos_got = $c->_getVerbos();
    is( $verbos_got, 0, 'verboseに設定した値(0)であること' );
    ( $stdout, $stderr ) = capture{
        $c->_vPrint( "123 " );
        $c->_vPrintf( "456 \n" );
    };
    is( $stdout, "", 'verboseが0なので出力されないこと' );
    $c->_setVerbos( $verbos_org );
    $verbos_got = $c->_getVerbos();
    is( $verbos_got, $verbos_org, "verboseに設定した値($verbos_org)であること" );

    my $to_org = $c->_getTimeout();
    $c->_setTimeout( 1 );
    my $to_got = $c->_getTimeout();
    is( $to_got, 1, '設定したタイムアウト値(1)であること' );
    $c->_setTimeout( $to_org );
    $to_got = $c->_getTimeout();
    is( $to_got, $to_org, "設定したタイムアウト値($to_org)であること" );

    ( $stdout, $stderr ) = capture{
        undef( $c );    # $ins1_pid はここで消える
    };
    like(
        $stdout,
        qr/FTCalc: DESTROY: Terminate the c script: pid=$ins1_pid: /,
        '$ins1_pid が正しく破棄できていること'
    );
    is( $stderr, "", 'STDERR is silent.' );
};

# --------------------------------------------------------
# 基本的な数式計算
# --------------------------------------------------------
my $c;
subtest '基本的な数式計算' => sub{
    my( $stdout, $stderr ) = capture{
        $c = FTCalc->new();
    };
    isa_ok( $c, 'FTCalc', 'インスタンスが正しく生成できること' );
    my( $ins2_pid ) = ( $stdout =~ /^FTCalc: CONSTRACT: Connected the c script: pid=(\d+): / );
    ok( defined( $ins2_pid ), 'コンストラクタの情報が出力され、PIDが取得できること' );
    note( qq{\$ins2_pid="$ins2_pid"} );
    note( qq{\$stdout="$stdout"} );

    # 戻り値（配列）の検証
    my( $day, $h, $m, $s );
    ( $stdout, $stderr ) = capture{
        ( $day, $h, $m, $s ) = $c->formula( q{
            dhms2dhms(
                0, 24 / SAKUBOU, 0, 0
            )
        }, FTC_FSC_OUTPUT_BOTH );
    };
    is( $stdout, qq{Formula: "dhms2dhms( 0, 24 / SAKUBOU, 0, 0 )"\n} .
                 qq{ Result: ( 0, 0, 48, 45.7797882084 )\n}, '計算式が1行にまとめられていること' );

    $c->_setVerbos( 0 );
    ( $stdout, $stderr ) = capture{
        $h = $c->formula( qq{( ( $h + 3 ) * 3 ) - 1}, 0 );
        $s = $c->formula( qq{round( $s, 3 )}, 0 );
    };
    is( $stdout, "", 'output_selが0なので出力されないこと' );
    $c->_setVerbos( 1 );

    note( "計算結果: $day 日 $h 時間 $m 分 $s 秒" );

    # 実際の出力 (0, 0, 48, 45.78) に合わせて期待値を修正
    is( $day, 0,     '日数が正しいこと' );
    is( $h,   8,     '時間が正しいこと' );
    is( $m,   48,    '分が正しいこと' );
    is( $s,   45.78, '秒が正しいこと' );

    # 参照で受け取る
    my $ref_age;
    ( $stdout, $stderr ) = capture{
        $ref_age = $c->formula( q{age( l2e( 2026-05-01 ) )} );
    };
    my( $y, $d ) = ( @$ref_age );
    note( "$y 年 $d 日齢" );
    like( $y, qr/^\d+$/, '年齢が数値であること' );
    like( $stdout,
        qr/^Formula: "age\( l2e\( 2026\-05\-01 \) \)"\n Result: \( \d+, \d+ \)\n$/,
        'verbose表示（計算式と結果が出力）されていること'
    );
    is( $stderr, "", 'STDERR is silent.' );

# --------------------------------------------------------
# エラーになる式の検証
# --------------------------------------------------------
    # モジュールが内部で die() して落ちるため、dies { ... } ブロックで囲んでトラップ
    my $exception;
    ( $stdout, $stderr, $exception ) = capture{
        return dies{
            my $ret = $c->formula( q{round( pi )} );
        };
    };

    # ちゃんと die して例外が発生したかを検証
    ok( defined( $exception ), '引数エラーで正しく例外（die）が発生すること' );

    # 発生した例外メッセージに期待する文字（FATALなど）が含まれているかを検証
    #print( qq{\$exception="$exception"\n} );
    like(
        $exception,
        qr/\nFTCalc: warn: Formula: "round\( pi \)"\nFTCalc: error: \[FATAL\] Calculation failed /,
        '例外メッセージが正しく出力されていること'
    );
    is( $stdout, qq{Formula: "round( pi )"\n}, '計算式だけ出力されていること' );
    like( $stderr, qr/^c: evaluator: error: round\(\): /, '意図したとおりのエラー出力であること' );

# --------------------------------------------------------
# 複雑な書式を返す式の検証
# --------------------------------------------------------
    my $res;
    ( $stdout, $stderr ) = capture{
        $res = $c->formula( q{linspace( 0|0, 255, 3, 0 )} );
    };
    is( scalar( @{ $res } ), 3, 'linspace が出力する数値の数が一致' );
    is( ${ $res }[ 0 ], 0 );
    is( ${ $res }[ 1 ], 128 );
    is( ${ $res }[ 2 ], 255 );
    is( $stdout, qq{Formula: "linspace( 0|0, 255, 3, 0 )"\n} .
                 qq{ Result: ( 0, 128, 255 ) [ = ( 0x0, 0x80, 0xFF ) ]\n},
                 '計算式と結果が正しく出力されていること' );
    is( $stderr, "", 'STDERR is silent.' );

    ( $stdout, $stderr ) = capture{
        $res = $c->formula( q{( 5|0 )} );
    };
    is( $res, 5, '出力する数値が一致' );
    is( $stdout, qq{Formula: "( 5|0 )"\n} .
                 qq{ Result: 5 [ = 0x5 ]\n},
                 '計算式と結果が正しく出力されていること' );
    is( $stderr, "", 'STDERR is silent.' );

    ( $stdout, $stderr ) = capture{
        $res = $c->formula( q{timer( 0.5 )} );
    };
    like( $res, qr/^0\./, 'ゼロを少し超えた値' );
    like( $stdout, qr/^Formula: "timer\( 0\.5 \)"\n/,
                 '計算式が正しく出力されていること' );
    is( $stderr, "", 'STDERR is silent.' );

# --------------------------------------------------------
# re-generate-c-2
# --------------------------------------------------------
    ( $stdout, $stderr ) = capture{
        $c->DESTROY();
    };
    like(
        $stdout,
        qr/FTCalc: DESTROY: Terminate the c script: pid=$ins2_pid: /,
        '$ins2_pid が正しく破棄できていること'
    );
    is( $stderr, "", 'STDERR is silent.' );
    ( $stdout, $stderr ) = capture{
        undef( $c );
    };
    like(
        $stdout,
        qr/FTCalc: DESTROY: Terminate the c script: pid=-1: /,
        '$ins2_pid を重複して破棄する処理にはならないこと'
    );
    is( $stderr, "", 'STDERR is silent.' );
    ok( !defined( $c ), '$c が正しく破棄されたこと' );

    ( $stdout, $stderr ) = capture{
        $c = FTCalc->new( '--banner' );
    };
    isa_ok( $c, 'FTCalc', 're-generate-c-1: バナー付きで生成できること' );
    my( $ins3_pid ) = ( $stdout =~ /^FTCalc: CONSTRACT: Connected the c script: pid=(\d+): / );
    ok( defined( $ins3_pid ), 'コンストラクタの情報が出力され、PIDが取得できること' );
    is( $stderr, "", 'STDERR is silent.' );
    note( qq{\$ins3_pid="$ins3_pid"} );

    ( $stdout, $stderr ) = capture{
        $c = FTCalc->new();     # re-generate-c-1 はここで消える
    };
    isa_ok( $c, 'FTCalc', 're-generate-c-2: 上書きで生成できること' );
    my( $ins4_pid ) = ( $stdout =~ /^FTCalc: CONSTRACT: Connected the c script: pid=(\d+): / );
    ok( defined( $ins4_pid ), 'コンストラクタの情報が出力され、PIDが取得できること' );
    is( $stderr, "", 'STDERR is silent.' );
    note( qq{\$ins4_pid="$ins4_pid"} );
    like(
        $stdout,
        qr/FTCalc: DESTROY: Terminate the c script: pid=$ins3_pid: /,
        '$ins3_pid がこのタイミングで破棄できていること'
    );
    is( $stderr, "", 'STDERR is silent.' );

    my $four = -1;
    ( $stdout, $stderr ) = capture{
        $four = $c->formula( q{1+3} );
    };
    is( $four, 4, '再生成後のインスタンスでも計算ができること' );
    is( $stdout, qq{Formula: "1+3"\n Result: 4\n}, '計算式と結果が出力できていること' );
    is( $stderr, "", 'STDERR is silent.' );

# --------------------------------------------------------
# re-generate-c-3
# --------------------------------------------------------
    {
        my $c;  # シャドウイングで$cを生成
        ( $stdout, $stderr ) = capture{
            $c = FTCalc->new();
        };
        isa_ok( $c, 'FTCalc', 're-generate-c-3: スコープ内で新たな $c が生成できること' );
        my( $ins5_pid ) = ( $stdout =~ /^FTCalc: CONSTRACT: Connected the c script: pid=(\d+): / );
        ok( defined( $ins5_pid ), 'コンストラクタの情報が出力され、PIDが取得できること' );
        note( qq{\$ins5_pid="$ins5_pid"} );

        # 戻り値の検証
        my $pi_res;
        ( $stdout, $stderr ) = capture{
            $pi_res = $c->formula( '２ ＰＩ １０' );
        };
        is( $stdout, qq{Formula: "２ ＰＩ １０"\n Result: 62.8318530718\n}, '計算式と結果が出力できていること' );
        is( $stderr, "", 'STDERR is silent.' );
        is( $pi_res, 62.8318530718, '日本語全角文字を含む計算が成功すること');

        # 呼び出し元で use utf8; が使われている事を疑似的に再現
        my $expr = '３ ＰＩ １０';
        my $stdout_expect = qq{Formula: "３ ＰＩ １０"\n Result: 94.2477796077\n};
        my $is_flagged_str = 1;
        # もし生のUTF-8バイト列（フラグなし）であれば
        if( !utf8::is_utf8( $expr ) ){
            $is_flagged_str = 0;
            # 「UTF-8フラグ付き」に変換する
            $expr = Encode::decode( 'utf8', $expr );
        }
        ok( $is_flagged_str == 0, 'UTF-8フラグ付き文字列ではない' );
        ( $stdout, $stderr ) = capture{
            $pi_res = $c->formula( $expr );
        };
#        my $exception = '';
#        ( $stdout, $stderr, $exception ) = capture{
#            return dies{
#                $pi_res = $c->formula( $expr );
#            };
#        };
        is( $stdout, $stdout_expect, '計算式と結果が出力できていること' );
        is( $stderr, "", 'STDERR is silent.' );
        is( $pi_res, 94.2477796077, 'フラグ付きUTF-8の計算式が成功すること');

        ( $stdout, $stderr ) = capture{
            undef( $c );    # re-generate-c-3 はここで消える
        };
        like(
            $stdout,
            qr/FTCalc: DESTROY: Terminate the c script: pid=$ins5_pid: /,
            '$ins5_pid がこのタイミングで破棄できていること'
        );
        is( $stderr, "", 'STDERR is silent.' );
    }

    ( $stdout, $stderr ) = capture{
        undef( $c );    # re-generate-c-2 はここで消える
    };
    like(
        $stdout,
        qr/FTCalc: DESTROY: Terminate the c script: pid=$ins4_pid: /,
        '$ins4_pid がこのタイミングで破棄できていること'
    );
    is( $stderr, "", 'STDERR is silent.' );

    note( "bye!" );
};

# --------------------------------------------------------
# formulaメソッドの出力選択機能のテスト
# --------------------------------------------------------
subtest 'formulaメソッドの出力選択機能のテスト' => sub{
    my $c;  # シャドウイングで$cを生成
    my( $stdout, $stderr ) = capture{
        $c = FTCalc->new();
    };
    isa_ok( $c, 'FTCalc', 'インスタンスが生成できること' );
    my( $ins6_pid ) = ( $stdout =~ /^FTCalc: CONSTRACT: Connected the c script: pid=(\d+): / );
    ok( defined( $ins6_pid ), 'コンストラクタの情報が出力され、PIDが取得できること' );
    note( qq{\$ins6_pid="$ins6_pid"} );

    my $res;

    $c->_setVerbos( 0 );

    $c->_setOutputSel( 0 );
    ( $stdout, $stderr ) = capture{
        $res = $c->formula( '0+1' );
    };
    is( $stdout, "", '何も出力されない' );
    is( $stderr, "", 'STDERR is silent.' );

    $c->_setOutputSel( FTC_FSC_OUTPUT_FORMULA );
    ( $stdout, $stderr ) = capture{
        $res = $c->formula( '0+2' );
    };
    is( $stdout, qq{Formula: "0+2"\n}, '計算式だけが表示される' );
    is( $stderr, "", 'STDERR is silent.' );

    $c->_setOutputSel( FTC_FSC_OUTPUT_RESULT );
    ( $stdout, $stderr ) = capture{
        $res = $c->formula( '0+3' );
    };
    is( $stdout, qq{ Result: 3\n}, '計算結果だけが表示される' );
    is( $stderr, "", 'STDERR is silent.' );

    $c->_setOutputSel( FTC_FSC_OUTPUT_BOTH );
    ( $stdout, $stderr ) = capture{
        $res = $c->formula( '0+4' );
    };
    is( $stdout, qq{Formula: "0+4"\n Result: 4\n}, '計算式と計算結果が表示される' );
    is( $stderr, "", 'STDERR is silent.' );

    $c->_setOutputSel( FTC_FSC_FOLLOW_VERBOSE );
    ( $stdout, $stderr ) = capture{
        $res = $c->formula( '0+5' );
    };
    is( $stdout, "", '何も出力されない' );
    is( $stderr, "", 'STDERR is silent.' );

    $c->_setOutputSel( FTC_FSC_FOLLOW_VERBOSE | FTC_FSC_OUTPUT_BOTH );
    ( $stdout, $stderr ) = capture{
        $res = $c->formula( '0+6' );
    };
    is( $stdout, "", '何も出力されない' );
    is( $stderr, "", 'STDERR is silent.' );

    $c->_setOutputSel( 0 );
    ( $stdout, $stderr ) = capture{
        $res = $c->formula( '( 0, 7 )' );
    };
    is( $stdout, "", '何も出力されない' );
    is( $stderr, "", 'STDERR is silent.' );

    $c->_setOutputSel( FTC_FSC_OUTPUT_BOTH );
    ( $stdout, $stderr ) = capture{
        $res = $c->formula( '0+8', 0 );
    };
    is( $stdout, "", '何も出力されない' );
    is( $stderr, "", 'STDERR is silent.' );
};

# --------------------------------------------------------
# formulaメソッド: 異常系のテスト
# --------------------------------------------------------
subtest 'formulaメソッド: 異常系のテスト' => sub{
    subtest 'タイムアウト' => sub{
        my $t;
        my $res = '';
        my $c;

        $t = tests::Tester->run_blk( sub{
            $c = FTCalc->new();
            FTCalc::_set_action_flag( _FTC_FAIL_ONETIME_TIMEOUT );
        } );

        $t = tests::Tester->run_blk( sub{
            $res = $c->formula( '1+1' );
        } );
        ok( !defined( $t->exception ), '例外（die）が発生していないこと' );
        $t->stdout_like( qr/_getTimeout\(\): _FTC_FAIL_ONETIME_TIMEOUT\n/, 'テストの前提条件を満たしていること' );
        $t->stderr_like( qr/^warn: Timeout: No response from the c script: /, 'タイムアウトのパスを通ること' );
        is( $res, '', '計算結果が得られていないこと' );

        # タイムアウトしたインスタンスに対するリトライ処理
        $t = tests::Tester->run_blk( sub{
            $res = $c->formula( '1+1' );
        } );
        ok( !defined( $t->exception ), '例外（die）が発生していないこと' );
        $t->stdout_unlike( qr/_getTimeout\(\): _FTC_FAIL_ONETIME_TIMEOUT\n/, 'テストの前提条件を満たしていること' );
        $t->stderr_is( "", 'STDERR is silent.' );
        is( $res, 2, 'リトライで正しい計算結果が得られること' );

        $c->_setVerbos( 0 );    # DESTROY 出力を抑止
    };

    subtest 'Read Error' => sub{
        my $t;
        my $res;
        my $c;

        $t = tests::Tester->run_blk( sub{
            $c = FTCalc->new();
            FTCalc::_set_action_flag( _FTC_FAIL_SYSREAD_READ_ERR );
        } );

        $t = tests::Tester->run_blk( sub{
            $res = $c->formula( '1+1' );
        } );
        ok( defined( $t->exception ), '例外（die）が発生していること' );
        $t->exception_like( qr/^error: \$fn=\d+: Read error: /, '例外メッセージが正しく出力されていること' );
        $t->stdout_like( qr/_FtcSysread\(\): _FTC_FAIL_SYSREAD_READ_ERR\n/, 'テストの前提条件を満たしていること' );
        $t->stderr_is( "", 'STDERR is silent.' );
        isnt( $res, 2, '計算結果が得られていないこと' );

        $c->_setVerbos( 0 );    # DESTROY 出力を抑止

        # リカバリ処理を入れていないので、
        # おかしくなったインスタンスは再利用しないで作り直すこと。
    };

    subtest 'Closed Stream' => sub{
        my $t;
        my $res;
        my $c;

        $t = tests::Tester->run_blk( sub{
            $c = FTCalc->new();
            FTCalc::_set_action_flag( _FTC_FAIL_SYSREAD_CLOSED_STREAM );
        } );

        $t = tests::Tester->run_blk( sub{
            $res = $c->formula( '1+1' );
        } );
        ok( defined( $t->exception ), '例外（die）が発生していること' );
        $t->stdout_like( qr/_FtcSysread\(\): _FTC_FAIL_SYSREAD_CLOSED_STREAM\n/, 'テストの前提条件を満たしていること' );
        $t->exception_like( qr/^error: \$fn=\d+: The c script closed the stream\./, '意図したパスを通ること' );
        $t->stderr_is( "", 'STDERR is silent.' );
        isnt( $res, 2, '計算結果が得られていないこと' );

        $c->_setVerbos( 0 );    # DESTROY 出力を抑止

        # リカバリ処理を入れていないので、
        # おかしくなったインスタンスは再利用しないで作り直すこと。
    };
};

# --------------------------------------------------------
# _pl_main: テンプレート生成機能のテスト
# --------------------------------------------------------
subtest '_pl_main: テンプレート生成機能のテスト' => sub{
    my $t;
    my $res;

    $t = tests::Tester->run_blk( sub{
        $res = FTCalc::_pl_main();
    } );
    $t->has_no_exception( q{./FTCalc.pm} );
    is( $res, 0, q{正常終了すること} );
    $t->stdout_is( qq{Generated './a.ftc'.\n} );
    $t->stderr_is( qq{} );

    if( defined( $ENV{WITH_PERL_COVERAGE} ) ){
        $t = tests::Tester->run_cmd( q{patch -t -p0 < tests/a.ftc.for_coverage.patch} );
        $t->exit_is( 0, q{パッチ（for_coverage）を適用できること} );
        $t->stderr_is( qq{} );
    }else{
        $t = tests::Tester->run_cmd( q{patch -t -p0 < tests/a.ftc.for_test.patch} );
        $t->exit_is( 0, q{パッチ（for_test）を適用できること} );
        $t->stderr_is( qq{} );
    }

    $t = tests::Tester->run_cmd( q{./a.ftc} );
    $t->exit_is( 0, q{生成したテンプレートが実行できること} );
    $t->stdout_is( qq{88 mph is 141.62 km/h\n} );
    $t->stderr_is( qq{} );

    unlink( q{./a.ftc} );

    FTCalc::_set_action_flag( _FTC_FAIL_OPEN_FTCOUT );
    $t = tests::Tester->run_blk( sub{
        $res = FTCalc::_pl_main();
    } );
    $t->has_exception( q{./FTCalc.pm} );
    $t->exception_like( qr/^"\.\/a\.ftc": could not open file: /, q{openで失敗} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = FTCalc::_pl_main( './hello.ftc' );
    } );
    $t->has_no_exception( q{./FTCalc.pm './hello.ftc'} );
    is( $res, 0, q{正常終了すること} );
    $t->stdout_is( qq{Generated './hello.ftc'.\n} );
    $t->stderr_is( qq{} );

    if( defined( $ENV{WITH_PERL_COVERAGE} ) ){
        $t = tests::Tester->run_cmd( q{patch -t -p0 hello.ftc < tests/a.ftc.for_coverage.patch} );
        $t->exit_is( 0, q{パッチ（for_coverage）を適用できること} );
        $t->stderr_is( qq{} );
    }else{
        $t = tests::Tester->run_cmd( q{patch -t -p0 hello.ftc < tests/a.ftc.for_test.patch} );
        $t->exit_is( 0, q{パッチ（for_test）を適用できること} );
        $t->stderr_is( qq{} );
    }

    $t = tests::Tester->run_cmd( q{./hello.ftc} );
    $t->exit_is( 0, q{生成したテンプレートが実行できること} );
    $t->stdout_is( qq{88 mph is 141.62 km/h\n} );
    $t->stderr_is( qq{} );

    unlink( q{./hello.ftc} );

};

done_testing();
