// Checks the installer's update signature against the key built into the app
// and writes latest.json, the manifest the in-app updater reads.
//   node scripts/manifest.mjs <version> <installer> <output folder>
import { createHash, createPublicKey, verify } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";
import { basename, join } from "node:path";

const [version, installer, out] = process.argv.slice(2);
const app = JSON.parse(readFileSync(join(import.meta.dirname, "../resources/app.json"), "utf8"));
if (app.version !== version) throw Error(`resources/app.json is ${app.version}, not ${version}`);
const signature = readFileSync(`${installer}.sig`, "utf8").trim();
const lines = (text) => Buffer.from(text, "base64").toString("utf8").split("\n");
const pk = Buffer.from(lines(app.updater.pubkey)[1], "base64");
const [, sigLine, commentLine, globalLine] = lines(signature);
const sig = Buffer.from(sigLine, "base64");
const comment = commentLine.replace(/^trusted comment: /, "").trimEnd();
const key = createPublicKey({ key: { kty: "OKP", crv: "Ed25519", x: pk.subarray(10).toString("base64url") }, format: "jwk" });
const data = readFileSync(installer);
const message = sig.subarray(0, 2).toString() === "ED" ? createHash("blake2b512").update(data).digest() : data;
if (!sig.subarray(2, 10).equals(pk.subarray(2, 10))) throw Error("signed with another key");
if (!verify(null, message, key, sig.subarray(10))) throw Error("signature does not match the installer");
if (!verify(null, Buffer.concat([sig.subarray(10), Buffer.from(comment)]), key, Buffer.from(globalLine, "base64")))
  throw Error("trusted comment does not verify");
if (!comment.split("\t").includes(`version:${version}`)) throw Error(`signed for ${comment}`);

const asset = { signature, url: `${app.homepage}/releases/download/v${version}/${basename(installer)}` };
const manifest = JSON.stringify(
  { version, pub_date: new Date().toISOString(), platforms: { "windows-x86_64-nsis": asset, "windows-x86_64": asset } }, null, 2);
for (const name of ["latest.json", "beta.json"]) writeFileSync(join(out, name), manifest);
console.log(`signature verified, manifest written for ${version}`);
