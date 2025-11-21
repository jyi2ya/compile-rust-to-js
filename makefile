RUSTFILES= $(wildcard src/*.rs) $(wildcard src/**/*.rs) Cargo.toml

all: pkg/hamster_es5.js

pkg/hamster_es5.js: pkg/hamster_optimized.js
	babeljs $^ --presets=@babel/preset-env -o $@

pkg/hamster_optimized.js: pkg/hamster.js
	google-closure-compiler $^ --js_output_file $@

pkg/hamster.js: pkg/hamfarm_sdk.js pkg/hamfarm_sdk_bg.js
	perl fuse.pl $^ > $@

pkg/hamfarm_sdk_bg.js: pkg/hamfarm_sdk_bg.wasm
	wasm2js $^ -Oz -o $@

pkg/hamfarm_sdk.js: pkg/hamfarm_sdk_bg.wasm

pkg/hamfarm_sdk_bg.wasm: $(RUSTFILES)
	wasm-pack build --release --target no-modules

.PHONY: clean
clean:
	rm -rf pkg
