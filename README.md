# multichain_preflight_validator

Deterministic Ruby pre-flight address format and mandatory Destination Tag / Memo validator across 46 blockchains for Web3 payout workers, exchange withdrawal queues, and AI agent pipelines.

For interactive browser-based verification across all 46 supported networks, try the [AllSwap Address Validator](https://allswap.io/tools/address-validator).

## Why Regex Alone Fails in Multi-Chain Ruby Services

Production withdrawal workers and cross-chain routers regularly encounter silent fund-loss bugs when validating addresses with naive regular expressions:

- **EVM mixed-case and hex length**: Standard `0x` addresses require exact 40-hex formatting (and EIP-55 checksum verification in production pipelines).
- **Bitcoin Bech32 vs. Taproot Bech32m & Base58**: Legacy `1...`, P2SH `3...`, SegWit `bc1q...`, and Taproot `bc1p...` follow distinct encoding rules.
- **Solana, TRON & Polkadot**: Solana uses 32-byte Base58 Ed25519 keys, TRON uses `T`-prefixed Base58Check, and Polkadot/Kusama use SS58 prefix-encoded payloads.
- **Mandatory Destination Tag / Memo Enforcement**: Centralized deposit addresses on **XRP**, **XLM**, **TON**, **EOS**, and **ATOM** will silently misroute or freeze funds if the Destination Tag or Memo is omitted or non-numeric (for XRP).

## Installation

```bash
gem install multichain_preflight_validator
```

Or add it to your `Gemfile`:

```ruby
gem "multichain_preflight_validator", "~> 1.0"
```

## Quick Start

```ruby
require "multichain_preflight_validator"

res = MultichainPreflightValidator.validate("XRP", "rEb8TK3gBgk5auZkwc6sHnwrGVJH8DuaLh")
puts res.valid         # => false
puts res.requires_memo # => true
puts res.reason        # => "Mandatory Destination Tag / Memo missing for XRP"

ok = MultichainPreflightValidator.validate("XRP", "rEb8TK3gBgk5auZkwc6sHnwrGVJH8DuaLh", memo: "1048291")
puts ok.valid          # => true
```

## AI Agent & Non-Custodial Routing Integration

Pair local pre-flight Ruby checks with deterministic MCP tool calls and cross-chain routing endpoints:

- [AllSwap Address Validator](https://allswap.io/tools/address-validator)
- [@allswapio/mcp-server](https://allswap.io/docs/mcp)
- [AllSwap API Docs](https://allswap.io/docs)
- [Primary Reference Vectors (GitHub)](https://github.com/mh185/multichain-memo-address-validator)

## License

MIT
