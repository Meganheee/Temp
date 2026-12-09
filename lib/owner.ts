import type { VerifiedIdentity } from "../cursor/identity";

export function ownerKey(identity: VerifiedIdentity): string {
  return `${identity.stage}:${identity.sub}`;
}
