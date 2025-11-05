# User Verification System: Preventing Admin/Hacker Impersonation

## Problem Statement

**Critical Security Requirement**: The platform must cryptographically guarantee that posts attributed to a user were actually created by that user, and not by:
- A malicious administrator
- A hacker who compromised the database
- A compromised server
- Anyone with elevated privileges

Traditional authentication (username/password, sessions) only proves identity at login time. It doesn't prove that a specific piece of content was created by the authenticated user.

---

## Solution: Client-Side Signing with User-Controlled Keys

### Core Principle

**Every post is cryptographically signed with the user's private key, which NEVER leaves the user's device.**

This creates an **immutable proof of authorship** that cannot be forged by anyone who doesn't possess the user's private key — including system administrators.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│ USER'S DEVICE (Browser/Mobile App)                              │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ PRIVATE KEY STORAGE (Client-Side Only)                   │  │
│  │                                                           │  │
│  │  - Ed25519 Private Key (32 bytes)                       │  │
│  │  - Stored in: Browser IndexedDB, Mobile Secure Storage  │  │
│  │  - NEVER transmitted to server                          │  │
│  │  - Protected by device encryption + user password       │  │
│  └──────────────────────────────────────────────────────────┘  │
│                            │                                    │
│                            ▼                                    │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ SIGNING PROCESS (Client-Side JavaScript/Native Code)     │  │
│  │                                                           │  │
│  │  1. User writes post: "We should approve the zoning..."  │  │
│  │  2. Compute SHA-256 hash of post content                │  │
│  │  3. Sign hash with private key → signature (64 bytes)   │  │
│  │  4. Attach signature to post metadata                   │  │
│  └──────────────────────────────────────────────────────────┘  │
│                            │                                    │
└────────────────────────────┼────────────────────────────────────┘
                             │
                             ▼
               ┌─────────────────────────────┐
               │ HTTPS (TLS) CONNECTION      │
               └─────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│ SERVER (API + Database)                                         │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ POST DATA RECEIVED                                       │  │
│  │                                                           │  │
│  │  {                                                       │  │
│  │    "content": "We should approve the zoning...",        │  │
│  │    "author_did": "did:web:ethelo1.demo.ca:alice",      │  │
│  │    "signature": "a8f3e2d1c4b5...",                     │  │
│  │    "verification_method": "#signing-key",              │  │
│  │    "signed_at": "2025-11-05T14:30:00Z"                 │  │
│  │  }                                                       │  │
│  └──────────────────────────────────────────────────────────┘  │
│                            │                                    │
│                            ▼                                    │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ SIGNATURE VERIFICATION (Server-Side)                     │  │
│  │                                                           │  │
│  │  1. Retrieve user's public key from DID document        │  │
│  │  2. Compute SHA-256 hash of received post content       │  │
│  │  3. Verify signature using public key                   │  │
│  │  4. If valid: accept post, log signature               │  │
│  │  5. If invalid: REJECT post, log failed attempt        │  │
│  └──────────────────────────────────────────────────────────┘  │
│                            │                                    │
│                            ▼                                    │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ DATABASE STORAGE                                         │  │
│  │                                                           │  │
│  │  - post_signatures table: signature + verification      │  │
│  │  - at_protocol_posts table: post content               │  │
│  │  - signature_verification_log: audit trail             │  │
│  │                                                           │  │
│  │  ADMINS CANNOT MODIFY SIGNATURES                        │  │
│  │  (Database constraint: immutable after insert)          │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│ PUBLIC VERIFICATION (Anyone Can Verify)                         │
│                                                                  │
│  GET /api/posts/{postId}/verify                                │
│  → Returns: post content + signature + user's public key       │
│  → Client can independently verify signature                   │
│  → No trust in server required                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## Key Management

### 1. Key Generation (On First Use)

**When**: User creates account or first logs in from a device

**Process**:
```javascript
// Client-side code (browser/mobile app)
async function generateUserKeys() {
  // Generate Ed25519 key pair
  const keyPair = await crypto.subtle.generateKey(
    {
      name: "Ed25519",
      namedCurve: "Ed25519"
    },
    true, // extractable (for backup)
    ["sign", "verify"]
  );

  // Store private key in secure storage
  // Browser: IndexedDB (encrypted with user password)
  // Mobile: iOS Keychain / Android Keystore
  await secureStorage.set("signing_private_key", keyPair.privateKey);

  // Send ONLY public key to server
  const publicKeyJwk = await crypto.subtle.exportKey("jwk", keyPair.publicKey);

  await fetch("/api/users/register-signing-key", {
    method: "POST",
    body: JSON.stringify({
      public_key: publicKeyJwk,
      verification_method_type: "Ed25519VerificationKey2020"
    })
  });
}
```

### 2. Private Key Storage

**Client-Side Only** - Private key NEVER transmitted:

| Platform | Storage Mechanism | Protection |
|----------|-------------------|------------|
| Web Browser | IndexedDB | Encrypted with user-derived key (PBKDF2 from password) |
| iOS | Keychain | Hardware-backed encryption (Secure Enclave if available) |
| Android | Keystore | Hardware-backed encryption (TEE/StrongBox) |
| Desktop | OS Keychain | System keychain (Windows Credential Manager, macOS Keychain, Linux Secret Service) |

**Additional Protection**:
- User must enter password/PIN to unlock private key
- Keys encrypted at rest
- Biometric authentication (optional)
- Auto-lock after inactivity

### 3. Public Key Distribution

**Server-Side** - Public keys are stored and distributed:

```sql
-- In users table
public_signing_key TEXT NOT NULL -- Ed25519 public key (base64)

-- In did_verification_methods table
public_key_multibase TEXT NOT NULL -- Multibase-encoded public key
public_key_jwk JSONB -- JWK format for compatibility
```

Public keys are:
- ✅ Included in user's DID document
- ✅ Publicly accessible via DID resolution
- ✅ Cached for performance
- ✅ Versioned (can be rotated)

---

## Signing Process (Detailed)

### Step 1: Create Post (Client-Side)

```javascript
async function createPost(content, groupId) {
  // 1. Get user's private key from secure storage
  const privateKey = await secureStorage.get("signing_private_key");

  // 2. Prepare post payload
  const postPayload = {
    content: content,
    author_did: currentUser.did,
    group_id: groupId,
    created_at: new Date().toISOString(),
    nonce: generateNonce() // Prevents replay attacks
  };

  // 3. Compute canonical hash of post content
  const postHash = await computeCanonicalHash(postPayload);

  // 4. Sign the hash with private key
  const signature = await crypto.subtle.sign(
    "Ed25519",
    privateKey,
    postHash
  );

  // 5. Encode signature as base64
  const signatureB64 = btoa(String.fromCharCode(...new Uint8Array(signature)));

  // 6. Send to server with signature
  const response = await fetch("/api/posts", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      ...postPayload,
      signature: signatureB64,
      verification_method: currentUser.did + "#signing-key"
    })
  });

  return response.json();
}

// Canonical hash computation (critical for verification)
async function computeCanonicalHash(postPayload) {
  // Use canonical JSON to ensure consistent hashing
  const canonical = JSON.stringify(postPayload, Object.keys(postPayload).sort());
  const encoder = new TextEncoder();
  const data = encoder.encode(canonical);
  const hashBuffer = await crypto.subtle.digest("SHA-256", data);
  return new Uint8Array(hashBuffer);
}
```

### Step 2: Verify Signature (Server-Side)

```typescript
// api-server/src/middleware/verify-signature.ts

import { verifySignature } from "../services/crypto/signature-verifier";
import { getUserPublicKey } from "../services/did/did-resolver";

export async function verifyPostSignature(req, res, next) {
  const { content, author_did, signature, verification_method, ...postData } = req.body;

  try {
    // 1. Retrieve user's public key from DID document
    const publicKey = await getUserPublicKey(author_did, verification_method);

    if (!publicKey) {
      return res.status(403).json({
        error: "Invalid verification method",
        message: "Could not resolve public key for this DID"
      });
    }

    // 2. Reconstruct canonical hash (same as client)
    const postPayload = { content, author_did, ...postData };
    const postHash = computeCanonicalHash(postPayload);

    // 3. Verify signature using public key
    const isValid = await verifySignature(
      postHash,
      Buffer.from(signature, "base64"),
      publicKey
    );

    if (!isValid) {
      // Log failed verification attempt
      await logFailedVerification({
        author_did,
        content_hash: postHash.toString("hex"),
        signature,
        ip: req.ip,
        reason: "Invalid signature"
      });

      return res.status(403).json({
        error: "Invalid signature",
        message: "Post signature verification failed. The post may have been tampered with."
      });
    }

    // 4. Signature is valid - store in database
    await storeVerifiedPost({
      ...postPayload,
      signature,
      verified: true,
      verified_at: new Date()
    });

    // 5. Continue to post creation
    req.verifiedPost = postPayload;
    next();

  } catch (error) {
    console.error("Signature verification error:", error);
    return res.status(500).json({
      error: "Verification failed",
      message: "Could not verify post signature"
    });
  }
}
```

### Step 3: Store Signature (Database)

```typescript
// api-server/src/services/posts/post-service.ts

export async function createVerifiedPost(postData, signature) {
  const db = getDatabase();

  // Begin transaction
  await db.transaction(async (trx) => {
    // 1. Create post record
    const [post] = await trx("at_protocol_posts")
      .insert({
        id: uuid(),
        group_id: postData.group_id,
        user_id: postData.user_id,
        post_text: postData.content,
        post_record: postData,
        record_uri: generateRecordUri(postData),
        record_cid: await computeCID(postData),
        published_at: new Date()
      })
      .returning("*");

    // 2. Store signature (IMMUTABLE after insert)
    const contentHash = await computeCanonicalHash(postData);

    await trx("post_signatures")
      .insert({
        id: uuid(),
        post_type: "at_protocol",
        post_id: post.id,
        post_content_hash: contentHash.toString("hex"),
        signer_user_id: postData.user_id,
        signer_did: postData.author_did,
        verification_method_id: postData.verification_method,
        signature: signature,
        signature_algorithm: "Ed25519",
        verified: true,
        verified_at: new Date(),
        signed_at: postData.created_at
      });

    // 3. Log verification success
    await trx("signature_verification_log")
      .insert({
        post_signature_id: signature.id,
        verified_by: "system",
        verification_success: true,
        verified_at: new Date()
      });
  });
}
```

---

## Protection Mechanisms

### 1. Preventing Admin Impersonation

**Scenario**: Malicious admin tries to create a post as another user

**Protection**:
```
❌ Admin creates post: "I support the corrupt policy"
   - Signed with: admin's private key
   - Attributed to: victim's DID

✅ Verification fails because:
   - Post signature was created with admin's key
   - Victim's public key cannot verify the signature
   - POST REJECTED
```

**Code Check**:
```typescript
// Server ALWAYS verifies signature against claimed author
const claimedAuthor = postData.author_did;
const publicKey = await getUserPublicKey(claimedAuthor);

// This will fail if signature wasn't created by claimedAuthor's private key
const isValid = await verifySignature(postHash, signature, publicKey);
```

### 2. Preventing Database Tampering

**Scenario**: Attacker gains database access and modifies a post

**Protection**:
```
Original post:
- Content: "I oppose the policy"
- Signature: validSignature123

❌ Attacker modifies post:
- Content: "I support the policy" (CHANGED)
- Signature: validSignature123 (same)

✅ Verification fails because:
   - Content hash changed
   - Signature no longer matches the hash
   - TAMPERING DETECTED
```

**Additional Protection**:
```sql
-- Database constraint: post_signatures is append-only
CREATE TRIGGER prevent_signature_update
BEFORE UPDATE ON post_signatures
FOR EACH ROW
EXECUTE FUNCTION reject_update();

CREATE FUNCTION reject_update() RETURNS TRIGGER AS $$
BEGIN
  RAISE EXCEPTION 'Signatures are immutable and cannot be updated';
END;
$$ LANGUAGE plpgsql;
```

### 3. Preventing Signature Replay Attacks

**Scenario**: Attacker copies a valid signature and tries to reuse it

**Protection**:
```typescript
// Post payload includes nonce and timestamp
const postPayload = {
  content: "...",
  author_did: "...",
  created_at: "2025-11-05T14:30:00Z",
  nonce: "abc123-unique-value" // Random, used once
};

// Server checks:
1. Timestamp is recent (within 5 minutes)
2. Nonce has never been seen before
3. Signature matches this specific payload (including nonce)
```

**Database Check**:
```sql
-- Nonce tracking to prevent replay
CREATE TABLE signature_nonces (
    nonce VARCHAR(255) PRIMARY KEY,
    used_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_nonces_time ON signature_nonces(used_at);

-- Clean up old nonces (older than 1 hour)
DELETE FROM signature_nonces WHERE used_at < NOW() - INTERVAL '1 hour';
```

### 4. Key Rotation & Compromise Recovery

**If Private Key is Compromised**:

```typescript
// User-initiated key rotation
async function rotateSigningKey() {
  // 1. Generate new key pair
  const newKeyPair = await generateUserKeys();

  // 2. Sign key rotation request with OLD key (proves identity)
  const rotationRequest = {
    old_verification_method: currentUser.did + "#signing-key",
    new_public_key: newKeyPair.publicKey,
    rotation_reason: "key_compromised",
    timestamp: new Date().toISOString()
  };

  const rotationSignature = await signWithOldKey(rotationRequest);

  // 3. Send to server
  await fetch("/api/users/rotate-key", {
    method: "POST",
    body: JSON.stringify({
      ...rotationRequest,
      signature: rotationSignature
    })
  });

  // 4. Server verifies with OLD key, then updates to NEW key
  // 5. Old key is revoked in DID document
  // 6. All future posts must use new key
}
```

**Server-Side Key Rotation**:
```sql
-- Revoke old key
UPDATE did_verification_methods
SET status = 'revoked',
    revoked_at = NOW()
WHERE user_id = $1
  AND method_id = $2;

-- Add new key
INSERT INTO did_verification_methods (...);

-- Update DID document
UPDATE did_documents
SET document = updated_document,
    version = version + 1,
    updated_at = NOW()
WHERE user_id = $1;

-- Log key rotation
INSERT INTO user_key_audit (
  user_id, key_type, old_public_key, new_public_key,
  change_reason, verified_by_email
) VALUES (...);
```

---

## Public Verification

**Anyone can verify a post's authenticity without trusting the server:**

```javascript
// Public verification endpoint
GET /api/posts/{postId}/verify-signature

Response:
{
  "post_id": "uuid",
  "content": "We should approve the zoning...",
  "author_did": "did:web:ethelo1.demo.ca:alice",
  "signature": "a8f3e2d1c4b5...",
  "verification_method": "did:web:ethelo1.demo.ca:alice#signing-key",
  "signed_at": "2025-11-05T14:30:00Z",
  "verification_status": {
    "verified": true,
    "verified_at": "2025-11-05T14:30:02Z",
    "public_key": "z6Mk..." // User's public key
  }
}

// Third-party verification (no server trust required)
async function verifyPostIndependently(postData) {
  // 1. Resolve DID to get public key (via DID resolver, not our server)
  const didDocument = await resolveDID(postData.author_did);
  const publicKey = extractPublicKey(didDocument, postData.verification_method);

  // 2. Compute content hash (same canonical method)
  const contentHash = await computeCanonicalHash({
    content: postData.content,
    author_did: postData.author_did,
    created_at: postData.signed_at
  });

  // 3. Verify signature with public key
  const isValid = await crypto.subtle.verify(
    "Ed25519",
    publicKey,
    base64ToBuffer(postData.signature),
    contentHash
  );

  return isValid; // true = authentic, false = forged
}
```

---

## Audit Trail

**Every signature verification is logged for compliance:**

```sql
-- Complete audit trail
SELECT
  svl.verified_at,
  svl.verification_success,
  svl.verified_by,
  ps.signer_did,
  ps.post_content_hash,
  ps.signature,
  app.post_text,
  u.display_name as author_name
FROM signature_verification_log svl
JOIN post_signatures ps ON svl.post_signature_id = ps.id
JOIN at_protocol_posts app ON ps.post_id = app.id
JOIN users u ON ps.signer_user_id = u.id
WHERE ps.signer_user_id = $1
ORDER BY svl.verified_at DESC;
```

**Compliance Reports**:
- ✅ Who created each post (cryptographically proven)
- ✅ When each post was signed
- ✅ All verification attempts (success and failure)
- ✅ Key rotation history
- ✅ Immutable audit trail (append-only log)

---

## Security Guarantees

| Threat | Protection | Enforcement |
|--------|-----------|-------------|
| **Admin creates fake post as user** | Signature verification fails (wrong private key) | Cryptographic (Ed25519) |
| **Hacker modifies post content** | Content hash changes, signature invalid | Cryptographic (SHA-256 + Ed25519) |
| **Database admin changes signature** | Database trigger prevents updates | Database constraint (immutable) |
| **Replay attack (reuse old signature)** | Nonce + timestamp check | Application logic + database uniqueness |
| **Stolen session token** | Session allows login but not signing posts | Private key never leaves device |
| **Compromised server** | Server cannot forge signatures (no private keys) | Architecture (client-side signing) |
| **Man-in-the-middle attack** | TLS + signature verification | TLS 1.3 + Ed25519 |

---

## Implementation Checklist

### Backend (API Server)
- [x] Database schema: `post_signatures` table
- [x] Database schema: `signature_verification_log` table
- [x] Database trigger: Prevent signature updates
- [ ] Middleware: `verify-signature.ts`
- [ ] Service: `crypto/signature-verifier.ts`
- [ ] Service: `did/did-resolver.ts`
- [ ] API endpoint: `POST /api/posts` (with signature verification)
- [ ] API endpoint: `GET /api/posts/:id/verify-signature`
- [ ] Nonce tracking (prevent replay attacks)

### Frontend (Client)
- [ ] Key generation on account creation
- [ ] Secure key storage (IndexedDB + encryption)
- [ ] Post signing function
- [ ] Canonical hash computation
- [ ] Key rotation UI
- [ ] Public verification tool (independent verification)

### AT Protocol Bridge
- [x] DID document generation (with signing keys)
- [x] DID resolution (retrieve public keys)
- [ ] Signature verification for AT Protocol posts
- [ ] Relay submission (with signatures)

### Testing
- [ ] Unit tests: Signature generation
- [ ] Unit tests: Signature verification
- [ ] Integration test: Admin cannot forge signature
- [ ] Integration test: Modified content fails verification
- [ ] Integration test: Replay attack prevention
- [ ] E2E test: Full post creation and verification flow

### Documentation
- [x] User verification architecture (this document)
- [ ] Client integration guide
- [ ] API documentation (signature endpoints)
- [ ] Security audit report

---

## References

- **Ed25519**: [RFC 8032](https://tools.ietf.org/html/rfc8032)
- **DID Specification**: [W3C DID Core](https://www.w3.org/TR/did-core/)
- **AT Protocol**: [atproto.com](https://atproto.com/)
- **Web Crypto API**: [MDN Web Crypto](https://developer.mozilla.org/en-US/docs/Web/API/Web_Crypto_API)

---

## Summary

**The user verification system ensures that only the actual user can create posts attributed to them, using cryptographic signatures that cannot be forged by administrators, hackers, or anyone who doesn't possess the user's private key.**

**Key Points**:
1. ✅ Private keys NEVER leave the user's device
2. ✅ Every post is signed with user's private key
3. ✅ Server verifies signatures using public keys
4. ✅ Signatures are immutable (cannot be modified)
5. ✅ Anyone can independently verify authenticity
6. ✅ Complete audit trail for compliance
