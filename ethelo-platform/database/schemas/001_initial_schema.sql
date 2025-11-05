-- Ethelo Groups Platform - Database Schema
-- Initial schema for groups, members, encryption policy, and identity

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================================
-- GROUPS
-- ============================================================================

CREATE TABLE groups (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    description TEXT,

    -- Infrastructure
    ethelo_domain VARCHAR(255) UNIQUE NOT NULL, -- e.g., ethelo1.demo.ca
    matrix_homeserver VARCHAR(255) NOT NULL,    -- Matrix server URL

    -- Status
    status VARCHAR(50) NOT NULL DEFAULT 'provisioning',
    -- Status: provisioning, active, suspended, archived

    -- Resource allocation
    resource_tier VARCHAR(50) DEFAULT 'medium',
    -- Tiers: small, medium, large

    -- Settings
    max_members INTEGER DEFAULT 200,
    allow_public_join BOOLEAN DEFAULT false,
    require_email_verification BOOLEAN DEFAULT true,
    dm_enabled BOOLEAN DEFAULT true,
    allow_external_posts BOOLEAN DEFAULT false,

    -- Metadata
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_by UUID, -- Reference to admin user

    -- Soft delete
    deleted_at TIMESTAMP WITH TIME ZONE,

    CONSTRAINT groups_name_check CHECK (char_length(name) >= 3)
);

CREATE INDEX idx_groups_status ON groups(status) WHERE deleted_at IS NULL;
CREATE INDEX idx_groups_domain ON groups(ethelo_domain);

-- ============================================================================
-- ENCRYPTION POLICY (Admin-controlled message history visibility)
-- ============================================================================

CREATE TABLE encryption_policies (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,

    -- History access control
    new_member_history_access VARCHAR(50) NOT NULL DEFAULT 'partial',
    -- Options: 'full', 'partial', 'none'

    partial_history_days INTEGER DEFAULT 7,
    -- Only relevant when new_member_history_access = 'partial'

    history_retention_days INTEGER DEFAULT 90,
    -- Delete session keys older than this (compliance)

    thread_history_behavior VARCHAR(50) DEFAULT 'full',
    -- Options: 'full' (share all thread keys), 'topic' (same as room policy)

    -- Per-room overrides (JSON)
    sensitive_rooms_config JSONB DEFAULT '{}'::jsonb,
    -- Example: {"#rules-violations": "none", "#executive-session": "none"}

    -- Metadata
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_by UUID, -- Admin who last changed policy

    CONSTRAINT ep_history_days_check CHECK (partial_history_days >= 0 AND partial_history_days <= 365),
    CONSTRAINT ep_retention_days_check CHECK (history_retention_days >= 1 AND history_retention_days <= 3650),
    CONSTRAINT ep_history_access_check CHECK (new_member_history_access IN ('full', 'partial', 'none')),
    CONSTRAINT ep_thread_behavior_check CHECK (thread_history_behavior IN ('full', 'topic'))
);

CREATE UNIQUE INDEX idx_encryption_policies_group ON encryption_policies(group_id);

-- ============================================================================
-- USERS (Platform-wide user accounts)
-- ============================================================================

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    -- Basic info
    email VARCHAR(255) UNIQUE NOT NULL,
    email_verified BOOLEAN DEFAULT false,
    display_name VARCHAR(255),

    -- Matrix identity
    matrix_user_id VARCHAR(255) UNIQUE NOT NULL, -- @username:ethelo1.demo.ca

    -- AT Protocol identity
    did VARCHAR(255) UNIQUE NOT NULL, -- did:web:ethelo1.demo.ca:username
    did_document JSONB, -- Full DID document

    -- Bluesky handle (optional)
    bluesky_handle VARCHAR(255) UNIQUE,

    -- Authentication
    password_hash VARCHAR(255), -- For local auth (optional if using SSO)

    -- User-controlled signing keys (for post verification)
    public_signing_key TEXT NOT NULL, -- Ed25519 public key (base64)
    -- Private key is NEVER stored server-side (client-only)

    -- Device keys (for E2EE)
    device_keys JSONB DEFAULT '[]'::jsonb,

    -- Metadata
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    last_login_at TIMESTAMP WITH TIME ZONE,

    -- Account status
    status VARCHAR(50) DEFAULT 'active',
    -- Status: active, suspended, deleted

    -- Soft delete
    deleted_at TIMESTAMP WITH TIME ZONE,

    CONSTRAINT users_email_check CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

CREATE INDEX idx_users_email ON users(email) WHERE deleted_at IS NULL;
CREATE INDEX idx_users_matrix_id ON users(matrix_user_id);
CREATE INDEX idx_users_did ON users(did);
CREATE INDEX idx_users_status ON users(status);

-- ============================================================================
-- USER KEY AUDIT (Track key changes for security)
-- ============================================================================

CREATE TABLE user_key_audit (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Key change tracking
    key_type VARCHAR(50) NOT NULL, -- 'signing', 'device', 'recovery'
    old_public_key TEXT,
    new_public_key TEXT NOT NULL,

    -- Change metadata
    changed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    changed_from_ip VARCHAR(45), -- IP address of change
    change_reason VARCHAR(255), -- 'initial_setup', 'device_lost', 'rotation', etc.

    -- Verification
    verified_by_email BOOLEAN DEFAULT false,
    verified_by_2fa BOOLEAN DEFAULT false,

    CONSTRAINT uka_key_type_check CHECK (key_type IN ('signing', 'device', 'recovery'))
);

CREATE INDEX idx_uka_user ON user_key_audit(user_id, changed_at DESC);

-- ============================================================================
-- GROUP MEMBERS (Users' membership in groups)
-- ============================================================================

CREATE TABLE group_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Role
    role VARCHAR(50) NOT NULL DEFAULT 'member',
    -- Roles: admin, moderator, member

    -- Status
    status VARCHAR(50) NOT NULL DEFAULT 'active',
    -- Status: invited, active, warned, suspended, removed

    -- Warning system
    warning_level INTEGER DEFAULT 0, -- 0-3 (3 = auto-suspend)
    warnings_count INTEGER DEFAULT 0,
    last_warning_at TIMESTAMP WITH TIME ZONE,

    -- Suspension
    suspended_until TIMESTAMP WITH TIME ZONE,
    suspension_reason TEXT,

    -- Invitation
    invited_by UUID REFERENCES users(id),
    invite_token VARCHAR(255) UNIQUE,
    invite_expires_at TIMESTAMP WITH TIME ZONE,

    -- Timestamps
    joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    removed_at TIMESTAMP WITH TIME ZONE,

    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

    CONSTRAINT gm_unique_user_group UNIQUE(group_id, user_id),
    CONSTRAINT gm_role_check CHECK (role IN ('admin', 'moderator', 'member')),
    CONSTRAINT gm_status_check CHECK (status IN ('invited', 'active', 'warned', 'suspended', 'removed')),
    CONSTRAINT gm_warning_level_check CHECK (warning_level >= 0 AND warning_level <= 3)
);

CREATE INDEX idx_gm_group ON group_members(group_id, status);
CREATE INDEX idx_gm_user ON group_members(user_id);
CREATE INDEX idx_gm_role ON group_members(group_id, role);
CREATE INDEX idx_gm_suspended ON group_members(group_id) WHERE suspended_until > NOW();

-- ============================================================================
-- WARNINGS (Moderation warnings issued to members)
-- ============================================================================

CREATE TABLE warnings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Warning details
    level INTEGER NOT NULL, -- 1, 2, or 3
    reason VARCHAR(500) NOT NULL,
    message TEXT, -- Message sent to user

    -- Evidence
    evidence_message_id VARCHAR(255), -- Matrix event ID if warning relates to specific message
    evidence_json JSONB, -- Additional evidence

    -- Status
    status VARCHAR(50) DEFAULT 'active',
    -- Status: active, expired, appealed, overturned

    -- Expiration
    expires_at TIMESTAMP WITH TIME ZONE,
    expired_at TIMESTAMP WITH TIME ZONE, -- When it actually expired (may be different from expires_at if manually expired)

    -- Issuer
    issued_by UUID NOT NULL REFERENCES users(id),
    issued_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

    -- Appeal
    appeal_id UUID, -- Reference to appeals table

    CONSTRAINT w_level_check CHECK (level IN (1, 2, 3)),
    CONSTRAINT w_status_check CHECK (status IN ('active', 'expired', 'appealed', 'overturned'))
);

CREATE INDEX idx_warnings_user ON warnings(user_id, issued_at DESC);
CREATE INDEX idx_warnings_group ON warnings(group_id, issued_at DESC);
CREATE INDEX idx_warnings_status ON warnings(status) WHERE status = 'active';

-- ============================================================================
-- SUSPENSIONS (Member suspensions)
-- ============================================================================

CREATE TABLE suspensions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Suspension details
    reason TEXT NOT NULL,
    suspend_until TIMESTAMP WITH TIME ZONE, -- NULL = permanent
    appealable BOOLEAN DEFAULT true,

    -- Status
    status VARCHAR(50) DEFAULT 'active',
    -- Status: active, lifted, completed, appealed

    -- Issuer
    issued_by UUID NOT NULL REFERENCES users(id),
    issued_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

    -- Lift/completion
    lifted_at TIMESTAMP WITH TIME ZONE,
    lifted_by UUID REFERENCES users(id),
    lift_reason TEXT,

    -- Appeal
    appeal_id UUID,

    CONSTRAINT s_status_check CHECK (status IN ('active', 'lifted', 'completed', 'appealed'))
);

CREATE INDEX idx_suspensions_user ON suspensions(user_id, issued_at DESC);
CREATE INDEX idx_suspensions_active ON suspensions(group_id) WHERE status = 'active';

-- ============================================================================
-- APPEALS (User appeals of moderation actions)
-- ============================================================================

CREATE TABLE appeals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Appeal target
    action_type VARCHAR(50) NOT NULL, -- 'warning', 'suspension', 'removal'
    action_id UUID NOT NULL, -- ID of warning, suspension, or other action

    -- Appeal details
    reason TEXT NOT NULL,
    evidence TEXT,

    -- Status
    status VARCHAR(50) DEFAULT 'pending',
    -- Status: pending, under_review, approved, rejected

    -- Review
    reviewed_by UUID REFERENCES users(id),
    reviewed_at TIMESTAMP WITH TIME ZONE,
    review_decision TEXT,

    -- Timestamps
    submitted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

    CONSTRAINT a_action_type_check CHECK (action_type IN ('warning', 'suspension', 'removal')),
    CONSTRAINT a_status_check CHECK (status IN ('pending', 'under_review', 'approved', 'rejected'))
);

CREATE INDEX idx_appeals_user ON appeals(user_id, submitted_at DESC);
CREATE INDEX idx_appeals_group_status ON appeals(group_id, status);

-- ============================================================================
-- MESSAGE REPORTS (User reports of messages/users)
-- ============================================================================

CREATE TABLE message_reports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,

    -- Report target
    report_type VARCHAR(50) NOT NULL, -- 'message', 'user'
    target_message_id VARCHAR(255), -- Matrix event ID (if message report)
    target_user_id UUID REFERENCES users(id), -- User being reported

    -- Reporter
    reporter_id UUID NOT NULL REFERENCES users(id),

    -- Report details
    reason VARCHAR(500) NOT NULL,
    evidence TEXT,
    severity VARCHAR(50) DEFAULT 'medium',
    -- Severity: low, medium, high, critical

    -- Status
    status VARCHAR(50) DEFAULT 'pending',
    -- Status: pending, under_review, resolved, dismissed

    -- Resolution
    resolved_by UUID REFERENCES users(id),
    resolved_at TIMESTAMP WITH TIME ZONE,
    resolution_action VARCHAR(100), -- 'warning_issued', 'message_hidden', 'user_suspended', etc.
    resolution_notes TEXT,

    -- Timestamps
    reported_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

    CONSTRAINT mr_report_type_check CHECK (report_type IN ('message', 'user')),
    CONSTRAINT mr_severity_check CHECK (severity IN ('low', 'medium', 'high', 'critical')),
    CONSTRAINT mr_status_check CHECK (status IN ('pending', 'under_review', 'resolved', 'dismissed'))
);

CREATE INDEX idx_mr_group_status ON message_reports(group_id, status, reported_at DESC);
CREATE INDEX idx_mr_reporter ON message_reports(reporter_id);
CREATE INDEX idx_mr_target_user ON message_reports(target_user_id) WHERE target_user_id IS NOT NULL;

-- ============================================================================
-- MODERATION LOG (Audit trail of all moderation actions)
-- ============================================================================

CREATE TABLE moderation_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,

    -- Action
    action_type VARCHAR(100) NOT NULL,
    -- Types: warn_user, suspend_user, remove_user, hide_message, delete_message,
    --        lock_thread, pin_thread, update_encryption_policy, etc.

    -- Target
    target_user_id UUID REFERENCES users(id),
    target_message_id VARCHAR(255),
    target_room_id VARCHAR(255),

    -- Actor
    actor_id UUID NOT NULL REFERENCES users(id),
    actor_role VARCHAR(50), -- Role at time of action

    -- Details
    reason TEXT,
    details JSONB, -- Full details of action

    -- Metadata
    ip_address VARCHAR(45),
    user_agent TEXT,

    -- Timestamp
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_ml_group ON moderation_log(group_id, created_at DESC);
CREATE INDEX idx_ml_actor ON moderation_log(actor_id, created_at DESC);
CREATE INDEX idx_ml_target_user ON moderation_log(target_user_id, created_at DESC) WHERE target_user_id IS NOT NULL;
CREATE INDEX idx_ml_action_type ON moderation_log(action_type);

-- ============================================================================
-- BLOCKING (User-initiated blocks)
-- ============================================================================

CREATE TABLE blocks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,

    -- Blocker and blockee
    blocker_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    blocked_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Details
    reason TEXT, -- For blocker's personal reference

    -- Timestamps
    blocked_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

    CONSTRAINT b_unique_block UNIQUE(group_id, blocker_id, blocked_id),
    CONSTRAINT b_no_self_block CHECK (blocker_id != blocked_id)
);

CREATE INDEX idx_blocks_blocker ON blocks(blocker_id);
CREATE INDEX idx_blocks_blocked ON blocks(blocked_id);

-- ============================================================================
-- MATRIX SESSION KEYS (For encryption history sharing)
-- ============================================================================

CREATE TABLE matrix_session_keys (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    room_id VARCHAR(255) NOT NULL, -- Matrix room ID

    -- Session key details
    session_id VARCHAR(255) NOT NULL,
    session_key TEXT NOT NULL, -- Encrypted session key
    algorithm VARCHAR(50) DEFAULT 'megolm',

    -- Validity
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    expires_at TIMESTAMP WITH TIME ZONE,

    -- Sharing metadata
    shared_with_count INTEGER DEFAULT 0,
    last_shared_at TIMESTAMP WITH TIME ZONE,

    CONSTRAINT msk_unique_session UNIQUE(room_id, session_id)
);

CREATE INDEX idx_msk_room ON matrix_session_keys(room_id, created_at DESC);
CREATE INDEX idx_msk_expiry ON matrix_session_keys(expires_at) WHERE expires_at IS NOT NULL;
CREATE INDEX idx_msk_group ON matrix_session_keys(group_id);

-- ============================================================================
-- SESSION KEY SHARING LOG (Audit trail of key sharing for compliance)
-- ============================================================================

CREATE TABLE session_key_sharing_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    session_key_id UUID NOT NULL REFERENCES matrix_session_keys(id) ON DELETE CASCADE,

    -- Sharing details
    shared_with_user_id UUID NOT NULL REFERENCES users(id),
    shared_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

    -- Policy at time of sharing
    policy_applied VARCHAR(50), -- 'full', 'partial', 'none'
    history_days_shared INTEGER, -- How many days of history were shared

    -- Metadata
    shared_by_system BOOLEAN DEFAULT true, -- true if auto-shared, false if manually shared by admin
    reason TEXT
);

CREATE INDEX idx_sksl_user ON session_key_sharing_log(shared_with_user_id, shared_at DESC);
CREATE INDEX idx_sksl_session_key ON session_key_sharing_log(session_key_id);

-- ============================================================================
-- TRIGGERS FOR UPDATED_AT
-- ============================================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_groups_updated_at BEFORE UPDATE ON groups
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_encryption_policies_updated_at BEFORE UPDATE ON encryption_policies
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_group_members_updated_at BEFORE UPDATE ON group_members
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- VIEWS
-- ============================================================================

-- Active group members with current warnings
CREATE VIEW active_members_with_warnings AS
SELECT
    gm.*,
    u.display_name,
    u.email,
    u.matrix_user_id,
    u.did,
    COUNT(w.id) FILTER (WHERE w.status = 'active') as active_warnings_count,
    MAX(w.issued_at) FILTER (WHERE w.status = 'active') as last_warning_date
FROM group_members gm
JOIN users u ON gm.user_id = u.id
LEFT JOIN warnings w ON w.user_id = gm.user_id AND w.group_id = gm.group_id
WHERE gm.status IN ('active', 'warned')
  AND u.deleted_at IS NULL
GROUP BY gm.id, u.id;

-- Groups with encryption policy
CREATE VIEW groups_with_policy AS
SELECT
    g.*,
    ep.new_member_history_access,
    ep.partial_history_days,
    ep.history_retention_days,
    ep.thread_history_behavior,
    ep.sensitive_rooms_config
FROM groups g
LEFT JOIN encryption_policies ep ON g.id = ep.group_id
WHERE g.deleted_at IS NULL;

-- Pending moderation queue
CREATE VIEW moderation_queue AS
SELECT
    mr.*,
    u_reporter.display_name as reporter_name,
    u_target.display_name as target_user_name,
    g.name as group_name
FROM message_reports mr
JOIN users u_reporter ON mr.reporter_id = u_reporter.id
LEFT JOIN users u_target ON mr.target_user_id = u_target.id
JOIN groups g ON mr.group_id = g.id
WHERE mr.status IN ('pending', 'under_review')
ORDER BY
    CASE mr.severity
        WHEN 'critical' THEN 1
        WHEN 'high' THEN 2
        WHEN 'medium' THEN 3
        WHEN 'low' THEN 4
    END,
    mr.reported_at ASC;

-- ============================================================================
-- SEED DATA (for development)
-- ============================================================================

-- Insert default encryption policy values (will be applied to new groups)
-- This is handled by application code, not database defaults
