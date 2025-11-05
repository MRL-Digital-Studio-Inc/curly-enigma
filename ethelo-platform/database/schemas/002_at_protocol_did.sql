-- AT Protocol DID Integration Schema
-- Handles DID documents, signing keys, and public post records

-- ============================================================================
-- DID DOCUMENTS (Full DID document storage)
-- ============================================================================

CREATE TABLE did_documents (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- DID identifier
    did VARCHAR(255) UNIQUE NOT NULL, -- did:web:ethelo1.demo.ca:username

    -- Full DID document (JSON)
    document JSONB NOT NULL,
    /*
    Example document structure:
    {
      "@context": ["https://www.w3.org/ns/did/v1"],
      "id": "did:web:ethelo1.demo.ca:alice",
      "verificationMethod": [{
        "id": "did:web:ethelo1.demo.ca:alice#signing-key",
        "type": "Ed25519VerificationKey2020",
        "controller": "did:web:ethelo1.demo.ca:alice",
        "publicKeyMultibase": "z6Mk..."
      }],
      "authentication": ["did:web:ethelo1.demo.ca:alice#signing-key"],
      "service": [{
        "id": "#matrix",
        "type": "MatrixHomeserver",
        "serviceEndpoint": "https://ethelo1.demo.ca"
      }]
    }
    */

    -- Status
    status VARCHAR(50) DEFAULT 'active',
    -- Status: active, revoked, replaced

    -- Versioning
    version INTEGER DEFAULT 1,
    previous_version_id UUID REFERENCES did_documents(id),

    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    revoked_at TIMESTAMP WITH TIME ZONE,

    CONSTRAINT dd_status_check CHECK (status IN ('active', 'revoked', 'replaced'))
);

CREATE UNIQUE INDEX idx_did_documents_did ON did_documents(did) WHERE status = 'active';
CREATE INDEX idx_did_documents_user ON did_documents(user_id);

-- ============================================================================
-- DID VERIFICATION METHODS (Signing keys for DID documents)
-- ============================================================================

CREATE TABLE did_verification_methods (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    did_document_id UUID NOT NULL REFERENCES did_documents(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Verification method details
    method_id VARCHAR(255) NOT NULL, -- Fragment identifier (e.g., #signing-key)
    method_type VARCHAR(100) NOT NULL, -- Ed25519VerificationKey2020, JsonWebKey2020, etc.
    controller VARCHAR(255) NOT NULL, -- Usually the DID itself

    -- Public key (NEVER store private keys)
    public_key_multibase TEXT NOT NULL, -- Multibase-encoded public key
    public_key_jwk JSONB, -- Alternative: JWK format

    -- Purpose
    purpose VARCHAR(50)[] DEFAULT ARRAY['authentication'], -- authentication, assertionMethod, etc.

    -- Status
    status VARCHAR(50) DEFAULT 'active',
    -- Status: active, revoked, compromised

    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    revoked_at TIMESTAMP WITH TIME ZONE,

    CONSTRAINT dvm_status_check CHECK (status IN ('active', 'revoked', 'compromised')),
    CONSTRAINT dvm_unique_method UNIQUE(did_document_id, method_id)
);

CREATE INDEX idx_dvm_user ON did_verification_methods(user_id, status);
CREATE INDEX idx_dvm_did_doc ON did_verification_methods(did_document_id);

-- ============================================================================
-- AT PROTOCOL POSTS (Public posts to Bluesky/AT Protocol network)
-- ============================================================================

CREATE TABLE at_protocol_posts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- AT Protocol record details
    record_uri VARCHAR(500) UNIQUE NOT NULL, -- at://did:web:ethelo1.demo.ca:alice/app.bsky.feed.post/...
    record_cid VARCHAR(255) NOT NULL, -- Content identifier (IPFS CID)

    -- Post content
    post_text TEXT NOT NULL,
    post_record JSONB NOT NULL, -- Full AT Protocol record

    -- Linking to internal content
    matrix_event_id VARCHAR(255), -- Matrix message ID (if cross-posted from Matrix)
    matrix_room_id VARCHAR(255), -- Matrix room ID

    -- Publishing details
    published_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    relay_url VARCHAR(500), -- Bluesky relay that accepted the post

    -- Status
    status VARCHAR(50) DEFAULT 'published',
    -- Status: published, deleted, failed

    deleted_at TIMESTAMP WITH TIME ZONE,
    delete_reason TEXT,

    -- Engagement (optional, synced from relay)
    like_count INTEGER DEFAULT 0,
    repost_count INTEGER DEFAULT 0,
    reply_count INTEGER DEFAULT 0,
    last_synced_at TIMESTAMP WITH TIME ZONE,

    CONSTRAINT app_status_check CHECK (status IN ('published', 'deleted', 'failed'))
);

CREATE INDEX idx_app_user ON at_protocol_posts(user_id, published_at DESC);
CREATE INDEX idx_app_group ON at_protocol_posts(group_id, published_at DESC);
CREATE INDEX idx_app_matrix_event ON at_protocol_posts(matrix_event_id) WHERE matrix_event_id IS NOT NULL;
CREATE INDEX idx_app_status ON at_protocol_posts(status);

-- ============================================================================
-- POST SIGNATURES (Cryptographic proof of authorship)
-- ============================================================================

CREATE TABLE post_signatures (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    -- Post reference
    post_type VARCHAR(50) NOT NULL, -- 'at_protocol', 'matrix', 'api'
    post_id UUID, -- Reference to at_protocol_posts or other post table
    post_content_hash VARCHAR(255) NOT NULL, -- SHA-256 hash of post content

    -- Signer
    signer_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    signer_did VARCHAR(255) NOT NULL, -- DID of signer
    verification_method_id VARCHAR(255) NOT NULL, -- Which key was used

    -- Signature
    signature TEXT NOT NULL, -- Base64-encoded signature
    signature_algorithm VARCHAR(50) DEFAULT 'Ed25519', -- Ed25519, ECDSA, etc.

    -- Verification status
    verified BOOLEAN DEFAULT false,
    verified_at TIMESTAMP WITH TIME ZONE,
    verification_error TEXT,

    -- Metadata
    signed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    client_info JSONB, -- Info about client that created signature (for debugging)

    CONSTRAINT ps_post_type_check CHECK (post_type IN ('at_protocol', 'matrix', 'api')),
    CONSTRAINT ps_signature_algorithm_check CHECK (signature_algorithm IN ('Ed25519', 'ECDSA', 'RSA'))
);

CREATE INDEX idx_ps_post ON post_signatures(post_type, post_id);
CREATE INDEX idx_ps_signer ON post_signatures(signer_user_id, signed_at DESC);
CREATE INDEX idx_ps_content_hash ON post_signatures(post_content_hash);
CREATE INDEX idx_ps_verified ON post_signatures(verified);

-- ============================================================================
-- SIGNATURE VERIFICATION LOG (Audit trail of verification attempts)
-- ============================================================================

CREATE TABLE signature_verification_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    post_signature_id UUID NOT NULL REFERENCES post_signatures(id) ON DELETE CASCADE,

    -- Verification attempt
    verified_by VARCHAR(50), -- 'system', 'admin', 'public_api'
    verification_success BOOLEAN NOT NULL,
    verification_error TEXT,

    -- Metadata
    verified_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    verifier_ip VARCHAR(45),
    verifier_user_agent TEXT
);

CREATE INDEX idx_svl_signature ON signature_verification_log(post_signature_id, verified_at DESC);
CREATE INDEX idx_svl_success ON signature_verification_log(verification_success);

-- ============================================================================
-- AT PROTOCOL LEXICONS (Custom schemas for group posts)
-- ============================================================================

CREATE TABLE at_protocol_lexicons (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    -- Lexicon details
    nsid VARCHAR(255) UNIQUE NOT NULL, -- e.g., demo.groups.post
    version VARCHAR(50) NOT NULL DEFAULT '1.0.0',

    -- Schema definition
    schema JSONB NOT NULL,
    /*
    Example:
    {
      "lexicon": 1,
      "id": "demo.groups.post",
      "defs": {
        "main": {
          "type": "record",
          "key": "tid",
          "record": {
            "type": "object",
            "required": ["text", "createdAt"],
            "properties": {
              "text": {"type": "string", "maxLength": 3000},
              "groupDID": {"type": "string"},
              "createdAt": {"type": "string", "format": "datetime"}
            }
          }
        }
      }
    }
    */

    -- Status
    status VARCHAR(50) DEFAULT 'active',
    -- Status: active, deprecated, archived

    -- Metadata
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deprecated_at TIMESTAMP WITH TIME ZONE,

    CONSTRAINT apl_status_check CHECK (status IN ('active', 'deprecated', 'archived'))
);

CREATE INDEX idx_apl_nsid ON at_protocol_lexicons(nsid);

-- ============================================================================
-- DID RESOLUTION CACHE (Cache for external DID resolution)
-- ============================================================================

CREATE TABLE did_resolution_cache (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    -- DID being resolved
    did VARCHAR(255) NOT NULL,

    -- Resolution result
    document JSONB NOT NULL,
    resolution_metadata JSONB,

    -- Cache control
    resolved_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    cache_hits INTEGER DEFAULT 0,

    -- Error tracking
    last_error TEXT,
    error_count INTEGER DEFAULT 0,

    CONSTRAINT drc_unique_did UNIQUE(did)
);

CREATE INDEX idx_drc_did ON did_resolution_cache(did);
CREATE INDEX idx_drc_expires ON did_resolution_cache(expires_at);

-- ============================================================================
-- RELAY SUBSCRIPTIONS (Track which relays accept our group's posts)
-- ============================================================================

CREATE TABLE relay_subscriptions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,

    -- Relay details
    relay_url VARCHAR(500) NOT NULL,
    relay_did VARCHAR(255), -- Relay's DID (if available)

    -- Subscription status
    status VARCHAR(50) DEFAULT 'active',
    -- Status: active, paused, failed, rejected

    -- Health tracking
    last_successful_post TIMESTAMP WITH TIME ZONE,
    last_failed_post TIMESTAMP WITH TIME ZONE,
    failure_count INTEGER DEFAULT 0,

    -- Rate limiting
    daily_post_limit INTEGER,
    posts_today INTEGER DEFAULT 0,
    limit_reset_at TIMESTAMP WITH TIME ZONE,

    -- Timestamps
    subscribed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    last_health_check TIMESTAMP WITH TIME ZONE,

    CONSTRAINT rs_unique_group_relay UNIQUE(group_id, relay_url),
    CONSTRAINT rs_status_check CHECK (status IN ('active', 'paused', 'failed', 'rejected'))
);

CREATE INDEX idx_rs_group ON relay_subscriptions(group_id, status);
CREATE INDEX idx_rs_health ON relay_subscriptions(status, last_health_check);

-- ============================================================================
-- FUNCTIONS & TRIGGERS
-- ============================================================================

-- Function to auto-update did_documents updated_at
CREATE TRIGGER update_did_documents_updated_at BEFORE UPDATE ON did_documents
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Function to increment cache hits on DID resolution
CREATE OR REPLACE FUNCTION increment_did_cache_hits()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE did_resolution_cache
    SET cache_hits = cache_hits + 1
    WHERE id = NEW.id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to verify post signature (stub - actual verification in application layer)
CREATE OR REPLACE FUNCTION verify_post_signature(
    p_signature_id UUID
) RETURNS BOOLEAN AS $$
DECLARE
    v_result BOOLEAN := false;
BEGIN
    -- This is a placeholder - actual cryptographic verification happens in application layer
    -- This function would be called after verification to update the database
    UPDATE post_signatures
    SET verified = true,
        verified_at = NOW()
    WHERE id = p_signature_id;

    v_result := FOUND;
    RETURN v_result;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- VIEWS
-- ============================================================================

-- Active DIDs with signing keys
CREATE VIEW active_dids_with_keys AS
SELECT
    dd.did,
    dd.user_id,
    u.display_name,
    u.email,
    dd.document,
    dd.created_at,
    json_agg(
        json_build_object(
            'method_id', dvm.method_id,
            'method_type', dvm.method_type,
            'public_key', dvm.public_key_multibase,
            'purpose', dvm.purpose
        )
    ) FILTER (WHERE dvm.id IS NOT NULL) as verification_methods
FROM did_documents dd
JOIN users u ON dd.user_id = u.id
LEFT JOIN did_verification_methods dvm ON dd.id = dvm.did_document_id AND dvm.status = 'active'
WHERE dd.status = 'active'
  AND u.deleted_at IS NULL
GROUP BY dd.id, u.id;

-- Public posts with signatures
CREATE VIEW public_posts_with_signatures AS
SELECT
    app.id,
    app.group_id,
    app.user_id,
    app.record_uri,
    app.post_text,
    app.published_at,
    app.status,
    u.did as author_did,
    u.display_name as author_name,
    ps.signature,
    ps.verified as signature_verified,
    ps.verification_method_id,
    g.name as group_name
FROM at_protocol_posts app
JOIN users u ON app.user_id = u.id
JOIN groups g ON app.group_id = g.id
LEFT JOIN post_signatures ps ON ps.post_id = app.id AND ps.post_type = 'at_protocol'
WHERE app.status = 'published';

-- Relay health status
CREATE VIEW relay_health_status AS
SELECT
    rs.group_id,
    g.name as group_name,
    rs.relay_url,
    rs.status,
    rs.failure_count,
    rs.last_successful_post,
    rs.last_failed_post,
    rs.posts_today,
    rs.daily_post_limit,
    CASE
        WHEN rs.posts_today >= rs.daily_post_limit THEN 'rate_limited'
        WHEN rs.failure_count > 5 THEN 'unhealthy'
        WHEN rs.last_successful_post > NOW() - INTERVAL '1 hour' THEN 'healthy'
        WHEN rs.last_failed_post > NOW() - INTERVAL '1 hour' THEN 'degraded'
        ELSE 'unknown'
    END as health_status
FROM relay_subscriptions rs
JOIN groups g ON rs.group_id = g.id;

-- ============================================================================
-- COMMENTS
-- ============================================================================

COMMENT ON TABLE did_documents IS 'Full DID document storage for all users';
COMMENT ON TABLE post_signatures IS 'Cryptographic signatures proving post authorship - prevents admin impersonation';
COMMENT ON COLUMN post_signatures.signature IS 'Ed25519 signature created with user private key (client-side only)';
COMMENT ON TABLE signature_verification_log IS 'Audit trail of all signature verification attempts for compliance';
COMMENT ON TABLE at_protocol_posts IS 'Published posts to AT Protocol network (Bluesky)';
COMMENT ON VIEW public_posts_with_signatures IS 'Public feed with signature verification status';
