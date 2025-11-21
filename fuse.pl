#!/usr/bin/env perl
use 5.036;
use utf8;
use warnings 'all';
use autodie ':all';
use open qw/:std :utf8/;
utf8::decode($_) for @ARGV;

use Text::Balanced qw/extract_bracketed/;

my ($glue_js, $wasm_js) = @ARGV;

my $sdk = do {
    open my $fh, '<:utf8', $wasm_js;
    local $/ = undef;
    scalar <$fh>;
};

$sdk =~ s/^import.*$//gm;
$sdk =~ s/^export\s*//gm;

my $glue = do {
    open my $fh, '<:utf8', $glue_js;
    local $/ = undef;
    scalar <$fh>;
};

$glue =~ s/\bwasm_bindgen\s*=\s*.*/wasm_bindgen = __wbg_get_imports();/m;
$glue =~ s/\blet\s*wasm\s*=.*//m;
$glue =~ s/\bTextDecoder\b/StubTextDecoder/mg;
$glue =~ s/\bTextEncoder\b/StubTextEncoder/mg;

my $utils = <<'EOF';
class StubTextDecoder {
  decode(uint8Array) {
    if (uint8Array === null || uint8Array === undefined) {
      return uint8Array;
    }

    let result = '';
    for (let i = 0; i < uint8Array.length; i++) {
      result += String.fromCharCode(uint8Array[i]);
    }
    return result;
  }
}

class StubTextEncoder {
  encode(str) {
    if (str === null || str === undefined) {
      return str;
    }

    const result = new Uint8Array(str.length);
    for (let i = 0; i < str.length; i++) {
      result[i] = str.charCodeAt(i);
    }
    return result;
  }
}
EOF

say <<EOF;
$utils

var wbg;
var wasm;

$glue
wbg = wasm_bindgen.wbg;

$sdk
wasm = retasmFunc;
EOF

# my ($body_and_res) = $glue =~ /\Qfunction\E\s+\Q__wbg_get_imports()\E\s+(.*)/s;
# my ($body) = extract_bracketed( $body_and_res, '{}' );
# print <<EOF;
# let wbg = ((function () $body)()).wbg;
# EOF
