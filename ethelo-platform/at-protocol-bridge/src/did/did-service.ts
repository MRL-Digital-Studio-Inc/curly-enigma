/**
 * DID Service - DID Generation and Management
 *
 * Handles creation, resolution, and management of DID documents
 * for user identity in the AT Protocol network.
 */

import * as ed25519 from '@noble/ed25519';
import { sha256 } from '@noble/hashes/sha256';
import { base58btc } from 'multiformats/bases/base58';

interface DIDDocument {
  '@context': string[];
  id: string;
  verificationMethod: VerificationMethod[];
  authentication: string[];
  assertionMethod?: string[];
  service?: Service[];
}

interface VerificationMethod {
  id: string;
  type: string;
  controller: string;
  publicKeyMultibase: string;
}

interface Service {
  id: string;
  type: string;
  serviceEndpoint: string;
}

interface CreateDIDOptions {
  username: string;
  groupDomain: string;
  publicKey: Uint8Array;
  matrixHomeserver: string;
}

/**
 * Generate a DID (Decentralized Identifier) for a user
 *
 * Format: did:web:{groupDomain}:{username}
 * Example: did:web:ethelo1.demo.ca:alice
 */
export function generateDID(username: string, groupDomain: string): string {
  // Validate username (alphanumeric + underscore + hyphen)
  if (!/^[a-z0-9_-]+$/i.test(username)) {
    throw new Error('Invalid username: must be alphanumeric with underscores and hyphens');
  }

  // Validate domain
  if (!/^[a-z0-9.-]+\.[a-z]{2,}$/i.test(groupDomain)) {
    throw new Error('Invalid domain format');
  }

  return `did:web:${groupDomain}:${username}`;
}

/**
 * Create a complete DID document for a user
 *
 * The DID document contains:
 * - User's public signing key
 * - Verification methods
 * - Service endpoints (Matrix homeserver)
 */
export async function createDIDDocument(options: CreateDIDOptions): Promise<DIDDocument> {
  const { username, groupDomain, publicKey, matrixHomeserver } = options;

  // Generate DID
  const did = generateDID(username, groupDomain);

  // Encode public key in multibase format (base58-btc)
  // Multibase format: z = base58-btc prefix
  const publicKeyMultibase = 'z' + base58btc.encode(publicKey).toString();

  // Verification method ID (fragment identifier)
  const verificationMethodId = `${did}#signing-key`;

  const didDocument: DIDDocument = {
    '@context': [
      'https://www.w3.org/ns/did/v1',
      'https://w3id.org/security/suites/ed25519-2020/v1'
    ],
    id: did,
    verificationMethod: [
      {
        id: verificationMethodId,
        type: 'Ed25519VerificationKey2020',
        controller: did,
        publicKeyMultibase
      }
    ],
    authentication: [verificationMethodId],
    assertionMethod: [verificationMethodId],
    service: [
      {
        id: `${did}#matrix`,
        type: 'MatrixHomeserver',
        serviceEndpoint: matrixHomeserver
      }
    ]
  };

  return didDocument;
}

/**
 * Resolve a DID to retrieve its DID document
 *
 * For did:web, this fetches the document from:
 * https://{domain}/.well-known/did.json (for root domain)
 * https://{domain}/{path}/did.json (for path-based DIDs)
 */
export async function resolveDID(did: string): Promise<DIDDocument | null> {
  // Parse did:web format
  if (!did.startsWith('did:web:')) {
    throw new Error('Only did:web method is supported');
  }

  // Extract domain and path from DID
  // Example: did:web:ethelo1.demo.ca:alice
  // → https://ethelo1.demo.ca/alice/did.json
  const parts = did.replace('did:web:', '').split(':');
  const domain = parts[0];
  const path = parts.slice(1).join('/');

  // Construct URL
  const url = path
    ? `https://${domain}/${path}/did.json`
    : `https://${domain}/.well-known/did.json`;

  try {
    const response = await fetch(url);

    if (!response.ok) {
      console.error(`DID resolution failed for ${did}: ${response.status}`);
      return null;
    }

    const didDocument = await response.json();

    // Basic validation
    if (didDocument.id !== did) {
      console.error(`DID mismatch: expected ${did}, got ${didDocument.id}`);
      return null;
    }

    return didDocument;
  } catch (error) {
    console.error(`Error resolving DID ${did}:`, error);
    return null;
  }
}

/**
 * Extract public key from DID document for signature verification
 */
export function extractPublicKey(
  didDocument: DIDDocument,
  verificationMethodId: string
): Uint8Array | null {
  // Find the verification method
  const method = didDocument.verificationMethod.find(
    (vm) => vm.id === verificationMethodId || vm.id === `${didDocument.id}${verificationMethodId}`
  );

  if (!method) {
    console.error(`Verification method ${verificationMethodId} not found in DID document`);
    return null;
  }

  // Decode multibase public key
  if (method.publicKeyMultibase) {
    // Remove multibase prefix (z = base58-btc)
    const base58Key = method.publicKeyMultibase.slice(1);
    return base58btc.decode(base58Key);
  }

  console.error('No public key found in verification method');
  return null;
}

/**
 * Update DID document (for key rotation, service changes, etc.)
 */
export async function updateDIDDocument(
  existingDocument: DIDDocument,
  updates: Partial<DIDDocument>
): Promise<DIDDocument> {
  const updatedDocument: DIDDocument = {
    ...existingDocument,
    ...updates,
    // Preserve critical fields
    id: existingDocument.id,
    '@context': updates['@context'] || existingDocument['@context']
  };

  return updatedDocument;
}

/**
 * Revoke a verification method (for key compromise)
 */
export function revokeVerificationMethod(
  didDocument: DIDDocument,
  verificationMethodId: string
): DIDDocument {
  return {
    ...didDocument,
    verificationMethod: didDocument.verificationMethod.filter(
      (vm) => vm.id !== verificationMethodId
    ),
    authentication: didDocument.authentication.filter(
      (auth) => auth !== verificationMethodId
    ),
    assertionMethod: didDocument.assertionMethod?.filter(
      (assert) => assert !== verificationMethodId
    )
  };
}

/**
 * Validate DID format
 */
export function validateDID(did: string): boolean {
  // Basic did:web format validation
  // Format: did:web:{domain}[:{path}]*
  const didRegex = /^did:web:[a-z0-9.-]+(:[a-z0-9_-]+)*$/i;
  return didRegex.test(did);
}

/**
 * Generate DID resolution URL
 */
export function didToUrl(did: string): string {
  if (!did.startsWith('did:web:')) {
    throw new Error('Only did:web method is supported');
  }

  const parts = did.replace('did:web:', '').split(':');
  const domain = parts[0];
  const path = parts.slice(1).join('/');

  return path
    ? `https://${domain}/${path}/did.json`
    : `https://${domain}/.well-known/did.json`;
}

/**
 * Verify DID ownership by checking signature
 *
 * Used during key rotation to prove that the user still controls the old key
 */
export async function verifyDIDOwnership(
  did: string,
  challenge: string,
  signature: Uint8Array,
  publicKey: Uint8Array
): Promise<boolean> {
  try {
    const messageHash = sha256(new TextEncoder().encode(challenge));
    return await ed25519.verify(signature, messageHash, publicKey);
  } catch (error) {
    console.error('DID ownership verification failed:', error);
    return false;
  }
}

export default {
  generateDID,
  createDIDDocument,
  resolveDID,
  extractPublicKey,
  updateDIDDocument,
  revokeVerificationMethod,
  validateDID,
  didToUrl,
  verifyDIDOwnership
};
