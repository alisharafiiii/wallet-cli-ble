# wallet-cli over bluetooth 🔐

get ledger's agent-kit cli ([@ledgerhq/wallet-cli](https://www.npmjs.com/package/@ledgerhq/wallet-cli)) talking to your ledger over **bluetooth** instead of usb-c, and unlock the **base** network for sends — before either ships officially.

```
$ wallet-cli devices
✔ Scan complete
Ledger Nano   ble   7c2e91b4…   apexp

$ wallet-cli send base-1 --to 0x… --amount '1 USDC' --device 7c2e91
⧖ Review on device. Approve or reject.        ← appears on the ledger, wirelessly
```

## ⚠️ disclaimer

this is **not a ledger feature**. nothing here is tested, endorsed, or approved by the ledger team. it builds unmerged pull-request code and applies local patches — for educational purposes only. every transaction still requires physical approval on the device (that part never changes), but do NOT point experimental signer builds at a wallet holding meaningful funds.

## what's happening

1. **BLE transport exists but isn't released.** it lives in two open PRs on [ledger-live](https://github.com/LedgerHQ/ledger-live): [#18437](https://github.com/LedgerHQ/ledger-live/pull/18437) (noble-backed node BLE transport) and [#18442](https://github.com/LedgerHQ/ledger-live/pull/18442) (`devices` command + `--device` selection). the npm release is usb-only.
2. **the build needs bun.** wallet-cli compiles with `bunli build` into a standalone binary (`dist/<platform>/cli`, ~100mb, no runtime deps).
3. **the npm launcher can't find local builds.** the `bin/wallet-cli` stub resolves `@ledgerhq/wallet-cli-<platform>` packages that only exist for published releases → replace it with `patches/bin-wallet-cli-local-launcher.mjs`, which execs your local `dist` binary.
4. **base isn't whitelisted.** the cli hard-codes `["bitcoin", "ethereum", "solana"]` even though the evm coin module is bundled. `patches/base-currency.patch` adds `"base"` — one line.

## quick start

```bash
# prereqs: git, node >= 20, bun (curl -fsSL https://bun.sh/install | bash)
bash build-wallet-cli-ble.sh          # clone → PR branch → filtered install → build → npm link

# apply the two patches (the script prints their locations):
#   cp patches/bin-wallet-cli-local-launcher.mjs  <repo>/apps/wallet-cli/bin/wallet-cli
#   git apply patches/base-currency.patch          (then rebuild: pnpm run build)

wallet-cli devices                                  # scan usb + BLE
wallet-cli account discover base --device <id>      # approve on device
wallet-cli send base-1 --to 0x… --amount '1 USDC' --dry-run --device <id>
```

## notes from the field

- **requires a bluetooth-capable ledger:** nano gen5, nano x, stax, or flex. nano s / s plus have no radio.
- **pin your device by its stable BLE id** (`--device <id>` or `WALLET_CLI_DEVICE`). scans see every ledger in radio range — including your neighbors'. pairing + physical approval protect everyone, but "first device found" is not a selection strategy.
- BLE is opt-in by design: `noble` is an optionalDependency. if it's missing, the cli tells you.
- when the PRs merge, all of this becomes `npm update -g @ledgerhq/wallet-cli` and you can delete this repo.

## license

MIT. not affiliated with ledger. educational use only.
