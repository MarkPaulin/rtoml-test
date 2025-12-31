go install github.com/toml-lang/toml-test/cmd/toml-test@latest
Rscript -e 'if (!requireNamespace("pak", quietly = TRUE)) install.packages("pak"); pak::pak("MarkPaulin/rtoml")'
toml-test $PWD/parse_toml.R -timeout "10s" -color "never" > toml-test-results.txt