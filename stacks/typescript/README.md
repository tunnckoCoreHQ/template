# __NAME__ [![license](https://badgen.net/github/license/tunnckoCoreHQ/__NAME__)](LICENSE)

[![depot ci](https://badgen.net/github/checks/tunnckoCoreHQ/__NAME__/master?label=depot%20ci&icon=https://depot.dev/favicon-dark/favicon.svg)](https://github.com/tunnckoCoreHQ/__NAME__/commits/master)

__DESCRIPTION__

**Thank you, [Depot CI](https://depot.dev/products/ci), for powering our builds and deployments.**

[Docs](docs/index.md) - [Glossary](docs/reference/glossary.md) - [Knowledge base](lat.md/lat.md)

## Stages

| Stage | Origin |
| --- | --- |
| `prod` | `__NAME__.wgw.lol` |
| `nightly` | `nightly.__NAME__.wgw.lol` |
| `pr-N` | `pr-N.nightly.__NAME__.wgw.lol` |

## Develop

```sh
pnpm install
pnpm check
pnpm test
pnpm build
```

## License

Apache-2.0. See [LICENSE](LICENSE).
