Gem::Specification.new do |spec|
  spec.name          = "multichain_preflight_validator"
  spec.version       = "1.0.0"
  spec.authors       = ["AllSwap Engineering"]
  spec.email         = ["yaobawu66@gmail.com"]
  spec.summary       = "Deterministic pre-flight address format and mandatory memo/tag validator across 46 blockchains"
  spec.description   = "Zero-dependency Ruby pre-flight validation library for EVM (0x), Bitcoin (Bech32/Bech32m/Base58), Solana, TRON, Polkadot SS58, and mandatory Destination Tag/Memo chains (XRP, XLM, TON, EOS, ATOM)."
  spec.homepage      = "https://allswap.io/tools/address-validator"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  spec.files         = ["lib/multichain_preflight_validator.rb", "README.md", "LICENSE"]
  spec.require_paths = ["lib"]

  spec.metadata = {
    "homepage_uri"      => "https://allswap.io/tools/address-validator",
    "documentation_uri" => "https://allswap.io/docs/mcp",
    "source_code_uri"   => "https://github.com/mh185/multichain-memo-address-validator-rb",
    "changelog_uri"     => "https://allswap.io/docs"
  }
end
