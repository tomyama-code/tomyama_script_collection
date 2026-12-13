#!/usr/bin/env perl
################################################################################
## FTCalc -- Perl interface for The Flat-Text Calculator
##
## - A module that provides an API for manipulating the calculation script "c".
##
## - Version: 1
## - $Revision: 1.27 $
##
## - Author: 2026, tomyama
## - Intended primarily for personal use, but BSD license permits redistribution.
##
## BSD 2-Clause License:
## Copyright (c) 2026, tomyama
## All rights reserved.
################################################################################

=pod

=encoding utf8

=head1 NAME

FTCalc - Perl interface for The Flat-Text Calculator

=head1 VERSION

This document describes $Revision: 1.27 $.

=head1 SYNOPSIS

  use lib qx/tsc_bin_path.pl/;
  use FTCalc;

  my $c = FTCalc->new();

  my( $day, $h, $m, $s ) =
      $c->formula( qq{
          dhms2dhms(
              0, 24 / SAKUBOU, 0, 0
          )
      } );
  $s = $c->formula( qq{round( $s, 3 )} );
  print( qq{Calculated result: $day days $h hours $m minutes $s seconds.\n} );
  # Calculated result: 0 days 0 hours 48 minutes 45.78 seconds.

=head1 DESCRIPTION

A module that provides an API for manipulating the calculation script "c".

=head1 METHODS

=cut

package FTCalc;
use 5.022_000;      # Support level equivalent to Flat-Text Calc
use strict;                         # first released with perl 5
use warnings;                       # first released with perl v5.6.0
use bytes;                          # first released with perl v5.6.0
use Encode qw();                    # first released with perl v5.7.3
use Carp qw();                      # first released with perl 5
use IPC::Open3 qw();                # first released with perl 5
use Symbol 'gensym';                # first released with perl 5.002
                                    # vivify a separate handle for STDERR
use IO::Select;                     # first released with perl 5.00307
use Scalar::Util qw();              # first released with perl v5.7.3
use File::Basename qw();            # first released with perl 5
use parent 'Exporter';              # first released with perl v5.10.1

our @EXPORT = qw(
    _FTC_FAIL_OPEN3
    _FTC_FAIL_SYSREAD_READ_ERR
    _FTC_FAIL_SYSREAD_CLOSED_STREAM
    _FTC_FAIL_ONETIME_TIMEOUT
    _FTC_FAIL_OPEN_STDOUT
    _FTC_FAIL_OPEN_STDERR
    _FTC_FAIL_OPEN_FTCOUT
    FTC_FSC_FOLLOW_VERBOSE
    FTC_FSC_OUTPUT_FORMULA
    FTC_FSC_OUTPUT_RESULT
    FTC_FSC_OUTPUT_BOTH
);

use constant _FTC_FAIL_OPEN3 => 0x01;
use constant _FTC_FAIL_SYSREAD_READ_ERR      => 0x02;
use constant _FTC_FAIL_SYSREAD_CLOSED_STREAM => 0x04;
use constant _FTC_FAIL_ONETIME_TIMEOUT => 0x08;

use constant _FTC_FAIL_OPEN_STDOUT => 0x10;
use constant _FTC_FAIL_OPEN_STDERR => 0x20;
use constant _FTC_FAIL_OPEN_FTCOUT => 0x40;

use constant FTC_FSC_FOLLOW_VERBOSE => 0x01;
use constant FTC_FSC_OUTPUT_FORMULA => 0x10;
use constant FTC_FSC_OUTPUT_RESULT  => 0x20;
use constant FTC_FSC_OUTPUT_BOTH    => 0x30;

#local *STDOUT;
#binmode( STDOUT, ':raw' );

$main::def_autoflush = 1;
#$main::def_timeout = 0.5;
$main::def_timeout = 1.0;
$main::def_b_verbose = 0;
$main::def_formula_os = ( FTC_FSC_FOLLOW_VERBOSE | FTC_FSC_OUTPUT_BOTH );
$main::action_flag = 0x00;

=over 4

=item C<new( [ @OPTIONS ] )>

Creates an instance.
For @OPTIONS, specify any arguments you wish to pass to the c script.

  my $c = FTCalc->new( '--banner' );

=back

=cut

sub new
{
    my( $class, @opts ) = @_;

    my $module_path = _get_my_path();
    my $path_to_c = "$module_path/c";
    #print( qq{\$path_to_c="$path_to_c"\n} );

    # c スクリプトを標準入力待ちモードで起動
    my( $chld_in, $chld_out, $chld_err );
    $chld_out = gensym();   # ファイルハンドル用のシンボル生成
    $chld_err = gensym();
    $chld_in  = gensym();

    # プロセス起動 (c スクリプトを実行)
    my $pid;
    eval{
        $pid = _FtcOpen3( $chld_in, $chld_out, $chld_err, $path_to_c, @opts );
    };
    if( $@ ){
        Carp::croak( "FTCalc: _FtcOpen3(): Failed to start '$path_to_c': $!" );
    }

    # 両方のハンドルをバッファリング無効（即時出力）にする
    $chld_in->autoflush( 1 );
    $chld_out->autoflush( 1 );
    $chld_err->autoflush( 1 );

    # 出力を効率よく読み込むためのSelectオブジェクト
    my $selector = IO::Select->new();
    $selector->add( $chld_out );
    $selector->add( $chld_err );

    my $self = {
        autoflush => $main::def_autoflush,  # インスタンスの出力だけを対象にする
        path_to_c => $path_to_c,
        c_pid => $pid,
        c_in  => $chld_in,
        c_out => $chld_out,
        c_err => $chld_err,
        selector => $selector,
        timeout => $main::def_timeout,
        b_verbose => $main::def_b_verbose,
        formula_os => $main::def_formula_os,
    };

    bless( $self, $class );     # クラス名を関連付け

    my( $package, $filename, $line ) = caller( 0 );
    my $msg = sprintf( qq{%s: CONSTRACT: Connected the c script: pid=%d: at $filename line $line.\n},
                __PACKAGE__, $self->{c_pid} );
    $msg .= sprintf( qq{%s: CONSTRACT: timeout: %d, b_verbose: %d, formula_os=0x%02X\n},
                __PACKAGE__, $self->_getTimeout(), $self->{b_verbose}, $self->{formula_os} );
    $self->_vPrint( $msg );

    if( _get_action_flag( _FTC_FAIL_OPEN_STDERR ) ){
        $self->_errPrint( "test\n" );
    }

    return $self;
}

# デストラクタ（オブジェクトが消えるときに安全に c を終了させる）
sub DESTROY
{
    my $self = shift;

    local $?; # 現在の終了ステータスをローカルに保護（DESTROY内の処理による上書きを防ぐ）

    my( $package, $filename, $line ) = caller( 0 );
    $self->_vPrintf( qq{%s: DESTROY: Terminate the c script: pid=%d: at $filename line $line.\n},
        __PACKAGE__, ( defined( $self->{c_pid} ) ? $self->{c_pid} : -1 ) );

    if( $self->{c_in} ){
        # STDINを閉じると c 側は EOF (Ctrl+D) を検知して終了する
        close( $self->{c_in} );
        undef( $self->{c_in} );
    }
    if( $self->{c_out} ){
        close( $self->{c_out} );
        undef( $self->{c_out} );
    }
    if( $self->{c_err} ){
        close( $self->{c_err} );
        undef( $self->{c_err} );
    }
    if( $self->{c_pid} ){
        # ゾンビプロセスの防止
        waitpid( $self->{c_pid}, 0 );
        undef( $self->{c_pid} );
    }
}

=over 4

=item C<formula( $FORMULA [, $SELECTION ] )>

Executes the specified calculation formula and returns the result.

Depending on the context and $SELECTION, it can return either a list or a scalar value:

  my( $y, $d ) = $c->formula( qq{age( l2e( 2026-05-01 ) )} );
  print( qq{Age: $y years, $d days old\n} );
  # Age: 0 years, 67 days old

The optional argument $SELECTION accepts a bitmask combined from the B<Formula Selection Constants> below.

=over 4

=item B<Formula Selection Constants>

The default is C<FTC_FSC_FOLLOW_VERBOSE | FTC_FSC_OUTPUT_BOTH>.

Verbosity Flags:

=over 4

=item C<FTC_FSC_FOLLOW_VERBOSE> (0x01)

Follows the global verbose setting.

=back

Output Flags:

=over 4

=item C<FTC_FSC_OUTPUT_FORMULA> (0x10)

Outputs the calculation formula only.

=item C<FTC_FSC_OUTPUT_RESULT> (0x20)

Outputs the calculation result only.

=item C<FTC_FSC_OUTPUT_BOTH> (0x30)

Outputs both the calculation formula and the result.

=back

=back

Examples:

Outputs both the formula and the result, regardless of the verbose output setting:

  my $four = $c->formula( q{1+3}, FTC_FSC_OUTPUT_BOTH );
  # Formula: "1+3"
  #  Result: 4

Produces no output by passing 0 (clearing all flags), regardless of the verbose setting:

  my $three = $c->formula( q{1+2}, 0 );

If a calculation that returns a list is evaluated in a scalar context, a reference to the list is returned.

  my $ref_results = $c->formula( qq{dhms2dhms( 0, 3, 45, 12 + 666 )} );
  print( q{results: }, join( ', ', @$ref_results ), "\n" );
  # results: 0, 3, 56, 18

Please refer to L<the c script documentation|https://github.com/tomyama-code/tomyama_script_collection/blob/main/docs/c.md> for information on the types of calculation formulas you can write.

=back

=cut

sub formula( $$;$ )
{
    my( $self, $expr, $output_sel ) = @_;

    # Perlフラグ付きUTF-8だったら
    if( utf8::is_utf8( $expr ) ){
        # 呼び出し側がutf8フラグを使っていたとしても
        # cスクリプトは1バイト文字しか出力しない。
        # 入力だけ処理すればよく、出力はそのまま呼び出し元に流せば良いはず。
        # そもそもストリームにフラグ付きUTF-8を流すべきではない。
        # これは呼び出し側にもそのまま当てはまるので
        # 入力前にフラグを除去した計算式にしてからformula()を呼び出すべきである。
        # ただし、救済できるケースなので、ここで救済しておくことに。
        $expr = Encode::encode( 'utf8', $expr );
    }
    if( !defined( $output_sel ) ){
        $output_sel = $self->_getOutputSel();
    }
    #printf( qq{\$output_sel=0x%02X\n}, $output_sel );

    # 計算式を1行にする
    $expr =~ s!\n! !go;
    $expr =~ s!\s+! !go;
    $expr =~ s!^ !!o;
    $expr =~ s! $!!o;

    if( $output_sel & FTC_FSC_OUTPUT_FORMULA ){
        if( $output_sel & FTC_FSC_FOLLOW_VERBOSE ){
            $self->_vPrintf( qq{Formula: "$expr"\n} );
        }else{
            $self->_printf( qq{Formula: "$expr"\n} );
        }
    }

    # c スクリプトの標準入力に計算式を書き込む
    my $fh_in = $self->{c_in};
    print $fh_in ( "$expr\n" );

    # c スクリプトからの結果を読み込む（計算結果は最後の1行）

    my %buffers = (     # 各ハンドルの読み込みバッファを保持するハッシュ
        fileno( $self->{c_out} ) => '',
        fileno( $self->{c_err} ) => '',
    );
    my $calc_result = '';
    my $raw_result = '';
    my $turn_completed = 0;
    my $error_occurred = 0;
    my @result_list = ();
    while( !$turn_completed ){
        my $time_out = $self->_getTimeout();
        my @ready = $self->{selector}->can_read( $time_out );

        if( !@ready ){
            Carp::carp( "warn: Timeout: No response from the c script: $time_out sec\n" );
            last;
        }

        foreach my $fh( @ready ){
            my $fn = fileno( $fh );
            my $data;
            my $bytes = _FtcSysread( $fh, $data, 4096 );

            if( !defined( $bytes ) ){
                $self->{selector}->remove( $fh );
                $fh->close();
                Carp::croak( "error: \$fn=$fn: Read error: $!" );
            }
            elsif( $bytes == 0 ){
                # EOF: 子プロセスが終了した
                $self->{selector}->remove( $fh );
                Carp::croak( "error: \$fn=$fn: The c script closed the stream.\n" );
            }

            # バッファにデータを追加
            $buffers{$fn} .= $data;

            # 改行が含まれているかチェック（1行単位で処理する場合）
            while( $buffers{$fn} =~ s/^(.*\n)// ){
                my $line = $1;
                $line =~ s!\r?\n$!!o;

                # 読み込んだデータをそれぞれの変数に格納
                if( $fh == $self->{c_err} ){
                    $self->_errPrint( $line . "\n" );
                    if( $line =~ m/error: /o ){
                        $turn_completed = 1;
                        $error_occurred = 1;
                    }
                }else{
                    # 最後の行だけを残す
                    $raw_result = $line;

                    $calc_result = $raw_result;

                    $calc_result =~ s!^ Result: !!o;
                    # 別表記を除去
                    while( $calc_result =~ s! \[ = .+ \]$!!o ){};

                    # 「( 0, 0, 48, 45.779788... )」という文字列をパース
                    # カッコを除去してカンマで分割
                    if( $calc_result =~ m/^\(\s*(.*?)\s*\)$/o ){
                        my @list = split( /, /, $1 );
                        $turn_completed = 1;
                        my $list_len = scalar( @list );
                        for( my $idx=0; $idx<$list_len; $idx++ ){
                            # 強制的に数値に
                            $result_list[ $idx ] = $list[ $idx ] + 0;
                        }
                    }

                    if( Scalar::Util::looks_like_number( $calc_result ) ){
                        $turn_completed = 1;
                        $calc_result += 0;

                        @result_list = ( $calc_result );
                    }
                }
            }
        }
    }

    if( $error_occurred ){
        my $msg = "FTCalc: warn: There is no data in the standard input (likely due to a calculation error).\n";
        $msg .= qq{FTCalc: warn: Formula: "$expr"\n};
        my( $package, $filename, $line ) = caller( 0 );
        $msg .= "FTCalc: error: [FATAL] Calculation failed at $filename line $line.\n";
        Carp::croak( $msg );
    }

    if( $output_sel & FTC_FSC_OUTPUT_RESULT ){
        if( $output_sel & FTC_FSC_FOLLOW_VERBOSE ){
            $self->_vPrint( qq{ Result: $raw_result\n} );
        }else{
            $self->_print( qq{ Result: $raw_result\n} );
        }
    }

    if( scalar( @result_list ) > 1 ){
        return wantarray ? @result_list : \@result_list;
    }
    return $result_list[ 0 ] if( defined( $result_list[ 0 ] ) );
    return '';
}

sub _dupe_handle_stdout( $ )
{
    my( undef ) = @_;

    if( _get_action_flag( _FTC_FAIL_OPEN_STDOUT ) ){
        _clr_action_flag( _FTC_FAIL_OPEN_STDOUT );
        return;
    }

    # 成功すれば真（1）、失敗すれば偽（undef）が返る
    return open( $_[ 0 ], '>&', \*STDOUT );
}

sub _dupe_handle_stderr( $ )
{
    my( undef ) = @_;

    if( _get_action_flag( _FTC_FAIL_OPEN_STDERR ) ){
        _clr_action_flag( _FTC_FAIL_OPEN_STDERR );
        return;
    }

    # 成功すれば真（1）、失敗すれば偽（undef）が返る
    return open( $_[ 0 ], '>&', \*STDERR );
}

sub _FtcOpen3( $$$@ )
{
    my( $chld_in, $chld_out, $chld_err, $path_to_c, @opts ) = @_;
    #open3 は子プロセスのプロセスIDを返す。
    #失敗した場合は値を返さず、単に /^open3:/ にマッチする例外を発生させる。
    #ただし、子プロセスでの exec の失敗は検出されない。
    #SIGPIPE は自分で捕捉（トラップ）する必要がある。
    if( _get_action_flag( _FTC_FAIL_OPEN3 ) ){
        _clr_action_flag( _FTC_FAIL_OPEN3 );
        print( qq{_FtcOpen3(): _FTC_FAIL_OPEN3\n} );
        my $msg = qq{_FtcOpen3(): open3: fail test\n};
        Carp::croak( $msg );
    }else{
        # エラー時はdie()されるがままに委ねている
        return IPC::Open3::open3( $chld_in, $chld_out, $chld_err, $path_to_c, @opts );
    }
}

sub _FtcSysread( *\$$;$ )
{
    my( $_filehandle, undef, $_length ) = @_;
    if( _get_action_flag( _FTC_FAIL_SYSREAD_READ_ERR ) ){
        _clr_action_flag( _FTC_FAIL_SYSREAD_READ_ERR );
        print( qq{_FtcSysread(): _FTC_FAIL_SYSREAD_READ_ERR\n} );
        return undef;
    }elsif( _get_action_flag( _FTC_FAIL_SYSREAD_CLOSED_STREAM ) ){
        _clr_action_flag( _FTC_FAIL_SYSREAD_CLOSED_STREAM );
        print( qq{_FtcSysread(): _FTC_FAIL_SYSREAD_CLOSED_STREAM\n} );
        $_filehandle->close();
        return 0;
    }

    return sysread( $_filehandle, $_[ 1 ], $_length );
}

=head1 FUNCTIONS

=over 4

=item C<get_default_value()>

Get the default value of the module.
Returns a hash keyed by the setting name.

  my %def_val = FTCalc::get_default_value();
  printf( qq{def_autoflush is %d\n}, $def_val{def_autoflush} );         # def_autoflush is 1
  printf( qq{def_timeout is %f\n}, $def_val{def_timeout} );             # def_timeout is 0.500000
  printf( qq{def_b_verbose is %d\n}, $def_val{def_b_verbose} );         # def_b_verbose is 0
  printf( qq{def_formula_os is 0x%02X\n}, $def_val{def_formula_os} );   # def_formula_os is 0x31

=back

=cut

sub get_default_value()
{
    my %def_value;
    $def_value{def_autoflush} = $main::def_autoflush;
    $def_value{def_timeout}   = $main::def_timeout;
    $def_value{def_b_verbose} = $main::def_b_verbose;
    $def_value{def_formula_os} = $main::def_formula_os;
    return %def_value;
}

=over 4

=item C<set_default_value( %DEFAULT_VALUES )>

Sets the default values ​​for the module.
Specify a hash where the setting names serve as keys.

  my %def_val;
  $def_val{def_autoflush} = 1;
  $def_val{def_timeout} = 3.0;
  $def_val{def_b_verbose} = 1;
  $def_val{def_formula_os} = ( FTC_FSC_FOLLOW_VERBOSE | FTC_FSC_OUTPUT_BOTH );
  FTCalc::set_default_value( %def_val );

=back

=cut

sub set_default_value( % )
{
    my( %def_value ) = @_;
    if( defined( $def_value{def_autoflush} ) ){
        $main::def_autoflush = $def_value{def_autoflush};
    }
    if( defined( $def_value{def_timeout} ) ){
        $main::def_timeout = $def_value{def_timeout};
    }
    if( defined( $def_value{def_b_verbose} ) ){
        $main::def_b_verbose = $def_value{def_b_verbose};
    }
    if( defined( $def_value{def_formula_os} ) ){
        $main::def_formula_os = $def_value{def_formula_os};
    }
}

sub _getAutoflush( $ )
{
    my( $self ) = @_;
    return $self->{autoflush};
}

sub _setAutoflush( $$ )
{
    my( $self, $val ) = @_;
    $self->{autoflush} = $val;
}

sub _getTimeout( $ )
{
    my( $self ) = @_;
    if( _get_action_flag( _FTC_FAIL_ONETIME_TIMEOUT ) ){
        _clr_action_flag( _FTC_FAIL_ONETIME_TIMEOUT );
        print( qq{_getTimeout(): _FTC_FAIL_ONETIME_TIMEOUT\n} );
        return 0.01;
    }
    return $self->{timeout};
}

sub _setTimeout( $$ )
{
    my( $self, $val ) = @_;

    $self->{timeout} = $val;
}

sub _getVerbos( $ )
{
    my( $self ) = @_;
    return $self->{b_verbose};
}

sub _setVerbos( $$ )
{
    my( $self, $val ) = @_;

    $self->{b_verbose} = $val;
}

sub _getOutputSel( $ )
{
    my( $self ) = @_;
    return $self->{formula_os};
}

sub _setOutputSel( $$ )
{
    my( $self, $val ) = @_;
    #printf( qq{\$val: $val [ 0x%02X ]\n}, $val );
    $self->{formula_os} = $val;
}

sub _get_action_flag( $ )
{
    my( $flag_bit ) = @_;
    return ( $main::action_flag & $flag_bit ? 1 : 0 );
}

sub _set_action_flag( $ )
{
    my( $flag_bit ) = @_;
    $main::action_flag |= $flag_bit;
}

sub _clr_action_flag( $ )
{
    my( $flag_bit ) = @_;
    $main::action_flag &= ~$flag_bit;
}

sub _print( $@ )
{
    my( $self, @args ) = @_;

    # 呼び出し元のハンドルまで汚染しないこと
    # 出力する「その瞬間だけ」一時的に有効なハンドルを用いる

    _dupe_handle_stdout( my $out ) || Carp::croak( "Cannot dupe STDOUT: $!" );
    binmode( $out, ':raw' );
    $out->autoflush( $self->{autoflush} );

    print $out ( @args );

    # 明示的にclose
    # 書かなくても$outのスコープで自動的にcloseされる
    $out->close();
}

sub _vPrint( $@ )
{
    my( $self, @args ) = @_;
    if( $self->{b_verbose} ){
        $self->_print( @args );
    }
}

sub _printf( $$;@ )
{
    my( $self, $format, @args ) = @_;
    my $str = sprintf( $format, @args );
    $self->_print( $str );
}

sub _vPrintf( $$;@ )
{
    my( $self, $format, @args ) = @_;
    if( $self->{b_verbose} ){
        $self->_printf( $format, @args );
    }
}

sub _errPrint( $@ )
{
    my( $self, @args ) = @_;

    # 呼び出し元のハンドルまで汚染しないこと
    # 出力する「その瞬間だけ」一時的に有効なハンドルを用いる

    _dupe_handle_stderr( my $err ) || Carp::croak( "Cannot dupe STDERR: $!" );
    binmode( $err, ':raw' );
    $err->autoflush( $self->{autoflush} );

    print $err ( @args );

    # 明示的にclose
    # 書かなくても$errのスコープで自動的にcloseされる
    $err->close();
}

sub _get_my_path()
{
    # 自身のパッケージ名（My::Module）をファイルパスの形式（My/Module.pm）に変換
    my $module_file = __PACKAGE__ . '.pm';
    $module_file =~ s!::!/!g;

    # %INC から実際の配置パス（フルパス）を取得
    my $full_path = $INC{ $module_file };

    # ディレクトリのパスだけを抽出したい場合
    my $dir_path = File::Basename::dirname( $full_path );

    return $dir_path;
}

=over 4

=item C<GetVersion()>

Get the module version.

  my $mod_ver = FTCalc::GetVersion();   # ex) 1.01.023

=back

=cut

sub GetVersion()
{
    my $rev = _GetRevision();

    my $major = 1;
    my( $minor, $revision ) = split( /\./, $rev );
    my $version = sprintf( '%d.%02d.%03d', $major, $minor, $revision );

    ## ex) 1.04.207
    return $version;
}
sub _GetRevision()
{
    my $rev = q{$Revision: 1.27 $};
    $rev =~ s!^\$[R]evision: (\d+\.\d+) \$$!$1!o;
    return $rev;
}

=head1 COMMAND LINE USAGE

This module can be executed directly as a command to generate a default template file.

=head2 How to Run

=over 4

=item FTCalc.pm [ I<filename> ]

Generates a template file.
If I<filename> is omitted, it defaults to C<./a.ftc>.

Note: C<FTCalc.pm> is in your C<PATH> and has execute permissions, so it can be run directly.

=back

=head2 Execution example

  $ FTCalc.pm
  Generated './a.ftc'.
  $ cat -n ./a.ftc
       1  #!/usr/bin/env perl
       2  use strict;
       3  use warnings;
       4  use bytes;
       5  use lib qx/tsc_bin_path.pl/;
       6  use FTCalc;
       7
       8  my $c = FTCalc->new();
       9
      10  my $mph = 88;
      11  my $km_per_h = $c->formula( qq{MPH( $mph, km_per_h )} );
      12  $km_per_h = sprintf( '%.2f', $km_per_h );
      13
      14  print( qq{$mph mph is $km_per_h km/h\n} );
      15  # 88 mph is 141.62 km/h
      16
      17  exit( 0 );
  $ ./a.ftc
  88 mph is 141.62 km/h
  $

=cut

sub _open_ftc_out( $$$ )
{
    my( undef, $mode, $file_path ) = @_;

    if( _get_action_flag( _FTC_FAIL_OPEN_FTCOUT ) ){
        _clr_action_flag( _FTC_FAIL_OPEN_FTCOUT );
        return;
    }

    # 成功すれば真（1）、失敗すれば偽（undef）が返る
    return open( $_[ 0 ], $mode, $file_path );
}

sub _pl_main( @ )
{
    my $ftc_file = './a.ftc';
    $ftc_file = $_[ 0 ] if( defined( $_[ 0 ] ) );
    #print( qq{\$ftc_file="$ftc_file"\n} );

    my @ftc_body = (
        q{#!/usr/bin/env perl},
        q{use strict;},
        q{use warnings;},
        q{use bytes;},
        q{use lib qx/tsc_bin_path.pl/;},
        q{use FTCalc;},
        q{},
        q{my $c = FTCalc->new();},
        q{},
        q{my $mph = 88;},
        q{my $km_per_h = $c->formula( qq{MPH( $mph, km_per_h )} );},
        q{$km_per_h = sprintf( '%.2f', $km_per_h );},
        q{},
        q{print( qq{$mph mph is $km_per_h km/h\n} );},
        q{# 88 mph is 141.62 km/h},
        q{},
        q{exit( 0 );}
    );
    _open_ftc_out( my $ftcout_fh, '>', $ftc_file ) ||
        die( qq{"$ftc_file": could not open file: $!} );
    print $ftcout_fh ( join( "\n", @ftc_body ) . "\n" );
    close( $ftcout_fh );

    chmod( 0755, $ftc_file );

    print( qq{Generated '$ftc_file'.\n} );

    return 0;
}

# uncoverable branch false
exit( _pl_main( @ARGV ) ) unless caller();

1;

__END__

=head1 DEPENDENCIES

The minimum version of Perl required to run this script is Perl 5.22 or later.
If run on an older version, it will terminate safely with an error (specifically, a compilation error).

This script uses only B<core Perl modules>. No external modules from CPAN are required.

=head2 Core Modules Used

=over 4

=item * L<bytes> — first released with perl v5.6.0

=item * L<Carp> — first released with perl 5

=item * L<constant> — first included in perl 5.004

=item * L<Encode> — first released with perl v5.7.3

=item * L<File::Basename> — first included in perl 5

=item * L<IO::Select> — first released with perl 5.00307

=item * L<IPC::Open3> — first included in perl 5

=item * L<parent> — first included in perl v5.10.1

=item * L<Scalar::Util> — first released with perl v5.7.3

=item * L<strict> — first included in perl 5

=item * L<Symbol> - first included in perl 5.002

=item * L<warnings> — first included in perl v5.6.0

=back

=head2 Survey methodology

=over 4

=item 1. Preparation

Define the script name:

  $ target_script=FTCalc.pm

=item 2. Extract used modules

Generate a list of modules from C<use> statements:

  $ grep '^use ' $target_script | sed 's!^use \([^ ;{][^ ;{]*\).*$!\1!' | \
      sort | uniq | tee ${target_script}.uselist

=item 3. Check core module status

Run C<corelist> for each module to find the first Perl version it appeared in:

  $ cat ${target_script}.uselist | while read line; do
      corelist $line
    done

=back

=head1 SEE ALSO

=over 4

=item L<C<c -- The Flat-Text Calculator (Perl Script)>|https://github.com/tomyama-code/tomyama_script_collection/blob/main/docs/c.md>

=item L<C<tsc_bin_path.pl -- Prints the installation path or project root directory>|https://github.com/tomyama-code/tomyama_script_collection/blob/main/docs/tsc_bin_path.pl.md>

=item L<C<perl(1)>>

=back

=head1 AUTHOR

2026, tomyama

=head1 LICENSE

Copyright (c) 2026, tomyama

All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

1. Redistributions of source code must retain the above copyright notice,
   this list of conditions and the following disclaimer.

2. Redistributions in binary form must reproduce the above copyright notice,
   this list of conditions and the following disclaimer in the documentation
   and/or other materials provided with the distribution.

3. Neither the name of tomyama nor the names of its contributors
   may be used to endorse or promote products derived from this software
   without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

=cut

# --- ここから Pod::Coverage への指示 ---
# 先頭がアンダースコア（_）で始まるものや、
# 定数（FTC_ で始まるものなど）をドキュメント対象から除外する
package
  Pod::Coverage::FTCalc;

sub new {
    return bless {}, shift;
}

sub _is_private {
    my( $self, $sub ) = @_;
    # 例：先頭が「_」で始まるなら非公開とみなす
    return 1 if $sub =~ /^_/;
    return 0;
}
