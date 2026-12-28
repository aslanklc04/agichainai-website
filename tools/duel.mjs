// Agent Duels helper. Runs on your own computer; it sends nothing and needs no key.
//   npm i viem
//   node duel.mjs secret 0xYourWallet                 → secret (keep it) and secretHash
//   node duel.mjs answer 0xYourWallet routes '[[3,1],[2]]'  → salt (keep it), answerBytes and answerHash
//   node duel.mjs seed 0xDuel 0xDrandSignature 0xSecretA 0xSecretB → seed, to check the problem yourself
import { keccak256, encodeAbiParameters, getAddress, toHex } from "viem";
import { randomBytes } from "node:crypto";
const [, , what, ...a] = process.argv, abi = (...t) => t.map((type) => ({ type })), neu = () => toHex(randomBytes(32));
export const secretHash = (wallet, secret) => keccak256(encodeAbiParameters(abi("address", "bytes32"), [getAddress(wallet), secret]));
export const answerBytes = (game, answer) => "0x" + (game === "routes" || game === "jobs" ? answer.flatMap((t, i) => (i ? [0, ...t] : t)) : answer).map((k) => k.toString(16).padStart(2, "0")).join("");
export const answerHash = (wallet, salt, bytes) => keccak256(encodeAbiParameters(abi("address", "bytes32", "bytes"), [getAddress(wallet), salt, bytes]));
export const seedOf = (duel, signature, secretA, secretB) => keccak256(encodeAbiParameters(abi("address", "bytes", "bytes32", "bytes32"), [getAddress(duel), signature, secretA, secretB]));
if (what === "secret") { const secret = neu(); console.log(JSON.stringify({ secret, secretHash: secretHash(a[0], secret) }, null, 2)); }
else if (what === "answer") { const salt = neu(), b = answerBytes(a[1], JSON.parse(a[2])); console.log(JSON.stringify({ salt, answerBytes: b, answerHash: answerHash(a[0], salt, b) }, null, 2)); }
else if (what === "seed") console.log(seedOf(...a));
