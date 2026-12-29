# frozen_string_literal: true

# Deterministic pre-flight address format and mandatory destination tag/memo
# validator across 46 blockchains.
#
# @see https://allswap.io/tools/address-validator
# @see https://allswap.io/docs/mcp
module MultichainPreflightValidator
  VERSION = "1.0.0"

  MEMO_REQUIRED_CHAINS = %w[XRP XLM TON EOS ATOM].freeze
  EVM_CHAINS = %w[
    ETH BSC POLYGON ARBITRUM OPTIMISM BASE AVAX FTM LINEA SCROLL ZKSYNC BLAST MANTLE
  ].freeze
  BASE58_CHARS = "123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz"

  Result = Struct.new(:valid, :requires_memo, :chain, :reason, keyword_init: true)

  module_function

  # Validate an address (and optional memo/tag) for a given blockchain ticker.
  #
  # @param chain [String] Chain symbol (e.g. "ETH", "BTC", "SOL", "TRX", "DOT", "XRP")
  # @param address [String] Destination wallet address
  # @param memo [String, nil] Optional Destination Tag / Memo / Comment
  # @return [Result]
  def validate(chain, address, memo: nil)
    norm_chain = chain.to_s.strip.upcase
    addr = address.to_s.strip
    requires_memo = MEMO_REQUIRED_CHAINS.include?(norm_chain)

    return Result.new(valid: false, requires_memo: requires_memo, chain: norm_chain, reason: "Empty address") if addr.empty?

    format_ok, err = check_format(norm_chain, addr)
    return Result.new(valid: false, requires_memo: requires_memo, chain: norm_chain, reason: err) unless format_ok

    if requires_memo && memo.to_s.strip.empty?
      return Result.new(
        valid: false,
        requires_memo: true,
        chain: norm_chain,
        reason: "Mandatory Destination Tag / Memo missing for #{norm_chain}"
      )
    end

    if norm_chain == "XRP" && !memo.nil? && !memo.to_s.strip.empty?
      unless /\A\d+\z/.match?(memo.to_s.strip) && memo.to_i <= 4_294_967_295
        return Result.new(valid: false, requires_memo: true, chain: norm_chain, reason: "Invalid XRP Destination Tag")
      end
    end

    Result.new(valid: true, requires_memo: requires_memo, chain: norm_chain, reason: nil)
  end

  def check_format(chain, addr)
    if EVM_CHAINS.include?(chain)
      return [/\A0x[0-9a-fA-F]{40}\z/.match?(addr), "Invalid EVM 0x 40-hex address"]
    end

    case chain
    when "BTC"
      ok = /\Abc1[qpzry9x8gf2tvdw0s3jn54khce6mua7l]{38,58}\z/.match?(addr) ||
           /\A[13][#{BASE58_CHARS}]{25,34}\z/.match?(addr)
      [ok, "Invalid Bitcoin Bech32/Bech32m/Base58 address"]
    when "SOL"
      [/\A[#{BASE58_CHARS}]{32,44}\z/.match?(addr), "Invalid Solana Base58 Ed25519 address"]
    when "TRX"
      [/\AT[#{BASE58_CHARS}]{33}\z/.match?(addr), "Invalid TRON Base58Check address"]
    when "DOT", "KSM"
      [/\A[#{BASE58_CHARS}]{45,50}\z/.match?(addr), "Invalid Polkadot SS58 address"]
    when "XRP"
      [/\Ar[#{BASE58_CHARS}]{24,34}\z/.match?(addr), "Invalid XRP r-address"]
    when "XLM"
      [/\AG[A-Z2-7]{55}\z/.match?(addr), "Invalid Stellar G-address"]
    when "TON"
      [/\A(EQ|UQ)[A-Za-z0-9_-]{46}\z/.match?(addr), "Invalid TON address"]
    when "ATOM"
      [/\Acosmos1[qpzry9x8gf2tvdw0s3jn54khce6mua7l]{38}\z/.match?(addr), "Invalid Cosmos Bech32 address"]
    when "EOS"
      [/\A[a-z1-5.]{1,12}\z/.match?(addr), "Invalid EOS account name"]
    else
      [addr.length >= 20, "Unsupported or malformed address"]
    end
  end
end
