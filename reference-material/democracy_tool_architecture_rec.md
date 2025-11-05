# Advanced Architecture: Matrix-Based Encrypted Group Communication with AT Protocol Integration

## Executive Summary

A unified platform combining Matrix for encrypted communications, Ethelo subdomain management for group/identity organization, and automated infrastructure-as-code provisioning to enable rapid deployment of new group servers on demand. Each group operates as a self-contained but federated instance, with Canadian data residency and full administrative controls.

---

## System Architecture Overview

```
┌──────────────────────────────────────────────────────────────────────────┐
│                        DEMOCRACY TOOL PLATFORM                           │
├──────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  ┌────────────────────────────────────────────────────────────────────┐ │
│  │                    ADMIN & PROVISIONING LAYER                      │ │
│  │  • Group creation requests & approval workflow                    │ │
│  │  • Infrastructure automation (IaC / Terraform)                    │ │
│  │  • Subdomain routing & DNS management                            │ │
│  │  • Certificate provisioning (Let's Encrypt)                      │ │
│  └────────────────────────────────────────────────────────────────────┘ │
│                                    │                                    │
│  ┌─────────────┬──────────────────┼──────────────────┬──────────────┐  │
│  │             │                  │                  │              │  │
│  ▼             ▼                  ▼                  ▼              ▼  │
│ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐     │
│ │  Group 1 │ │  Group 2 │ │  Group 3 │ │  Group N │ │  ...     │    │
│ │  Matrix  │ │  Matrix  │ │  Matrix  │ │  Matrix  │ │          │    │
│ │  Server  │ │  Server  │ │  Server  │ │  Server  │ │          │    │
│ │          │ │          │ │          │ │          │ │          │    │
│ │ ethelo1. │ │ ethelo2. │ │ ethelo3. │ │ ethelo-n.│ │          │    │
│ │ demo.ca  │ │ demo.ca  │ │ demo.ca  │ │ demo.ca  │ │          │    │
│ │          │ │          │ │          │ │          │ │          │    │
│ │  Synapse │ │  Synapse │ │  Synapse │ │  Synapse │ │          │    │
│ │   + E2EE │ │   + E2EE │ │   + E2EE │ │   + E2EE │ │          │    │
│ │  PostgreSQL       PostgreSQL       PostgreSQL       PostgreSQL  │    │
│ └──────────┘ └──────────┘ └──────────┘ └──────────┘ └──────────┘    │
│        │            │            │            │           │          │
│        └────────────┴────────────┴────────────┴───────────┘          │
│                            │                                         │
│  ┌──────────────────────────▼─────────────────────────────────────┐ │
│  │        FEDERATION & IDENTITY BRIDGE LAYER                     │ │
│  │                                                               │ │
│  │  ┌──────────────────────┐      ┌──────────────────────────┐  │ │
│  │  │ AT Protocol Bridge   │      │ Ethelo Subdomain Manager│  │ │
│  │  │ Service              │      │                         │  │ │
│  │  │                      │      │ • Subdomain allocation  │  │ │
│  │  │ • User DID mgmt      │      │ • Handle mapping        │  │ │
│  │  │ • PDS integration    │◄────►│ • DNS records           │  │ │
│  │  │ • OAuth routing      │      │ • Reverse proxy config  │  │ │
│  │  │ • Public post bridge │      │                         │  │ │
│  │  └──────────────────────┘      └──────────────────────────┘  │ │
│  └───────────────────────┬─────────────────────────────────────┘ │
│                          │                                        │
└──────────────────────────┼────────────────────────────────────────┘
                           │
        ┌──────────────────┼──────────────────┐
        │                  │                  │
        ▼                  ▼                  ▼
   ┌─────────────┐  ┌──────────────┐  ┌──────────────┐
   │ Bluesky     │  │ Personal PDS │  │ Public Relay │
   │ Network     │  │ Instance     │  │ (Optional)   │
   │ Integration │  │ (User data)  │  │              │
   └─────────────┘  └──────────────┘  └──────────────┘
```

---

## Core Components

### 1. Matrix Deployment Architecture

#### Why Matrix?
- **End-to-end encryption (Megolm)** native and automatic
- **Room-based model** maps naturally to groups and threads
- **Federation-ready** (though we'll deploy isolated instances per group for sovereignty)
- **Active development** with strong security practices
- **Open-source** (AGPLv3) and widely deployed
- **Admin controls** built-in for member management and moderation

#### Per-Group Matrix Instance Design

Each group gets its own **Synapse** instance (Matrix homeserver) deployed as a containerized service:

```yaml
Structure per group (ethelo1.demo.ca):
├── Synapse (Matrix Homeserver)
│   ├── PostgreSQL database (encrypted at rest)
│   ├── Redis cache (optional, for performance)
│   ├── Media server (file storage)
│   └── Admin API endpoints
├── Reverse Proxy (Caddy or nginx)
│   ├── TLS termination
│   ├── Rate limiting
│   └── Request logging
├── Configuration
│   ├── Trusted ID servers
│   ├── Admin users list
│   ├── Moderation settings
│   └── OIDC/SAML for SSO (optional)
└── Backup & Persistence
    ├── Database backups (nightly)
    └── Media backup (S3-compatible storage)
```

#### Matrix Room Structure (Inside Each Group)

```
Group: "City Council Zoning Discussion" (ethelo1.demo.ca)
│
├── Room: #public-announcements
│   ├── Type: Announcements (read-only for members, post for admins/moderators)
│   ├── E2EE: Enabled (with history sharing)
│   └── New member history access: Configurable per group
│
├── Room: #general-discussion
│   ├── Type: Open forum
│   ├── Threads: Enabled (Matrix thread support via `m.in_reply_to`)
│   ├── E2EE: Enabled
│   └── New member history access: Last 7 days (default, admin-configurable)
│
├── Room: #proposal-voting
│   ├── Type: Proposals with voting (custom state events)
│   ├── Threads: Per proposal (each thread maintains separate history)
│   ├── E2EE: Enabled
│   └── New member history access: Full thread context when joining
│
├── Room: #rules-violations
│   ├── Type: Moderation log (admin/moderator only)
│   ├── Purpose: Track warnings, violations, actions
│   ├── E2EE: Enabled
│   └── New member history access: Limited (7 days) unless admin override
│
└── DM Channels: (Point-to-point encrypted rooms)
    ├── User A ↔ User B (with Block management)
    │   └── E2EE: Enabled (Perfect Forward Secrecy, no history sharing)
    └── User C ↔ User D (with Block management)
        └── E2EE: Enabled (Perfect Forward Secrecy, no history sharing)
```

#### Encryption & History Visibility Policy

**Problem**: Matrix Megolm uses rotating session keys (Perfect Forward Secrecy). New members cannot decrypt messages before their join time, breaking group context.

**Solution**: Admin-controlled history visibility policy allows secure sharing of recent session keys with new members while maintaining encryption.

```
Group Settings Example:

{
  "groupId": "ethelo1",
  "encryptionPolicy": {
    "newMemberHistoryAccess": "partial",
    // Options: 
    // "full": Share all historical session keys (no history limit)
    // "partial": Share last N days (default: 7 days)
    // "none": Only see messages from join time forward (no history)
    
    "partialHistoryDays": 7,
    // Only used when newMemberHistoryAccess = "partial"
    
    "historyRetentionDays": 90,
    // Delete old session keys after N days (admin cleanup)
    
    "threadHistoryBehavior": "full",
    // "full": Share complete thread history when joining thread
    // "topic": Share last N days within thread context
    
    "sensitiveRoomsOverride": {
      "#rules-violations": "none",  // Moderation logs not shared
      "#executive-session": "none"   // Sensitive discussions hidden
    }
  }
}
```

**Security Notes**:
- Sharing recent session keys with new members is a deliberate UX/security trade-off
- Still end-to-end encrypted (keys shared only to authorized new members)
- Message history only visible within the session key retention window
- Very old messages remain encrypted and inaccessible
- Sensitive rooms can opt out of history sharing entirely
- All key-sharing events are logged in audit trail

---

### 2. Infrastructure Provisioning & Automation Layer

#### Group Provisioning Workflow

```
┌─────────────────────────────────────────────────────────────────┐
│ GROUP CREATION REQUEST                                          │
│ (Authorized user submits form: group name, description, scope) │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│ ADMIN APPROVAL (Optional Workflow)                              │
│ • Admin reviews request                                         │
│ • Allocates budget/resources                                   │
│ • Approves or rejects                                          │
└────────────┬────────────────────────────────────────────────────┘
             │ (Approved)
             ▼
┌─────────────────────────────────────────────────────────────────┐
│ PROVISIONING AUTOMATION                                         │
│ (Terraform / Helm / Custom Orchestration)                       │
│                                                                 │
│ 1. Generate unique ethelo subdomain                            │
│    → ethelo{N}.demo.ca                                         │
│    → Check DNS availability                                    │
│    → Reserve in database                                       │
│                                                                 │
│ 2. Allocate infrastructure:                                    │
│    → Kubernetes pod or VM for Synapse                         │
│    → PostgreSQL instance (or namespace in shared cluster)     │
│    → Redis instance (optional)                                │
│    → S3 bucket for media storage                              │
│    → Resource limits/quotas                                   │
│                                                                 │
│ 3. Configure networking & security:                           │
│    → DNS A record → load balancer/ingress                    │
│    → TLS certificate (Let's Encrypt ACME)                    │
│    → Firewall rules (ingress/egress)                         │
│    → WAF rules (optional)                                     │
│                                                                 │
│ 4. Deploy Matrix instance:                                    │
│    → Generate homeserver config                              │
│    → Set signing key / server secret                         │
│    → Initialize database                                     │
│    → Deploy Synapse container                               │
│    → Run migrations                                          │
│                                                                 │
│ 5. Configure Matrix-specific settings:                        │
│    → Create admin user account (temporary)                    │
│    → Set room join rules (invite-only)                       │
│    → Configure moderation policies                           │
│    → Initialize system rooms (#general, etc.)               │
│    → Set up bot/automation accounts (optional)              │
│                                                                 │
│ 6. Register AT Protocol integration:                         │
│    → Create group record in AT Protocol service             │
│    → Link Ethelo subdomain → AT Protocol DID               │
│    → Provision Matrix-specific PDS (optional)              │
└────────────┬────────────────────────────────────────────────────┘
             │
             ▼
┌─────────────────────────────────────────────────────────────────┐
│ DEPLOYMENT COMPLETE & NOTIFICATION                              │
│ • Group admins receive access credentials                       │
│ • Invitation links generated                                    │
│ • Member enrollment begins                                      │
│ • Group is live at https://ethelo1.demo.ca                    │
└─────────────────────────────────────────────────────────────────┘
```

#### Infrastructure-as-Code (IaC) Example Structure

```
infrastructure/
├── terraform/
│   ├── main.tf                  # Root module
│   ├── groups/
│   │   ├── main.tf              # Group instance module
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── templates/
│   │       ├── synapse-config.j2
│   │       └── docker-compose.yml.j2
│   ├── shared/
│   │   ├── postgres-cluster.tf
│   │   ├── load-balancer.tf
│   │   └── dns-zone.tf
│   ├── monitoring/
│   │   ├── prometheus.tf
│   │   └── alerting.tf
│   └── tfvars/
│       └── canada-prod.tfvars
│
├── helm-charts/
│   ├── matrix-synapse/          # Custom Helm chart
│   │   ├── Chart.yaml
│   │   ├── values.yaml
│   │   ├── templates/
│   │   │   ├── deployment.yaml
│   │   │   ├── service.yaml
│   │   │   ├── configmap.yaml
│   │   │   ├── secret.yaml
│   │   │   └── ingress.yaml
│   │   └── values/
│   │       └── group-{N}-values.yaml
│   └── postgresql/
│
├── ansible/
│   ├── playbooks/
│   │   ├── provision-group.yml
│   │   ├── update-group.yml
│   │   └── destroy-group.yml
│   ├── roles/
│   │   ├── matrix-deployment/
│   │   ├── dns-management/
│   │   └── backup-restore/
│   └── inventory/
│       └── canadian-servers.ini
│
└── scripts/
    ├── provision-group.sh       # High-level orchestration
    ├── generate-certs.sh
    ├── create-admin-user.sh
    └── health-check.sh
```

#### API Trigger for Provisioning

```typescript
// POST /api/admin/groups/create
interface GroupCreationRequest {
  name: string;                      // "City Council Zoning"
  description: string;
  adminUserId: string;               // DID of group creator
  initialMembers?: string[];         // DIDs to auto-invite
  autoApprove?: boolean;             // Auto-approve if user has permission
  resourceTier?: 'small' | 'medium' | 'large';  // CPU/memory/storage
}

interface GroupCreationResponse {
  groupId: string;                   // UUID
  etheloDomain: string;              // "ethelo5.demo.ca"
  status: 'provisioning' | 'active';
  statusUrl: string;                 // Webhook to track progress
  groupUrl: string;                  // https://ethelo5.demo.ca
  matrixHomeserver: string;          // @user:ethelo5.demo.ca
}

// Webhook progress events
{
  "event": "infrastructure_allocated",
  "timestamp": "2025-10-16T14:30:00Z"
}
{
  "event": "dns_configured",
  "timestamp": "2025-10-16T14:31:00Z"
}
{
  "event": "synapse_deployed",
  "timestamp": "2025-10-16T14:32:00Z"
}
{
  "event": "ready",
  "groupUrl": "https://ethelo5.demo.ca",
  "timestamp": "2025-10-16T14:33:00Z"
}
```

---

### 3. Ethelo Subdomain & Identity Management

#### Subdomain Allocation Strategy

```
Base domain: demo.ca

Group subdomains:
├── ethelo1.demo.ca       → City Council
├── ethelo2.demo.ca       → Community Planning
├── ethelo3.demo.ca       → Transportation Committee
├── ethelo{N}.demo.ca     → Auto-allocated on group creation
│
└── Reverse DNS:
    ├── ethelo1.demo.ca is the Matrix homeserver
    ├── Users get @username:ethelo1.demo.ca
    └── Group AT Protocol DID → did:web:ethelo1.demo.ca
```

#### Identity Bridging: Matrix ↔ AT Protocol ↔ Bluesky

```
User: Alice

Within Group (Ethelo1):
├── Matrix ID: @alice:ethelo1.demo.ca
│   ├── Local part: alice
│   ├── Homeserver: ethelo1.demo.ca
│   ├── E2EE device keys: ✓ Registered
│   └── Room memberships: #general, #proposals, etc.
│
├── AT Protocol DID (Group-scoped):
│   ├── DID: did:web:ethelo1.demo.ca:alice
│   ├── Public key: (linked to Matrix key material)
│   ├── Delegate: Can post to public Bluesky via this identity
│   └── Scope: This group's posts only
│
└── Optional Bluesky Handle:
    ├── @alice.ethelo1.demo.ca (if elected for public)
    ├── OR @alice (via personal PDS, if they choose)
    └── Posts: Cross-posted via AT Protocol bridge

Mapping Database:
{
  "matrix_id": "@alice:ethelo1.demo.ca",
  "at_protocol_did": "did:web:ethelo1.demo.ca:alice",
  "bluesky_handle": "@alice.ethelo1.demo.ca",
  "real_name": "Alice Johnson",
  "email": "alice@example.com",
  "verified": true,
  "group_id": "ethelo1",
  "roles": ["member", "moderator"],
  "created_at": "2025-10-16T14:00:00Z"
}
```

#### Reverse Proxy & DNS Configuration

```nginx
# Central reverse proxy (Caddy/nginx)

# Wildcard catch for all group subdomains
server {
    server_name ~^ethelo(?<group_num>\d+)\.demo\.ca$;
    
    location / {
        # Route to appropriate group's Synapse instance
        # E.g., ethelo1.demo.ca → 10.0.1.50:8008
        proxy_pass http://synapse-group-${group_num}:8008;
        
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # WebSocket support for Matrix
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }
    
    # TLS via Let's Encrypt wildcard cert
    listen 443 ssl http2;
    ssl_certificate /etc/letsencrypt/live/demo.ca/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/demo.ca/privkey.pem;
}
```

---

### 4. Group Member Management & Moderation

#### Admin Dashboard Features

```
Group: "City Council Zoning Discussion" (ethelo1.demo.ca)

┌──────────────────────────────────────────────────────┐
│ MEMBER MANAGEMENT                                    │
├──────────────────────────────────────────────────────┤
│                                                      │
│ Members (47):                                        │
│ ┌─────────────────────────────────────────────────┐ │
│ │ Name            Role        Status   Actions    │ │
│ ├─────────────────────────────────────────────────┤ │
│ │ Alice Johnson   Admin       Active   [...]      │ │
│ │ Bob Chen        Moderator   Active   [...]      │ │
│ │ Carol Smith     Member      Active   [...]      │ │
│ │ David Lee       Member      Active   [...]      │ │
│ │ Eve Martinez    Member      Warned   [...]      │ │
│ │ Frank Brown     Member      Suspended [...]     │ │
│ │ Grace Wu        Member      Active   [...]      │ │
│ └─────────────────────────────────────────────────┘ │
│                                                      │
│ Bulk Actions:                                        │
│ ☑ Select All  [Remove] [Suspend] [Export]          │
│                                                      │
└──────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────┐
│ MODERATION LOG                                       │
├──────────────────────────────────────────────────────┤
│                                                      │
│ Recent Actions:                                      │
│ ┌─────────────────────────────────────────────────┐ │
│ │ Time       User  Action    Reason        By    │ │
│ ├─────────────────────────────────────────────────┤ │
│ │ 14:22:15   Eve   Warning   Inappropriate language │
│ │            Level: 1/3     Expires: 7 days      │ │
│ │            Message: "Please be respectful"     │ │
│ │                                                │ │
│ │ 13:45:00   Frank Suspended Spam violations (3) │ │
│ │            Level: Indefinite (until appeal)    │ │
│ │            Message: "Account suspended"        │ │
│ │                                                │ │
│ │ 12:30:00   Carol Invited   New member request  │ │
│ │            Email sent: carol@example.com       │ │
│ └─────────────────────────────────────────────────┘ │
│                                                      │
└──────────────────────────────────────────────────────┘
```

#### Member Management API

```typescript
// PUT /api/groups/{groupId}/members/{userId}
interface MemberManagementRequest {
  action: 'role' | 'warning' | 'suspend' | 'remove' | 'block';
  
  // For 'role' action
  newRole?: 'admin' | 'moderator' | 'member';
  
  // For 'warning' action
  warningLevel?: 1 | 2 | 3;  // Three strikes
  reason?: string;
  message?: string;           // Sent to user
  expiresIn?: number;         // Days (0 = permanent)
  
  // For 'suspend' action
  suspendUntil?: string;      // ISO date (null = permanent)
  appealable?: boolean;
  
  // For 'remove' action
  reason?: string;
}

interface WarningSystemResponse {
  userId: string;
  currentLevel: 1 | 2 | 3;
  history: Array<{
    level: number;
    reason: string;
    issuedAt: string;
    issuedBy: string;
    expiresAt: string;
  }>;
  // At level 3, automatic actions can be triggered
  // (e.g., 7-day suspension, or removal)
}
```

#### User-Initiated Actions: Blocking & Privacy

```typescript
// User can block other users in their group
// POST /api/groups/{groupId}/users/{userId}/blocks

interface BlockRequest {
  blockedUserId: string;
  reason?: string;  // For personal reference
}

// Effect in Matrix:
// - Blocked user cannot send DMs to blocking user
// - Blocked user's messages in group rooms appear as "[blocked user]"
// - No notification to blocked user that they're blocked
// - Can be undone by unblocking

// GET /api/groups/{groupId}/users/{userId}/blocks
// Returns list of blocked users
```

---

### 5. Threaded Discussion Model

#### Matrix Thread Support

Matrix natively supports threads via `m.in_reply_to` state events:

```
Room: #general-discussion (ethelo1.demo.ca)

Main Thread:
├── [14:00] Alice: "Should we approve the zoning variance?"
│   ├── [14:05] Bob: "I support it, here's why... [detailed reasoning]"
│   │   └── [14:08] Carol: "I disagree with Bob because..."
│   │       └── [14:10] David: "Carol makes a good point"
│   │
│   ├── [14:15] Eve: "Let's look at the environmental impact"
│   │   ├── [14:18] Frank: "The EIS shows..."
│   │   └── [14:20] Grace: "But we also need to consider..."
│   │
│   └── [14:30] Alice: "Let's vote on this. [Proposal Poll]"
│       ├── [14:32] Bob: "Vote: Yes"
│       ├── [14:33] Carol: "Vote: No"
│       ├── [14:34] David: "Vote: Yes"
│       ├── [14:35] Eve: "Vote: Abstain"
│       └── [14:36] Results: Yes: 2, No: 1, Abstain: 1

├── [14:45] Alice: "New topic: Traffic impacts"
│   └── [14:48] Frank: "We need to consider..."
│
└── [15:00] Bob: "Proposal voting is closed"
    └── [15:02] Grace: "When are results announced?"
```

#### Thread Features in Admin Interface

```typescript
// GET /api/groups/{groupId}/rooms/{roomId}/threads
interface ThreadQueryResponse {
  threads: Array<{
    rootEventId: string;
    rootMessage: string;
    author: string;
    createdAt: string;
    messageCount: number;
    lastActivityAt: string;
    tags: string[];           // User or admin-applied labels
    pinned: boolean;
    locked: boolean;          // Admin can lock thread
    
    recentMessages: Array<{
      eventId: string;
      sender: string;
      content: string;
      timestamp: string;
      reactions: Array<{ emoji: string; count: number }>;
      moderated: boolean;     // Flagged/hidden by moderator
    }>;
  }>;
}

// Admin can:
// - Pin important threads (stay at top)
// - Lock threads (prevent new replies)
// - Collapse/hide threads (for spam/off-topic)
// - Highlight threads (sticky threads)
// - Generate thread summaries (AI-assisted, optional)
```

---

### 6. Direct Messages (Between Group Members)

#### DM Architecture

```
Alice wants to DM Bob (both in ethelo1.demo.ca):

1. Create private room: !private-alice-bob:ethelo1.demo.ca
2. Invite both users
3. Set join_rules: invite
4. Enable E2EE: Megolm with perfect forward secrecy
5. Disable history for new users (privacy by default)

Features:
├── Encryption: E2E automatic for 1:1 rooms
├── Typing indicators: Live updates
├── Read receipts: Optional per-user setting
├── Message reactions: Emoji support
├── Media sharing: Images, files (uploaded to group's media server)
├── Voice/video: Optional via WebRTC bridge (Jitsi)
└── Blocking:
    │   If Alice blocks Bob:
    │   - Bob cannot send new messages
    │   - Alice doesn't see Bob's messages
    │   - Bob unaware he's blocked (privacy)
    │   - Alice can unblock anytime
    └── If both blocked: Room becomes read-only for both
```

#### DM User Interface

```typescript
// GET /api/groups/{groupId}/users/{userId}/dms
interface DMListResponse {
  conversations: Array<{
    roomId: string;
    otherUser: {
      userId: string;
      displayName: string;
      avatar?: string;
      onlineStatus: 'online' | 'offline' | 'idle';
    };
    lastMessage: {
      content: string;
      timestamp: string;
      sender: string;
      read: boolean;
    };
    unreadCount: number;
    isPinned: boolean;
    isBlocked: boolean;
    blockedBy: boolean;
    createdAt: string;
  }>;
}

// POST /api/groups/{groupId}/users/{userId}/dms/new
interface CreateDMRequest {
  targetUserId: string;
}

// Messages in DM are stored in Matrix
// WebSocket connection: /matrix/_matrix/client/r0/sync
// New messages pushed in real-time
```

---

### 7. AT Protocol & Bluesky Integration

#### Public Post Bridge

Group members can post to Bluesky (optionally) from within their group discussions:

```
Flow:
1. Member composes message in group room
2. Clicks "Post to Bluesky" button
3. Message is published to AT Protocol:
   {
     "type": "post",
     "text": "The city council should...",
     "createdAt": "2025-10-16T14:30:00Z",
     "authorDID": "did:web:ethelo1.demo.ca:alice",
     "groupReference": {
       "groupDID": "did:web:ethelo1.demo.ca",
       "groupName": "City Council Zoning",
       "roomId": "#general-discussion:ethelo1.demo.ca"
     }
   }
4. Post appears in:
   - AT Protocol relay (if relay federates it)
   - Bluesky (if user's Bluesky client subscribes to group's relay)
   - Potentially other AT Protocol apps
```

#### Custom AT Protocol Lexicon for Groups

```
Namespace: demo.groups.*

Core schemas:
├── demo.groups.group
│   ├── Fields:
│   │   ├── name: string
│   │   ├── description: string
│   │   ├── avatar?: blob
│   │   ├── memberCount: number
│   │   ├── createdAt: datetime
│   │   └── matrixHomeserver: string (ethelo{N}.demo.ca)
│   └── DID: did:web:ethelo{N}.demo.ca
│
├── demo.groups.member
│   ├── Fields:
│   │   ├── did: DID (member's DID)
│   │   ├── displayName: string
│   │   ├── joinedAt: datetime
│   │   ├── role: "admin" | "moderator" | "member"
│   │   └── status: "active" | "warned" | "suspended"
│   └── Collection: /demo.groups/members
│
├── demo.groups.post
│   ├── Fields:
│   │   ├── text: string
│   │   ├── threadRoot?: CID (for threaded replies)
│   │   ├── createdAt: datetime
│   │   ├── matrixEventId?: string (reference back to Matrix)
│   │   └── hashtags: string[]
│   └── Collection: /demo.groups/posts
│
└── demo.groups.warning
    ├── Fields:
    │   ├── targetDID: DID
    │   ├── level: 1 | 2 | 3
    │   ├── reason: string
    │   ├── issuedAt: datetime
    │   ├── issuedBy: DID
    │   └── expiresAt?: datetime
    └── Collection: /demo.groups/warnings
```

#### Syncing Group Activity to AT Protocol (Optional)

```
Goal: Enable federated discovery and cross-app interoperability

Option A: Lazy Sync (on-demand)
- When someone queries Bluesky for "demo.groups" posts
- Relay fetches posts from group's AT Protocol bridge service
- No constant sync overhead

Option B: Active Sync (periodic)
- Scheduled sync job polls group's AT Protocol records
- Updates Bluesky relay with new group posts
- Enables "trending groups" calculations

Option C: Hybrid
- Active sync for high-priority groups
- Lazy sync for less-active groups
```

---

### 8. Deployment Architecture (Kubernetes Example)

#### Cloud Infrastructure Setup (Canada-hosted)

```yaml
# DigitalOcean App Platform / AWS / Azure Canada region
---
namespace: democracy-groups
---

# PostgreSQL Operator for managing DB instances
apiVersion: v1
kind: ConfigMap
metadata:
  name: postgres-config
data:
  PGDATA: /var/lib/postgresql/data/pgdata
  backup_retention: "30"  # Keep 30-day backups

---
# Synapse Helm Release (for each group)
apiVersion: helm.fluxcd.io/v1
kind: HelmRelease
metadata:
  name: synapse-ethelo1
  namespace: democracy-groups
spec:
  chart:
    repository: https://charts.example.com/matrix
    name: synapse
    version: 1.0.0
  values:
    matrixImage:
      repository: matrixdotorg/synapse
      tag: v1.123.0
    
    homeserver:
      serverName: ethelo1.demo.ca
      logLevel: INFO
      
    postgresql:
      enabled: true
      auth:
        password: <secret-ref>
      primary:
        persistence:
          size: 50Gi
          storageClassName: ssd-encrypted
    
    media:
      persistence:
        size: 100Gi
        storageClassName: ssd-encrypted
      uploadMaxSize: "50M"
    
    synapse:
      log:
        level: INFO
      listeners:
        http:
          - port: 8008
            resources:
              - names: [client, federation]
      registration:
        enabled: false  # Manual/API-driven registration
      macaroonSecretKey: <secret-ref>
      signingKey: <secret-ref>
    
    ingress:
      enabled: true
      className: nginx
      hosts:
        - host: ethelo1.demo.ca
          paths:
            - path: /
              pathType: Prefix
      tls:
        - secretName: ethelo1-tls
          hosts:
            - ethelo1.demo.ca

---
# Backup CronJob
apiVersion: batch/v1
kind: CronJob
metadata:
  name: synapse-ethelo1-backup
spec:
  schedule: "0 2 * * *"  # 2 AM daily
  jobTemplate:
    spec:
      template:
        spec:
          serviceAccountName: backup-sa
          containers:
          - name: backup
            image: bitnami/postgresql:latest
            env:
            - name: PGPASSWORD
              valueFrom:
                secretKeyRef:
                  name: postgres-secret
                  key: password
            command:
            - /bin/sh
            - -c
            - |
              pg_dump -h postgres-ethelo1 -U synapse synapse_db | \
              gzip > /backups/synapse-ethelo1-$(date +%Y%m%d-%H%M%S).sql.gz
            volumeMounts:
            - name: backup-storage
              mountPath: /backups
          volumes:
          - name: backup-storage
            persistentVolumeClaim:
              claimName: backup-pvc
          restartPolicy: OnFailure
```

#### Load Balancing & High Availability

```yaml
# Reverse Proxy (Caddy or nginx-ingress)
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: matrix-ingress
  namespace: democracy-groups
  annotations:
    cert-manager.io/cluster-issuer: letsencrypt-prod
    nginx.ingress.kubernetes.io/websocket-services: synapse-service
    nginx.ingress.kubernetes.io/websocket-connect-timeout: "3600"
    nginx.ingress.kubernetes.io/websocket-read-timeout: "3600"
    nginx.ingress.kubernetes.io/websocket-send-timeout: "3600"
spec:
  ingressClassName: nginx
  tls:
  - hosts:
    - "*.demo.ca"
    secretName: wildcard-tls
  rules:
  - host: "ethelo1.demo.ca"
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: synapse-ethelo1
            port:
              number: 8008
  # Pattern repeats for ethelo2, ethelo3, etc.
```

---

### 9. Monitoring, Logging & Compliance

#### Observability Stack

```
┌────────────────────────────────────────┐
│ Prometheus (Metrics)                   │
│ • Group activity metrics               │
│ • Database performance                 │
│ • Synapse JVM metrics                  │
│ • Infrastructure utilization           │
└────────────────────────────────────────┘
              ↓
┌────────────────────────────────────────┐
│ Grafana (Dashboards)                   │
│ • Group health per-instance            │
│ • Message throughput                   │
│ • User activity heatmaps               │
│ • Moderation action frequency          │
└────────────────────────────────────────┘

┌────────────────────────────────────────┐
│ ELK / Loki (Log Aggregation)           │
│ • Synapse logs (all groups)            │
│ • Auth events                          │
│ • Moderation actions                   │
│ • API request/response logs            │
│ • Retention: 90 days                   │
└────────────────────────────────────────┘

┌────────────────────────────────────────┐
│ Sentry / Error Tracking                │
│ • Application exceptions               │
│ • Provisioning failures                │
│ • Bridge sync errors                   │
│ • Alert on critical issues             │
└────────────────────────────────────────┘

┌────────────────────────────────────────┐
│ Audit Logging (Compliance)             │
│ • Admin actions (user management)      │
│ • Moderation decisions                 │
│ • System changes (new groups)          │
│ • Access logs (who accessed what, when)│
│ • Immutable log store (S3)             │
└────────────────────────────────────────┘
```

#### Data Residency & Privacy Compliance

```
Canadian Data Sovereignty:
✓ All servers in Canada (AWS CA, Azure CA, or ThinkOn)
✓ Encryption at rest: AES-256
✓ Encryption in transit: TLS 1.3
✓ Database backups: Encrypted, stored in-country
✓ Media storage: Canada-based S3-compatible storage

Privacy by Default:
✓ Messages not logged beyond immediate display
✓ Metadata minimized (no profile tracking)
✓ User deletion: Full data removal within 30 days
✓ Right to data portability: Export format available
✓ DM history: User-configurable (default: 7 days)

Audit Trail:
✓ Admin actions: Logged with timestamp, actor, action, result
✓ Moderation: Full history with reasoning
✓ Access: Who logged in, when, from where
✓ Retention: 365 days (configurable)
```

---

### 10. API Reference (Orchestration & Admin)

#### Group Management API

```typescript
// Base: /api/v1/groups

// CREATE GROUP (with auto-provisioning)
POST /groups
{
  "name": "City Council Zoning",
  "description": "Discussion and voting on zoning variances",
  "adminDID": "did:web:example.com:alice",
  "resourceTier": "medium",
  "autoApprove": false,
  "metadata": {
    "jurisdiction": "Toronto",
    "type": "civic",
    "language": "en"
  }
}
→ Response:
{
  "id": "group-uuid-1234",
  "etheloDomain": "ethelo5.demo.ca",
  "status": "provisioning",
  "statusCheckUrl": "/groups/group-uuid-1234/status",
  "estimatedReadyTime": "2025-10-16T15:00:00Z"
}

// CHECK PROVISIONING STATUS
GET /groups/{groupId}/status
→ Response:
{
  "id": "group-uuid-1234",
  "status": "active",
  "completedSteps": [
    "subdomain_allocated",
    "infrastructure_provisioned",
    "database_initialized",
    "synapse_deployed",
    "tls_configured",
    "admin_user_created"
  ],
  "groupUrl": "https://ethelo5.demo.ca",
  "readyAt": "2025-10-16T14:59:30Z"
}

// LIST ALL GROUPS
GET /groups?limit=50&offset=0
→ Response:
{
  "total": 47,
  "groups": [
    {
      "id": "group-uuid-1",
      "name": "City Council Zoning",
      "etheloDomain": "ethelo1.demo.ca",
      "memberCount": 52,
      "createdAt": "2025-09-01T10:00:00Z",
      "admin": "Alice Johnson"
    },
    ...
  ]
}

// GET GROUP DETAILS
GET /groups/{groupId}
→ Response: (detailed group info)

// UPDATE GROUP SETTINGS
PATCH /groups/{groupId}
{
  "name": "City Council Zoning (Updated)",
  "description": "...",
  "maxMembers": 200,
  "settings": {
    "allowPublicJoin": false,
    "requireEmailVerification": true,
    "dmEnabled": true,
    "allowExternalPosts": true
  }
}

// DELETE GROUP (soft delete, with grace period)
DELETE /groups/{groupId}?gracePeriod=30
→ Sends notifications to all members
→ After 30 days, group is purged
```

#### Member Management API

```typescript
// GET GROUP MEMBERS
GET /groups/{groupId}/members?role=all&status=active
→ Response: List of members with roles, status, join dates

// ADD MEMBER
POST /groups/{groupId}/members
{
  "userDID": "did:web:example.com:bob",
  "displayName": "Bob Chen",
  "role": "member",
  "sendInvite": true,
  "inviteExpiresIn": 7  // days
}

// UPDATE MEMBER ROLE
PATCH /groups/{groupId}/members/{userId}
{
  "role": "moderator"
}

// ISSUE WARNING
POST /groups/{groupId}/members/{userId}/warnings
{
  "level": 1,
  "reason": "Inappropriate language",
  "message": "Please maintain a respectful tone",
  "expiresIn": 7
}

// GET MEMBER WARNINGS
GET /groups/{groupId}/members/{userId}/warnings
→ Response: Warning history

// SUSPEND MEMBER
POST /groups/{groupId}/members/{userId}/suspend
{
  "suspendUntil": "2025-10-30T00:00:00Z",
  "reason": "Repeated violations",
  "appealable": true
}

// REMOVE MEMBER
DELETE /groups/{groupId}/members/{userId}
{
  "reason": "Requested by member"
}
```

#### Room & Chat Management API

```typescript
// GET ROOMS IN GROUP
GET /groups/{groupId}/rooms
→ Response: All rooms (#general, #proposals, etc.)

// CREATE ROOM
POST /groups/{groupId}/rooms
{
  "name": "housing-policy",
  "topic": "Discussion of housing policy amendments",
  "joinRule": "invite",  // invite | public
  "preset": "private_chat"
}

// GET THREADS IN ROOM
GET /groups/{groupId}/rooms/{roomId}/threads
→ Response: List of threads with summaries

// PIN THREAD
POST /groups/{groupId}/rooms/{roomId}/threads/{threadId}/pin
{
  "pinnedBy": "admin-user-did",
  "priority": 1
}

// LOCK THREAD (prevent new replies)
POST /groups/{groupId}/rooms/{roomId}/threads/{threadId}/lock
{
  "lockedBy": "moderator-user-did",
  "reason": "Discussion concluded"
}

// HIDE/MODERATE MESSAGE
POST /groups/{groupId}/rooms/{roomId}/messages/{messageId}/moderate
{
  "action": "hide" | "redact" | "flag",
  "reason": "Violates community guidelines",
  "appealable": true
}
```

#### Moderation & Reporting API

```typescript
// REPORT MESSAGE / USER
POST /groups/{groupId}/reports
{
  "reportType": "message" | "user",
  "targetId": "message-event-id or user-did",
  "reason": "Harassment",
  "evidence": "Quote or context",
  "reporterDID": "did:..."
}
→ Response: Ticket ID for tracking

// GET MODERATION QUEUE
GET /groups/{groupId}/moderation/queue
→ Response: Pending reports and complaints

// RESOLVE REPORT
POST /groups/{groupId}/moderation/tickets/{ticketId}/resolve
{
  "action": "approve" | "dismiss" | "escalate",
  "reason": "...",
  "targetAction": "warn_user" | "suspend_user" | "remove_message",
  "moderatorDID": "..."
}

// APPEAL MODERATION ACTION
POST /groups/{groupId}/appeals
{
  "actionId": "warning-or-suspension-id",
  "reason": "I believe this was unfair because...",
  "userDID": "..."
}
```

#### Provisioning & Admin API

```typescript
// TRIGGER GROUP PROVISIONING (or polling-based)
POST /admin/provision
{
  "groupId": "group-uuid-1234"
}

// MANUALLY CREATE INFRASTRUCTURE
POST /admin/infrastructure
{
  "groupId": "group-uuid-1234",
  "action": "create",
  "config": {
    "resourceTier": "medium",
    "region": "ca-central-1",
    "backupEnabled": true
  }
}

// DESTROY INFRASTRUCTURE (cleanup after group deletion)
POST /admin/infrastructure
{
  "groupId": "group-uuid-1234",
  "action": "destroy",
  "confirmDeletion": true
}

// EXPORT GROUP DATA (for compliance/archival)
POST /admin/export
{
  "groupId": "group-uuid-1234",
  "format": "json" | "csv",
  "includeMessages": true,
  "includeUsers": true,
  "includeModeration": true
}
→ Response: Download link to encrypted archive
```

---

## Deployment Checklist

- [ ] **Infrastructure**
  - [ ] Kubernetes cluster (EKS/AKS/DO) in Canada
  - [ ] PostgreSQL managed service (or self-hosted)
  - [ ] S3-compatible object storage (media, backups)
  - [ ] DNS wildcard zone (*.demo.ca)
  - [ ] Load balancer / reverse proxy
  - [ ] Let's Encrypt certificate automation (wildcard)

- [ ] **Matrix Deployment**
  - [ ] Helm chart customization for multi-group setup
  - [ ] Synapse configuration templates (IaC)
  - [ ] Database initialization scripts
  - [ ] Admin user onboarding automation

- [ ] **Provisioning Automation**
  - [ ] Terraform modules for group infrastructure
  - [ ] Ansible playbooks for deployment
  - [ ] Provisioning API server
  - [ ] Webhook handlers for async status updates
  - [ ] CLI tools for manual provisioning (backup)

- [ ] **Identity & Bridging**
  - [ ] AT Protocol bridge service
  - [ ] DID registration service
  - [ ] Ethelo subdomain allocator
  - [ ] User mapping database

- [ ] **Monitoring & Security**
  - [ ] Prometheus + Grafana setup
  - [ ] Log aggregation (ELK/Loki)
  - [ ] Audit logging system
  - [ ] Backup automation (daily, encrypted)
  - [ ] Security scanning (Trivy, Snyk)
  - [ ] Rate limiting / DDoS protection

- [ ] **API & Integration**
  - [ ] REST API server (group management)
  - [ ] WebSocket server (real-time updates)
  - [ ] OAuth/OIDC provider (optional SSO)
  - [ ] Webhook system (provisioning events)

- [ ] **Documentation & Training**
  - [ ] Admin guides
  - [ ] User guides
  - [ ] API documentation
  - [ ] Runbooks for common operations

---

## Key Advantages of This Architecture

✅ **Full Data Sovereignty**: Each group's data in Canada, under local control  
✅ **Rapid Scalability**: New groups provisioned in minutes, not months  
✅ **End-to-End Encryption**: Matrix Megolm for all communications by default  
✅ **Modular & Federated**: Groups can join / federate if desired (future)  
✅ **Admin Control**: Powerful moderation, member management, warnings  
✅ **Open Ecosystem**: AT Protocol integration for public discourse  
✅ **Democratic Features**: Threading, voting proposals, member roles  
✅ **Compliance-Ready**: Audit logging, data residency, GDPR-compatible  

---

## Implementation Roadmap (Phases)

**Phase 1 (Weeks 1-4)**: Foundation & Single Group  
- Set up Kubernetes cluster in Canada
- Deploy single Synapse instance (pilot group)
- Build basic provisioning API
- AT Protocol identity layer

**Phase 2 (Weeks 5-8)**: Multi-Group Provisioning  
- Terraform modules for automation
- Ethelo subdomain system
- Provisioning UI / Admin dashboard
- Member management API

**Phase 3 (Weeks 9-12)**: Moderation & Features  
- Moderation dashboard
- Warnings system
- Threading enhancements
- DM blocking/privacy

**Phase 4 (Weeks 13-16)**: AT Protocol Integration & Polish  
- Public posting bridge
- Custom lexicon implementation
- Monitoring & observability
- Documentation & training

**Phase 5+**: Optimization & Federation  
- Relay federation (optional multi-country)
- AI-assisted moderation
- Advanced analytics
- Custom clients

---

## Technology Stack Summary

| Layer | Component | Technology |
|-------|-----------|-----------|
| **Chat** | Homeserver | Matrix Synapse (Python) |
| **Chat** | Database | PostgreSQL (14+) |
| **Chat** | Storage | S3-compatible (backblaze, wasabi, AWS S3) |
| **Identity** | DIDs | AT Protocol (did:web) |
| **Identity** | Key Management | Matrix key material + custom PDS |
| **Provisioning** | IaC | Terraform + Helm |
| **Provisioning** | Orchestration | Kubernetes + Helm Operator |
| **Provisioning** | Configuration | Ansible |
| **Provisioning** | API | REST (Node.js / Go / Rust) |
| **Networking** | Reverse Proxy | Caddy or nginx-ingress |
| **Networking** | DNS | Route53 / Cloudflare / local DNS |
| **Networking** | TLS | Let's Encrypt (cert-manager) |
| **Monitoring** | Metrics | Prometheus |
| **Monitoring** | Visualization | Grafana |
| **Monitoring** | Logs | ELK Stack or Grafana Loki |
| **Monitoring** | Tracing | Jaeger (optional) |
| **Deployment** | Cloud | AWS Canada / Azure Canada / DigitalOcean |
| **Deployment** | CI/CD | GitLab CI / GitHub Actions |

---

## Final Notes

This architecture delivers a production-grade platform for democratic engagement with strong privacy guarantees, full data sovereignty in Canada, and the flexibility to scale from a single group to hundreds of organizations. The combination of Matrix for secure communications and AT Protocol for public discourse creates a unique bridge between private group collaboration and open network participation on Bluesky and beyond.