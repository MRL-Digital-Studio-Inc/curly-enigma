/**
 * Signature Verification Middleware
 *
 * Express middleware that verifies cryptographic signatures on posts
 * to prevent admin/hacker impersonation.
 *
 * Usage:
 *   app.post('/api/posts', verifyPostSignature, createPostHandler);
 */

import { Request, Response, NextFunction } from 'express';
import { verifySignatureComplete, validateSignatureFormat } from '../../../at-protocol-bridge/src/signing/signature-service';
import { getDatabase } from '../utils/database';
import { logModerationAction } from '../services/moderation/moderation-service';

/**
 * Extended Request type with verified post data
 */
export interface VerifiedRequest extends Request {
  verifiedPost?: {
    payload: any;
    signature: string;
    verificationMethod: string;
    verifiedAt: Date;
    publicKey: string;
  };
}

/**
 * Middleware: Verify post signature before accepting post
 *
 * This is the critical security check that prevents impersonation.
 */
export async function verifyPostSignature(
  req: VerifiedRequest,
  res: Response,
  next: NextFunction
): Promise<void> {
  const {
    content,
    author_did,
    created_at,
    nonce,
    signature,
    verification_method,
    ...additionalData
  } = req.body;

  // 1. Check that all required fields are present
  if (!signature) {
    res.status(400).json({
      error: 'Missing signature',
      message: 'Posts must be cryptographically signed to prove authorship'
    });
    return;
  }

  if (!verification_method) {
    res.status(400).json({
      error: 'Missing verification_method',
      message: 'Must specify which key was used to sign this post'
    });
    return;
  }

  // 2. Construct payload (must match what was signed on client)
  const payload = {
    content,
    author_did,
    created_at,
    nonce,
    ...additionalData
  };

  // 3. Validate signature format (fast check before cryptographic verification)
  const formatCheck = validateSignatureFormat(payload, signature);
  if (!formatCheck.valid) {
    res.status(400).json({
      error: 'Invalid signature format',
      message: formatCheck.error
    });
    return;
  }

  // 4. Get database connection
  const db = getDatabase();

  try {
    // 5. Verify signature (checks cryptography + nonce + DID resolution)
    const verificationResult = await verifySignatureComplete(
      payload,
      signature,
      verification_method,
      db
    );

    if (!verificationResult.valid) {
      // Log failed verification attempt (potential attack)
      await logFailedVerification(req, payload, signature, verificationResult.error || 'Unknown error');

      res.status(403).json({
        error: 'Signature verification failed',
        message: verificationResult.error || 'The signature could not be verified',
        details: 'This post may have been tampered with or was not signed by the claimed author'
      });
      return;
    }

    // 6. Signature is valid! Store verified data in request for next handler
    req.verifiedPost = {
      payload,
      signature,
      verificationMethod: verification_method,
      verifiedAt: verificationResult.verifiedAt,
      publicKey: verificationResult.publicKey || ''
    };

    // 7. Continue to post creation handler
    next();

  } catch (error) {
    console.error('Signature verification middleware error:', error);

    res.status(500).json({
      error: 'Verification error',
      message: 'An error occurred while verifying the post signature'
    });
  }
}

/**
 * Log failed signature verification attempts
 *
 * This is important for security monitoring and detecting attacks
 */
async function logFailedVerification(
  req: Request,
  payload: any,
  signature: string,
  reason: string
): Promise<void> {
  const db = getDatabase();

  try {
    await db('signature_verification_log').insert({
      id: crypto.randomUUID(),
      // Note: We can't link to post_signature_id since verification failed
      post_signature_id: null,
      verified_by: 'system',
      verification_success: false,
      verification_error: reason,
      verified_at: new Date(),
      verifier_ip: req.ip,
      verifier_user_agent: req.get('user-agent')
    });

    // Also log to moderation log if this looks like an impersonation attempt
    if (reason.includes('verification failed') || reason.includes('replay attack')) {
      await logModerationAction({
        group_id: payload.group_id,
        action_type: 'signature_verification_failed',
        target_user_id: null,
        actor_id: null,
        reason: `Failed signature verification: ${reason}`,
        details: {
          author_did: payload.author_did,
          signature_preview: signature.substring(0, 20),
          ip_address: req.ip,
          timestamp: new Date()
        },
        ip_address: req.ip || undefined,
        user_agent: req.get('user-agent')
      });
    }
  } catch (error) {
    console.error('Error logging failed verification:', error);
    // Don't throw - logging failure shouldn't break the main flow
  }
}

/**
 * Optional: Require signature verification for specific routes
 *
 * Use this to enforce signature verification on sensitive endpoints
 */
export function requireSignature(
  req: VerifiedRequest,
  res: Response,
  next: NextFunction
): void {
  if (!req.verifiedPost) {
    res.status(403).json({
      error: 'Signature required',
      message: 'This endpoint requires a verified cryptographic signature'
    });
    return;
  }

  next();
}

/**
 * Optional: Verify signature but don't reject if invalid
 *
 * Use this for public posts where signatures are optional but preferred
 */
export async function verifySignatureOptional(
  req: VerifiedRequest,
  res: Response,
  next: NextFunction
): Promise<void> {
  const { signature } = req.body;

  // If no signature provided, continue without verification
  if (!signature) {
    next();
    return;
  }

  // If signature provided, verify it
  await verifyPostSignature(req, res, next);
}

/**
 * Middleware: Extract user from verified signature
 *
 * Use this after verifyPostSignature to get the authenticated user
 */
export async function extractUserFromSignature(
  req: VerifiedRequest,
  res: Response,
  next: NextFunction
): Promise<void> {
  if (!req.verifiedPost) {
    res.status(401).json({
      error: 'Not authenticated',
      message: 'No verified signature found'
    });
    return;
  }

  const db = getDatabase();

  try {
    // Look up user by DID
    const user = await db('users')
      .where({ did: req.verifiedPost.payload.author_did })
      .whereNull('deleted_at')
      .first();

    if (!user) {
      res.status(404).json({
        error: 'User not found',
        message: 'No user found with this DID'
      });
      return;
    }

    // Attach user to request
    (req as any).user = user;

    next();
  } catch (error) {
    console.error('Error extracting user from signature:', error);
    res.status(500).json({
      error: 'Authentication error',
      message: 'Could not authenticate user from signature'
    });
  }
}

export default {
  verifyPostSignature,
  requireSignature,
  verifySignatureOptional,
  extractUserFromSignature
};
