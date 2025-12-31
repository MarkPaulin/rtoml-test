# Extra tests for rtoml

Run the [standard TOML test suite](https://github.com/toml-lang/toml-test) on rtoml.

```
  valid tests: 170 passed, 15 failed
invalid tests: 361 passed, 10 failed
```

## Issues

* Need to use yyjsonr instead of jsonlite to preserve empty names - R doesn't let you construct these directly, but you can set names to `""`
* TOML supports 64-bit integers, so rtoml stores anything bigger than 2^31 as doubles
* Weird characters aren't being handled right, rtoml is failing on both valid and invalid tests
* Flattening arrays has broken a few tests, not sure how to distinguish between `key = 'value'` and `key = ['value']`
