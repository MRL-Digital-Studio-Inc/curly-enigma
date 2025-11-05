/**
 * Signature Service - Cryptographic Signing and Verification
 *
 * Provides functions for signing content and verifying signatures
 * to prevent admin/hacker impersonation.
 *
 * KEY PRINCIPLE: Private keys NEVER leave the user's device.
 * This service only handles signature VERIFICATION on the server side.
 */

import * as ed25519 from '@noble/ed25519';
import { sha256 } from '@noble/hashes/sha256';
import { resolveDID, extractPublicKey } from '../did/did-service';

interface SignaturePayload {
  content: string;
  author_did: string;
  created_at: string;
  nonce: string;
  [key: string]: any;
}

interface VerificationResult {
  valid: boolean;
  error?: string;
  verifiedAt: Date;
  publicKey?: string;
}

/**
 * Compute canonical hash of content
 *
 * CRITICAL: This must produce the same hash on client and server
 * for signature verification to work.
 */
export function computeCanonicalHash(payload: SignaturePayload): Uint8Array {
  // Sort keys alphabetically for canonical representation
  const sortedKeys = Object.keys(payload).sort();

  // Build canonical JSON string
  const canonical: Record<string, any> = {};
  sortedKeys.forEach((key) => {
    canonical[key] = payload[key];
  });

  // Convert to JSON and hash
  const jsonString = JSON.stringify(canonical);
  const messageBytes = new TextEncoder().encode(jsonString);

  return sha256(messageBytes);
}

/**
 * Verify signature on server side
 *
 * This is the core security function that prevents impersonation.
 * It verifies that the signature was created by the claimed author's private key.
 */
export async function verifySignature(
  payload: SignaturePayload,
  signatureBase64: string,
  verificationMethodId: string
): Promise<VerificationResult> {
  try {
    // 1. Resolve the author's DID document to get public key
    const didDocument = await resolveDID(payload.author_did);

    if (!didDocument) {
      return {
        valid: false,
        error: 'Could not resolve DID document',
        verifiedAt: new Date()
      };
    }

    // 2. Extract public key from DID document
    const publicKey = extractPublicKey(didDocument, verificationMethodId);

    if (!publicKey) {
      return {
        valid: false,
        error: 'Public key not found in DID document',
        verifiedAt: new Date()
      };
    }

    // 3. Compute canonical hash of payload (same as client did)
    const contentHash = computeCanonicalHash(payload);

    // 4. Decode signature from base64
    const signatureBytes = Buffer.from(signatureBase64, 'base64');

    // 5. Verify signature using Ed25519
    const isValid = await ed25519.verify(signatureBytes, contentHash, publicKey);

    if (!isValid) {
      return {
        valid: false,
        error: 'Signature verification failed',
        verifiedAt: new Date()
      };
    }

    // 6. Success - signature is valid
    return {
      valid: true,
      verifiedAt: new Date(),
      publicKey: Buffer.from(publicKey).toString('base64')
    };
  } catch (error) {
    console.error('Signature verification error:', error);
    return {
      valid: false,
      error: error instanceof Error ? error.message : 'Unknown verification error',
      verifiedAt: new Date()
    };
  }
}

/**
 * Verify signature with cached public key (faster)
 *
 * Use this when you already have the public key and don't need to resolve DID
 */
export async function verifySignatureWithPublicKey(
  payload: SignaturePayload,
  signatureBase64: string,
  publicKeyBase64: string
): Promise<VerificationResult> {
  try {
    // 1. Decode public key
    const publicKey = Buffer.from(publicKeyBase64, 'base64');

    // 2. Compute canonical hash
    const contentHash = computeCanonicalHash(payload);

    // 3. Decode signature
    const signatureBytes = Buffer.from(signatureBase64, 'base64');

    // 4. Verify signature
    const isValid = await ed25519.verify(signatureBytes, contentHash, publicKey);

    return {
      valid: isValid,
      error: isValid ? undefined : 'Signature verification failed',
      verifiedAt: new Date(),
      publicKey: publicKeyBase64
    };
  } catch (error) {
    console.error('Signature verification error:', error);
    return {
      valid: false,
      error: error instanceof Error ? error.message : 'Unknown verification error',
      verifiedAt: new Date()
    };
  }
}

/**
 * Validate signature format and basic checks
 *
 * Run this BEFORE cryptographic verification to catch obvious errors
 */
export function validateSignatureFormat(
  payload: SignaturePayload,
  signatureBase64: string
): { valid: boolean; error?: string } {
  // Check required fields
  if (!payload.content) {
    return { valid: false, error: 'Missing content field' };
  }

  if (!payload.author_did) {
    return { valid: false, error: 'Missing author_did field' };
  }

  if (!payload.created_at) {
    return { valid: false, error: 'Missing created_at field' };
  }

  if (!payload.nonce) {
    return { valid: false, error: 'Missing nonce field' };
  }

  // Check DID format
  if (!payload.author_did.startsWith('did:')) {
    return { valid: false, error: 'Invalid DID format' };
  }

  // Check timestamp is recent (within 5 minutes)
  const createdAt = new Date(payload.created_at);
  const now = new Date();
  const ageMinutes = (now.getTime() - createdAt.getTime()) / 1000 / 60;

  if (ageMinutes > 5) {
    return { valid: false, error: 'Signature is too old (timestamp > 5 minutes)' };
  }

  if (ageMinutes < -1) {
    return { valid: false, error: 'Signature timestamp is in the future' };
  }

  // Check signature is base64
  if (!signatureBase64 || !/^[A-Za-z0-9+/=]+$/.test(signatureBase64)) {
    return { valid: false, error: 'Invalid signature format (must be base64)' };
  }

  // Check signature length (Ed25519 signatures are 64 bytes = 88 base64 chars)
  const decodedLength = Buffer.from(signatureBase64, 'base64').length;
  if (decodedLength !== 64) {
    return {
      valid: false,
      error: `Invalid signature length: expected 64 bytes, got ${decodedLength}`
    };
  }

  return { valid: true };
}

/**
 * Generate a nonce for signature creation (client-side helper)
 *
 * Nonces prevent replay attacks by ensuring each signature is unique
 */
export function generateNonce(): string {
  // Generate 16 random bytes and encode as base64
  const bytes = new Uint8Array(16);
  crypto.getRandomValues(bytes);
  return Buffer.from(bytes).toString('base64');
}

/**
 * Check if nonce has been used before (replay attack prevention)
 *
 * This should query the database to check if the nonce exists
 */
export async function checkNonceUsed(
  nonce: string,
  db: any // Database connection
): Promise<boolean> {
  try {
    const result = await db('signature_nonces')
      .where({ nonce })
      .first();

    return !!result;
  } catch (error) {
    console.error('Nonce check error:', error);
    // If we can't check, assume it's used to be safe
    return true;
  }
}

/**
 * Mark nonce as used
 */
export async function markNonceUsed(
  nonce: string,
  db: any // Database connection
): Promise<void> {
  try {
    await db('signature_nonces').insert({
      nonce,
      used_at: new Date()
    });
  } catch (error) {
    // Ignore duplicate key errors (nonce already used)
    if ((error as any).code !== '23505') {
      console.error('Error marking nonce as used:', error);
    }
  }
}

/**
 * Complete signature verification pipeline
 *
 * This combines all checks: format, nonce, and cryptographic verification
 */
export async function verifySignatureComplete(
  payload: SignaturePayload,
  signatureBase64: string,
  verificationMethodId: string,
  db: any // Database connection
): Promise<VerificationResult> {
  // 1. Validate format
  const formatCheck = validateSignatureFormat(payload, signatureBase64);
  if (!formatCheck.valid) {
    return {
      valid: false,
      error: formatCheck.error,
      verifiedAt: new Date()
    };
  }

  // 2. Check nonce (replay attack prevention)
  const nonceUsed = await checkNonceUsed(payload.nonce, db);
  if (nonceUsed) {
    return {
      valid: false,
      error: 'Nonce has already been used (possible replay attack)',
      verifiedAt: new Date()
    };
  }

  // 3. Verify cryptographic signature
  const verificationResult = await verifySignature(
    payload,
    signatureBase64,
    verificationMethodId
  );

  // 4. If valid, mark nonce as used
  if (verificationResult.valid) {
    await markNonceUsed(payload.nonce, db);
  }

  return verificationResult;
}

/**
 * Client-side helper: Create signature (for reference/testing only)
 *
 * NOTE: In production, this MUST run on the client device, not the server.
 * The private key must never be transmitted to or stored on the server.
 */
export async function createSignature(
  payload: SignaturePayload,
  privateKey: Uint8Array
): Promise<string> {
  // Compute canonical hash
  const contentHash = computeCanonicalHash(payload);

  // Sign with private key
  const signature = await ed25519.sign(contentHash, privateKey);

  // Return base64-encoded signature
  return Buffer.from(signature).toString('base64');
}

/**
 * Batch verify multiple signatures (for efficiency)
 */
export async function verifySignatureBatch(
  items: Array<{
    payload: SignaturePayload;
    signature: string;
    verificationMethodId: string;
  }>,
  db: any
): Promise<VerificationResult[]> {
  const results = await Promise.all(
    items.map((item) =>
      verifySignatureComplete(item.payload, item.signature, item.verificationMethodId, db)
    )
  );

  return results;
}

export default {
  computeCanonicalHash,
  verifySignature,
  verifySignatureWithPublicKey,
  validateSignatureFormat,
  generateNonce,
  checkNonceUsed,
  markNonceUsed,
  verifySignatureComplete,
  createSignature,
  verifySignatureBatch
};
