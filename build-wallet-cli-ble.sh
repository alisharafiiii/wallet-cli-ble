#!/bin/bash
# build ledger wallet-cli WITH the unreleased BLE transport
# ⚠️ NOT a ledger feature — unmerged PR code, educational use only.
# (open PRs LedgerHQ/ledger-live #18437 BLE + #18442 device discovery — #18442 contains both commits)
# usage: bash ~/signal-deck/build-wallet-cli-ble.sh     (takes ~10-20 min first run)
set -e

DIR="$HOME/ledger-live-ble"
PKG="@ledgerhq/wallet-cli"

echo "== 1/5 clone (shallow) =="
if [ ! -d "$DIR/.git" ]; then
  git clone --depth 1 https://github.com/LedgerHQ/ledger-live.git "$DIR"
fi
cd "$DIR"

echo "== 2/5 fetch PR branch =="
git fetch --depth 1 origin pull/18442/head:wallet-cli-ble || git fetch origin pull/18442/head:wallet-cli-ble
git checkout wallet-cli-ble

echo "== 3/5 install (filtered — wallet-cli + its deps only) =="
corepack enable 2>/dev/null || npm i -g pnpm
pnpm install --filter "${PKG}..." --filter "ledger-live" || pnpm install

echo "== 4/5 build =="
pnpm turbo run build --filter "${PKG}..." \
  || pnpm --filter "${PKG}..." run build \
  || (cd apps/wallet-cli && pnpm run build)

echo "== 5/5 link over the npm 1.0.2 =="
cd "$DIR/apps/wallet-cli"
npm link
echo
echo "done. sanity checks:"
wallet-cli --version || true
echo
echo "now put the gen5 near the mac, bluetooth ON, unlocked, then:"
echo "  wallet-cli devices"
echo "  WALLET_CLI_TRANSPORT=ble wallet-cli account discover ethereum"
