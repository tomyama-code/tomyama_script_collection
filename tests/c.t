#!/usr/bin/env perl
################################################################################
## - $Revision: 1.64 $
################################################################################

use strict;                         # first released with perl 5
use warnings;                       # first released with perl v5.6.0

#use lib '.';
use FindBin;                        # first released with perl 5.00307
use lib File::Spec->catdir( $FindBin::Bin, '..' );
use tests::Tester;

my $perl_ver = $];
#print( qq{\$perl_ver="$perl_ver"\n} );    # $perl_ver="5.040003"
my $earlier_than_v5_30 = ( $perl_ver < 5.030_000 ? 1 : 0 );
#print( qq{\$earlier_than_v5_30 = $earlier_than_v5_30\n} );

my $UV_bit_width = log( ~0 + 1 ) / log( 2 );    # perlの整数は固定幅ではないので桁溢れしない。
#print( qq{\$UV_bit_width="$UV_bit_width"\n} );

`gzip -dc tests/c.rc.tar.gz | tar xf - .c.rc.deploy && mv .c.rc.deploy .c.rc`;

use FTCalc;

if( defined( $ENV{WITH_PERL_COVERAGE} ) ){
    my %def_val;
    $def_val{def_timeout} = 3.0;
    FTCalc::set_default_value( %def_val );
}

## 座標：緯度・経度

## ガラパゴス諸島
my $deg_Galapagos_Iss_Lat = "-0.3831";
my $deg_Galapagos_Iss_Lon = "-90.42333";
my $deg_Galapagos_Iss     = "$deg_Galapagos_Iss_Lat, $deg_Galapagos_Iss_Lon";
my $dms_Galapagos_Iss_Lat = "-0, -22, -59.16";
my $dms_Galapagos_Iss_Lon = "-90, -25, -23.9880000000255";

## マダガスカル島
my $deg_Madagascar_Lat = "-18.76694";
my $deg_Madagascar_Lon = "46.8691";
my $deg_Madagascar     = "$deg_Madagascar_Lat, $deg_Madagascar_Lon";

## ウォータールー駅
my $deg_Waterloo_St = "51.50324, -0.1134";

## ユニオン駅
my $deg_Union_St = "43.64524, -79.38063";

## 東京駅
my $deg_Tokyo_St_Lat = "35.68129";
my $deg_Tokyo_St_Lon = "139.76706";
my $deg_Tokyo_St     = "$deg_Tokyo_St_Lat, $deg_Tokyo_St_Lon";
my $dms_Tokyo_St_Lat = "35, 40, 52.6439999999894";
my $dms_Tokyo_St_Lon = "139, 46, 1.41599999995151";
my $dms_Tokyo_St     = "$dms_Tokyo_St_Lat, $dms_Tokyo_St_Lon";

## 大阪駅
my $deg_Osaka_St_Lat = "34.70248";
my $deg_Osaka_St_Lon = "135.49595";
my $deg_Osaka_St     = "$deg_Osaka_St_Lat, $deg_Osaka_St_Lon";
my $dms_Osaka_St_Lat = "34, 42, 6.8";
my $dms_Osaka_St_Lon = "135, 29, 41.9";
my $dms_Osaka_St     = "$dms_Osaka_St_Lat, $dms_Osaka_St_Lon";

## 昭和基地
my $deg_Showa_Base_Lat = "-69.00439";
my $deg_Showa_Base_Lon = "39.5822";
my $deg_Showa_Base     = "$deg_Showa_Base_Lat, $deg_Showa_Base_Lon";
my $dms_Showa_Base = "-69, 0, -15.8040000000028, 39, 34, 55.920000000001";

## $ ./tests/c.test.pl
#subtest qq{Normal (Ex-Proc Test)} => sub{
#    my $t;
#
#    $t = tests::Tester->run_cmd( qq{./c 'ニュートン→キログラム重( 17 )'} );
#    $t->exit_is( 0, qq{./c 'ニュートン→キログラム重( 17 )'} );
#    $t->stdout_is( qq{1.73351756206\n} );
#    $t->stderr_is( qq{} );
#
#};
#subtest qq{Normal (In-Proc Test 1)} => sub{
#
#    require './c';
#
#    my $t;
#    my $status;
#
#    $t = tests::Tester->run_blk( sub{
#        $status = pl_main( 'ニュートン→キログラム重( 17 )' );
#    } );
#    $t->exit_is( 0, qq{./c 'ニュートン→キログラム重( 17 )'} );
#    $t->has_no_exception();
#    $t->stdout_is( qq{1.73351756206\n} );
#    $t->stderr_is( qq{} );
#};
#subtest qq{Normal (In-Proc Test 2)} => sub{
#    my $c = FTCalc->new();
#    my $t;
#    my $res;
#
#    $t = tests::Tester->run_blk( sub{
#        $res = $c->formula( qq{ニュートン→キログラム重( 17 )} );
#    } );
#    $t->exit_is( 0, qq{Alias for newton2kgf()} );
#    $t->has_no_exception();
#    is( $res, 1.73351756206, qq{ニュートン→キログラム重( 17 ) => 1.73351756206} );
#    $t->stdout_is( qq{} );
#    $t->stderr_is( qq{} );
#
#};
#done_testing();
#exit( 0 );

subtest qq{Normal (In-Proc Test)} => sub{
    my $c = FTCalc->new();
    my $t;
    my $res;

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{testfunc(10)=} );
    } );
    $t->exit_isnt( 0, qq{./c 'testfunc(10)='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{c: parser: error: "testfunc": There is a problem with the calculation formula.\n} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{unknownfunc(10)=} );
    } );
    $t->exit_isnt( 0, qq{./c 'unknownfunc(10)='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: lexer: error: "unknownfunc\(\)": unknown function\.\n/ );
    $t->stderr_like( qr/\nc: lexer: info: Supported functions: / );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{123456-59+123.456*2=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 123643.912 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{123456-(59+123.456)*2=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 123091.088 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{123+45*6-7=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 386, qq{整数の計算} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0xfc & 0x10  ~0x1 | 0x8 =} );
    } );
    $t->exit_is( 0, qq{./c '0xfc & 0x10  ~0x1 | 0x8 ='} );
    $t->has_no_exception();
    is( $res, 252 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{１cos(deg2rad(４５))} );
    } );
    $t->exit_is( 0, qq{./c '１cos(deg2rad(４５))'} );
    $t->has_no_exception();
    is( $res, 0.707106781187 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{12(3 2)2=} );
    } );
    $t->exit_is( 0, qq{暗黙の乗算記号(*)を補完} );
    $t->has_no_exception();
    is( $res, 144, qq{12(3 2)2 => 144} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{2 3 4 =} );
    } );
    $t->exit_is( 0, qq{暗黙の乗算記号(*)を補完} );
    $t->has_no_exception();
    is( $res, 24, qq{2 3 4 => 24} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{123 +2=} );
    } );
    $t->exit_is( 0, qq{./c '123 +2='} );
    $t->has_no_exception();
    is( $res, 125, qq{乗算記号(*)を補完しない} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{123 2=} );
    } );
    $t->exit_is( 0, qq{./c '123 2='} );
    $t->has_no_exception();
    is( $res, 246, qq{乗算記号(*)を補完する} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0.22*10**(-6)=} );
    } );
    $t->exit_is( 0, qq{指数表記} );
    $t->has_no_exception();
    is( $res, 0.00000022, qq{0.22*10**(-6) = 0.00000022} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{)(=} );
    } );
    $t->exit_isnt( 0, qq{./c ')(='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: parser: error: "BEGIN", "\)": Wrong combination\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{***=} );
    } );
    $t->exit_isnt( 0, qq{./c '***='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: "\*\*": Operand missing\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{1+2*3+=} );
    } );
    $t->exit_isnt( 0, qq{./c '1+2*3+='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: "\+": Operand missing\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{-pi} );
    } );
    $t->exit_is( 0, qq{./c '-pi'} );
    $t->has_no_exception( qq{単項演算子 Neg + 定数} );
    is( $res, -3.14159265359 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{+pi} );
    } );
    $t->exit_is( 0, qq{./c '+pi'} );
    $t->has_no_exception( qq{単項演算子 Pos + 定数} );
    is( $res, 3.14159265359 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{3--pi} );
    } );
    $t->exit_is( 0, qq{./c '3--pi'} );
    $t->has_no_exception( qq{式の途中で、単項演算子 Neg + 定数 （注意：デクリメントではない！）} );
    is( $res, 6.14159265359 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{3++pi} );
    } );
    $t->exit_is( 0, qq{./c '3++pi'} );
    $t->has_no_exception( qq{式の途中で、単項演算子 Pos + 定数 （注意：インクリメントではない！）} );
    is( $res, 6.14159265359 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{3-pi} );
    } );
    $t->exit_is( 0, qq{./c '3-pi'} );
    $t->has_no_exception( qq{二項演算子の引き算} );
    is( $res, -0.14159265359 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{3+pi} );
    } );
    $t->exit_is( 0, qq{./c '3+pi'} );
    $t->has_no_exception( qq{二項演算子の足し算} );
    is( $res, 6.14159265359 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{5 * - abs(3)} );
    } );
    $t->exit_is( 0, qq{./c '5 * - abs(3)'} );
    $t->has_no_exception( qq{単項演算子 Neg + 関数} );
    is( $res, -15 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{5 * + abs(3)} );
    } );
    $t->exit_is( 0, qq{./c '5 * + abs(3)'} );
    $t->has_no_exception( qq{単項演算子 Pos + 関数} );
    is( $res, 15 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{-(3)} );
    } );
    $t->exit_is( 0, qq{./c '-(3)'} );
    $t->has_no_exception( qq{単項演算子 Neg + 括弧} );
    is( $res, -3 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{+(3)} );
    } );
    $t->exit_is( 0, qq{./c '+(3)'} );
    $t->has_no_exception( qq{単項演算子 Pos + 括弧} );
    is( $res, 3 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{1_2 + 2_1=} );
    } );
    $t->exit_is( 0, qq{./c '1_2 + 2_1='} );
    $t->has_no_exception( qq{桁区切り文字【_】を許容} );
    is( $res, 33 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{1_2 + _21} );
    } );
    $t->exit_isnt( 0, qq{./c '1_2 + _21'} );
    $t->has_exception( qq{桁区切り文字【_】の場所が不正} );
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: lexer: error: "_21=": Could not interpret\.\n/ );
    $t->stderr_like( qr/\nc: lexer: info: Supported operators: / );
    $t->stderr_like( qr/\nc: lexer: info: Supported functions: / );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{1_2 + 21_} );
    } );
    $t->exit_isnt( 0, qq{./c '1_2 + 21_'} );
    $t->has_exception( qq{桁区切り文字【_】の場所が不正} );
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: lexer: error: "_=": Could not interpret\.\n/ );
    $t->stderr_like( qr/\nc: lexer: info: Supported operators: / );
    $t->stderr_like( qr/\nc: lexer: info: Supported functions: / );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0.1_2 + 0.2_1=} );
    } );
    $t->exit_is( 0, qq{./c '0.1_2 + 0.2_1='} );
    $t->has_no_exception( qq{桁区切り文字【_】を許容} );
    is( $res, 0.33 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0.1_2 + 0._21} );
    } );
    $t->exit_isnt( 0, qq{./c '0.1_2 + 0._21'} );
    $t->has_exception( qq{桁区切り文字【_】の場所が不正} );
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: lexer: error: "_21=": Could not interpret\.\n/ );
    $t->stderr_like( qr/\nc: lexer: info: Supported operators: / );
    $t->stderr_like( qr/\nc: lexer: info: Supported functions: / );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0.1_2 + 0.21_} );
    } );
    $t->exit_isnt( 0, qq{./c '0.1_2 + 0.21_'} );
    $t->has_exception( qq{桁区切り文字【_】の場所が不正} );
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: lexer: error: "_=": Could not interpret\.\n/ );
    $t->stderr_like( qr/\nc: lexer: info: Supported operators: / );
    $t->stderr_like( qr/\nc: lexer: info: Supported functions: / );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{123_456.7_8_9 + 987_654.3_2_1=} );
    } );
    $t->exit_is( 0, qq{./c '123_456.7_8_9 + 987_654.3_2_1='} );
    $t->has_no_exception( qq{桁区切り文字【_】を許容} );
    is( $res, 1111111.11 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{123_456. + 654_321.=} );
    } );
    $t->exit_is( 0, qq{./c '123_456. + 654_321.='} );
    $t->has_no_exception( qq{ドットで終わる数値を許容} );
    is( $res, 777777 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0x12_34_cd_ef | 0xedcb_3210=} );
    } );
    $t->exit_is( 0, qq{./c '0x12_34_cd_ef | 0xedcb_3210='} );
    $t->has_no_exception( qq{桁区切り文字【_】を許容} );
    is( $res, 4294967295 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0x12_34_cd_ef | 0x_edcb3210=} );
    } );
    $t->exit_isnt( 0, qq{./c '0x12_34_cd_ef | 0x_edcb3210='} );
    $t->has_exception( qq{桁区切り文字【_】の場所が不正} );
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: lexer: error: "x_edcb3210=": Could not interpret\.\n/ );
    $t->stderr_like( qr/\nc: lexer: info: Supported operators: / );
    $t->stderr_like( qr/\nc: lexer: info: Supported functions: / );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0x12_34_cd_ef | 0xedcb3210_=} );
    } );
    $t->exit_isnt( 0, qq{./c '0x12_34_cd_ef | 0xedcb3210_='} );
    $t->has_exception( qq{桁区切り文字【_】の場所が不正} );
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: lexer: error: "_=": Could not interpret\.\n/ );
    $t->stderr_like( qr/\nc: lexer: info: Supported operators: / );
    $t->stderr_like( qr/\nc: lexer: info: Supported functions: / );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sqrt(#)=} );
    } );
    $t->exit_isnt( 0, qq{./c 'sqrt(#)='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: lexer: error: "#\)=": Could not interpret\.\n/ );
    $t->stderr_like( qr/\nc: lexer: info: Supported operators: / );
    $t->stderr_like( qr/\nc: lexer: info: Supported functions: / );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sqrt(power(2, 100)+power(2,100))=} );
    } );
    $t->exit_isnt( 0, qq{./c 'sqrt(power(2, 100)+power(2,100))='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed /, qq{3桁区切り数値解釈の回避} );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: pow: \$arg_counter="1": The number of operands is incorrect\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sqrt(power(2, 100)+power(2, 100))=} );
    } );
    $t->exit_is( 0, qq{./c 'sqrt(power(2, 100)+power(2, 100))='} );
    $t->has_no_exception();
    is( $res, 1592262918131443.25, qq{3桁区切り数値解釈の回避} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{１２３，４５６－５９ ＋ １２３．４５６＊２＝} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 123643.912 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{１２３，４５６－５９ ＋ １２３．４５６（３－１）＝} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 123643.912 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{１２３，４５６－５９ ＋ １２３．４５６（３－２＊１＋１）＝} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 123643.912 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{１２３，４５６－５９ ＋ １２３．４５６（（３－２）＊１＋１）＝} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 123643.912 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{１２３，４５６＋－５９ ＋ １２３．４５６（（３－２）＊１＋１）＝} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 123643.912 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{round( geo_distance_km( 北緯５１．５０３２４度、西経０．１１３４度,　南緯６９．００４３９°，東経３９．５８２２° ), 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 13756 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{round( geo_distance_km( 51°30'11.6639999999933"N, 0°6'48.24"W,　69°0'15.8040000000028"S，39°34'55.920000000001"E ), 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 13756 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{2--10=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 12 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{2/-10=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -0.2 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{3+10%3=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 4 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    my $os_org = $c->_getOutputSel();
    $c->_setOutputSel( FTC_FSC_OUTPUT_RESULT );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{3+0xf*2=} );
    } );
    $t->exit_is( 0, qq{./c '3+0xf*2='} );
    $t->has_no_exception();
    is( $res, 33, qq{数値のみ受け取る} );
    $t->stdout_is( qq{ Result: 33 \[ = 0x21 \]\n}, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0x0055**2-0XC-2=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 7211, qq{数値のみ受け取る} );
    $t->stdout_is( qq{ Result: 7211 \[ = 0x1C2B \]\n}, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0x9+0xc&0xe=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 4, qq{数値のみ受け取る} );
    $t->stdout_is( qq{ Result: 4 \[ = 0x4 \]\n}, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0x9&0xc+0xe=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 8, qq{数値のみ受け取る} );
    $t->stdout_is( qq{ Result: 8 \[ = 0x8 \]\n}, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0x9+0xc|0xe=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 31, qq{数値のみ受け取る} );
    $t->stdout_is( qq{ Result: 31 \[ = 0x1F \]\n}, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0x9|0xc+0xe=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 27, qq{数値のみ受け取る} );
    $t->stdout_is( qq{ Result: 27 \[ = 0x1B \]\n}, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0x1 ^ 0x2 =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 3, qq{数値のみ受け取る} );
    $t->stdout_is( qq{ Result: 3 [ = 0x3 ]\n}, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0x3 ^ 0x2 =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1, qq{数値のみ受け取る} );
    $t->stdout_is( qq{ Result: 1 [ = 0x1 ]\n}, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0x3 ^ 0x3 =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{数値のみ受け取る} );
    $t->stdout_is( qq{ Result: 0 [ = 0x0 ]\n}, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{5 ^ 3 =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 6, qq{数値のみ受け取る} );
    $t->stdout_is( qq{ Result: 6 [ = 0x6 ]\n}, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0x6 << 1} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 12, qq{数値のみ受け取る} );
    $t->stdout_is( qq{ Result: 12 [ = 0xC ]\n}, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0x6 >> 1} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 3, qq{数値のみ受け取る} );
    $t->stdout_is( qq{ Result: 3 [ = 0x3 ]\n}, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    my $num_of_shifts = $UV_bit_width - 1;
    my $expect_L = qq{ Result: 9223372036854775808 [ = -9223372036854775808 ] [ = 0x8000000000000000 ]\n};
    my $arg_R = 9223372036854775808;
    if( $UV_bit_width == 32 ){
        $expect_L = qq{ Result: 2147483648 [ = -2147483648 ] [ = 0x80000000 ]\n};
        $arg_R = 2147483648;
    }

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{1 << $num_of_shifts} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, $arg_R, qq{数値のみ受け取る} );
    $t->stdout_is( $expect_L, qq{UVの最大シフト数: $num_of_shifts} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{$arg_R >> $num_of_shifts} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1, qq{数値のみ受け取る} );
    $t->stdout_is( qq{ Result: 1 [ = 0x1 ]\n}, qq{UVの最大シフト数: $num_of_shifts} );
    $t->stderr_is( qq{} );

    my $expect = qq{ Result: 18446744073709551615 \[ = -1 \] \[ = 0xFFFFFFFFFFFFFFFF \]\n};
    $arg_R = 18446744073709551615;
    if( $UV_bit_width == 32 ){
        $expect = qq{ Result: 4294967295 \[ = -1 \] \[ = 0xFFFFFFFF \]\n};
        $arg_R  = 4294967295;
    }
    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{~1+1=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, $arg_R, qq{数値のみ受け取る} );
    $t->stdout_is( $expect, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $expect = qq{ Result: 18446744073709551615 \[ = -1 \] \[ = 0xFFFFFFFFFFFFFFFF \]\n};
    $arg_R  = 18446744073709551615;
    if( $UV_bit_width == 32 ){
        $expect = qq{ Result: 4294967295 \[ = -1 \] \[ = 0xFFFFFFFF \]\n};
        $arg_R  = 4294967295;
    }
    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{1+~1=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, $arg_R, qq{数値のみ受け取る} );
    $t->stdout_is( $expect, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $expect = qq{ Result: 36893488147419103232 \[ = -1 \] \[ = 0xFFFFFFFFFFFFFFFF \]\n};
    $arg_R  = 36893488147419103232;
    if( $UV_bit_width == 32 ){
        $expect = qq{ Result: 8589934588 \[ = -1 \] \[ = 0xFFFFFFFF \]\n};
        $arg_R  = 8589934588;
    }
    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{~1*2=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, $arg_R, qq{数値のみ受け取る} );
    $t->stdout_is( $expect, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $expect = qq{ Result: 36893488147419103232 \[ = -1 \] \[ = 0xFFFFFFFFFFFFFFFF \]\n};
    $arg_R  = 36893488147419103232;
    if( $UV_bit_width == 32 ){
        $expect = qq{ Result: 8589934588 \[ = -1 \] \[ = 0xFFFFFFFF \]\n};
        $arg_R  = 8589934588;
    }
    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{2*~1=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, $arg_R, qq{数値のみ受け取る} );
    $t->stdout_is( $expect, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $expect = qq{ Result: 36893488147419103232 \[ = -1 \] \[ = 0xFFFFFFFFFFFFFFFF \]\n};
    $arg_R  = 36893488147419103232;
    if( $UV_bit_width == 32 ){
        $expect = qq{ Result: 8589934588 \[ = -1 \] \[ = 0xFFFFFFFF \]\n};
        $arg_R  = 8589934588;
    }
    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{2*~1=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, $arg_R, qq{数値のみ受け取る} );
    $t->stdout_is( $expect, qq{複雑な書式をそのまま出力していること} );
    $t->stderr_is( qq{} );

    $c->_setOutputSel( $os_org );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{（１９２０＊＊２＋１０８０＊＊２）＝} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 4852800 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{√(1920**2+1080**2)=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 2202.90717008 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{２π１０＝} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 62.8318530718, qq{２π１０＝62.83185307179586476925286766559} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{5/0=} );
    } );
    $t->exit_isnt( 0, qq{./c '5/0='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: "5 \/ 0": Illegal division by zero\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{5%0=} );
    } );
    $t->exit_isnt( 0, qq{./c '5%0='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: Division by zero: Illegal modulus operand\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{0.0e0+9.876_543_21e+10+1.0e+0} );
    } );
    $t->exit_is( 0, qq{./c '0.0e0+9.876_543_21e+10+1.0e+0'} );
    $t->has_no_exception( qq{「浮動小数点リテラル」の「指数表記（科学的記数法）（Scientific Notation）」} );
    is( $res, 98765432101, qq{Result: 98765432101} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{1.2e-0+1.234_567e-3+8.9e-10} );
    } );
    $t->exit_is( 0, qq{./c '1.2e-0+1.234_567e-3+8.9e-10'} );
    $t->has_no_exception( qq{「浮動小数点リテラル」の「指数表記（科学的記数法）（Scientific Notation）」} );
    is( $res, 1.20123456789, qq{Result: 1.20123456789} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ＳＱＲＴ(1920**2+1080**2)=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 2202.90717008, qq{2202.90717008} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sqrt(power(1920,2)+power(1080,2))=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 2202.90717008, qq{2202.90717008} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sqrt( power( 1920, 2 ) + power( 1080, 2 ) ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 2202.90717008, qq{2202.90717008} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sqrt( 1920 ** 2, 1080 ** 2 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 1920, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], 1080, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sqrt(-1)} );
    } );
    $t->exit_isnt( 0, qq{./c 'sqrt(-1)'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: Can't take sqrt of \-1\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{hypot( 1920, 1080 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 2202.90717008, qq{2202.90717008} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{angle_deg( 1920, 1080 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 29.3577535428, qq{29.3577535428} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{angle_deg( 1920, 1080, 0 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 29.3577535428, qq{29.3577535428} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{angle_deg( 1920, 1080, 1 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 60.6422464572, qq{60.6422464572} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dist_between_points( -50, -50, 50, 50 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 141.421356237, qq{141.421356237} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dist_between_points( -50, -50, -50, 50, 50 )=} );
    } );
    $t->exit_isnt( 0, qq{./c 'dist_between_points( -50, -50, -50, 50, 50 )='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: dist_between_points: \$argc=5: Invalid number of arguments\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dist_between_points( -50, -50, -50, 50, 50, 50 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 173.205080757, qq{173.205080757} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{midpt_between_points( -50, -50, 50, 50 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 0, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], 0, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{midpt_between_points( -50, -50, -50, 50, 50 )=} );
    } );
    $t->exit_isnt( 0, qq{./c 'midpt_between_points( -50, -50, -50, 50, 50 )='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: midpt_between_points: \$argc=5: Invalid number of arguments\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{midpt_between_points( -50, -50, -50, 50, 50, 50 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 0, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], 0, qq{リストを受け取る} );
    is( ${ $res }[ 2 ], 0, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{angle_between_points( -50, -50, 50, 75 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 51.3401917459, qq{51.3401917459} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{angle_between_points( -50, -50, 50, 75, 0 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 51.3401917459, qq{51.3401917459} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{angle_between_points( -50, -50, 50, 75, 1 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 38.6598082541, qq{38.6598082541} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{angle_between_points( 50, -50, -50, 75, 1 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 321.340191746, qq{321.340191746} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{angle_between_points( -50, -50, -50, 50, 75, 50 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 51.3401917459, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], 31.9928170002, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{angle_between_points( -50, -50, -50, 50, 75, 50, 0 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 51.3401917459, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], 31.9928170002, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{angle_between_points( -50, -50, -50, 50, 75, 50, 1 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 38.6598082541, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], 31.9928170002, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{angle_between_points( 50, -50, -50, -50, 75, 50, 1 )=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 321.340191746, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], 31.9928170002, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{vector_angle( 100, 100, 100, 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 45 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{vector_angle( 100, 0, 100, 100, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0.785398163397, qq{0.785398163397} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{vector_angle( 2309627.42153, -5833452.97682, 1143792.85864, -3959659.21279, 3350075.51702, 3699524.90488 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 127.008055363, qq{127.008055363} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{vector_angle( -3959659.21279, 3350075.51702, 3699524.90488, 2309627.42153, -5833452.97682, 1143792.85864, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 2.21670874265, qq{2.21670874265} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{vector_angle( -100, -100, 100, -100, 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 90 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dist_between_points( geo2xyz( deg2rad( 35.6, 139.0 ), -20 * 1000 ), geo2xyz( deg2rad( $deg_Tokyo_St ) ) ) / 1000} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 72.7492079698, qq{72.7492079698} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{pow(2+1,2*2)=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 81 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{pow(6/2,pow(2,1)*2)=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 81 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{pow(-1+2**2,pow(2,1)*2)=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 81 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{pow(1+sqrt(4),pow(2,1)*2)=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 81 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

#    $t = tests::Tester->run_blk( sub{
#        $res = $c->formula( qq{0.22*10**(-6)=} );
#    } );
#    $t->exit_is( 0 );
#    $t->has_no_exception();
#    is( $res, 0.00000022, qq{0.00000022} );
#    $t->stdout_is( qq{} );
#    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rad2deg(atan2(100, 200=} );
    } );
    $t->exit_is( 0, qq{./c 'rad2deg(atan2(100, 200='} );
    $t->has_no_exception();
    is( $res, 26.5650511771 );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: parser: warn: "atan2\(": "\)" may be incorrect\.\n/ );
    $t->stderr_like( qr/\nc: parser: warn: "rad2deg\(": "\)" may be incorrect\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rad2deg(atan2(100, 200)=} );
    } );
    $t->exit_is( 0, qq{./c 'rad2deg(atan2(100, 200)='} );
    $t->has_no_exception();
    is( $res, 26.5650511771 );
    $t->stdout_is( qq{} );
    $t->stderr_unlike( qr/^c: parser: warn: "atan2\(": "\)" may be incorrect\.\n/ );
    $t->stderr_like( qr/^c: parser: warn: "rad2deg\(": "\)" may be incorrect\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ｄｅｇ２ｒａｄ（１８０）＝} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 3.14159265359, qq{ｄｅｇ２ｒａｄ（１８０）＝3.14159265359} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ｒａｄ２ｄｅｇ（ｐｉ／２）＝} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 90 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{1/cos(deg2rad(45))=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1.41421356237, qq{1/cos(deg2rad(45))=1.41421356237} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{1080/sin(deg2rad(45))=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1527.35064736, qq{1080/sin(deg2rad(45))=1527.35064736} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rad2deg(asin(1080/1527.3506473629426527058238221465))=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 45 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{1920/cos(deg2rad(45))=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 2715.29003976 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rad2deg(acos(1920/2715.2900397563424936992423504826))=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 45 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rad2deg(atan(1080/1920))=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 29.3577535428 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rad2deg( 2.26892802759263, 2.0943951023932 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 130, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], 120, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{1920*tan(deg2rad(29.3577535427913))=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1080 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2deg( $dms_Osaka_St_Lat )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 34.7018888889 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2deg( $dms_Osaka_St_Lon )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 135.494972222 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2deg( $dms_Tokyo_St_Lat )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 35.68129 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2deg( $dms_Tokyo_St_Lon )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 139.76706 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2deg( $dms_Galapagos_Iss_Lat )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -0.3831 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2deg( $dms_Galapagos_Iss_Lon )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -90.42333 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2deg( $dms_Tokyo_St )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 35.68129, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], 139.76706, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2rad( $dms_Osaka_St_Lat )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0.605662217772 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2rad( $dms_Osaka_St_Lon )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 2.36483338518 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2rad( $dms_Tokyo_St_Lat )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0.622755991859 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2rad( $dms_Tokyo_St_Lon )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 2.43939538283 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2rad( $dms_Tokyo_St_Lat ) - dms2rad( $dms_Osaka_St_Lat )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0.017093774087 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2rad( $dms_Tokyo_St_Lon ) - dms2rad( $dms_Osaka_St_Lon )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0.074561997656 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2rad( $dms_Galapagos_Iss_Lat )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -0.006686356364 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2rad( $dms_Galapagos_Iss_Lon )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -1.57818482912 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2rad( -90, -25.399800000000425, 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -1.57818482912 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2rad( $deg_Galapagos_Iss_Lon, 0, 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -1.57818482912 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2rad( $dms_Galapagos_Iss_Lon, $dms_Galapagos_Iss_Lon )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], -1.57818482912, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], -1.57818482912, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2rad( $dms_Galapagos_Iss_Lon, -90, -25 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'dms2rad( $dms_Galapagos_Iss_Lon, -90, -25 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: dms2rad: \$arg_counter="5": Not a multiple of 3\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2rad( -90, -25 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'dms2rad( -90, -25 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: "dms2rad": Operand missing\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{1 + ( 2 + ( 3 + dms2rad( -90, -25 ) ) )} );
    } );
    $t->exit_isnt( 0, qq{./c '1 + ( 2 + ( 3 + dms2rad( -90, -25 ) ) )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: dms2rad: \$arg_counter="2": Not a multiple of 3\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{deg2dms( $deg_Madagascar_Lat )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], -18, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], -46, qq{リストを受け取る} );
    {
        my $expect = -0.984000000006;
        $expect = -0.983999999993 if( $earlier_than_v5_30 );
        is( ${ $res }[ 2 ], $expect, qq{リストを受け取る} );
    }
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{deg2dms( $deg_Madagascar_Lon )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 46, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], 52, qq{リストを受け取る} );
    is( ${ $res }[ 2 ], 8.76000000001, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{deg2dms( dms2deg( -18, -46.01640000000010388333333333333333, -0 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], -18, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], -46, qq{リストを受け取る} );
    is( ${ $res }[ 2 ], -0.984000000006, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{deg2dms( dms2deg( 46, 52.1460000000001855, 0 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 46, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], 52, qq{リストを受け取る} );
    is( ${ $res }[ 2 ], 8.76000000001, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{deg2dms( abs( $deg_Galapagos_Iss_Lat ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{( \$d == 0 and \$deg < 0 ) : true, false} );
    is( ${ $res }[ 0 ], 0, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], 22, qq{リストを受け取る} );
    is( ${ $res }[ 2 ], 59.16, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2deg( deg2dms( $deg_Galapagos_Iss_Lat ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -0.3831 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{deg2dms( $deg_Galapagos_Iss_Lat )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{リストを受け取る} );
    is( ${ $res }[ 0 ],   0, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], -22, qq{リストを受け取る} );
    is( ${ $res }[ 2 ], -59.16, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2deg( deg2dms( $deg_Galapagos_Iss_Lat ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -0.3831 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{deg2dms( 40.6983333333333, 143.595 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 40, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], 41, qq{リストを受け取る} );
    is( ${ $res }[ 2 ], 53.9999999999, qq{リストを受け取る} );
    is( ${ $res }[ 3 ], 143, qq{リストを受け取る} );
    is( ${ $res }[ 4 ], 35, qq{リストを受け取る} );
    is( ${ $res }[ 5 ], 42, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2dms( $deg_Galapagos_Iss_Lat, 0, 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{リストを受け取る} );
    is( ${ $res }[ 0 ],   0, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], -22, qq{リストを受け取る} );
    is( ${ $res }[ 2 ], -59.16, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2dms( $deg_Galapagos_Iss_Lat, 0, 0, $deg_Showa_Base_Lat, 0, 0, $deg_Showa_Base_Lon, 0, 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 9, qq{リストを受け取る} );
    is( ${ $res }[ 0 ],   0, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], -22, qq{リストを受け取る} );
    is( ${ $res }[ 2 ], -59.16, qq{リストを受け取る} );
    is( ${ $res }[ 3 ], -69, qq{リストを受け取る} );
    is( ${ $res }[ 4 ], 0, qq{リストを受け取る} );
    is( ${ $res }[ 5 ], -15.804, qq{リストを受け取る} );
    is( ${ $res }[ 6 ], 39, qq{リストを受け取る} );
    is( ${ $res }[ 7 ], 34, qq{リストを受け取る} );
    is( ${ $res }[ 8 ], 55.92, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dms2dms( -30, -5 + 5.5, -24 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], -29, qq{リストを受け取る} );
    is( ${ $res }[ 1 ], -59, qq{リストを受け取る} );
    is( ${ $res }[ 2 ], -54, qq{リストを受け取る} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_radius( deg2rad( 0 ) ) / 1000 =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 6378.137, qq{地球の赤道半径（km）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_radius( deg2rad( $deg_Tokyo_St_Lat ) ) / 1000 =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 6370.90194344, qq{地球が楕円である事を考慮して地球の中心から東京駅（地表）までの距離（km）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_radius_of_lat_circle( deg2rad( $deg_Tokyo_St_Lat ) ) / 1000 =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 5186.70483555, qq{地球が楕円である事を考慮して東京駅を通る緯線の半径（km）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_distance_m( deg2rad( $deg_Tokyo_St_Lat ), deg2rad( $deg_Tokyo_St_Lon ), deg2rad( $deg_Osaka_St_Lat ), deg2rad( $deg_Osaka_St_Lon ) ) / 1000} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 403.822719846, qq{東京駅から大阪駅までの距離（km）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_distance_m( dms2rad( $dms_Tokyo_St ), dms2rad( $dms_Showa_Base ) ) / 1000} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 14056.1311832, qq{東京駅から昭和基地までの距離（km）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_azimuth( dms2rad( $dms_Tokyo_St ), dms2rad( $dms_Showa_Base ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 206.108012524, qq{東京駅から昭和基地までの方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_azimuth( deg2rad( $deg_Waterloo_St ), deg2rad( $deg_Union_St ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 294.538064998, qq{ウォータールー駅からユニオン駅までの方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_dist_m_and_azimuth( dms2rad( $dms_Tokyo_St ), dms2rad( $dms_Showa_Base ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 14056131.1832, qq{東京駅から昭和基地までの距離（m）} );
    is( ${ $res }[ 1 ], 206.108012524, qq{東京駅から昭和基地までの方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_dist_km_and_azimuth( dms2rad( $dms_Tokyo_St ), dms2rad( $dms_Showa_Base ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 14056.1311832, qq{東京駅から昭和基地までの距離（km）} );
    is( ${ $res }[ 1 ], 206.108012524, qq{東京駅から昭和基地までの方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_rl_distance_m( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Showa_Base ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 14484256.5649, qq{東京駅から昭和基地までの等角航路の距離（m）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_rl_distance_km( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Showa_Base ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 14484.2565649, qq{東京駅から昭和基地までの等角航路の距離（km）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_rl_azimuth( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Showa_Base ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 216.733277422, qq{東京駅から昭和基地までの等角航路の方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_rl_azimuth( deg2rad( $deg_Galapagos_Iss ), deg2rad( $deg_Tokyo_St ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 286.477790179, qq{ガラパゴス諸島から東京駅までの等角航路の方角（度）。( \$dlon > pi )} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_rl_azimuth( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Galapagos_Iss ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 106.477790179, qq{東京駅からガラパゴス諸島までの等角航路の方角（度）。( \$dlon < -pi )} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_rl_dist_m_and_azimuth( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Showa_Base ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 14484256.5649, qq{東京駅から昭和基地までの等角航路の距離（m）} );
    is( ${ $res }[ 1 ], 216.733277422, qq{東京駅から昭和基地までの等角航路の方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_rl_dist_km_and_azimuth( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Showa_Base ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{リストを受け取る} );
    is( ${ $res }[ 0 ], 14484.2565649, qq{東京駅から昭和基地までの等角航路の距離（km）} );
    is( ${ $res }[ 1 ], 216.733277422, qq{東京駅から昭和基地までの等角航路の方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_angular_distance( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Galapagos_Iss ) )} );
    } );
    $t->exit_is( 0, qq{./c "geo_angular_distance( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Galapagos_Iss ) )"} );
    $t->has_no_exception();
    is( $res, 121.673550048, qq{東京駅からガラパゴス諸島までの角度距離（度）。} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_angular_distance( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Galapagos_Iss ), 0 )} );
    } );
    $t->exit_is( 0, qq{./c "geo_angular_distance( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Galapagos_Iss ), 0 )"} );
    $t->has_no_exception();
    is( $res, 121.673550048, qq{東京駅からガラパゴス諸島までの角度距離（度）。} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_angular_distance( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Galapagos_Iss ), 1 )} );
    } );
    $t->exit_is( 0, qq{./c "geo_angular_distance( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Galapagos_Iss ), 1 )"} );
    $t->has_no_exception();
    is( $res, 2.12360406093, qq{東京駅からガラパゴス諸島までの角度距離（ラジアン）。} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_angular_distance( deg2rad( $deg_Tokyo_St ), 4, deg2rad( $deg_Galapagos_Iss ), -200 )} );
    } );
    $t->exit_is( 0, qq{./c "geo_angular_distance( deg2rad( $deg_Tokyo_St ), 4, deg2rad( $deg_Galapagos_Iss ), -200 )"} );
    $t->has_no_exception();
    is( $res, 121.673549945, qq{東京駅（標高4m）からガラパゴス諸島（水深200m）までの角度距離（度）。} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_angular_distance( deg2rad( $deg_Tokyo_St ), 4, deg2rad( $deg_Galapagos_Iss ), -200, 1 )} );
    } );
    $t->exit_is( 0, qq{./c "geo_angular_distance( deg2rad( $deg_Tokyo_St ), 4, deg2rad( $deg_Galapagos_Iss ), -200, 1 )"} );
    $t->has_no_exception();
    is( $res, 2.12360405912, qq{東京駅（標高4m）からガラパゴス諸島（水深200m）までの角度距離（ラジアン）。} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_all_m( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Showa_Base ) )} );
    } );
    $t->exit_is( 0, qq{./c "geo_all_m( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Showa_Base ) )"} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{東京駅から昭和基地まで} );
    is( ${ $res }[ 0 ], 14056131.1832, qq{大圏航路（Great Circle）の距離（m）} );
    is( ${ $res }[ 1 ], 206.108012524, qq{大圏航路（Great Circle）の方角（度）} );
    is( ${ $res }[ 2 ], 14484256.5649, qq{等角航路（Rhumb Line）の距離（m）} );
    is( ${ $res }[ 3 ], 216.733277422, qq{等角航路（Rhumb Line）の方角（度）} );
    is( ${ $res }[ 4 ], 126.409302042, qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_all_km( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Showa_Base ) )} );
    } );
    $t->exit_is( 0, qq{./c "geo_all_km( deg2rad( $deg_Tokyo_St ), deg2rad( $deg_Showa_Base ) )"} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{東京駅から昭和基地まで} );
    is( ${ $res }[ 0 ], 14056.1311832, qq{大圏航路（Great Circle）の距離（km）} );
    is( ${ $res }[ 1 ], 206.108012524, qq{大圏航路（Great Circle）の方角（度）} );
    is( ${ $res }[ 2 ], 14484.2565649, qq{等角航路（Rhumb Line）の距離（km）} );
    is( ${ $res }[ 3 ], 216.733277422, qq{等角航路（Rhumb Line）の方角（度）} );
    is( ${ $res }[ 4 ], 126.409302042, qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_all_km( deg2rad( $deg_Waterloo_St ), deg2rad( $deg_Waterloo_St ) )} );
    } );
    $t->exit_is( 0, qq{./c "geo_all_km( deg2rad( $deg_Waterloo_St ), deg2rad( $deg_Waterloo_St ) )"} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{同一地点の距離と方位角} );
    is( ${ $res }[ 0 ], 0, qq{大圏航路（Great Circle）の距離（km）} );
    is( ${ $res }[ 1 ], 0, qq{大圏航路（Great Circle）の方角（度）} );
    is( ${ $res }[ 2 ], 0, qq{等角航路（Rhumb Line）の距離（km）} );
    is( ${ $res }[ 3 ], 0, qq{等角航路（Rhumb Line）の方角（度）} );
    is( ${ $res }[ 4 ], 0, qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_all_km( deg2rad( 0, 90, 0, -90 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'geo_all_km( deg2rad( 0, 90, 0, -90 ) )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{赤道上のケース} );
    is( ${ $res }[ 0 ], 19903.5933909, qq{大圏航路（Great Circle）の距離（km）} );
    is( ${ $res }[ 1 ], 270          , qq{大圏航路（Great Circle）の方角（度）} );
    is( ${ $res }[ 2 ], 20037.5083428, qq{等角航路（Rhumb Line）の距離（km）} );
    is( ${ $res }[ 3 ], 270          , qq{等角航路（Rhumb Line）の方角（度）} );
    is( ${ $res }[ 4 ], 180          , qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_all_km( deg2rad( 0, 180, 0, -180 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'geo_all_km( deg2rad( 0, 180, 0, -180 ) )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{対蹠点（真裏）, 経度の正規化（ー）} );
    is( ${ $res }[ 0 ], 0, qq{大圏航路（Great Circle）の距離（km）} );
    is( ${ $res }[ 1 ], 0, qq{大圏航路（Great Circle）の方角（度）} );
    is( ${ $res }[ 2 ], 0, qq{等角航路（Rhumb Line）の距離（km）} );
    is( ${ $res }[ 3 ], 0, qq{等角航路（Rhumb Line）の方角（度）} );
    is( ${ $res }[ 4 ], 0, qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_all_km( deg2rad( 0, -180, 0, 180 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'geo_all_km( deg2rad( 0, -180, 0, 180 ) )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{対蹠点（真裏）, 経度の正規化（＋）} );
    is( ${ $res }[ 0 ], 0, qq{大圏航路（Great Circle）の距離（km）} );
    is( ${ $res }[ 1 ], 0, qq{大圏航路（Great Circle）の方角（度）} );
    is( ${ $res }[ 2 ], 0, qq{等角航路（Rhumb Line）の距離（km）} );
    is( ${ $res }[ 3 ], 0, qq{等角航路（Rhumb Line）の方角（度）} );
    is( ${ $res }[ 4 ], 0, qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_all_km( deg2rad( 0, 0, 45, -10 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'geo_all_km( deg2rad( 0, 0, 45, -10 ) )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{ラジアンの正規化（ー）} );
    is( ${ $res }[ 0 ], 5081.68969015, qq{大圏航路（Great Circle）の距離（km）} );
    is( ${ $res }[ 1 ], 350.091119424, qq{大圏航路（Great Circle）の方角（度）} );
    is( ${ $res }[ 2 ], 5082.78218063, qq{等角航路（Rhumb Line）の距離（km）} );
    is( ${ $res }[ 3 ], 348.739975473, qq{等角航路（Rhumb Line）の方角（度）} );
    is( ${ $res }[ 4 ], 45.677283123 , qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_all_km( 10, 10, -10, -10 )} );
    } );
    $t->exit_is( 0, qq{./c 'geo_all_km( 10, 10, -10, -10 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{座標の正規化 ; same: geo_all_km( -0.575222039230621, 0.575222039230621, 0.575222039230621, -0.575222039230621 )} );
    is( ${ $res }[ 0 ], 10045.2740731, qq{大圏航路（Great Circle）の距離（km）} );
    is( ${ $res }[ 1 ], 309.826898594, qq{大圏航路（Great Circle）の方角（度）} );
    is( ${ $res }[ 2 ], 10058.0659261, qq{等角航路（Rhumb Line）の距離（km）} );
    is( ${ $res }[ 3 ], 316.502246503, qq{等角航路（Rhumb Line）の方角（度）} );
    is( ${ $res }[ 4 ], 90.2705425717, qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^Coordinates out of range: /, qq{警告メッセージが出力されること} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_all_km( 1, 4, 2, -100 )} );
    } );
    $t->exit_is( 0, qq{./c 'geo_all_km( 1, 4, 2, -100 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{座標の正規化 ; same: geo_all_km( 1, -2.28318530717959, 1.14159265358979, -2.61062773871641 )} );
    is( ${ $res }[ 0 ], 1341.45302198, qq{大圏航路（Great Circle）の距離（km）} );
    is( ${ $res }[ 1 ], 319.995434444, qq{大圏航路（Great Circle）の方角（度）} );
    is( ${ $res }[ 2 ], 1346.08951591, qq{等角航路（Rhumb Line）の距離（km）} );
    is( ${ $res }[ 3 ], 312.190223662, qq{等角航路（Rhumb Line）の方角（度）} );
    is( ${ $res }[ 4 ], 12.081682434 , qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^Coordinates out of range: /, qq{警告メッセージが出力されること} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_all_km( 100, 100, -100, -100 )} );
    } );
    $t->exit_is( 0, qq{./c 'geo_all_km( 100, 100, -100, -100 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{座標の正規化 ; same: geo_all_km( -0.53096491487338, -0.530964914873376, 0.53096491487338, 0.530964914873383 )} );
    is( ${ $res }[ 0 ], 9315.0650115 , qq{大圏航路（Great Circle）の距離（km）} );
    is( ${ $res }[ 1 ], 49.4032576339, qq{大圏航路（Great Circle）の方角（度）} );
    is( ${ $res }[ 2 ], 9323.62154307, qq{等角航路（Rhumb Line）の距離（km）} );
    is( ${ $res }[ 3 ], 43.7610906052, qq{等角航路（Rhumb Line）の方角（度）} );
    is( ${ $res }[ 4 ], 83.7042686098, qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^Coordinates out of range: /, qq{警告メッセージが出力されること} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_all_km( 1, -4, 1, 4 )} );
    } );
    $t->exit_is( 0, qq{./c 'geo_all_km( 1, -4, 1, 4 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{座標の正規化 ; same: geo_all_km( 1, 2.28318530717959, 1, -2.28318530717959 ) ; ( P  A B  dec ) = ( 1  0 1  0 )} );
    is( ${ $res }[ 0 ], 5386.30789906, qq{大圏航路（Great Circle）の距離（km）} );
    is( ${ $res }[ 1 ], 45.7429575198, qq{大圏航路（Great Circle）の方角（度）} );
    is( ${ $res }[ 2 ], 5930.42524018, qq{等角航路（Rhumb Line）の距離（km）} );
    is( ${ $res }[ 3 ], 90           , qq{等角航路（Rhumb Line）の方角（度）} );
    is( ${ $res }[ 4 ], 48.5161924258, qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^Coordinates out of range: /, qq{警告メッセージが出力されること} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon2xyz( deg2rad( 8.5, 84.6 ), -3_731 )} );
    } );
    $t->exit_is( 0, qq{./c 'moon2xyz( deg2rad( 8.5, 84.6 ), -3_731 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{Neper Crater の緯度・経度を XYZ座標 に変換} );
    is( ${ $res }[ 0 ], 161430.008143, qq{X == 161430.008143} );
    is( ${ $res }[ 1 ], 1707751.10493, qq{Y == 1707751.10493} );
    is( ${ $res }[ 2 ], 255740.414968, qq{Z == 255740.414968} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_radius_of_lat_circle( deg2rad( 45 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_radius_of_lat_circle( deg2rad( 45 ) )'} );
    $t->has_no_exception();
    is( $res, 1229767.38396, qq{月の45度の緯線の半径 = 1_229_767.38396 meters} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_distance_m( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_distance_m( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )'} );
    $t->has_no_exception( qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( $res, 877530.462324, qq{大圏航路（Great Circle）の距離（m）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_distance_km( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_distance_km( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )'} );
    $t->has_no_exception( qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( $res, 877.530462324, qq{大圏航路（Great Circle）の距離（km）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_azimuth( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_azimuth( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )'} );
    $t->has_no_exception( qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( $res, 82.7979964281, qq{大圏航路（Great Circle）の方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_dist_m_and_azimuth( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_dist_m_and_azimuth( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( ${ $res }[ 0 ], 877530.462324, qq{大圏航路（Great Circle）の距離（m）} );
    is( ${ $res }[ 1 ], 82.7979964281, qq{大圏航路（Great Circle）の方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_dist_km_and_azimuth( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_dist_km_and_azimuth( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( ${ $res }[ 0 ], 877.530462324, qq{大圏航路（Great Circle）の距離（km）} );
    is( ${ $res }[ 1 ], 82.7979964281, qq{大圏航路（Great Circle）の方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_rl_distance_m( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_rl_distance_m( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )'} );
    $t->has_no_exception( qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( $res, 877535.786021, qq{等角航路（Rhumb Line）の距離（m）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_rl_distance_km( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_rl_distance_km( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )'} );
    $t->has_no_exception( qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( $res, 877.535786021, qq{等角航路（Rhumb Line）の距離（km）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_rl_azimuth( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_rl_azimuth( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )'} );
    $t->has_no_exception( qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( $res, 82.3105720616, qq{等角航路（Rhumb Line）の方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_rl_dist_m_and_azimuth( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_rl_dist_m_and_azimuth( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( ${ $res }[ 0 ], 877535.786021, qq{等角航路（Rhumb Line）の距離（m）} );
    is( ${ $res }[ 1 ], 82.3105720616, qq{等角航路（Rhumb Line）の方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_rl_dist_km_and_azimuth( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_rl_dist_km_and_azimuth( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( ${ $res }[ 0 ], 877.535786021, qq{等角航路（Rhumb Line）の距離（km）} );
    is( ${ $res }[ 1 ], 82.3105720616, qq{等角航路（Rhumb Line）の方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_angular_distance( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_angular_distance( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )'} );
    $t->has_no_exception( qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( $res, 28.9274762175, qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_angular_distance( deg2rad( -3.21, -5.21, 0.67, 23.47 ), 0 )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_angular_distance( deg2rad( -3.21, -5.21, 0.67, 23.47 ), 0 )'} );
    $t->has_no_exception( qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( $res, 28.9274762175, qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_angular_distance( deg2rad( -3.21, -5.21, 0.67, 23.47 ), 1 )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_angular_distance( deg2rad( -3.21, -5.21, 0.67, 23.47 ), 1 )'} );
    $t->has_no_exception( qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( $res, 0.504879704288, qq{角度距離（ラジアン）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_angular_distance( deg2rad( -3.21, -5.21 ), -1000, deg2rad( 0.67, 23.47 ), -1800 )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_angular_distance( deg2rad( -3.21, -5.21 ), -1000, deg2rad( 0.67, 23.47 ), -1800 )'} );
    $t->has_no_exception( qq{メスティングAクレーター（標高-1000m）からアポロ11号着陸地点（静かの海）（標高-1800m）まで} );
    is( $res, 28.9274754274, qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_angular_distance( deg2rad( -3.21, -5.21 ), -1000, deg2rad( 0.67, 23.47 ), -1800, 1 )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_angular_distance( deg2rad( -3.21, -5.21 ), -1000, deg2rad( 0.67, 23.47 ), -1800, 1 )'} );
    $t->has_no_exception( qq{メスティングAクレーター（標高-1000m）からアポロ11号着陸地点（静かの海）（標高-1800m）まで} );
    is( $res, 0.504879690499, qq{角度距離（ラジアン）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_all_m( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_all_m( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( ${ $res }[ 0 ], 877530.462324, qq{大圏航路（Great Circle）の距離（km）} );
    is( ${ $res }[ 1 ], 82.7979964281, qq{大圏航路（Great Circle）の方角（度）} );
    is( ${ $res }[ 2 ], 877535.786021, qq{等角航路（Rhumb Line）の距離（km）} );
    is( ${ $res }[ 3 ], 82.3105720616, qq{等角航路（Rhumb Line）の方角（度）} );
    is( ${ $res }[ 4 ], 28.9274762175, qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_all_km( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_all_km( deg2rad( -3.21, -5.21, 0.67, 23.47 ) )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{メスティングA（クレーター）から静かの海（アポロ11号着陸地点）まで} );
    is( ${ $res }[ 0 ], 877.530462324, qq{大圏航路（Great Circle）の距離（km）} );
    is( ${ $res }[ 1 ], 82.7979964281, qq{大圏航路（Great Circle）の方角（度）} );
    is( ${ $res }[ 2 ], 877.535786021, qq{等角航路（Rhumb Line）の距離（km）} );
    is( ${ $res }[ 3 ], 82.3105720616, qq{等角航路（Rhumb Line）の方角（度）} );
    is( ${ $res }[ 4 ], 28.9274762175, qq{角度距離（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gis_mercator_y( deg2rad( 90.0 ) )} );
    } );
    $t->exit_isnt( 0, qq{./c 'gis_mercator_y( deg2rad( 90.0 ) )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: gis_mercator_y\(\): \$lat_rad\[=1\.5707963267949\] is out of range\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gis_mercator_y( deg2rad( 89.9 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'gis_mercator_y( deg2rad( 89.9 ) )'} );
    $t->has_no_exception();
    is( $res, 7.04395898475 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gis_mercator_y( deg2rad( -89.9 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'gis_mercator_y( deg2rad( -89.9 ) )'} );
    $t->has_no_exception();
    is( $res, -7.04395898475 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gis_mercator_y( deg2rad( -90.0 ) )} );
    } );
    $t->exit_isnt( 0, qq{./c 'gis_mercator_y( deg2rad( -90.0 ) )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: gis_mercator_y\(\): \$lat_rad\[=\-1\.5707963267949\] is out of range\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gis_miller_y( deg2rad( 90.0 ) )} );
    } );
    $t->exit_isnt( 0, qq{./c 'gis_miller_y( deg2rad( 90.0 ) )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: gis_miller_y\(\): \$lat_rad\[=1\.5707963267949\] is out of range\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gis_miller_y( deg2rad( 89.9 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'gis_miller_y( deg2rad( 89.9 ) )'} );
    $t->has_no_exception();
    is( $res, 2.29777663826 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gis_miller_y( deg2rad( -89.9 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'gis_miller_y( deg2rad( -89.9 ) )'} );
    $t->has_no_exception();
    is( $res, -2.29777663826 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gis_miller_y( deg2rad( -90.0 ) )} );
    } );
    $t->exit_isnt( 0, qq{./c 'gis_miller_y( deg2rad( -90.0 ) )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: gis_miller_y\(\): \$lat_rad\[=\-1\.5707963267949\] is out of range\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{epoch2local( 1763999942 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{年月日時分秒} );
    is( ${ $res }[ 0 ], 2025 );
    is( ${ $res }[ 1 ], 11 );
    is( ${ $res }[ 2 ], 25 );
    is( ${ $res }[ 3 ], 0 );
    is( ${ $res }[ 4 ], 59 );
    is( ${ $res }[ 5 ], 2 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{epoch2gmt( 1763999942 )} );
    } );
    $t->exit_is( 0 );
    is( scalar( @{ $res } ), 6, qq{年月日時分秒} );
    is( ${ $res }[ 0 ], 2025 );
    is( ${ $res }[ 1 ], 11 );
    is( ${ $res }[ 2 ], 24 );
    is( ${ $res }[ 3 ], 15 );
    is( ${ $res }[ 4 ], 59 );
    is( ${ $res }[ 5 ], 2 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{local2gmt( 2026/08/15 19:54:51 )} );
    } );
    $t->exit_is( 0, qq{./c 'local2gmt( 2026/08/15 19:54:51 )'\n} );
    is( scalar( @{ $res } ), 6, qq{年月日時分秒} );
    is( ${ $res }[ 0 ], 2026, qq{2026 年} );
    is( ${ $res }[ 1 ],    8, qq{08 月} );
    is( ${ $res }[ 2 ],   15, qq{15 日} );
    is( ${ $res }[ 3 ],   10, qq{10 時 (+0[UTC])} );
    is( ${ $res }[ 4 ],   54, qq{54 分} );
    is( ${ $res }[ 5 ],   51, qq{51 秒} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gmt2local( 2026-08-15 10:54:51 )} );
    } );
    $t->exit_is( 0, qq{./c 'gmt2local( 2026-08-15 10:54:51 )'\n} );
    is( scalar( @{ $res } ), 6, qq{年月日時分秒} );
    is( ${ $res }[ 0 ], 2026, qq{2026 年} );
    is( ${ $res }[ 1 ],    8, qq{08 月} );
    is( ${ $res }[ 2 ],   15, qq{15 日} );
    is( ${ $res }[ 3 ],   19, qq{19 時 (+9[JST])} );
    is( ${ $res }[ 4 ],   54, qq{54 分} );
    is( ${ $res }[ 5 ],   51, qq{51 秒} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{is_leap( 1996 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1, qq{is_leap( 1996 ) => 1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{is_leap( 1999 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{is_leap( 1999 ) => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{is_leap( 2000 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1, qq{is_leap( 2000 ) => 1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{is_leap( 1200, 1300, 1400, 1500, 1600, 1700, 1800, 1900, 2000, 2100 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 10, qq{閏年判定の確認} );
    is( ${ $res }[ 0 ], 1, qq{is_leap( 1200 ) => 1} );
    is( ${ $res }[ 1 ], 0, qq{is_leap( 1300 ) => 0} );
    is( ${ $res }[ 2 ], 0, qq{is_leap( 1400 ) => 0} );
    is( ${ $res }[ 3 ], 0, qq{is_leap( 1500 ) => 0} );
    is( ${ $res }[ 4 ], 1, qq{is_leap( 1600 ) => 1} );
    is( ${ $res }[ 5 ], 0, qq{is_leap( 1700 ) => 0} );
    is( ${ $res }[ 6 ], 0, qq{is_leap( 1800 ) => 0} );
    is( ${ $res }[ 7 ], 0, qq{is_leap( 1900 ) => 0} );
    is( ${ $res }[ 8 ], 1, qq{is_leap( 2000 ) => 1} );
    is( ${ $res }[ 9 ], 0, qq{is_leap( 2100 ) => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{age( l2e( 2026-05-01 ), l2e( 2026-06-14 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{平月の31日（5月）を正しくまたいで計算できているか} );
    is( ${ $res }[ 0 ], 0, qq{0 年} );
    is( ${ $res }[ 1 ], 44, qq{44 日齢} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{age( l2e( 2025年12月25日 ), l2e( 2026-06-14 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{年をまたいでも、エポック秒ベースで正確な日数が引けているか} );
    is( ${ $res }[ 0 ], 0, qq{0 年} );
    is( ${ $res }[ 1 ], 171, qq{171 日齢} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{age( l2e( 2024年2月28日 ), l2e( 2024年3月1日 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{1日齢ではなく2日齢になること} );
    is( ${ $res }[ 0 ], 0, qq{0 年} );
    is( ${ $res }[ 1 ], 2, qq{2 日齢} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{age( l2e( 2001年6月14日 ), l2e( 2026-06-14 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{当日なので、きっちり25歳になっていること} );
    is( ${ $res }[ 0 ], 25, qq{25 年} );
    is( ${ $res }[ 1 ], 0, qq{0 日齢} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{age( l2e( 2001年6月15日 ), l2e( 2026-06-14 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{フライングして25歳にならず「24歳」を維持できていること} );
    is( ${ $res }[ 0 ], 24, qq{24 年} );
    is( ${ $res }[ 1 ], 364, qq{364 日齢} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{age( l2e( 2001年6月15日 ), l2e( 2026-06-14 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{フライングして25歳にならず「24歳」を維持できていること} );
    is( ${ $res }[ 0 ], 24, qq{24 年} );
    is( ${ $res }[ 1 ], 364, qq{364 日齢} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{age( l2e( 1999-03-02 ), l2e( 2020-03-01 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{日齢の最大値} );
    is( ${ $res }[ 0 ], 20, qq{20 年} );
    is( ${ $res }[ 1 ], 365, qq{365 日齢} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{age( l2e( 2026年6月15日 ), l2e( 2026-06-14 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{誕生日が未来} );
    is( ${ $res }[ 0 ], 0, qq{0 年} );
    is( ${ $res }[ 1 ], -1, qq{-1 日齢} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{age( l2e( 2026年06月14日 ), l2e( 2001-6-15 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{誕生日が未来} );
    is( ${ $res }[ 0 ], -24, qq{-24 年} );
    is( ${ $res }[ 1 ], -364, qq{-364 日齢} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{age( l2e( 2000年1月1日 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{誕生日} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_age( 0, 1, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 24, qq{既存の挙動との変化を検知する為だけのテスト。西暦0年は存在しない。} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_age( 1900, 2, 28 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 28.3 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_age( 1999, 12, 31 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 23 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_age( 2000, 1, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 24 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_age( 2000, 2, 28 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 23 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_age( 2000, 2, 29 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 24 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_age( 2000, 03, 01 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 25 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_age( 2025, 12, 19 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 28.7 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_age( 2025, 12, 20 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0.2 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_age_instant( gmt2epoch( 1969年7月20日 20時17分40秒 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'moon_age_instant( gmt2epoch( 1969年7月20日 20時17分40秒 ) )'} );
    $t->has_no_exception();
    is( $res, 6.24701057982, qq{アポロ11号が月面に着陸した時} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_age_instant()} );
    } );
    $t->exit_is( 0, qq{./c 'moon_age_instant()'} );
    $t->has_no_exception();
    ok( 0 <= $res && $res < 29.530588853, qq{月齢の範囲内の数値が返されること} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    my $now = CORE::time();

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{get_next_moon_age_epoch( -0.000000001 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'get_next_moon_age_epoch( -0.000000001 )'} );
    $t->has_exception( qq{MOON_AGEが範囲外（ 0 未満 )} );
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: "\-1e\-09": MOON_AGE is out of range\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{get_next_moon_age_epoch( 0, $now )} );
    } );
    $t->exit_is( 0, qq{MOON_AGEが範囲内の最小値} );
    $t->has_no_exception();
    ok( $res >= $now, qq{未来の時間} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    my $res_last = $res;

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{get_next_moon_age_epoch( 29.530588852, $now )} );
    } );
    $t->exit_is( 0, qq{MOON_AGEが範囲内の最大値ぎりぎり} );
    $t->has_no_exception();
    ok( $res == $res_last, qq{未来の時間，かつ大概は0と同じ秒を指す} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{get_next_moon_age_epoch( 29.530588853 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'get_next_moon_age_epoch( 29.530588853 )'} );
    $t->has_exception( qq{MOON_AGEが範囲外（ 朔望月以上 )});
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: "29.530588853": MOON_AGE is out of range\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_age_instant( get_next_moon_age_epoch( 23, local2epoch( 2027-01-01 00:00:00 ) ) )} );
    } );
    $t->exit_is( 0, qq{MOON_AGEが基準日(22.308323098)よりも大きい} );
    $t->has_no_exception();
    is( $res, 23.0000013388 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_age_instant( get_next_moon_age_epoch( 23, local2epoch( 2027-01-01 00:00:00 ) ) -1 )} );
    } );
    $t->exit_is( 0, qq{1秒前であれば23にはならないこと} );
    $t->has_no_exception();
    is( $res, 22.9999897647 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{epoch2local( get_next_moon_age_epoch( 22, local2epoch( 2027-01-01 00:00:00 ) ) )} );
    } );
    $t->exit_is( 0, qq{MOON_AGEが基準日(22.308323098)よりも小さい} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{( 2027, 1, 30, 5, 20, 4 )} );
    is( ${ $res }[ 0 ], 2027 );
    is( ${ $res }[ 1 ], 1 );
    is( ${ $res }[ 2 ], 30 );
    is( ${ $res }[ 3 ], 5 );
    is( ${ $res }[ 4 ], 20 );
    is( ${ $res }[ 5 ], 4 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{local2epoch( 2000, 12, 31, 23, 59, 59 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 978274799 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{local2epoch( ２０２６／３／１１　１６：００：０１ )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1773212401 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{local2epoch( 2026-03-11 16:00:01 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1773212401 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{local2epoch( 2026-03-11, 16:00:01 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1773212401 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gmt2epoch( 2000, 12, 31, 23, 59, 59 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 978307199 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sec2dhms( gmt2epoch( 2040, 1, 1 ) - now )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 4, qq{未来} );
    ok( ${ $res }[ 0 ] >= 0, qq{日: ( ${ $res }[ 0 ] >= 0 )} );
    ok( ${ $res }[ 1 ] >= 0, qq{時: ( ${ $res }[ 1 ] >= 0 )} );
    ok( ${ $res }[ 2 ] >= 0, qq{分: ( ${ $res }[ 2 ] >= 0 )} );
    ok( ${ $res }[ 3 ] >= 0, qq{秒: ( ${ $res }[ 3 ] >= 0 )} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sec2dhms( gmt2epoch( 2020, 1, 1 ) - now )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 4, qq{過去} );
    ok( ${ $res }[ 0 ] <= 0, qq{日: ( ${ $res }[ 0 ] <= 0 )} );
    ok( ${ $res }[ 1 ] <= 0, qq{時: ( ${ $res }[ 1 ] <= 0 )} );
    ok( ${ $res }[ 2 ] <= 0, qq{分: ( ${ $res }[ 2 ] <= 0 )} );
    ok( ${ $res }[ 3 ] <= 0, qq{秒: ( ${ $res }[ 3 ] <= 0 )} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sec2dhms( 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 4, qq{日時分秒} );
    is( ${ $res }[ 0 ], 0 );
    is( ${ $res }[ 1 ], 0 );
    is( ${ $res }[ 2 ], 0 );
    is( ${ $res }[ 3 ], 0 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{epoch2local( local2epoch( 2020, 1, 1, 15, 0, 0 ) + dhms2sec( 10 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{年月日時分秒} );
    is( ${ $res }[ 0 ], 2020 );
    is( ${ $res }[ 1 ], 1 );
    is( ${ $res }[ 2 ], 11 );
    is( ${ $res }[ 3 ], 15 );
    is( ${ $res }[ 4 ], 0 );
    is( ${ $res }[ 5 ], 0 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{epoch2local( local2epoch( 2020, 1, 1, 15, 0, 0 ) + dhms2sec( -2, 3, -4, 5 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{年月日時分秒} );
    is( ${ $res }[ 0 ], 2019 );
    is( ${ $res }[ 1 ], 12 );
    is( ${ $res }[ 2 ], 30 );
    is( ${ $res }[ 3 ], 17 );
    is( ${ $res }[ 4 ], 56 );
    is( ${ $res }[ 5 ], 5 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dhms2dhms( 0, 24 / SAKUBOU )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 4, qq{日時分秒} );
    is( ${ $res }[ 0 ], 0 );
    is( ${ $res }[ 1 ], 0 );
    is( ${ $res }[ 2 ], 48 );
    is( ${ $res }[ 3 ], 45.7797882084 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{the_solar_system( 1, -0.1 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'the_solar_system( 1, -0.1 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: the_solar_system\(\): \$celestial_body\[=\-0\.1\] is out of range\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{the_solar_system( 1, 14.0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'the_solar_system( 1, 14.0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: the_solar_system\(\): \$celestial_body\[=14\] is out of range\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{the_solar_system( 1, 13.9 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'the_solar_system( 1, 13.9 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: the_solar_system\(\): \$celestial_body\[=13\.9\] is a decimal number\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{the_solar_system( orbital_inclination_angle, Sun )} );
    } );
    $t->exit_isnt( 0, qq{./c 'the_solar_system( orbital_inclination_angle, Sun )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: the_solar_system\(\): The combination of \$column\[=2\] and \$celestial_body\[=0\] is undefined\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{the_solar_system( 1, Eris )} );
    } );
    $t->exit_is( 0, qq{./c 'the_solar_system( 1, Eris )'} );
    $t->has_no_exception();
    is( $res, 16600000000000000000000 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{the_solar_system( -0.1 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'the_solar_system( -0.1 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: the_solar_system\(\): \$column\[=\-0\.1\] is out of range\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{the_solar_system( 9.0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'the_solar_system( 9.0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: the_solar_system\(\): \$column\[=9\] is out of range\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{the_solar_system( 8.9 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'the_solar_system( 8.9 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: the_solar_system\(\): \$column\[=8\.9\] is a decimal number\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{the_solar_system( number_of_satellites )} );
    } );
    $t->exit_is( 0, qq{./c 'the_solar_system( number_of_satellites )'} );
    $t->has_no_exception();
    is( $res, 1, qq{Earth has one satellite.} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{the_solar_system()} );
    } );
    $t->exit_is( 0, qq{./c 'the_solar_system()'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 9, qq{デフォルトの天体（地球）のデータを参照} );
    is( ${ $res }[ 0 ],                      6378.137   , qq{radius: 6378.137} );
    is( ${ $res }[ 1 ], 5972299999999999636144128       , qq{mass: 5972299999999999636144128} );
    is( ${ $res }[ 2 ],                         0       , qq{orbital_inclination_angle: 0} );
    is( ${ $res }[ 3 ],                         0.0167  , qq{orbital_eccentricity: 0.0167} );
    is( ${ $res }[ 4 ],                         1       , qq{orbit_semi_major_axis: 1} );
    is( ${ $res }[ 5 ],                         9.798   , qq{surface_gravity: 9.798} );
    is( ${ $res }[ 6 ],                         1       , qq{orbital_period: 1} );
    is( ${ $res }[ 7 ],                         0.997271, qq{rotation_period: 0.997271} );
    is( ${ $res }[ 8 ],                         1       , qq{number_of_satellites: 1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{mul_each( round( normalize_ratio( the_solar_system( radius, Sun, Mercury, Venus, Earth, Mars, Jupiter, Saturn, Uranus, Neptune, Pluto ) ), 2 ), 100 )} );
    } );
    $t->exit_is( 0, qq{./c 'mul_each( round( normalize_ratio( the_solar_system( radius, Sun, Mercury, Venus, Earth, Mars, Jupiter, Saturn, Uranus, Neptune, Pluto ) ), 2 ), 100 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 10, qq{Ratios calculated relative to the smallest body, scaled to 100.} );
    is( ${ $res }[ 0 ], 58546, qq{太陽  : 58546} );
    is( ${ $res }[ 1 ],   205, qq{水星  :   205} );
    is( ${ $res }[ 2 ],   509, qq{金星  :   509} );
    is( ${ $res }[ 3 ],   537, qq{地球  :   537} );
    is( ${ $res }[ 4 ],   286, qq{火星  :   286} );
    is( ${ $res }[ 5 ],  6016, qq{木星  :  6016} );
    is( ${ $res }[ 6 ],  5072, qq{土星  :  5072} );
    is( ${ $res }[ 7 ],  2151, qq{天王星:  2151} );
    is( ${ $res }[ 8 ],  2084, qq{海王星:  2084} );
    is( ${ $res }[ 9 ],   100, qq{冥王星:   100} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{km_per_h( 1, -1 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'km_per_h( 1, -1 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: km_per_h\(\): \$target_unit\[=\-1\] is out of range\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{km_per_h( 1, 6 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'km_per_h( 1, 6 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: km_per_h\(\): \$target_unit\[=6\] is out of range\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{km_per_h( 1, 4.9 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'km_per_h( 1, 4.9 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: km_per_h\(\): \$target_unit\[=4\.9\] is a decimal number\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{km_per_h( 1, 5.0 )} );
    } );
    $t->exit_is( 0, qq{./c 'km_per_h( 1, 5.0 )'} );
    $t->has_no_exception();
    is( $res, 0.00000000093 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{km_per_h( 1, mph )} );
    } );
    $t->exit_is( 0, qq{./c 'km_per_h( 1, mph )'} );
    $t->has_no_exception();
    is( $res, 0.621371192237 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{km_per_h( 1, 0.0 )} );
    } );
    $t->exit_is( 0, qq{./c 'km_per_h( 1, 0.0 )'} );
    $t->has_no_exception();
    is( $res, 1 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{km_per_h( 1 )} );
    } );
    $t->exit_is( 0, qq{./c 'km_per_h( 1 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{1 km/h を変換} );
    is( ${ $res }[ 0 ], 1             , qq{ km/h: 1} );
    is( ${ $res }[ 1 ], 0.621371192237, qq{  mph: 0.621371192237} );
    is( ${ $res }[ 2 ], 0.539956803456, qq{   kn: 0.539956803456} );
    is( ${ $res }[ 3 ], 0.277777777778, qq{  m/s: 0.277777777778} );
    is( ${ $res }[ 4 ], 0.000839207788, qq{ Mach: 0.000839207788} );
    is( ${ $res }[ 5 ], 0.00000000093 , qq{  sol: 0.00000000093} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{mph( 1 )} );
    } );
    $t->exit_is( 0, qq{./c 'mph( 1 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{1 mph を変換} );
    is( ${ $res }[ 0 ], 1.609344      , qq{ km/h: 1.609344} );
    is( ${ $res }[ 1 ], 1             , qq{  mph: 1} );
    is( ${ $res }[ 2 ], 0.868976241901, qq{   kn: 0.868976241901} );
    is( ${ $res }[ 3 ], 0.44704       , qq{  m/s: 0.44704} );
    is( ${ $res }[ 4 ], 0.001350574018, qq{ Mach: 0.001350574018} );
    is( ${ $res }[ 5 ], 0.00000000149 , qq{  sol: 0.00000000149} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{kn( 1 )} );
    } );
    $t->exit_is( 0, qq{./c 'kn( 1 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{1 kn を変換} );
    is( ${ $res }[ 0 ], 1.852         , qq{ km/h: 1.852} );
    is( ${ $res }[ 1 ], 1.15077944802 , qq{  mph: 1.15077944802} );
    is( ${ $res }[ 2 ], 1             , qq{   kn: 1} );
    is( ${ $res }[ 3 ], 0.514444444444, qq{  m/s: 0.514444444444} );
    is( ${ $res }[ 4 ], 0.001554212823, qq{ Mach: 0.001554212823} );
    is( ${ $res }[ 5 ], 0.00000000172 , qq{  sol: 0.00000000172} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{m_per_s( 1 )} );
    } );
    $t->exit_is( 0, qq{./c 'm_per_s( 1 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{1 m/s を変換} );
    is( ${ $res }[ 0 ], 3.6           , qq{ km/h: 3.6} );
    is( ${ $res }[ 1 ], 2.23693629205 , qq{  mph: 2.23693629205} );
    is( ${ $res }[ 2 ], 1.94384449244 , qq{   kn: 1.94384449244} );
    is( ${ $res }[ 3 ], 1             , qq{  m/s: 1} );
    is( ${ $res }[ 4 ], 0.003021148036, qq{ Mach: 0.003021148036} );
    is( ${ $res }[ 5 ], 0.00000000334 , qq{  sol: 0.00000000334} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{Mach( 1 )} );
    } );
    $t->exit_is( 0, qq{./c 'Mach( 1 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{1 Mach を変換} );
    is( ${ $res }[ 0 ], 1191.6         , qq{ km/h: 1191.6} );
    is( ${ $res }[ 1 ],  740.42591267  , qq{  mph:  740.42591267} );
    is( ${ $res }[ 2 ],  643.412526998 , qq{   kn:  643.412526998} );
    is( ${ $res }[ 3 ],  331           , qq{  m/s:  331} );
    is( ${ $res }[ 4 ],    1           , qq{ Mach:    1} );
    is( ${ $res }[ 5 ],    0.0000011041, qq{  sol:    0.0000011041} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{speed_of_light( 1 )} );
    } );
    $t->exit_is( 0, qq{./c 'speed_of_light( 1 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{1 Mach を変換} );
    is( ${ $res }[ 0 ], 1079252848.8    , qq{ km/h: 1079252848.8} );
    is( ${ $res }[ 1 ],  670616629.384  , qq{  mph:  670616629.384} );
    is( ${ $res }[ 2 ],  582749918.359  , qq{   kn:  582749918.359} );
    is( ${ $res }[ 3 ],  299792458      , qq{  m/s:  299792458} );
    is( ${ $res }[ 4 ],     905717.39577, qq{ Mach:     905717.39577} );
    is( ${ $res }[ 5 ],          1      , qq{  sol:          1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{au2km( 39.445 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 5900888009.76, qq{au2km( 39.445 ) => 5900888009.76} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{km2au( 778_360_000 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 5.20301523249, qq{km2au( 778_360_000 ) => 5.20301523249} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ri2meter( 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 3927.27272727, qq{ri2meter( 1 ) => 3927.27272727} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{meter2ri( 4000 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1.01851851852, qq{meter2ri( 4000 ) => 1.01851851852} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{mile2meter( 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1609.344, qq{mile2meter( 1 ) => 1609.344} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{meter2mile( 2000 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1.24274238447, qq{meter2mile( 2000 ) => 1.24274238447} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ft2meter( 3_000 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 914.4, qq{ft2meter( 3_000 ) => 914.4} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{meter2ft( 1_000 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 3280.83989501, qq{meter2ft( 1_000 ) => 3280.83989501} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{nautical_mile2meter( 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1852, qq{nautical_mile2meter( 1 ) => 1852} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{meter2nautical_mile( 2000 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1.07991360691, qq{meter2nautical_mile( 2000 ) => 1.07991360691} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{inch2mm( 0.25 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 6.35, qq{inch2mm( 0.25 ) => 6.35} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{mm2inch( 12.7 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0.5, qq{mm2inch( 12.7 ) => 0.5} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{pound2gram( 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 453.59237, qq{pound2gram( 1 ) => 453.59237} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gram2pound( 500 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1.10231131092, qq{gram2pound( 500 ) => 1.10231131092} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ounce2gram( 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 28.349523125, qq{ounce2gram( 1 ) => 28.349523125} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gram2ounce( 30 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1.05821885849, qq{gram2ounce( 30 ) => 1.05821885849} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{kgf2newton( 6.5 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 63.743225, qq{kgf2newton( 6.5 ) => 63.743225} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{newton2kgf( 64 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 6.52618376306, qq{newton2kgf( 64 ) => 6.52618376306} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{kPa( 221, -1 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'kPa( 221, -1 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: kPa\(\): \$target_unit\[=\-1\] is out of range\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{kPa( 221, 4 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'kPa( 221, 4 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: kPa\(\): \$target_unit\[=4\] is out of range\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{kPa( 221, 2.9 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'kPa( 221, 2.9 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: kPa\(\): \$target_unit\[=2\.9\] is a decimal number\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{kPa( 221, 3.0 )} );
    } );
    $t->exit_is( 0, qq{./c 'kPa( 221, 3.0 )'} );
    $t->has_no_exception();
    is( $res, 2.21 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{kPa( 221, kgf_per_cm2 )} );
    } );
    $t->exit_is( 0, qq{./c 'kPa( 221, kgf_per_cm2 )'} );
    $t->has_no_exception();
    is( $res, 2.2535812 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{kPa( 221, 0.0 )} );
    } );
    $t->exit_is( 0, qq{./c 'kPa( 221, 0.0 )'} );
    $t->has_no_exception();
    is( $res, 221 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{kPa( 221 )} );
    } );
    $t->exit_is( 0, qq{./c 'kPa( 221 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 4, qq{221 kPa を変換} );
    is( ${ $res }[ 0 ], 221        , qq{   kPa: 221} );
    is( ${ $res }[ 1 ],   2.2535812, qq{kg/cm2:   2.2535812} );
    is( ${ $res }[ 2 ],  32.053398 , qq{   PSI:  32.053398} );
    is( ${ $res }[ 3 ],   2.21     , qq{   bar:   2.21} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{kgf_per_cm2( 2.25 )} );
    } );
    $t->exit_is( 0, qq{./c 'kgf_per_cm2( 2.25 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 4, qq{2.25 kgf/cm2 を変換} );
    is( ${ $res }[ 0 ], 220.648805554  , qq{   kPa: 220.648805554} );
    is( ${ $res }[ 1 ],   2.25         , qq{kg/cm2:   2.25} );
    is( ${ $res }[ 2 ],  32.00246146   , qq{   PSI:  32.00246146} );
    is( ${ $res }[ 3 ],   2.20648805554, qq{   bar:   2.20648805554} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{PSI( 32 )} );
    } );
    $t->exit_is( 0, qq{./c 'PSI( 32 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 4, qq{32 PSI を変換} );
    is( ${ $res }[ 0 ], 220.631834416  , qq{   kPa: 220.631834416} );
    is( ${ $res }[ 1 ],   2.2498269419 , qq{kg/cm2:   2.2498269419} );
    is( ${ $res }[ 2 ],  32            , qq{   PSI:  32} );
    is( ${ $res }[ 3 ],   2.20631834416, qq{   bar:   2.20631834416} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{bar( 2.2 )} );
    } );
    $t->exit_is( 0, qq{./c 'bar( 2.2 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 4, qq{2.2 bar を変換} );
    is( ${ $res }[ 0 ], 220            , qq{   kPa: 220} );
    is( ${ $res }[ 1 ],   2.243384     , qq{kg/cm2:   2.243384} );
    is( ${ $res }[ 2 ],  31.90836      , qq{   PSI:  31.90836} );
    is( ${ $res }[ 3 ],   2.2          , qq{   bar:   2.2} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{laptimer( 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{laptimer( 0 ) => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{telemeter_m( 8 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 2725.2, qq{telemeter_m( 8 ) => 2725.2} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{telemeter_km( 8 )} );
    } );
    $t->exit_is( 0, q{./c 'telemeter_km( 8 )'} );
    $t->has_no_exception();
    is( $res, 2.7252, qq{telemeter_km( 8 ) => 2.7252} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{telemeter( 8, 20 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 2749.6, qq{telemeter( 8, 20 ) => 2749.6} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{exp( -2.3 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0.100258843723, qq{exp( -2.3 ) => 0.100258843723} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{exp( -2 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0.135335283237, qq{exp( -2 ) => 0.135335283237} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{exp( -1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0.367879441171, qq{exp( -1 ) => 0.367879441171} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{exp( 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1, qq{exp( 0 ) => 1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{exp( 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 2.71828182846, qq{exp( 1 ) => 2.71828182846} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{exp( 2 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 7.38905609893, qq{exp( 2 ) => 7.38905609893} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{exp( 2.3 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 9.97418245481, qq{exp( 2.3 ) => 9.97418245481} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{exp( -1, 0, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{3回の一括処理} );
    is( ${ $res }[ 0 ], 0.367879441171, qq{exp( -1 ) => 0.367879441171} );
    is( ${ $res }[ 1 ], 1,              qq{exp(  0 ) => 1} );
    is( ${ $res }[ 2 ], 2.71828182846,  qq{exp(  1 ) => 2.71828182846} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{log(3)=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1.09861228867, qq{log(3) => 1.09861228867} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{log( -123.456 ) =} );
    } );
    $t->exit_isnt( 0, qq{./c 'log( -123.456 ) ='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: log\( -123.456 \): Must be a positive number\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{log(0)/log(2)=} );
    } );
    $t->exit_isnt( 0, qq{./c 'log(0)/log(2)='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: log\( 0 \): Must be a positive number\.\n/ );

    $os_org = $c->_getOutputSel();
    $c->_setOutputSel( FTC_FSC_OUTPUT_RESULT );

    $expect = qq{ Result: 64 [ = 0x40 ]\n};
    if( $UV_bit_width == 32 ){
        $expect = qq{ Result: 32 [ = 0x20 ]\n};
    }
    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{log(~0+1)/log(2)=} );
    } );
    $t->exit_is( 0, qq{${UV_bit_width}bit: perlの整数は固定幅ではないが基本は64bitが多いはず。} );
    $t->has_no_exception();
    is( $res, $UV_bit_width, qq{"~0+1": perlの整数は固定幅ではないので桁溢れしない。} );
    $t->stdout_is( $expect );
    $t->stderr_is( qq{} );

    $c->_setOutputSel( $os_org );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{log( 10, 100, 1000 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{3回の一括処理} );
    is( ${ $res }[ 0 ], 2.30258509299, qq{log(   10 ) => 2.30258509299} );
    is( ${ $res }[ 1 ], 4.60517018599, qq{log(  100 ) => 4.60517018599} );
    is( ${ $res }[ 2 ], 6.90775527898, qq{log( 1000 ) => 6.90775527898} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{exp2( 10 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1024, qq{exp2( 10 ) => 1024} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{exp2( 8, 16, 32 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{3回の一括処理} );
    is( ${ $res }[ 0 ],        256, qq{exp2(  8 ) => 256} );
    is( ${ $res }[ 1 ],      65536, qq{exp2( 16 ) => 65536} );
    is( ${ $res }[ 2 ], 4294967296, qq{exp2( 32 ) => 4294967296} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{log2( 4294967296 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 32, qq{log2( 4294967296 ) => 32} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{log2( 256, 65536, 4294967296 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{3回の一括処理} );
    is( ${ $res }[ 0 ],  8, qq{log2(        256 ) =>  8} );
    is( ${ $res }[ 1 ], 16, qq{log2(      65536 ) => 16} );
    is( ${ $res }[ 2 ], 32, qq{log2( 4294967296 ) => 32} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{log2( -123.456 ) =} );
    } );
    $t->exit_isnt( 0, qq{./c 'log2( -123.456 ) ='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: log2\( -123.456 \): Must be a positive number\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{log2(0)=} );
    } );
    $t->exit_isnt( 0, qq{./c 'log2(0)='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: log2\( 0 \): Must be a positive number\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{exp10( 5 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 100000, qq{exp10( 5 ) => 100000} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{exp10( 1, 2, 3 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{3回の一括処理} );
    is( ${ $res }[ 0 ],   10, qq{exp10( 1 ) =>   10} );
    is( ${ $res }[ 1 ],  100, qq{exp10( 2 ) =>  100} );
    is( ${ $res }[ 2 ], 1000, qq{exp10( 3 ) => 1000} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{log10( 4294967296 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 9.63295986125, qq{log10( 4294967296 ) => 9.63295986125} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{log10( 10, 100, 1000 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{3回の一括処理} );
    is( ${ $res }[ 0 ], 1, qq{log10(   10 ) => 1} );
    is( ${ $res }[ 1 ], 2, qq{log10(  100 ) => 2} );
    is( ${ $res }[ 2 ], 3, qq{log10( 1000 ) => 3} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{log10( -123.456 ) =} );
    } );
    $t->exit_isnt( 0, qq{./c 'log10( -123.456 ) ='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: log10\( -123.456 \): Must be a positive number\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{log10(0)=} );
    } );
    $t->exit_isnt( 0, qq{./c 'log10(0)='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: log10\( 0 \): Must be a positive number\.\n/ );

    $os_org = $c->_getOutputSel();
    $c->_setOutputSel( FTC_FSC_OUTPUT_RESULT );

    $expect = qq{ Result: 64 [ = 0x40 ]\n};
    if( $UV_bit_width == 32 ){
        $expect = qq{ Result: 32 [ = 0x20 ]\n};
    }
    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{pow_inv( ~0+1, 2 )} );
    } );
    $t->exit_is( 0, qq{${UV_bit_width}bit: perlの整数は固定幅ではないが基本は64bitが多いはず。} );
    $t->has_no_exception();
    is( $res, $UV_bit_width, qq{"~0+1": perlの整数は固定幅ではないので桁溢れしない。} );
    $t->stdout_is( $expect );
    $t->stderr_is( qq{} );

    $expect = qq{ Result: ( 18446744073709551615, 18446744073709551614 ) [ = ( -1, -2 ) ] [ = ( 0xFFFFFFFFFFFFFFFF, 0xFFFFFFFFFFFFFFFE ) ]\n};
    if( $UV_bit_width == 32 ){
        $expect = qq{ Result: ( 4294967295, 4294967294 ) [ = ( -1, -2 ) ] [ = ( 0xFFFFFFFF, 0xFFFFFFFE ) ]\n};
    }
    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linstep( ~0, -1, 2 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{2個のリストがあれば良し} );
    $t->stdout_is( $expect );
    $t->stderr_is( qq{} );

    $c->_setOutputSel( $os_org );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{pow_inv( 4294967296, 2 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 32, qq{pow_inv( 4294967296, 2 ) => 32} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{pow_inv( 4294967297, 2 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 32.0000000003, qq{pow_inv( 4294967297, 2 ) => 32.0000000003} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{2PI10=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 62.8318530718, qq{2PI10 => 62.8318530718} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{2･PI･10=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 62.8318530718, qq{2･PI･10 => 62.8318530718} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{２・ＰＩ・１０＝} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 62.8318530718, qq{２・ＰＩ・１０ => 62.8318530718} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{15/5=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 3, qq{15/5 => 3} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{5%-1.0=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{5%-1.0 => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{5%-0.9=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0.5, qq{5%-0.9 => 0.5} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{5%0.9=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0.5, qq{5%0.9 => 0.5} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{5%1.0=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{5%1.0 => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{10 % 3} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1, qq{10 % 3 => 1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{10 % -3} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1, qq{10 % -3 => 1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{-10 % 3} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -1, qq{-10 % 3 => -1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{-10 % -3} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -1, qq{-10 % -3 => -1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{10.987 % 3} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1.987, qq{10.987 % 3 => 1.987} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{-10=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -10, qq{-10 => -10} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{0 => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{fmod( 10.234, 3 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1.234, qq{fmod( 10.234, 3 ) => 1.234} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{fmod( 10, -1.2 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0.4, qq{fmod( 10, -1.2 ) => 0.4} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{math_mod( -100, -10 )} );
    } );
    $t->exit_is( 0, qq{( A B C D ) = ( 0 0 0 1 )} );
    $t->has_no_exception();
    is( $res, 0, qq{math_mod( -100, -10 ) => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{math_mod( 120, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'math_mod( 120, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: Division by zero: Illegal modulus operand\.\n/, qq{error message} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{math_mod( -120, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'math_mod( -120, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: Division by zero: Illegal modulus operand\.\n/, qq{error message} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{math_mod( 10, -1.2 )} );
    } );
    $t->exit_is( 0, qq{( A B C D ) = ( 0 0 1 1 )} );
    $t->has_no_exception();
    is( $res, -0.8, qq{math_mod( 10, -1.2 ) => -0.8} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{math_mod( -1.2, 1.2 )} );
    } );
    $t->exit_is( 0, qq{( A B C D ) = ( 0 1 0 0 )} );
    $t->has_no_exception();
    is( $res, 0, qq{math_mod( -1.2, 1.2 ) => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{math_mod( 1.2, 12.1 )} );
    } );
    $t->exit_is( 0, qq{( A B C D ) = ( 0 1 1 0 )} );
    $t->has_no_exception();
    is( $res, 1.2, qq{math_mod( 1.2, 12.1 ) => 1.2} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{math_mod( -10, -1.2 )} );
    } );
    $t->exit_is( 0, qq{( A B C D ) = ( 1 0 0 1 )} );
    $t->has_no_exception();
    is( $res, -0.4, qq{math_mod( -10, -1.2 ) => -0.4} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{math_mod( -1.2, 12.1 )} );
    } );
    $t->exit_is( 0, qq{( A B C D ) = ( 1 1 0 0 )} );
    $t->has_no_exception();
    is( $res, 10.9, qq{math_mod( -1.2, 12.1 ) => 10.9} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{abs(-29.3577535427913)=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 29.3577535428, qq{abs(-29.3577535427913) => 29.3577535428} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{( abs( -1.2, 1.2 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{2回の一括処理} );
    is( ${ $res }[ 0 ], 1.2, qq{abs( -1.2 ) => 1.2} );
    is( ${ $res }[ 1 ], 1.2, qq{abs(  1.2 ) => 1.2} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{int(10/3*100+0.5)/100=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 3.33, qq{int(10/3*100+0.5)/100 => 3.33} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{( int( -1.2, 1.2 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{2回の一括処理} );
    is( ${ $res }[ 0 ], -1, qq{int( -1.2 ) => -1} );
    is( ${ $res }[ 1 ],  1, qq{int(  1.2 ) =>  1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{floor( 192.168 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 192, qq{floor( 192.168 ) => 192} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{floor( -192.168 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -193, qq{floor( -192.168 ) => -193} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{( floor( -1.2, 1.2 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{2回の一括処理} );
    is( ${ $res }[ 0 ], -2, qq{floor( -1.2 ) => -2} );
    is( ${ $res }[ 1 ],  1, qq{floor(  1.2 ) =>  1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ceil( 192.168 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 193, qq{ceil( 192.168 ) => 193} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ceil( -192.168 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -192, qq{ceil( -192.168 ) => -192} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{( ceil( -1.2, 1.2 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{2回の一括処理} );
    is( ${ $res }[ 0 ], -1, qq{ceil( -1.2 ) => -1} );
    is( ${ $res }[ 1 ],  2, qq{ceil(  1.2 ) =>  2} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rounddown( 192.168 ) =} );
    } );
    $t->exit_isnt( 0, qq{./c 'rounddown( 192.168 ) ='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: rounddown\(\): \$argc=1: Insufficient arguments\.\n/, qq{Insufficient arguments.} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{round( 192.168 ) =} );
    } );
    $t->exit_isnt( 0, qq{./c 'round( 192.168 ) ='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: round\(\): \$argc=1: Insufficient arguments\.\n/, qq{Insufficient arguments.} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{roundup( 192.168 ) =} );
    } );
    $t->exit_isnt( 0, qq{./c 'roundup( 192.168 ) ='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: roundup\(\): \$argc=1: Insufficient arguments\.\n/, qq{Insufficient arguments.} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{round( 192.168, 2.1 ) =} );
    } );
    $t->exit_isnt( 0, qq{./c 'round( 192.168, 2.1 ) ='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: round\(\): \$digit\[=2\.1\] is a decimal number\.\n/, qq{The argument is not an integer.} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rounddown( 192.168, 2 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 192.16, qq{rounddown( 192.168, 2 ) => 192.16} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{round( 192.168, 2 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 192.17, qq{round( 192.168, 2 ) => 192.17} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{roundup( 192.168, 2 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 192.17, qq{roundup( 192.168, 2 ) => 192.17} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rounddown( -192.168, 2 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -192.16, qq{rounddown( -192.168, 2 ) => -192.16} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{round( -192.168, 2 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -192.17, qq{round( -192.168, 2 ) => -192.17} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{roundup( -192.168, 2 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -192.17, qq{roundup( -192.168, 2 ) => -192.17} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rounddown( -192.168, 3 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -192.168, qq{rounddown( -192.168, 3 ) => -192.168} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{round( -192.168, 3 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -192.168, qq{round( -192.168, 3 ) => -192.168} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{roundup( -192.168, 3 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -192.168, qq{roundup( -192.168, 3 ) => -192.168} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rounddown( -1, -0.5, -0.4, 0, 0.4, 0.5, 1, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 7, qq{7回の一括処理} );
    is( ${ $res }[ 0 ], -1  , qq{rounddown( -1  , 1 ) => -1  } );
    is( ${ $res }[ 1 ], -0.5, qq{rounddown( -0.5, 1 ) => -0.5} );
    is( ${ $res }[ 2 ], -0.4, qq{rounddown( -0.4, 1 ) => -0.4} );
    is( ${ $res }[ 3 ],  0  , qq{rounddown(  0  , 1 ) =>  0  } );
    is( ${ $res }[ 4 ],  0.4, qq{rounddown(  0.4, 1 ) =>  0.4} );
    is( ${ $res }[ 5 ],  0.5, qq{rounddown(  0.5, 1 ) =>  0.5} );
    is( ${ $res }[ 6 ],  1  , qq{rounddown(  1  , 1 ) =>  1  } );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{round( -1, -0.5, -0.4, 0, 0.4, 0.5, 1, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 7, qq{7回の一括処理} );
    is( ${ $res }[ 0 ], -1  , qq{round( -1  , 1 ) => -1  } );
    is( ${ $res }[ 1 ], -0.5, qq{round( -0.5, 1 ) => -0.5} );
    is( ${ $res }[ 2 ], -0.4, qq{round( -0.4, 1 ) => -0.4} );
    is( ${ $res }[ 3 ],  0  , qq{round(  0  , 1 ) =>  0  } );
    is( ${ $res }[ 4 ],  0.4, qq{round(  0.4, 1 ) =>  0.4} );
    is( ${ $res }[ 5 ],  0.5, qq{round(  0.5, 1 ) =>  0.5} );
    is( ${ $res }[ 6 ],  1  , qq{round(  1  , 1 ) =>  1  } );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{roundup( -1, -0.5, -0.4, 0, 0.4, 0.5, 1, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 7, qq{7回の一括処理} );
    is( ${ $res }[ 0 ], -1  , qq{roundup( -1  , 1 ) => -1  } );
    is( ${ $res }[ 1 ], -0.5, qq{roundup( -0.5, 1 ) => -0.5} );
    is( ${ $res }[ 2 ], -0.4, qq{roundup( -0.4, 1 ) => -0.4} );
    is( ${ $res }[ 3 ],  0  , qq{roundup(  0  , 1 ) =>  0  } );
    is( ${ $res }[ 4 ],  0.4, qq{roundup(  0.4, 1 ) =>  0.4} );
    is( ${ $res }[ 5 ],  0.5, qq{roundup(  0.5, 1 ) =>  0.5} );
    is( ${ $res }[ 6 ],  1  , qq{roundup(  1  , 1 ) =>  1  } );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rounddown( -1, -0.5, -0.4, 0, 0.4, 0.5, 1, 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 7, qq{7回の一括処理} );
    is( ${ $res }[ 0 ], -1, qq{rounddown( -1  , 0 ) => -1} );
    is( ${ $res }[ 1 ],  0, qq{rounddown( -0.5, 0 ) =>  0} );
    is( ${ $res }[ 2 ],  0, qq{rounddown( -0.4, 0 ) =>  0} );
    is( ${ $res }[ 3 ],  0, qq{rounddown(  0  , 0 ) =>  0} );
    is( ${ $res }[ 4 ],  0, qq{rounddown(  0.4, 0 ) =>  0} );
    is( ${ $res }[ 5 ],  0, qq{rounddown(  0.5, 0 ) =>  0} );
    is( ${ $res }[ 6 ],  1, qq{rounddown(  1  , 0 ) =>  1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{round( -1, -0.5, -0.4, 0, 0.4, 0.5, 1, 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 7, qq{7回の一括処理} );
    is( ${ $res }[ 0 ], -1, qq{round( -1  , 0 ) => -1} );
    is( ${ $res }[ 1 ], -1, qq{round( -0.5, 0 ) => -1} );
    is( ${ $res }[ 2 ],  0, qq{round( -0.4, 0 ) =>  0} );
    is( ${ $res }[ 3 ],  0, qq{round(  0  , 0 ) =>  0} );
    is( ${ $res }[ 4 ],  0, qq{round(  0.4, 0 ) =>  0} );
    is( ${ $res }[ 5 ],  1, qq{round(  0.5, 0 ) =>  1} );
    is( ${ $res }[ 6 ],  1, qq{round(  1  , 0 ) =>  1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{roundup( -1, -0.5, -0.4, 0, 0.4, 0.5, 1, 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 7, qq{7回の一括処理} );
    is( ${ $res }[ 0 ], -1, qq{roundup( -1  , 0 ) => -1} );
    is( ${ $res }[ 1 ], -1, qq{roundup( -0.5, 0 ) => -1} );
    is( ${ $res }[ 2 ], -1, qq{roundup( -0.4, 0 ) => -1} );
    is( ${ $res }[ 3 ],  0, qq{roundup(  0  , 0 ) =>  0} );
    is( ${ $res }[ 4 ],  1, qq{roundup(  0.4, 0 ) =>  1} );
    is( ${ $res }[ 5 ],  1, qq{roundup(  0.5, 0 ) =>  1} );
    is( ${ $res }[ 6 ],  1, qq{roundup(  1  , 0 ) =>  1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{percentage( 2, 3 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 66.6666666667, qq{percentage( 2, 3 ) => 66.6666666667} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{percentage( 2, 3, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 66.7, qq{percentage( 2, 3, 1 ) => 66.7} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{percentage( 2, 3, 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 67, qq{percentage( 2, 3, 0 ) => 67} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{percentage( 2, 3, -1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 70, qq{percentage( 2, 3, -1 ) => 70} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{percentage( 2 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'percentage( 2 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: "percentage": Operand missing\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{percentage()} );
    } );
    $t->exit_isnt( 0, qq{./c 'percentage()'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: "percentage": Operand missing\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{percentage( 2, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'percentage( 2, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: Illegal division by zero.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ratio_scaling( 3, 10, 20 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 66.6666666667, qq{ratio_scaling( 3, 10, 20 ) => 66.6666666667} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ratio_scaling( 3, 10, 20, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 66.7, qq{ratio_scaling( 3, 10, 20, 1 ) => 66.7} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ratio_scaling( 0, 10, 20 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'ratio_scaling( 0, 10, 20 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: Illegal division by zero.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{is_prime( 29 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1, qq{29は素数} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{is_prime( 29.1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{小数点付きの数は素数ではない} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{is_prime( -2 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{2未満の数は素数ではない} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{is_prime( 2 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1, qq{2は素数} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{is_prime( 4 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{2以外の偶数は素数ではない} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{is_prime( 0xfffffffb )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1, qq{32bitクラスの整数（素数）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{is_prime( 0xfffffffd )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{32bitクラスの整数（非素数）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{is_prime( 1576770817, 1576770818 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{2回の一括処理} );
    is( ${ $res }[ 0 ], 1, qq{is_prime( 1576770817 ) => 1} );
    is( ${ $res }[ 1 ], 0, qq{is_prime( 1576770818 ) => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{prime_factorize( 1234567890 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{prime_factorize( 1234567890 )} );
    is( ${ $res }[ 0 ], 2 );
    is( ${ $res }[ 1 ], 3 );
    is( ${ $res }[ 2 ], 3 );
    is( ${ $res }[ 3 ], 5 );
    is( ${ $res }[ 4 ], 3607 );
    is( ${ $res }[ 5 ], 3803 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{prime_factorize( 2 ** 32 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 32, qq{prime_factorize( 2 ** 32 )} );
    is( ${ $res }[ 0 ], 2 );
    is( ${ $res }[ 1 ], 2 );
    is( ${ $res }[ 15 ], 2 );
    is( ${ $res }[ 30 ], 2 );
    is( ${ $res }[ 31 ], 2 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{prime_factorize( ( 2 ** 32 ) - 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{prime_factorize( ( 2 ** 32 ) - 1 )} );
    is( ${ $res }[ 0 ], 3 );
    is( ${ $res }[ 1 ], 5 );
    is( ${ $res }[ 2 ], 17 );
    is( ${ $res }[ 3 ], 257 );
    is( ${ $res }[ 4 ], 65537 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{prime_factorize( 2 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 2, qq{prime_factorize( 2 ) => 2} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{prime_factorize( -10 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'prime_factorize( -10 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: prime_factorize: \-10: Cannot be less than 2\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{prime_factorize( 2.345 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'prime_factorize( 2.345 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: prime_factorize: 2\.345: Decimals cannot be specified\.\n/ );

    $os_org = $c->_getOutputSel();
    $c->_setOutputSel( FTC_FSC_OUTPUT_RESULT );

    ## 64bit: 3473826439 [ = 0xCF0E6287 ]
    ## 32bit: 2942933887 [ = -1352033409 ] [ = 0xAF699B7F ]
    $expect = qr/^ Result: \d+ \[ = 0x[\dA-F]{1,8} \]$/;
    if( $UV_bit_width == 32 ){
        $expect = qr/^ Result: \d+(?: \[ = \-\d+ \])? \[ = 0x[\dA-F]{1,8} \]$/;
    }
    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{get_prime( 32 )|0} );
    } );
    $t->exit_is( 0, qq{\$UV_bit_width="$UV_bit_width"} );
    $t->has_no_exception();
    like( $res, qr/^\d+$/ );
    $t->stdout_like( $expect );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{get_prime( 24 )|0} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    like( $res, qr/^\d+$/ );
    $t->stdout_like( qr/^ Result: \d+ \[ = 0x[\dA-F]{1,6} \]$/ );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{get_prime( 16 )|0} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    like( $res, qr/^\d+$/ );
    $t->stdout_like( qr/^ Result: \d+ \[ = 0x[\dA-F]{1,6} \]$/ );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{get_prime( 4 )|0} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    like( $res, qr/^\d+$/ );
    $t->stdout_like( qr/^ Result: \d+ \[ = 0x[\dA-F]{1,6} \]$/ );
    $t->stderr_is( qq{} );

    $c->_setOutputSel( $os_org );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{get_prime( 32.1 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'get_prime( 32.1 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: get_prime: 32\.1: Decimals cannot be specified\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{get_prime( 64 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'get_prime( 64 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: get_prime: 64: Cannot specify a value greater than 32\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{get_prime( 3 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'get_prime( 3 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: get_prime: 3: Cannot specify a value less than 4\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gcd( 0 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{gcd( 0 ) => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gcd( 138 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 138, qq{gcd( 138 ) => 138} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gcd( 2040, 1920, 1080 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 120, qq{gcd( 2040, 1920, 1080 ) => 120} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{lcm( 1920, 1080 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 17280, qq{lcm( 1920, 1080 ) => 17280} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{lcm( 100, 0, 0 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{lcm( 100, 0, 0 ) => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rand(-10)} );
    } );
    $t->exit_is( 0, qq{./c 'rand(-10)'} );
    $t->has_no_exception();
    like( $res, qr/^\-[0-9]\.\d+$/ );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rand(0)} );
    } );
    $t->exit_is( 0, qq{./c 'rand(0)'} );
    $t->has_no_exception();
    like( $res, qr/^0\.\d+$/ );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rand(10)} );
    } );
    $t->exit_is( 0, qq{./c 'rand(10)'} );
    $t->has_no_exception();
    like( $res, qr/^[0-9]\.\d+$/ );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rand()} );
    } );
    $t->exit_isnt( 0, qq{./c 'rand()'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: "rand": Operand missing\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rand( 6, 5, 4 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'rand( 6, 5, 4 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: rand: \$arg_counter="3": The number of operands is incorrect\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rand( 6, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'rand( 6, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: rand\(\): \$count=0: Argument value is out of range\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rand( 6, 5.4 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'rand( 6, 5.4 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: rand\(\): \$count=5\.4: COUNT must be an integer\./ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{int( rand( 6, 5 ) )} );
    } );
    $t->exit_is( 0, qq{./c 'int( rand( 6, 5 ) )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5 );
    like( ${ $res }[ 0 ], qr/^[012345]$/ );
    like( ${ $res }[ 1 ], qr/^[012345]$/ );
    like( ${ $res }[ 2 ], qr/^[012345]$/ );
    like( ${ $res }[ 3 ], qr/^[012345]$/ );
    like( ${ $res }[ 4 ], qr/^[012345]$/ );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ncr( -1.0, 2.0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'ncr( -1.0, 2.0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: nCr\( \-1, 2 \): N\[=\-1\] must be a non-negative integer\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ncr( 1.1, 2.0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'ncr( 1.1, 2.0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: nCr\( 1\.1, 2 \): N\[=1\.1\] must be a non-negative integer\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ncr( 1.0, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'ncr( 1.0, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: nCr\( 1, 0 \): R\[=0\] must be a positive integer\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ncr( 1.0, 2.1 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'ncr( 1.0, 2.1 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: nCr\( 1, 2\.1 \): R\[=2\.1\] must be a positive integer\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ncr( 1.0, 2.0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{ncr( 1.0, 2.0 ) => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ncr( 7.0, 2.0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 21, qq{ncr( 7.0, 2.0 ) => 21} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{min() =} );
    } );
    $t->exit_isnt( 0, qq{./c 'min() ='} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: "min": Operand missing\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{min( 5 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 5, qq{min( 5 ) => 5} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{max( 5 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 5, qq{max( 5 ) => 5} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{min( 5, 4, 3, 1, 2, 9, 8, 7, 6 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1, qq{min( 5, 4, 3, 1, 2, 9, 8, 7, 6 ) => 1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{max( 5, 4, 3, 1, 2, 9, 8, 7, 6 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 9, qq{max( 5, 4, 3, 1, 2, 9, 8, 7, 6 ) => 9} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{min( 5, 4, 3, min( 5, 4, 3, 1, 2, 9, 8, 7, 6 ), 2, 9, 8, 7, 6 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1, qq{min( 5, 4, 3, min( 5, 4, 3, 1, 2, 9, 8, 7, 6 ), 2, 9, 8, 7, 6 ) => 1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{max( 5, 4, 3, max( 5, 4, 3, 1, 2, 9, 8, 7, 6 ), 2, 9, 8, 7, 6 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 9, qq{max( 5, 4, 3, max( 5, 4, 3, 1, 2, 9, 8, 7, 6 ), 2, 9, 8, 7, 6 ) => 9} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{shuffle( 5, 4, 3, 1, 2, 9, 8, 7, 6 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 9 );
    ok( !( ( ( ${ $res }[ 0 ] + ${ $res }[ 1 ] ) == 9 ) &&
           ( ( ${ $res }[ 2 ] + ${ $res }[ 3 ] ) == 4 ) &&
           ( ( ${ $res }[ 5 ] + ${ $res }[ 6 ] ) == 17 ) &&
           ( ( ${ $res }[ 7 ] + ${ $res }[ 8 ] ) == 13 ) ) );
    is( $$res[ 0 ] + $$res[ 1 ] + $$res[ 2 ] + $$res[ 3 ] + $$res[ 4 ] + $$res[ 5 ] + $$res[ 6 ] + $$res[ 7 ] + $$res[ 8 ], 45 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{min( shuffle( 5, 4, 3, 1, 2, 9, 8, 7, 6 ) ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1, qq{min( shuffle( 5, 4, 3, 1, 2, 9, 8, 7, 6 ) ) => 1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sample( 111 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'sample( 111 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: sample\(\): \$argc=1: Not enough arguments\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sample( 222, 111, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'sample( 222, 111, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: sample\(\): \$count=0: Argument value is out of range\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sample( 222, 111, 1.01 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'sample( 222, 111, 1.01 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: sample\(\): \$count=1\.01: COUNT must be an integer\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sample( 222.0, 111.0 )} );
    } );
    $t->exit_is( 0, qq{./c 'sample( 222.0, 111.0 )'} );
    $t->has_no_exception();
    is( $res, 222 );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: tbl_prvdr: warn: sample\(\): The specified quantity is 111, but the quantity obtained is 1\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sample( 222.0, 111.0, 1 )} );
    } );
    $t->exit_is( 0, qq{./c 'sample( 222.0, 111.0, 1 )'} );
    $t->has_no_exception();
    ok( $res == 222 || $res == 111, qq{\$res="$res"} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sample( 333.1, 222.0, 111.0, 3 )} );
    } );
    $t->exit_is( 0, qq{./c 'sample( 333.1, 222.0, 111.0, 3 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3 );
    ok( ${ $res }[ 0 ] == 333.1 || ${ $res }[ 0 ] == 222 || ${ $res }[ 0 ] == 111, qq{[ 0 ] = "${ $res }[ 0 ]"} );
    ok( ${ $res }[ 1 ] == 333.1 || ${ $res }[ 1 ] == 222 || ${ $res }[ 1 ] == 111, qq{[ 1 ] = "${ $res }[ 1 ]"} );
    ok( ${ $res }[ 2 ] == 333.1 || ${ $res }[ 2 ] == 222 || ${ $res }[ 2 ] == 111, qq{[ 2 ] = "${ $res }[ 2 ]"} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{first( 5, 4, 3, 1, 2, 9, 8, 7, 6 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 5, qq{first( 5, 4, 3, 1, 2, 9, 8, 7, 6 ) => 5} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{head( 111 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'head( 111 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: head\(\): \$argc=1: Not enough arguments\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{head( 222, 111, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'head( 222, 111, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: head\(\): \$length=0: Argument value is out of range\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{head( 222, 111, 1.01 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'head( 222, 111, 1.01 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: head\(\): \$length=1\.01: LENGTH must be an integer\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{head( 222.0, 111.0 )} );
    } );
    $t->exit_is( 0, qq{./c 'head( 222.0, 111.0 )'} );
    $t->has_no_exception();
    is( $res, 222 );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: tbl_prvdr: warn: head\(\): The specified quantity is 111, but the quantity obtained is 1\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{head( 222.0, 111.0, 1 )} );
    } );
    $t->exit_is( 0, qq{./c 'head( 222.0, 111.0, 1 )'} );
    $t->has_no_exception();
    is( $res, 222 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{head( 333.1, 222.0, 111.0, 3 )} );
    } );
    $t->exit_is( 0, qq{./c 'head( 333.1, 222.0, 111.0, 3 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3 );
    is( ${ $res }[ 0 ], 333.1 );
    is( ${ $res }[ 1 ], 222 );
    is( ${ $res }[ 2 ], 111 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{tail( 111 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'tail( 111 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: tail\(\): \$argc=1: Not enough arguments\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{tail( 222, 111, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'tail( 222, 111, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: tail\(\): \$length=0: Argument value is out of range\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{tail( 222, 111, 1.01 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'tail( 222, 111, 1.01 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: tail\(\): \$length=1\.01: LENGTH must be an integer\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{tail( 222.0, 111.0 )} );
    } );
    $t->exit_is( 0, qq{./c 'tail( 222.0, 111.0 )'} );
    $t->has_no_exception();
    is( $res, 222 );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: tbl_prvdr: warn: tail\(\): The specified quantity is 111, but the quantity obtained is 1\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{tail( 222.0, 111.0, 1 )} );
    } );
    $t->exit_is( 0, qq{./c 'tail( 222.0, 111.0, 1 )'} );
    $t->has_no_exception();
    is( $res, 111 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{tail( 333.1, 222.0, 111.0, 3 )} );
    } );
    $t->exit_is( 0, qq{./c 'tail( 333.1, 222.0, 111.0, 3 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3 );
    is( ${ $res }[ 0 ], 333.1 );
    is( ${ $res }[ 1 ], 222 );
    is( ${ $res }[ 2 ], 111 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{slice( 2025, 12 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'slice( 2025, 12 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: slice: \$argc=2: Not enough arguments\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{slice( 2025, 12, 16, 1.2, 1.3 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'slice( 2025, 12, 16, 1.2, 1.3 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: slice: \$offset=1\.2: \$offset cannot be a decimal number\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{slice( 2025, 12, 16, -1.2, 1.3 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'slice( 2025, 12, 16, -1.2, 1.3 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: slice: \$offset=\-1\.2: \$offset cannot be a decimal number\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{slice( 2025, 12, 16, 1, 1.3 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'slice( 2025, 12, 16, 1, 1.3 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: slice: \$length=1\.3: \$length cannot be a decimal number\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{slice( 2025, 12, 16, 3, 1 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'slice( 2025, 12, 16, 3, 1 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: slice: \$offset=3, \$argc=3: \$offset is large\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{slice( 2025, 12, 16, 0, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'slice( 2025, 12, 16, 0, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: slice: \$length=0: \$length must be greater than 0\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{slice( 2025, 12, 16, 0, 4 )} );
    } );
    $t->exit_is( 0, qq{./c 'slice( 2025, 12, 16, 0, 4 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3 );
    is( ${ $res }[ 0 ], 2025 );
    is( ${ $res }[ 1 ], 12 );
    is( ${ $res }[ 2 ], 16 );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: tbl_prvdr: warn: \$length=4: Decrease the value of \$length\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{slice( 2025, 12, 16, -2, 3 )} );
    } );
    $t->exit_is( 0, qq{./c 'slice( 2025, 12, 16, -2, 3 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2 );
    is( ${ $res }[ 0 ], 12 );
    is( ${ $res }[ 1 ], 16 );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: tbl_prvdr: warn: \$length=3: Decrease the value of \$length\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{slice( 2025, 12, 16, 0, 3 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{年月日} );
    is( ${ $res }[ 0 ], 2025 );
    is( ${ $res }[ 1 ], 12 );
    is( ${ $res }[ 2 ], 16 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{slice( 2025, 12, 16, -1, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 16, qq{slice( 2025, 12, 16, -1, 1 ) => 16} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{uniq( 5, 4, 3, 1, 2, 9, 8, 7, 6 ) =} );
    } );
    $t->exit_is( 0, q{./c 'uniq( 5, 4, 3, 1, 2, 9, 8, 7, 6 ) ='} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 9 );
    is( ${ $res }[ 0 ], 5 );
    is( ${ $res }[ 1 ], 4 );
    is( ${ $res }[ 2 ], 3 );
    is( ${ $res }[ 3 ], 1 );
    is( ${ $res }[ 4 ], 2 );
    is( ${ $res }[ 5 ], 9 );
    is( ${ $res }[ 6 ], 8 );
    is( ${ $res }[ 7 ], 7 );
    is( ${ $res }[ 8 ], 6 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{uniq( 5, 4, 3, 1, 2, 1, 3, 4, 5, 9, 8, 7, 6 ) =} );
    } );
    $t->exit_is( 0, q{./c 'uniq( 5, 4, 3, 1, 2, 1, 3, 4, 5, 9, 8, 7, 6 ) ='} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 9 );
    is( ${ $res }[ 0 ], 5 );
    is( ${ $res }[ 1 ], 4 );
    is( ${ $res }[ 2 ], 3 );
    is( ${ $res }[ 3 ], 1 );
    is( ${ $res }[ 4 ], 2 );
    is( ${ $res }[ 5 ], 9 );
    is( ${ $res }[ 6 ], 8 );
    is( ${ $res }[ 7 ], 7 );
    is( ${ $res }[ 8 ], 6 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{max( uniq( 5, 4, 3, 1, 2, 1, 3, 4, 5, 9, 8, 7, 6 ) ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 9, qq{max( uniq( 5, 4, 3, 1, 2, 1, 3, 4, 5, 9, 8, 7, 6 ) ) => 9} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sum( 1, 2, 3, 4, 5, 6, 7, 8, 9 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 45, qq{sum( 1, 2, 3, 4, 5, 6, 7, 8, 9 ) => 45} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sum( 0.1, 2.3, 4.5, 6.7, 8.9 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 22.5, qq{sum( 0.1, 2.3, 4.5, 6.7, 8.9 ) => 22.5} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{prod( linstep( 1, 1, 10 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 3628800, qq{prod( linstep( 1, 1, 10 ) ) => 3628800} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{prod( linstep( 0, 1, 10 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{prod( linstep( 0, 1, 10 ) ) => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{prod( linstep( -1, 2, 6 ) )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -945, qq{prod( linstep( -1, 2, 6 ) ) => -945} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{avg( 1, 2, 3, 4, 5, 6, 7, 8, 9 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 5, qq{avg( 1, 2, 3, 4, 5, 6, 7, 8, 9 ) => 5} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{avg( 0.1, 2.3, 4.5, 6.7, 8.9 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 4.5, qq{avg( 0.1, 2.3, 4.5, 6.7, 8.9 ) => 4.5} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{add_each( -10 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'add_each( -10 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: add_each\(\): \$argc=1: Insufficient number of arguments\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{add_each( 100, 200, -10 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{add_each( 100, 200, -10 )} );
    is( ${ $res }[ 0 ],  90, qq{100 + -10} );
    is( ${ $res }[ 1 ], 190, qq{200 + -10} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{mul_each( ( 1 / 25.4 ) * 300 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'mul_each( ( 1 / 25.4 ) * 300 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: mul_each\(\): \$argc=1: Insufficient number of arguments\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{mul_each( 210, 297, ( 1 / 25.4 ) * 300 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{mul_each( 210, 297, ( 1 / 25.4 ) * 300 )} );
    is( ${ $res }[ 0 ], 2480.31496063, qq{210 * ( ( 1 / 25.4 ) * 300 )} );
    is( ${ $res }[ 1 ], 3507.87401575, qq{297 * ( ( 1 / 25.4 ) * 300 )} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{div_each( 210 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'div_each( 210 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: div_each\(\): \$argc=1: Insufficient number of arguments\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{div_each( 31080, 62370, 124740, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'div_each( 31080, 62370, 124740, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: "0": Illegal division by zero\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{div_each( 31080, 62370, 124740, 210 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{div_each( 31080, 62370, 124740, 210 )} );
    is( ${ $res }[ 0 ], 148, qq{ 31080 / 210 = 148 } );
    is( ${ $res }[ 1 ], 297, qq{ 62370 / 210 = 297 } );
    is( ${ $res }[ 2 ], 594, qq{124740 / 210 = 594 } );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{simplify_ratio( pi )} );
    } );
    $t->exit_isnt( 0, qq{./c 'simplify_ratio( pi )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: simplify_ratio\(\): \$argc=1: Insufficient number of arguments\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{simplify_ratio( 0, 0, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'simplify_ratio( 0, 0, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: simplify_ratio\(\): A ratio cannot be formed with zeros alone\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{simplify_ratio( 3, 1, 2 )} );
    } );
    $t->exit_is( 0, qq{./c 'simplify_ratio( 3, 1, 2 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3 );
    is( ${ $res }[ 0 ], 3 );
    is( ${ $res }[ 1 ], 1 );
    is( ${ $res }[ 2 ], 2 );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: tbl_prvdr: warn: simplify_ratio\(\): Could not be simplified\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{simplify_ratio( 6, 10, 14 )} );
    } );
    $t->exit_is( 0, qq{./c 'simplify_ratio( 6, 10, 14 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3 );
    is( ${ $res }[ 0 ], 3 );
    is( ${ $res }[ 1 ], 5 );
    is( ${ $res }[ 2 ], 7 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{simplify_ratio( 9.876, pi, 1.2 )} );
    } );
    $t->exit_is( 0, qq{./c 'simplify_ratio( 9.876, pi, 1.2 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3 );
    is( ${ $res }[ 0 ], 987600000000000 );
    is( ${ $res }[ 1 ], 314159265358979 );
    is( ${ $res }[ 2 ], 120000000000000 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{normalize_ratio( pi )} );
    } );
    $t->exit_isnt( 0, qq{./c 'normalize_ratio( pi )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: normalize_ratio\(\): \$argc=1: Insufficient number of arguments\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{normalize_ratio( 0, 0, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'normalize_ratio( 0, 0, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: normalize_ratio\(\): A ratio cannot be formed with zeros alone\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{normalize_ratio( 3, 1, 2 )} );
    } );
    $t->exit_is( 0, qq{./c 'normalize_ratio( 3, 1, 2 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3 );
    is( ${ $res }[ 0 ], 3 );
    is( ${ $res }[ 1 ], 1 );
    is( ${ $res }[ 2 ], 2 );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: tbl_prvdr: warn: normalize_ratio\(\): Could not be normalized\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{normalize_ratio( 6, 10, 14 )} );
    } );
    $t->exit_is( 0, qq{./c 'normalize_ratio( 6, 10, 14 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3 );
    is( ${ $res }[ 0 ], 1 );
    is( ${ $res }[ 1 ], 1.66666666667 );
    is( ${ $res }[ 2 ], 2.33333333333 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{normalize_ratio( 9.876, pi, 1.2 )} );
    } );
    $t->exit_is( 0, qq{./c 'normalize_ratio( 9.876, pi, 1.2 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3 );
    is( ${ $res }[ 0 ], 8.23 );
    is( ${ $res }[ 1 ], 2.61799387799 );
    is( ${ $res }[ 2 ], 1 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linspace( -10, 10 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'linspace( -10, 10 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: "linspace": Operand missing\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linspace( -10, 10, 3, 1, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'linspace( -10, 10, 3, 1, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: linspace: \$arg_counter="5": The number of operands is incorrect\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linspace( -10, 10, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'linspace( -10, 10, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: linspace\(\): \$length\[=0\] is less than 2\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linspace( -10, 10, 1.2 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'linspace( -10, 10, 1.2 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: linspace\(\): \$length\[=1\.2\] is less than 2\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linspace( -10, 10, 2.1 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'linspace( -10, 10, 2.1 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: linspace\(\): \$length\[=2\.1\] is a decimal number\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linspace( 4, 10, 3 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{linspace( 4, 10, 3 )} );
    is( ${ $res }[ 0 ],  4 );
    is( ${ $res }[ 1 ],  7 );
    is( ${ $res }[ 2 ], 10 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linspace( -10, 10, 5 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{linspace( -10, 10, 5 )} );
    is( ${ $res }[ 0 ], -10 );
    is( ${ $res }[ 1 ],  -5 );
    is( ${ $res }[ 2 ],   0 );
    is( ${ $res }[ 3 ],   5 );
    is( ${ $res }[ 4 ],  10 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linspace( 10, -10, 5 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{linspace( 10, -10, 5 )} );
    is( ${ $res }[ 0 ],  10 );
    is( ${ $res }[ 1 ],   5 );
    is( ${ $res }[ 2 ],   0 );
    is( ${ $res }[ 3 ],  -5 );
    is( ${ $res }[ 4 ], -10 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linspace( -10, 10, 9 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 9, qq{linspace( -10, 10, 9 )} );
    is( ${ $res }[ 0 ], -10   );
    is( ${ $res }[ 1 ],  -7.5 );
    is( ${ $res }[ 2 ],  -5   );
    is( ${ $res }[ 3 ],  -2.5 );
    is( ${ $res }[ 4 ],   0   );
    is( ${ $res }[ 5 ],   2.5 );
    is( ${ $res }[ 6 ],   5   );
    is( ${ $res }[ 7 ],   7.5 );
    is( ${ $res }[ 8 ],  10   );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linspace( -10, 10, 9, 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 9, qq{linspace( -10, 10, 9, 0 )} );
    is( ${ $res }[ 0 ], -10 );
    is( ${ $res }[ 1 ],  -8 );
    is( ${ $res }[ 2 ],  -5 );
    is( ${ $res }[ 3 ],  -3 );
    is( ${ $res }[ 4 ],   0 );
    is( ${ $res }[ 5 ],   3 );
    is( ${ $res }[ 6 ],   5 );
    is( ${ $res }[ 7 ],   8 );
    is( ${ $res }[ 8 ],  10 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linspace( 0x64, 0xff, 5 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{linspace( 0x64, 0xff, 5 )} );
    is( ${ $res }[ 0 ], 100 );
    is( ${ $res }[ 1 ], 138.75 );
    is( ${ $res }[ 2 ], 177.5  );
    is( ${ $res }[ 3 ], 216.25 );
    is( ${ $res }[ 4 ], 255 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linstep( 4, 10, 3 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{linstep( 4, 10, 3 )} );
    is( ${ $res }[ 0 ],  4 );
    is( ${ $res }[ 1 ], 14 );
    is( ${ $res }[ 2 ], 24 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linstep( 4, -10, 3 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{linstep( 4, -10, 3 )} );
    is( ${ $res }[ 0 ],   4 );
    is( ${ $res }[ 1 ],  -6 );
    is( ${ $res }[ 2 ], -16 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linstep( 4, -10, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'linstep( 4, -10, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: linstep\(\): \$length\[=0\] is less than 1\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linstep( 4, 10, -1.2 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'linstep( 4, 10, -1.2 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: linstep\(\): \$length\[=\-1\.2\] is less than 1\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linstep( 4, 10, 1.2 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'linstep( 4, 10, 1.2 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: linstep\(\): \$length\[=1\.2\] is a decimal number\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linstep( 4, -10, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 4, qq{linstep( 4, -10, 1 ) => 4} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{linstep( -1.1, -1 sqrt( 2 ), 3 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{linstep( -1.1, -1 sqrt( 2 ), 3 )} );
    is( ${ $res }[ 0 ], -1.1 );
    is( ${ $res }[ 1 ], -2.51421356237 );
    is( ${ $res }[ 2 ], -3.92842712475 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{mul_growth( 0, 1, 10 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 10, qq{mul_growth( 0, 1, 10 )} );
    is( ${ $res }[ 0 ], 0 );
    is( ${ $res }[ 9 ], 0 );
    is( $c->formula( qq{sum( } . join( ', ', @$res ) . qq{ )} ), 0, qq{全てゼロ} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{mul_growth( 1, 1, -1.2 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'mul_growth( 1, 1, -1.2 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: mul_growth\(\): \$length\[=\-1\.2\] is less than 1\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{mul_growth( 1, 1, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'mul_growth( 1, 1, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: mul_growth\(\): \$length\[=0\] is less than 1\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{mul_growth( 1, 1, 1.2 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'mul_growth( 1, 1, 1.2 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: mul_growth\(\): \$length\[=1\.2\] is a decimal number\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{mul_growth( -100, 0, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -100, qq{mul_growth( -100, 0, 1 ) => -100} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{mul_growth( 100, 0.5, 2 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{mul_growth( 100, 0.5, 2 )} );
    is( ${ $res }[ 0 ], 100 );
    is( ${ $res }[ 1 ],  50 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{mul_growth( 4, 2, 5 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 5, qq{mul_growth( 4, 2, 5 )} );
    is( ${ $res }[ 0 ],  4 );
    is( ${ $res }[ 1 ],  8 );
    is( ${ $res }[ 2 ], 16 );
    is( ${ $res }[ 3 ], 32 );
    is( ${ $res }[ 4 ], 64 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gen_fibo_seq( 0, 1, 10 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 10, qq{gen_fibo_seq( 0, 1, 10 )} );
    is( ${ $res }[ 0 ],  0 );
    is( ${ $res }[ 1 ],  1 );
    is( ${ $res }[ 2 ],  1 );
    is( ${ $res }[ 3 ],  2 );
    is( ${ $res }[ 4 ],  3 );
    is( ${ $res }[ 5 ],  5 );
    is( ${ $res }[ 6 ],  8 );
    is( ${ $res }[ 7 ], 13 );
    is( ${ $res }[ 8 ], 21 );
    is( ${ $res }[ 9 ], 34 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gen_fibo_seq( 2, 1, 10 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 10, qq{gen_fibo_seq( 2, 1, 10 )} );
    is( ${ $res }[ 0 ],  2 );
    is( ${ $res }[ 1 ],  1 );
    is( ${ $res }[ 2 ],  3 );
    is( ${ $res }[ 3 ],  4 );
    is( ${ $res }[ 4 ],  7 );
    is( ${ $res }[ 5 ], 11 );
    is( ${ $res }[ 6 ], 18 );
    is( ${ $res }[ 7 ], 29 );
    is( ${ $res }[ 8 ], 47 );
    is( ${ $res }[ 9 ], 76 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gen_fibo_seq( -2, 5, 10 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 10, qq{gen_fibo_seq( -2, 5, 10 )} );
    is( ${ $res }[ 0 ],  -2 );
    is( ${ $res }[ 1 ],   5 );
    is( ${ $res }[ 2 ],   3 );
    is( ${ $res }[ 3 ],   8 );
    is( ${ $res }[ 4 ],  11 );
    is( ${ $res }[ 5 ],  19 );
    is( ${ $res }[ 6 ],  30 );
    is( ${ $res }[ 7 ],  49 );
    is( ${ $res }[ 8 ],  79 );
    is( ${ $res }[ 9 ], 128 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gen_fibo_seq( 2, 1, 0 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'gen_fibo_seq( 2, 1, 0 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: gen_fibo_seq\(\): \$length\[=0\] is less than 2\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gen_fibo_seq( 2, 1, -1.2 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'gen_fibo_seq( 2, 1, -1.2 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: gen_fibo_seq\(\): \$length\[=\-1\.2\] is less than 2\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gen_fibo_seq( 2, 1, 2.1 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'gen_fibo_seq( 2, 1, 2.1 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: gen_fibo_seq\(\): \$length\[=2\.1\] is a decimal number\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gen_fibo_seq( -100, 100, 2 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{gen_fibo_seq( -100, 100, 2 )} );
    is( ${ $res }[ 0 ], -100 );
    is( ${ $res }[ 1 ],  100 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gen_fibo_seq( -5.4, 3.2, 10 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 10, qq{gen_fibo_seq( -5.4, 3.2, 10 )} );
    is( ${ $res }[ 0 ], -5.4 );
    is( ${ $res }[ 1 ],  3.2 );
    is( ${ $res }[ 2 ], -2.2 );
    is( ${ $res }[ 3 ],  1   );
    is( ${ $res }[ 4 ], -1.2 );
    is( ${ $res }[ 5 ], -0.2 );
    is( ${ $res }[ 6 ], -1.4 );
    is( ${ $res }[ 7 ], -1.6 );
    is( ${ $res }[ 8 ], -3   );
    is( ${ $res }[ 9 ], -4.6 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rad2deg(atan2(100, 200))=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 26.5650511771, qq{rad2deg(atan2(100, 200)) => 26.5650511771} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

#    $t = tests::Tester->run_blk( sub{
#        $res = $c->formula( qq{timer( 1 )} );
#    } );
#    $t->exit_is( 0 );
#    $t->has_no_exception();
#    like( $res, qr/^0\.\d+$/, qq{1秒未満で検出: $res} );
#    $t->stdout_is( qq{} );  # STDOUTの出力を確認した方が良いという考えから Ex-Proc Test で実施
#    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{paper_size( 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{paper_size( 0 )} );
    is( ${ $res }[ 0 ],  841 );
    is( ${ $res }[ 1 ], 1189 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{paper_size( 4 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{paper_size( 4 )} );
    is( ${ $res }[ 0 ], 210 );
    is( ${ $res }[ 1 ], 297 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{paper_size( 19, 0 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{paper_size( 19, 0 )} );
    is( ${ $res }[ 0 ], 1 );
    is( ${ $res }[ 1 ], 1 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{paper_size( -1.2 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'paper_size( -1.2 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: paper_size\(\): \$size\[=\-1\.2\] is negative\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{paper_size( 1.2 )} );
    } );
    $t->exit_isnt( 0, qq{./c 'paper_size( 1.2 )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: evaluator: error: paper_size\(\): \$size\[=1\.2\] is a decimal number\.\n/ );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{paper_size( 20, 0 )} );
    } );
    $t->exit_is( 0, qq{./c 'paper_size( 20, 0 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{警告は出ても計算結果が得られること} );
    is( ${ $res }[ 0 ], 0 );
    is( ${ $res }[ 1 ], 1 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{paper_size(): A20: The short side reaches 0 mm.\n} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{paper_size( 100, 0 )} );
    } );
    $t->exit_is( 0, qq{./c 'paper_size( 100, 0 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{警告は出ても計算結果が得られること} );
    is( ${ $res }[ 0 ], 0 );
    is( ${ $res }[ 1 ], 0 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{paper_size(): A20: The short side reaches 0 mm.\npaper_size(): A21: The long side reaches 0 mm.\n} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{paper_size( 100, 1 )} );
    } );
    $t->exit_is( 0, qq{./c 'paper_size( 100, 1 )'} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{警告は出ても結果は得られること} );
    is( ${ $res }[ 0 ], 0 );
    is( ${ $res }[ 1 ], 0 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{paper_size(): B21: The short side reaches 0 mm.\npaper_size(): B22: The long side reaches 0 mm.\n} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{paper_size( 0, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{paper_size( 0, 1 )} );
    is( ${ $res }[ 0 ], 1030 );
    is( ${ $res }[ 1 ], 1456 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{paper_size( 4, 1 )} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{paper_size( 4, 1 )} );
    is( ${ $res }[ 0 ], 257 );
    is( ${ $res }[ 1 ], 364 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{()=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 0, qq{() => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{( 1 + 2 + 3, 4 ) =} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{( 1 + 2 + 3, 4 )} );
    is( ${ $res }[ 0 ], 6 );
    is( ${ $res }[ 1 ], 4 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{1+(2+(3+(4+(5+(6+((7+8*9)))))))=} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 100, qq{1+(2+(3+(4+(5+(6+((7+8*9))))))) => 100} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );



    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{12345678901 + 0.1234} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 12345678901.1, qq{12345678901 + 0.1234 => 12345678901.1} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{123456789012 + 0.1234} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 123456789012, qq{123456789012 + 0.1234 => 123456789012} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{1234567890123 + 0.1234} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 1234567890123, qq{1234567890123 + 0.1234 => 1234567890123} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{-0.1234567890123} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, -0.123456789012, qq{-0.1234567890123 => -0.123456789012} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

};

subtest qq{Require ./c} => sub {

    require './c';

    subtest qq{Script Structure} => sub{

        my $t;
        my $status;

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '1+(2+(3+(4+(5+(6+((7+8*9)))))))=', '--test-test', '-d' );
        } );
        $t->exit_is( 0, qq{./c '1+(2+(3+(4+(5+(6+((7+8*9)))))))=' --test-test -d} );
        $t->has_no_exception();
        ## OutputFunc
        $t->stdout_like( qr/\nengine: \$help_of_unknown_operator="    \*\*\*\n/, 'OutputFunc' );
        ## TableProvider
        $t->stdout_like( qr/\ntbl_prvdr: test: \$opeIdx=""\n/, 'TableProvider' );
        $t->stdout_like( qr/\ntbl_prvdr: test: \$bSentinel="0"\n/, 'TableProvider' );
        ## FormulaStack
        $t->stdout_like( qr/Pop\(\): enmpy/, 'FormulaStack' );
        $t->stdout_like( qr/GetNewer\(\): enmpy/, 'FormulaStack' );
        ## FormulaEvaluator
        $t->stdout_like( qr/\nevaluator: scalar\( \@\{ \$self->\{RPN\} \} \) = 3\n/, 'FormulaEvaluator' );
        $t->stdout_like( qr/\nevaluator: scalar\( \@\{ \$self->\{TOKENS\} \} \) = 2\n/, 'FormulaEvaluator' );
        $t->stdout_like( qr/\nevaluator: GetUsage\(\) test: \$usage=""\n/, 'FormulaEvaluator' );
        $t->stdout_like( qr/\n Result: 100\n/, qq{result: 100} );
        $t->stderr_like( qr/^Use of uninitialized value \$opeIdx / );
        $t->stderr_like( qr/\nc: evaluator: warn: There may be an error in the calculation formula\.\n/, 'FormulaEvaluator' );
        $t->stderr_like( qr/\nc: evaluator: error: "\*": Unexpected errors\.\n/, 'FormulaEvaluator' );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '1+(2+(3+(4+(5+(6+((7+8*9)))))))=', '--test-test' );
        } );
        $t->exit_is( 0, qq{./c '1+(2+(3+(4+(5+(6+((7+8*9)))))))=' --test-test} );
        $t->has_no_exception();
        ## OutputFunc
        $t->stdout_unlike( qr/\nengine: \$help_unknown_operator="  \*\*\*\n/, 'OutputFunc' );
        ## TableProvider
        $t->stdout_unlike( qr/\ntbl_prvdr: test: \$opeIdx=""\n/, 'TableProvider' );
        $t->stdout_unlike( qr/\ntbl_prvdr: test: \$bSentinel="0"\n/, 'TableProvider' );
        ## FormulaStack
        $t->stdout_unlike( qr/Pop\(\): enmpy/, 'FormulaStack' );
        $t->stdout_unlike( qr/GetNewer\(\): enmpy/, 'FormulaStack' );
        ## FormulaEvaluator
        $t->stdout_unlike( qr/\nevaluator: scalar\( \@FormulaEvaluator::RPN \) = 3\n/, 'FormulaEvaluator' );
        $t->stdout_unlike( qr/\nevaluator: scalar\( \@FormulaEvaluator::Tokens \) = 2\n/, 'FormulaEvaluator' );
        $t->stdout_unlike( qr/\nevaluator: GetUsage\(\) test: \$usage=""\n/, 'FormulaEvaluator' );
        $t->stdout_is( qq{100\n}, qq{result: 100} );
        $t->stderr_like( qr/^Use of uninitialized value \$opeIdx / );
        $t->stderr_like( qr/\nc: evaluator: warn: There may be an error in the calculation formula\.\n/, 'FormulaEvaluator' );
        $t->stderr_like( qr/\nc: evaluator: error: "\*": Unexpected errors\.\n/, 'FormulaEvaluator' );

    };

    subtest qq{Tests requiring checks of option switches or STDOUT} => sub{
        my $t;
        my $status;

        my $expect;

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '2', '~1=' );
        } );
        $t->exit_is( 0, qq{./c '2' '~1='} );
        $t->has_no_exception();
        $expect = qq{36893488147419103232 \[ = -1 \] \[ = 0xFFFFFFFFFFFFFFFF \]\n};
        if( $UV_bit_width == 32 ){
            $expect = qq{8589934588 \[ = -1 \] \[ = 0xFFFFFFFF \]\n};
        }
        $t->stdout_is( $expect );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '123,456-59', '+', '123.456((3-2)*1+1+(1-3/3))=' );
        } );
        $t->exit_is( 0, qq{./c 123,456-59 + '123.456((3-2)*1+1+(1-3/3))='} );
        $t->has_no_exception();
        $t->stdout_is( qq{123643.912\n} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( 'timer( 1 )' );
        } );
        $t->exit_is( 0, qq{./c 'timer( 1 )'} );
        $t->has_no_exception();
        $t->stdout_like( qr/^20\d{2}\-\d{2}\-\d{2} \d{2}:\d{2}:\d{2}\.\d{3}  TARGET\n/ );
        $t->stdout_like( qr/\n1\.\d+\n/, qq{STDOUTの出力を確認した方が良いという考えからFTCalcを使わない方法でテスト} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( ' ', '2PI10=' );
        } );
        $t->exit_is( 0, qq{./c ' ' '2PI10='} );
        $t->has_no_exception();
        $t->stdout_is( qq{62.8318530718\n} );  ## 62.83185307179586476925286766559
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '2PI10=', ' ' );
        } );
        $t->exit_is( 0, qq{./c '2PI10=' ' '} );
        $t->has_no_exception();
        $t->stdout_is( qq{62.8318530718\n} );  ## 62.83185307179586476925286766559
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '2PI10=', ' ', '-d' );
        } );
        $t->exit_is( 0, qq{./c '2PI10=' ' ' -d} );
        $t->has_no_exception();
        $t->stdout_like( qr/\n Result: 62\.8318530718\n$/ );  ## 62.83185307179586476925286766559
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '123', '2(=' );
        } );
        $t->exit_isnt( 0, qq{./c '123' '2(='} );
        $t->has_exception();
        $t->exception_like( qr/^c: parser: error: The position of the "\)" is incorrect\.\n/ );
        $t->stdout_is( qq{} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '123', '2(2=' );
        } );
        $t->exit_isnt( 0, qq{./c '123' '2(2='} );
        $t->has_exception();
        $t->exception_like( qr/^c: parser: error: The position of the "\)" is incorrect\.\n/ );
        $t->stdout_is( qq{} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( 'min( rand( 10 ), rand( 10 ), rand( 10 ), rand( 10 ), rand( 10 ) )', '-v' );
        } );
        $t->exit_is( 0, qq{./c 'min( rand( 10 ), rand( 10 ), rand( 10 ), rand( 10 ), rand( 10 ) )' -v} );
        $t->has_no_exception();
        $t->stdout_like( qr/\n Result: \d\.\d+\n$/ );
        $t->stderr_is( qq{} );

        ## Begin: print_moon_age_AA_if_necessary( MOON_AGE ) のテスト
        $t = tests::Tester->run_blk( sub{
            $status = pl_main( 'get_next_moon_age_epoch( 29.49, l2e( 2026, 1, 19 ) )', '-v' );
        } );
        $t->exit_is( 0, qq{./c 'get_next_moon_age_epoch( 29.49, l2e( 2026, 1, 19 ) )' -v} );
        $t->has_no_exception();
        $t->stdout_like( qr/\n  ....;;;;;;;;;;;;....  Age: 29 \( rounded \)\n/ );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( 'get_next_moon_age_epoch( 29.50, l2e( 2026, 1, 19 ) )', '-v' );
        } );
        $t->exit_is( 0, qq{./c 'get_next_moon_age_epoch( 29.50, l2e( 2026, 1, 19 ) )' -v} );
        $t->has_no_exception();
        $t->stdout_like( qr/\n  ....;;;;;;;;;;;;....  Age: 0 \( rounded \)\n/ );
        $t->stderr_is( qq{} );
        ##   End: print_moon_age_AA_if_necessary( MOON_AGE ) のテスト

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( 'sqrt(4)=', '=r' );
        } );
        $t->exit_is( 0, qq{./c 'sqrt(4)=' =r} );
        $t->has_no_exception();
        $t->stdout_is( qq{} );
        $t->stderr_is( qq{c: engine: warn: "=r": Ignore. The calculation process has been completed.\n} );

    };

    subtest qq{-d, --debug} =>sub{
        my $t;
        my $status;

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '123', '-d' );
        } );
        $t->exit_is( 0, qq{./c '123' -d} );
        $t->has_no_exception();
        $t->stdout_like( qr/^dbg: arg="\-d", \@val=0\n/ );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '123', '--debug' );
        } );
        $t->exit_is( 0, qq{./c '123' --debug} );
        $t->has_no_exception();
        $t->stdout_like( qr/^dbg: arg="\-\-debug", \@val=0\n/ );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '123', '-dv' );
        } );
        $t->exit_is( 0, qq{./c '123' -dv} );
        $t->has_no_exception();
        $t->stdout_like( qr/dbg: arg="\-d", \@val=1\ndbg: arg="\-v", \@val=0\n/ );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '-d', '-20-3*2(1+sqrt(4))=' );
        } );
        $t->exit_is( 0, qq{./c -d '-20-3*2(1+sqrt(4))='} );
        $t->has_no_exception();
        $t->stdout_like( qr/^dbg: arg="\-d", \@val=1\n/ );
        $t->stdout_like( qr/\nevaluator: Remain RPN: \-20 3 2\n/ );
        $t->stdout_like( qr/\n Result: \-38\n/ );
        $t->stderr_is( qq{} );

    };

    subtest qq{-v, --verbose} => sub{
        my $t;
        my $status;

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( 'sqrt(2**100)=', '-v' );
        } );
        $t->exit_is( 0, qq{./c 'sqrt(2**100)=' -v} );
        $t->has_no_exception();
        $t->stdout_like( qr/^2 \*\* 100 = 1\.26765060022823e\+30\n/ );
        $t->stdout_like( qr/\nsqrt\( 1\.26765060022823e\+30 \) = 1\.12589990684262e\+15\n/ );
        $t->stdout_like( qr/\n Result: 1125899906842624 \[ = 1\.12589990684262e\+15 \]\n/ );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( 'sqrt(pow(2, 100)+pow(2, 100))=', '--verbose' );
        } );
        $t->exit_is( 0, qq{./c 'sqrt(pow(2, 100)+pow(2, 100))=' --verbose} );
        $t->has_no_exception();
        $t->stdout_like( qr/\n Result: 1592262918131443\.25 \[ = 1\.59226291813144e\+15 \]\n/ );  ## 1592262918131443.1411559535896932
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '0.22*10**(-6)=', '--verbose' );
        } );
        $t->exit_is( 0, qq{./c '0.22*10**(-6)=' --verbose} );
        $t->has_no_exception();
        $t->stdout_like( qr/\n Result: 0.00000022 \[ = 2\.2e\-07 \]\n/ );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '-v', '-20-3*2(1+sqrt(4))=' );
        } );
        $t->exit_is( 0, qq{./c -v '-20-3*2(1+sqrt(4))='} );
        $t->has_no_exception();
        $t->stdout_like( qr/^3 \* 2 = 6\n/ );
        $t->stdout_like( qr/\nsqrt\( 4 \) = 2\n/ );
        $t->stdout_like( qr/\n1 \+ 2 = 3\n/ );
        $t->stdout_like( qr/\n6 \* 3 = 18\n/ );
        $t->stdout_like( qr/\n\-20 \- 18 = \-38\n/ );
        $t->stdout_like( qr/\n Result: \-38\n/ );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '10*-3*-5+-4/2=', '--verbose' );
        } );
        $t->exit_is( 0, qq{./c '10*-3*-5+-4/2=' --verbose} );
        $t->has_no_exception();
        $t->stdout_like( qr/^10 \* \-3 = \-30\n/ );
        $t->stdout_like( qr/\n\-30 \* \-5 = 150\n/ );
        $t->stdout_like( qr/\n\-4 \/ 2 = \-2\n/ );
        $t->stdout_like( qr/\n150 \+ \-2 = 148\n/ );
        $t->stdout_like( qr/\n Result: 148\n/ );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '--verbose', '0x0d*0xff/(-0x5*-0x0d)=' );
        } );
        $t->exit_is( 0, qq{./c --verbose '0x0d*0xff/(-0x5*-0x0d)='} );
        $t->has_no_exception();
        $t->stdout_like( qr/^13 \* 255 = 3315\n/ );
        $t->stdout_like( qr/\n\-5 \* \-13 = 65\n/ );
        $t->stdout_like( qr/\n3315 \/ 65 = 51\n/ );
        $t->stdout_like( qr/\n Result: 51 \[ = 0x33 \]\n/ );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( 'linstep( 0.00000022, -1, 2 )', '-v' );
        } );
        $t->exit_is( 0, qq{./c 'linstep( 0.00000022, -1, 2 )' -v} );
        $t->has_no_exception();
        $t->stdout_like( qr/\n Result: \( 0\.00000022, \-0\.99999978 \) \[ = \( 2\.2e\-07, \-0\.99999978 \) \]\n/ );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( 'the_solar_system()', '--verbose' );
        } );
        $t->exit_is( 0, qq{./c 'the_solar_system()' --verbose} );
        $t->has_no_exception();
        $t->stdout_is( qq{Return list and COLUMN: (Default: returns all columns)\n} .
                       qq{  0: radius [km]\n} .
                       qq{  1: mass [kg]\n} .
                       qq{  2: orbital_inclination_angle [DEG]\n} .
                       qq{  3: orbital_eccentricity [0-1]\n} .
                       qq{  4: orbit_semi_major_axis [au]\n} .
                       qq{  5: surface_gravity [m/s2]\n} .
                       qq{  6: orbital_period\n} .
                       qq{  7: rotation_period [day]\n} .
                       qq{  8: number_of_satellites\n} .
                       qq{CELESTIAL_BODY: (Default: 3: Earth)\n} .
                       qq{  0: Sun\n} .
                       qq{  1: Mercury\n} .
                       qq{  2: Venus\n} .
                       qq{  3: Earth\n} .
                       qq{  4: Mars\n} .
                       qq{  5: Jupiter\n} .
                       qq{  6: Saturn\n} .
                       qq{  7: Uranus\n} .
                       qq{  8: Neptune\n} .
                       qq{  9: Pluto\n} .
                       qq{ 10: Ceres\n} .
                       qq{ 11: Haumea\n} .
                       qq{ 12: Makemake\n} .
                       qq{ 13: Eris\n} .
                       qq{the_solar_system(  ) = ( 6378.137, 5.9723e+24, 0, 0.0167, 1, 9.798, 1, 0.997271, 1 )\n} .
                       qq{Formula: 'the_solar_system( ) ='\n} .
                       qq{ Result: ( 6378.137, 5972299999999999636144128, 0, 0.0167, 1, 9.798, 1, 0.997271, 1 ) [ = ( 6378.137, 5.9723e+24, 0, 0.0167, 1, 9.798, 1, 0.997271, 1 ) ]\n},
                       qq{[Hint]行が表示されること} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( 'the_solar_system( radius )', '--verbose' );
        } );
        $t->exit_is( 0, qq{./c 'the_solar_system( radius )' --verbose} );
        $t->has_no_exception();
        $t->stdout_is( qq{Return list and COLUMN: (Default: returns all columns)\n} .
                       qq{  0: radius [km]\n} .
                       qq{  1: mass [kg]\n} .
                       qq{  2: orbital_inclination_angle [DEG]\n} .
                       qq{  3: orbital_eccentricity [0-1]\n} .
                       qq{  4: orbit_semi_major_axis [au]\n} .
                       qq{  5: surface_gravity [m/s2]\n} .
                       qq{  6: orbital_period\n} .
                       qq{  7: rotation_period [day]\n} .
                       qq{  8: number_of_satellites\n} .
                       qq{CELESTIAL_BODY: (Default: 3: Earth)\n} .
                       qq{  0: Sun\n} .
                       qq{  1: Mercury\n} .
                       qq{  2: Venus\n} .
                       qq{  3: Earth\n} .
                       qq{  4: Mars\n} .
                       qq{  5: Jupiter\n} .
                       qq{  6: Saturn\n} .
                       qq{  7: Uranus\n} .
                       qq{  8: Neptune\n} .
                       qq{  9: Pluto\n} .
                       qq{ 10: Ceres\n} .
                       qq{ 11: Haumea\n} .
                       qq{ 12: Makemake\n} .
                       qq{ 13: Eris\n} .
                       qq{the_solar_system( 0 ) = 6378.137\n} .
                       qq{Formula: 'the_solar_system( 0 ) ='\n} .
                       qq{ Result: 6378.137\n},
                       qq{[Hint]行が表示されること} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( 'km_per_h( 1 )', '--verbose' );
        } );
        $t->exit_is( 0, qq{./c 'km_per_h( 1 )' --verbose} );
        $t->has_no_exception();
        {
            my $expect1 = 0.539956803455723;
            $expect1 = 0.539956803455724 if( $earlier_than_v5_30 );
            $t->stdout_is( qq{Available Units:\n} .
                           qq{  0:  km_per_h  km/h\n} .
                           qq{  1:  mph       mph\n} .
                           qq{  2:  kn        kn\n} .
                           qq{  3:  m_per_s   m/s\n} .
                           qq{  4:  Mach      Mach\n} .
                           qq{  5:  sol       speed_of_light\n} .
                           qq{km_per_h( 1 ) = ( 1, 0.621371192237334, $expect1, 0.277777777777778, 0.000839207787848271, 9.26566931105978e-10 )\n} .
                           qq{Formula: 'km_per_h( 1 ) ='\n} .
                           qq{ Result: ( 1, 0.621371192237, 0.539956803456, 0.277777777778, 0.000839207788, 0.00000000093 ) [ = ( 1, 0.621371192237, 0.539956803456, 0.277777777778, 0.000839207788, 9.3e-10 ) ]\n},
                           qq{[Hint]行が表示されること} );
        }
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( 'mph( 1, kn )', '--verbose' );
        } );
        $t->exit_is( 0, qq{./c 'mph( 1, kn )' --verbose} );
        $t->has_no_exception();
        $t->stdout_is( qq{Available Units:\n} .
                       qq{  0:  km_per_h  km/h\n} .
                       qq{  1:  mph       mph\n} .
                       qq{  2:  kn        kn\n} .
                       qq{  3:  m_per_s   m/s\n} .
                       qq{  4:  Mach      Mach\n} .
                       qq{  5:  sol       speed_of_light\n} .
                       qq{mph( 1, 2 ) = 0.868976241900648\n} .
                       qq{Formula: 'mph( 1, 2 ) ='\n} .
                       qq{ Result: 0.868976241901\n}, qq{[Hint]行が表示されること} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( 'kPa( 221 )', '--verbose' );
        } );
        $t->exit_is( 0, qq{./c 'kPa( 221 )' --verbose} );
        $t->has_no_exception();
        $t->stdout_is( qq{[Hint] Return list format: ( 0:kPa, 1:kgf/cm2, 2:PSI, 3:bar )\n} .
                       qq{kpa( 221 ) = ( 221, 2.2535812, 32.053398, 2.21 )\n} .
                       qq{Formula: 'kpa( 221 ) ='\n} .
                       qq{ Result: ( 221, 2.2535812, 32.053398, 2.21 )\n} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( 'kgf_per_cm2( 2.25, PSI )', '--verbose' );
        } );
        $t->exit_is( 0, qq{./c 'kgf_per_cm2( 2.25, PSI )' --verbose} );
        $t->has_no_exception();
        $t->stdout_unlike( qr/\[Hint\] Return list format: \( 0:kPa, 1:kgf\/cm2, 2:PSI, 3:bar \)\n/ );
        $t->stdout_is( qq{kgf_per_cm2( 2.25, 2 ) = 32.0024614600086\n} .
                       qq{Formula: 'kgf_per_cm2( 2.25, 2 ) ='\n} .
                       qq{ Result: 32.00246146\n}, qq{[Hint]行が表示されないこと} );
        $t->stderr_is( qq{} );

    };

    subtest qq{-r, --rpn} => sub{
        my $t;
        my $status;

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '10*-3', '*-5+-4/2=', '-r' );
        } );
        $t->exit_is( 0, qq{./c '10*-3' '*-5+-4/2=' -r} );
        $t->has_no_exception();
        $t->stdout_is( qq{    RPN: '10 -3 * -5 * -4 2 / +'\n148\n} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '10*-3', '*-5+-4/2=', '--rpn' );
        } );
        $t->exit_is( 0, qq{./c '10*-3' '*-5+-4/2=' --rpn} );
        $t->has_no_exception();
        $t->stdout_is( qq{    RPN: '10 -3 * -5 * -4 2 / +'\n148\n} );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '10*-3', '*-5+-4/2=', '--rpn', '--verbose' );
        } );
        $t->exit_is( 0, qq{./c '10*-3' '*-5+-4/2=' --rpn --verbose} );
        $t->has_no_exception();
        $t->stdout_like( qr/^10 \* \-3 = \-30\n/ );
        $t->stdout_like( qr/\n    RPN: '10 \-3 \* \-5 \* \-4 2 \/ \+'\n/ );
        $t->stderr_is( qq{} );

    };

    subtest qq{--version} => sub{
        my $t;
        my $status;

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '--version' );
        } );
        $t->exit_is( 0, qq{./c --version} );
        $t->has_no_exception();
        $t->stdout_like( qr/^Version: \d/ );
        $t->stdout_like( qr/\n   Perl: v\d/ );
        $t->stderr_is( qq{} );
    };

    subtest qq{-h, --help} => sub{
        my $t;
        my $status;

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '-h' );
        } );
        $t->exit_is( 0, qq{./c -h} );
        $t->has_no_exception();
        $t->stdout_like( qr/^Usage: c / );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '--help' );
        } );
        $t->exit_is( 0, qq{./c --help} );
        $t->has_no_exception();
        $t->stdout_like( qr/^Usage: c / );
        $t->stderr_is( qq{} );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '--test-test', '--help' );
        } );
        $t->exit_is( 0, qq{./c --test-test --help} );
        $t->has_no_exception();
        $t->stdout_like( qr/^Usage: c / );
        $t->stdout_like( qr/\n    =     Equals sign. In \*c\* script, it has the meaning of terminating the/ );
        $t->stderr_is( qq{} );

    };

    subtest qq{-b, --banner} => sub{
        my $t;
        my $status;

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '-b', 's2d( d2s( 0, 24 / 29.53, 0, 0 ), 1 )' );
        } );
        $t->exit_is( 0, qq{./c -b 's2d( d2s( 0, 24 / 29.53, 0, 0 ), 1 )'} );
        $t->has_no_exception();
        $t->stdout_is( qq{( 0, 0, 48, 45.8 )\n} );
        $t->stderr_like( qr/\nC \-\- The Flat\-Text Calculator \(Perl Script\)\n/ );

        $t = tests::Tester->run_blk( sub{
            $status = pl_main( '--banner', 'paper_size( 4 )' );
        } );
        $t->exit_is( 0, qq{./c --banner 'paper_size( 4 )'} );
        $t->has_no_exception();
        $t->stdout_is( qq{( 210, 297 )\n} );
        $t->stderr_like( qr/\nC \-\- The Flat\-Text Calculator \(Perl Script\)\n/ );

    };

};

subtest qq{Normal (Ex-Proc Test)} => sub{
    my $t;

    $t = tests::Tester->run_cmd( qq{echo | ./c} );
    $t->exit_is( 0, qq{echo | ./c} );
    $t->stdout_is( qq{\n} );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{echo '' | ./c 'laptimer( 1 )'} );
    $t->exit_is( 0, qq{echo '' | ./c 'laptimer( 1 )'} );
    $t->stdout_like( qr/^Elaps         Date\-Time\n/ );
    $t->stdout_like( qr/\n0\./ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{printf "\n\n" | ./c 'laptimer( 2 )'} );
    $t->exit_is( 0, qq{printf "\\n\\n" | ./c 'laptimer( 2 )'} );
    $t->stdout_like( qr/^Lap  Split\-Time    Lap\-Time      Date\-Time\n/ );
    $t->stdout_like( qr/\r2\/2  00:00:00\./ );
    $t->stdout_like( qr/\n0\./ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{printf "\nq\n" | ./c 'laptimer( 10 )'} );
    $t->exit_is( 0, qq{printf "\\nq\\n" | ./c 'laptimer( 10 )'} );
    $t->stdout_like( qr/^Lap    Split\-Time    Lap\-Time      Date\-Time\n/ );
    $t->stdout_like( qr/\r 2\/10  00:00:00\./ );
    $t->stdout_like( qr/\n0\./ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{printf "\n\n\nq\n" | ./c 'laptimer( 10 )' --test-test-test} );
    $t->exit_is( 0, qq{printf "\\n\\n\\nq\\n" | ./c 'laptimer( 10 )' --test-test-test} );
    $t->stdout_like( qr/^Lap    Split\-Time    Lap\-Time      Date\-Time\n/ );
    $t->stdout_like( qr/\r 4\/10  00:00:00\./ );
    $t->stdout_like( qr/\n0\./ );
    $t->stderr_like( qr/^c: warn: \d+: sysread\(\): /, qq{sysread()のエラー処理部分} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{echo '' | ./c 'timer( local2epoch( 2025, 1, 1 ), 1 )'} );
    $t->exit_is( 0, qq{echo '' | ./c 'timer( local2epoch( 2025, 1, 1 ), 1 )'} );
    $t->stdout_like( qr/^2025\-01\-01 00:00:00\.000  TARGET\n/ );
    $t->stdout_like( qr/\n\d+\.\d+\n/ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{echo '' | ./c 'timer( 3 )'} );
    $t->exit_is( 0, qq{echo '' | ./c 'timer( 3 )'} );
    $t->stdout_like( qr/^20\d{2}\-\d{2}\-\d{2} \d{2}:\d{2}:\d{2}\.\d{3}  TARGET\n/ );
    $t->stdout_like( qr/\n0\./ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{echo '' | ./c 'stopwatch()'} );
    $t->exit_is( 0, qq{echo '' | ./c 'stopwatch()'} );
    $t->stdout_like( qr/\nstopwatch\(\) = \d/ );
    $t->stdout_like( qr/\n0\./ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{echo '' | ./c 'bpm( 10, stopwatch() )'} );
    $t->exit_is( 0, qq{echo '' | ./c 'bpm( 10, stopwatch() )'} );
    $t->stdout_like( qr/\nstopwatch\(\) = \d/ );
    $t->stdout_like( qr/\n\d+(?:\.\d+)?$/ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{echo '' | ./c 'bpm15()'} );
    $t->exit_is( 0, qq{echo '' | ./c 'bpm15()'} );
    $t->stdout_like( qr/\nstopwatch\(\) = \d/ );
    $t->stdout_like( qr/\n\d+(?:\.\d+)?$/ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{echo '' | ./c 'bpm30()'} );
    $t->exit_is( 0, qq{echo '' | ./c 'bpm30()'} );
    $t->stdout_like( qr/\nstopwatch\(\) = \d/ );
    $t->stdout_like( qr/\n\d+(?:\.\d+)?$/ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{echo '' | ./c 'tachymeter( stopwatch() )'} );
    $t->exit_is( 0, qq{echo '' | ./c 'tachymeter( stopwatch() )'} );
    $t->stdout_like( qr/\nstopwatch\(\) = \d/ );
    $t->stdout_like( qr/\n\d+(?:\.\d+)?$/ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{echo '' | ./c 'telemeter( stopwatch() )'} );
    $t->exit_is( 0, qq{echo '' | ./c 'telemeter( stopwatch() )'} );
    $t->stdout_like( qr/\nstopwatch\(\) = \d/ );
    $t->stdout_like( qr/\n\d+(?:\.\d+)?$/ );
    $t->stderr_is( qq{} );
    undef( $t );

};

subtest qq{aliases (In-Proc Test)} => sub{
    my $c = FTCalc->new();
    my $t;
    my $res;

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ang_dist( -100, 100, 100, -100 )} );
    } );
    $t->exit_is( 0, qq{Alias for vector_angle()} );
    $t->has_no_exception();
    is( $res, 180, qq{ang_dist( -100, 100, 100, -100 ) => 180} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{angle( 100, 100, 0, 0 )} );
    } );
    $t->exit_is( 0, qq{Alias for angle_between_points()} );
    $t->has_no_exception();
    is( $res, -135, qq{angle( 100, 100, 0, 0 ) => -135} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{angular_distance( -100, 100, 100, -100 )} );
    } );
    $t->exit_is( 0, qq{Alias for vector_angle()} );
    $t->has_no_exception();
    is( $res, 180, qq{angular_distance( -100, 100, 100, -100 ) => 180} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{d2d( 0, 24 / SAKUBOU )} );
    } );
    $t->exit_is( 0, qq{Alias for dhms2dhms()} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 4, qq{d2d( 0, 24 / SAKUBOU )} );
    is( ${ $res }[ 0 ], 0 );
    is( ${ $res }[ 1 ], 0 );
    is( ${ $res }[ 2 ], 48 );
    is( ${ $res }[ 3 ], 45.7797882084 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{d2s( 1, 1:23:45 )} );
    } );
    $t->exit_is( 0, qq{Alias for dhms2sec()} );
    $t->has_no_exception();
    is( $res, 91425, qq{d2s( 1, 1:23:45 ) => 91425} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{dist( 100, 100, 0, 0 )} );
    } );
    $t->exit_is( 0, qq{Alias for dist_between_points()} );
    $t->has_no_exception();
    is( $res, 141.421356237, qq{dist( 100, 100, 0, 0 ) => 141.421356237} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{e2g( -14182940 )} );
    } );
    $t->exit_is( 0, qq{Alias for epoch2gmt()} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{アポロ11号が月面に着陸した時: e2g( -14182940 )} );
    is( ${ $res }[ 0 ], 1969 );
    is( ${ $res }[ 1 ], 7 );
    is( ${ $res }[ 2 ], 20 );
    is( ${ $res }[ 3 ], 20 );
    is( ${ $res }[ 4 ], 17 );
    is( ${ $res }[ 5 ], 40 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{e2l( -14182940 )} );
    } );
    $t->exit_is( 0, qq{Alias for epoch2local()} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{アポロ11号が月面に着陸した時: e2l( -14182940 )} );
    is( ${ $res }[ 0 ], 1969 );
    is( ${ $res }[ 1 ], 7 );
    is( ${ $res }[ 2 ], 21 );
    is( ${ $res }[ 3 ], 5 );
    is( ${ $res }[ 4 ], 17 );
    is( ${ $res }[ 5 ], 40 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{g2e( 1969年7月20日 20時17分40秒 )} );
    } );
    $t->exit_is( 0, qq{Alias for gmt2epoch()} );
    $t->has_no_exception();
    is( $res, -14182940, qq{アポロ11号が月面に着陸した時: g2e( 1969年7月20日 20時17分40秒 ) => -14182940} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{g2xyz( deg2rad( $deg_Tokyo_St ) )} );
    } );
    $t->exit_is( 0, qq{Alias for geo2xyz()} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 3, qq{g2xyz( deg2rad( $deg_Tokyo_St ) )} );
    is( ${ $res }[ 0 ], -3959659.21279 );
    is( ${ $res }[ 1 ],  3350075.51702 );
    is( ${ $res }[ 2 ],  3699524.90488 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gazm_rl( deg2rad( $deg_Tokyo_St, $deg_Showa_Base ) )} );
    } );
    $t->exit_is( 0, qq{Alias for geo_rl_azimuth()} );
    $t->has_no_exception();
    is( $res, 216.733277422, qq{東京駅から昭和基地までの等角航路の方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gazm( dms2rad( $dms_Tokyo_St, $dms_Showa_Base ) )} );
    } );
    $t->exit_is( 0, qq{Alias for geo_azimuth()} );
    $t->has_no_exception();
    is( $res, 206.108012524, qq{東京駅から昭和基地までの方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gd_km_azm( dms2rad( $dms_Tokyo_St, $dms_Showa_Base ) )} );
    } );
    $t->exit_is( 0, qq{Alias for geo_dist_km_and_azimuth()} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{東京駅から昭和基地まで} );
    is( ${ $res }[ 0 ], 14056.1311832, qq{大圏航路の距離（km）} );
    is( ${ $res }[ 1 ], 206.108012524, qq{大圏航路の方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gd_km( dms2rad( $dms_Tokyo_St, $dms_Showa_Base ) )} );
    } );
    $t->exit_is( 0, qq{Alias for geo_distance_km()} );
    $t->has_no_exception();
    is( $res, 14056.1311832, qq{東京駅から昭和基地までの距離（大圏航路）（km）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gd_m_azm( dms2rad( $dms_Tokyo_St, $dms_Showa_Base ) )} );
    } );
    $t->exit_is( 0, qq{Alias for geo_dist_m_and_azimuth()} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{東京駅から昭和基地まで} );
    is( ${ $res }[ 0 ], 14056131.1832, qq{大圏航路の距離（m）} );
    is( ${ $res }[ 1 ], 206.108012524, qq{大圏航路の方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gd_m( dms2rad( $dms_Tokyo_St, $dms_Showa_Base ) ) / 1000} );
    } );
    $t->exit_is( 0, qq{Alias for geo_distance_m()} );
    $t->has_no_exception();
    is( $res, 14056.1311832, qq{東京駅から昭和基地までの距離（大圏航路）（m->km）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gd_rl_km_azm( deg2rad( $deg_Tokyo_St, $deg_Showa_Base ) )} );
    } );
    $t->exit_is( 0, qq{Alias for geo_rl_dist_km_and_azimuth()} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{東京駅から昭和基地まで} );
    is( ${ $res }[ 0 ], 14484.2565649, qq{等角航路の距離（km）} );
    is( ${ $res }[ 1 ], 216.733277422, qq{等角航路の方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gd_rl_km( deg2rad( $deg_Tokyo_St, $deg_Showa_Base ) )} );
    } );
    $t->exit_is( 0, qq{Alias for geo_rl_distance_km()} );
    $t->has_no_exception();
    is( $res, 14484.2565649, qq{東京駅から昭和基地までの距離（等角航路）（km）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gd_rl_m_azm( deg2rad( $deg_Tokyo_St, $deg_Showa_Base ) )} );
    } );
    $t->exit_is( 0, qq{Alias for geo_rl_dist_m_and_azimuth()} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{東京駅から昭和基地まで} );
    is( ${ $res }[ 0 ], 14484256.5649, qq{等角航路の距離（m）} );
    is( ${ $res }[ 1 ], 216.733277422, qq{等角航路の方角（度）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{gd_rl_m( deg2rad( $deg_Tokyo_St, $deg_Showa_Base ) ) / 1000} );
    } );
    $t->exit_is( 0, qq{Alias for geo_rl_distance_m()} );
    $t->has_no_exception();
    is( $res, 14484.2565649, qq{東京駅から昭和基地までの距離（等角航路）（m->km）} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{kgf2n( 6.5 )} );
    } );
    $t->exit_is( 0, qq{Alias for kgf2newton()} );
    $t->has_no_exception();
    is( $res, 63.743225, qq{kgf2n( 6.5 ) => 63.743225} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{l2e( 1969年7月21日 5時17分40秒 )} );
    } );
    $t->exit_is( 0, qq{Alias for local2epoch()} );
    $t->has_no_exception();
    is( $res, -14182940, qq{アポロ11号が月面に着陸した時: l2e( 1969年7月21日 5時17分40秒 ) => -14182940} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{midpt( 100, 100, 0, 0 )} );
    } );
    $t->exit_is( 0, qq{Alias for midpt_between_points()} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 2, qq{midpt( 100, 100, 0, 0 )} );
    is( ${ $res }[ 0 ], 50 );
    is( ${ $res }[ 1 ], 50 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{mmod( 10, -1.2 )} );
    } );
    $t->exit_is( 0, qq{Alias for math_mod()} );
    $t->has_no_exception();
    is( $res, -0.8, qq{mmod( 10, -1.2 ) => -0.8} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{moon_age_i( l2e( 2025, 12, 5, 12 ) )} );
    } );
    $t->exit_is( 0, qq{Alias for moon_age_instant()} );
    $t->has_no_exception();
    is( $res, 14.705978187, qq{moon_age_i( l2e( 2025, 12, 5, 12 ) ) => 14.705978187} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{n2kgf( 64 )} );
    } );
    $t->exit_is( 0, qq{Alias for newton2kgf()} );
    $t->has_no_exception();
    is( $res, 6.52618376306, qq{n2kgf( 64 ) => 6.52618376306} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{nr( -100pi, -43, 0, 129 )} );
    } );
    $t->exit_is( 0, qq{Alias for normalize_ratio()} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 4, qq{./c 'nr( -100pi, -43, 0, 129 )'} );
    is( ${ $res }[ 0 ], -7.30602942695 );
    is( ${ $res }[ 1 ], -1 );
    is( ${ $res }[ 2 ],  0 );
    is( ${ $res }[ 3 ],  3 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{pct( 2, 3, 1 )} );
    } );
    $t->exit_is( 0, qq{Alias for percentage()} );
    $t->has_no_exception();
    is( $res, 66.7, qq{pct( 2, 3, 1 ) => 66.7} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{pf( 1234567890 )} );
    } );
    $t->exit_is( 0, qq{Alias for prime_factorize()} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 6, qq{pf( 1234567890 )} );
    is( ${ $res }[ 0 ], 2 );
    is( ${ $res }[ 1 ], 3 );
    is( ${ $res }[ 2 ], 3 );
    is( ${ $res }[ 3 ], 5 );
    is( ${ $res }[ 4 ], 3607 );
    is( ${ $res }[ 5 ], 3803 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{power( 2, 8 )} );
    } );
    $t->exit_is( 0, qq{Alias for pow()} );
    $t->has_no_exception();
    is( $res, 256, qq{power( 2, 8 ) => 256} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{rs( 3, 10, 20 )} );
    } );
    $t->exit_is( 0, qq{Alias for ratio_scaling()} );
    $t->has_no_exception();
    is( $res, 66.6666666667, qq{rs( 3, 10, 20 ) => 66.6666666667} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{s2d( 86400 + 7200 + 180 + 4 )} );
    } );
    $t->exit_is( 0, qq{Alias for sec2dhms()} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 4, qq{s2d( 86400 + 7200 + 180 + 4 )} );
    is( ${ $res }[ 0 ], 1 );
    is( ${ $res }[ 1 ], 2 );
    is( ${ $res }[ 2 ], 3 );
    is( ${ $res }[ 3 ], 4 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{sr( -100pi, -43, 0, 129 )} );
    } );
    $t->exit_is( 0, qq{Alias for simplify_ratio()} );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 4, qq{./c 'sr( -100pi, -43, 0, 129 )'} );
    is( ${ $res }[ 0 ], -7306029426953 );
    is( ${ $res }[ 1 ], -1000000000000 );
    is( ${ $res }[ 2 ],              0 );
    is( ${ $res }[ 3 ],  3000000000000 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{va( 100, 100, 100, 100 )} );
    } );
    $t->exit_is( 0, qq{Alias for vector_angle()} );
    $t->has_no_exception();
    is( $res, 0, qq{va( 100, 100, 100, 100 ) => 0} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );


    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{里→メートル( 1 )} );
    } );
    $t->exit_is( 0, qq{Alias for ri2meter()} );
    $t->has_no_exception();
    is( $res, 3927.27272727, qq{里→メートル( 1 ) => 3927.27272727} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{メートル→里( 4000 )} );
    } );
    $t->exit_is( 0, qq{Alias for meter2ri()} );
    $t->has_no_exception();
    is( $res, 1.01851851852, qq{メートル→里( 4000 ) => 1.01851851852} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{マイル→メートル( 1 )} );
    } );
    $t->exit_is( 0, qq{Alias for mile2meter()} );
    $t->has_no_exception();
    is( $res, 1609.344, qq{マイル→メートル( 1 ) => 1609.344} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{メートル→マイル( 2000 )} );
    } );
    $t->exit_is( 0, qq{Alias for meter2mile()} );
    $t->has_no_exception();
    is( $res, 1.24274238447, qq{メートル→マイル( 2000 ) => 1.24274238447} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{フィート→メートル( 3_000 )} );
    } );
    $t->exit_is( 0, qq{Alias for ft2meter()} );
    $t->has_no_exception();
    is( $res, 914.4, qq{フィート→メートル( 3_000 ) => 914.4} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{メートル→フィート( 1_000 )} );
    } );
    $t->exit_is( 0, qq{Alias for meter2ft()} );
    $t->has_no_exception();
    is( $res, 3280.83989501, qq{メートル→フィート( 1_000 ) => 3280.83989501} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{海里→メートル( 1 )} );
    } );
    $t->exit_is( 0, qq{Alias for nautical_mile2meter()} );
    $t->has_no_exception();
    is( $res, 1852, qq{海里→メートル( 1 ) => 1852} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{メートル→海里( 2000 )} );
    } );
    $t->exit_is( 0, qq{Alias for meter2nautical_mile()} );
    $t->has_no_exception();
    is( $res, 1.07991360691, qq{メートル→海里( 2000 ) => 1.07991360691} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ポンド→グラム( 1 )} );
    } );
    $t->exit_is( 0, qq{Alias for pound2gram()} );
    $t->has_no_exception();
    is( $res, 453.59237, qq{ポンド→グラム( 1 ) => 453.59237} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{グラム→ポンド( 500 )} );
    } );
    $t->exit_is( 0, qq{Alias for gram2pound()} );
    $t->has_no_exception();
    is( $res, 1.10231131092, qq{グラム→ポンド( 500 ) => 1.10231131092} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{オンス→グラム( 1 )} );
    } );
    $t->exit_is( 0, qq{Alias for ounce2gram()} );
    $t->has_no_exception();
    is( $res, 28.349523125, qq{オンス→グラム( 1 ) => 28.349523125} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{グラム→オンス( 30 )} );
    } );
    $t->exit_is( 0, qq{Alias for gram2ounce()} );
    $t->has_no_exception();
    is( $res, 1.05821885849, qq{グラム→オンス( 30 ) => 1.05821885849} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{キログラム重→ニュートン( 2.25 )} );
    } );
    $t->exit_is( 0, qq{Alias for kgf2newton()} );
    $t->has_no_exception();
    is( $res, 22.0649625, qq{キログラム重→ニュートン( 2.25 ) => 22.0649625} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{キログラム→ニュートン( 2.5 )} );
    } );
    $t->exit_is( 0, qq{Alias for kgf2newton()} );
    $t->has_no_exception();
    is( $res, 24.516625, qq{キログラム→ニュートン( 2.5 ) => 24.516625} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ニュートン→キログラム重( 17 )} );
    } );
    $t->exit_is( 0, qq{Alias for newton2kgf()} );
    $t->has_no_exception();
    is( $res, 1.73351756206, qq{ニュートン→キログラム重( 17 ) => 1.73351756206} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{ニュートン→キログラム( 20 )} );
    } );
    $t->exit_is( 0, qq{Alias for newton2kgf()} );
    $t->has_no_exception();
    is( $res, 2.03943242596, qq{ニュートン→キログラム( 20 ) => 2.03943242596} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );


    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{s2d(d2s(0,24/SAKUBOU,0,0),3)} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( scalar( @{ $res } ), 4, qq{日時分秒} );
    is( ${ $res }[ 0 ], 0 );
    is( ${ $res }[ 1 ], 0 );
    is( ${ $res }[ 2 ], 48 );
    is( ${ $res }[ 3 ], 45.78 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{(90-CHIJIKU)} );
    } );
    $t->exit_is( 0 );
    $t->has_no_exception();
    is( $res, 66.564, qq{(90-CHIJIKU) => 66.564} );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

};

subtest qq{aliases (Ex-Proc Test)} => sub{
    my $t;

    $t = tests::Tester->run_cmd( qq{printf "\n\n" | ./c 'lt( 2 )'} );
    $t->exit_is( 0, qq{printf "\\n\\n" | ./c 'lt( 2 )'} );
    $t->stdout_like( qr/^Lap  Split\-Time    Lap\-Time      Date\-Time\n/ );
    $t->stdout_like( qr/\r2\/2  00:00:00\./ );
    $t->stdout_like( qr/\n0\./ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{echo '' | ./c 'sw()'} );
    $t->exit_is( 0, qq{echo '' | ./c 'sw()'} );
    $t->stdout_like( qr/\nstopwatch\(\) = \d/ );
    $t->stdout_like( qr/\n0\./ );
    $t->stderr_is( qq{} );
    undef( $t );

};

subtest qq{-h, --help} => sub{
    my $t;

    $t = tests::Tester->run_cmd( qq{PATH="./tests:\$PATH" ./c --test-test --help} );
    $t->exit_is( 0, qq{PATH="./tests:\$PATH" ./c --test-test --help} );
    $t->stdout_like( qr/^Usage: c / );
    $t->stdout_like( qr/\n    =     Equals sign. In \*c\* script, it has the meaning of terminating the/ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{COLUMNS="70" LINES="30" ./c --help} );
    $t->exit_is( 0, qq{COLUMNS="70" LINES="30" ./c --help} );
    $t->stdout_like( qr/^Usage: c /, qq{Specified character width.} );
    $t->stdout_like( qr/\n    =     Equals sign. In \*c\* script, it has the meaning of\n/ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{env -u COLUMNS -u LINES ./c --help} );
    $t->exit_is( 0, qq{env -u COLUMNS -u LINES ./c --help} );
    $t->stdout_like( qr/^Usage: c / );
    $t->stdout_like( qr/\n    =     Equals sign. In \*c\* script, it has the meaning of terminating the\n/ );
    $t->stderr_is( qq{} );
    undef( $t );
};

subtest qq{-u, --user-defined} => sub{
    my $c = FTCalc->new();
    my $t;
    my $res;

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{geo_distance_km( TOKYO_ST_COORD, OSAKA_ST_COORD )} );
    } );
    $t->exit_is( 0, qq{./c 'geo_distance_km( TOKYO_ST_COORD, OSAKA_ST_COORD )'} );
    $t->has_no_exception();
    is( $res, 403.822719846 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

    #`rm -f .c.rc`;
    # ！ CORE::unlink だと呼び出せないので注意 ！
    CORE::unlink( '.c.rc' );

    $t = tests::Tester->run_cmd( qq{./c -u} );
    $t->exit_is( 0, qq{./c -u} );
    $t->stdout_like( qr/^=== User Defined ===\n/ );
    $t->stdout_like( qr/\n====================\n/ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{_LOAD_USER_RC} );
        $res = $c->formula( qq{geo_distance_km( TOKYO_ST_COORD, OSAKA_ST_COORD )} );
    } );
    $t->exit_isnt( 0, qq{./c 'geo_distance_km( TOKYO_ST_COORD, OSAKA_ST_COORD )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: lexer: error: "tokyo_st_coord, osaka_st_coord \)=": Could not interpret\.\n/ );

    # .c.rc.deploy
    # .c.rc.duplicate
    # .c.rc.failed
    `gzip -dc tests/c.rc.tar.gz | tar xf - && mv -f .c.rc.failed .c.rc`;

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{_LOAD_USER_RC} );
        $res = $c->formula( qq{geo_distance_km( TOKYO_ST_COORD, OSAKA_ST_COORD )} );
    } );
    $t->exit_isnt( 0, qq{./c 'geo_distance_km( TOKYO_ST_COORD, OSAKA_ST_COORD )'} );
    $t->has_exception();
    $t->exception_like( qr/\nFTCalc: error: \[FATAL\] Calculation failed / );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/c: lexer: error: .*\/\.c\.rc: Failed to load user rc file: / );

    CORE::rename( '.c.rc.duplicate', '.c.rc' );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{_VERBOSE} );
        $res = $c->formula( qq{_LOAD_USER_RC} );
        $res = $c->formula( qq{geo_distance_km( TOKYO_ST_COORD, OSAKA_ST_COORD )} );
    } );
    $c->formula( qq{_NO_VERBOSE} );
    $t->exit_is( 0, qq{./c 'geo_distance_km( TOKYO_ST_COORD, OSAKA_ST_COORD )' -v} );
    $t->has_no_exception();
    is( $res, 403.822719846 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{c: lexer: warn: "osaka_st_coord": "deg2rad( 34.70248, 135.49595 )" -> "deg2rad( 34.70248, 135.49595 )": Overwrites the existing definition.\n} );

    CORE::rename( '.c.rc.deploy', '.c.rc' );

    $t = tests::Tester->run_cmd( qq{./c --user-defined} );
    $t->exit_is( 0, qq{./c --user-defined} );
    $t->stdout_like( qr/^=== User Defined ===\n/ );
    $t->stdout_like( qr/\n====================\n/ );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_blk( sub{
        $res = $c->formula( qq{_LOAD_USER_RC} );
        $res = $c->formula( qq{geo_distance_km( TOKYO_ST_COORD, OSAKA_ST_COORD )} );
    } );
    $t->exit_is( 0, qq{./c 'geo_distance_km( TOKYO_ST_COORD, OSAKA_ST_COORD )'} );
    $t->has_no_exception();
    is( $res, 403.822719846 );
    $t->stdout_is( qq{} );
    $t->stderr_is( qq{} );

};

subtest qq{STDIN} => sub{
    my $t;

    $t = tests::Tester->run_cmd( qq{echo '１２３，４５６－５９ ＋ １２３．４５６＊２＝' | ./c} );
    $t->exit_is( 0, qq{echo '１２３，４５６－５９ ＋ １２３．４５６＊２＝' | ./c} );
    $t->stdout_is( qq{123643.912\n} );
    $t->stderr_is( qq{} );
    undef( $t );

    $t = tests::Tester->run_cmd( qq{echo '123 2(=' | ./c} );
    $t->exit_isnt( 0, qq{echo '123 2(=' | ./c} );
    $t->stdout_is( qq{} );
    $t->stderr_like( qr/^c: parser: error: The position of the "\)" is incorrect\.\n/ );
    undef( $t );
};

done_testing();
#&POSIX::_exit( 0 );
exit( 0 );
