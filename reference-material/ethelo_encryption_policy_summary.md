# Ethelo Groups: Encryption & History Policy - Implementation Summary

## Changes Made to Sprint Plan (Option 2: Admin-Controlled History Visibility)

### Overview of Change

The beta sprint plan has been updated to include **admin-configurable message history visibility** for new group members. This solves the critical UX problem where new members cannot decrypt or see existing messages due to Matrix Megolm's Perfect Forward Secrecy implementation.

---

## What Changed

### Sprint 2: Group Metadata Endpoints
**Developer A - Task 2.2** (+0.5 days, now 2.5 days instead of 2)

Added encryption policy fields to group database schema:
- `new_member_history_access` (full | partial | none)
- `partial_history_days` (default: 7, admin-configurable)
- `history_retention_days` (default: 90)
- `sensitive_rooms_config` (JSON for per-room overrides)

**New Endpoints**:
- `GET /groups/{id}/encryption-policy` - Retrieve current policy
- `PATCH /groups/{id}/encryption-policy` - Update policy

**Impact**: Sprint 2 Total: 7 → 7.5 days (minimal impact)

---

### Sprint 3: Matrix History Sharing Implementation
**Developer A - NEW Task 3.2** (+1.5 days)

Implements the core feature: sharing recent session keys with new members when they join.

**Functionality**:
- When member joins room, system retrieves recent Megolm session keys
- Keys are shared securely with new member's Matrix devices
- Amount of history shared depends on admin's configured policy
- All key-sharing events logged to audit trail for compliance

**Technical Details**:
- Uses Matrix API `_matrix/client/r0/rooms/{roomId}/encryption/keys`
- Respects per-room overrides (sensitive rooms can be excluded)
- Prevents keys older than `historyRetentionDays` from being shared
- Handles edge cases (new group with no history, member rejoin)

**Acceptance Criteria**: 
- New members decrypt and see messages from last 7 days (or configured policy)
- Audit trail records all key-shares
- Sensitive rooms can opt out entirely

**Impact**: Adds 1.5 days to Sprint 3 Developer A

---

### Sprint 3: Group Encryption Policy Settings UI
**Developer B - NEW Task 3.7** (+1 day)

Builds admin dashboard interface for managing encryption policy.

**Admin Controls**:
```
Dropdown: "New Member History Access"
├── Full (No limit - share all available keys)
├── Partial (Configurable days - default 7 days) ← RECOMMENDED
└── None (Only see messages from join time forward - most secure)

Input: "History Days" (1-90, default: 7)
Input: "History Retention" (1-365 days, when to delete old keys)

Advanced: Per-room overrides
├── #rules-violations → None (never share moderation logs)
├── #executive-session → None (private discussions)
└── #announcements → Full (important context always available)
```

**Features**:
- Inline help text explaining each option
- Warning: "Changing policy applies to future joins only"
- Toggle for "Apply to all rooms" vs "Custom per-room"
- Read-only audit log showing when policy changed

**Impact**: Adds 1 day to Sprint 3 Developer B

---

### Sprint 3: Updated Threading
**Developer A - Task 4.1** (+0.5 days, now 2 days instead of 1.5)

Enhanced thread implementation to use history policy intelligently.

**Thread-Specific Behavior**:
- New member joining a thread gets **full thread history** (all session keys for that thread)
- Locked/completed threads don't rotate keys → easier to share completely
- Active threads share keys per group's configured policy (usually full thread context)
- Maintains context for discussions across member join boundaries

**Benefit**: Discussions remain coherent and contextual regardless of when members joined

---

### Sprint 8: Documentation Updates
**Developer B - Task 8.5** (+0.5 days, now 2.5 days instead of 2)

Added encryption policy documentation to comprehensive guides.

**New Documentation Sections**:

**Admin Guide**:
- "Configuring Message History Visibility" subsection
- Explains Perfect Forward Secrecy / UX trade-off
- Policy recommendations per group type:
  - **Civic/Democratic groups** → Partial (7 days) - balances context and security
  - **Legal/Compliance groups** → None - maximum security
  - **Internal team groups** → Full - maximum usability
- Troubleshooting: "Members can't see old messages"

**Developer Guide**:
- "Encryption & Session Key Sharing Architecture" subsection
- Details of Megolm rotation and key-sharing flow
- API integration points

**User Guide**:
- Encryption transparency explanation
- "Why can't I see messages from before I joined?"

---

## Sprint Timing Impact

| Component | Before | After | Change |
|-----------|--------|-------|--------|
| **Sprint 2, Dev A** | 7 days | 7.5 days | +0.5 |
| **Sprint 3, Dev A** | 5 days | 6.5 days | +1.5 |
| **Sprint 3, Dev B** | 5.5 days | 6.5 days | +1 |
| **Sprint 4, Dev A** | 4.5 days | 5 days | +0.5 |
| **Sprint 8, Dev B** | 5 days | 5.5 days | +0.5 |

**Total Schedule Impact**: +4 days across entire 16-week project  
**Still achievable in 2-week sprints**: Yes, with manageable daily work

---

## Security & Privacy Implications

### What's Protected
✅ All messages remain **end-to-end encrypted** (users only)  
✅ New members cannot see pre-join history unless admin allows  
✅ Sensitive rooms can disable history sharing entirely  
✅ All key-sharing events are audited and logged  
✅ Session keys automatically expire (default: 90 days)

### UX vs Security Trade-off
- **Original design**: Perfect Forward Secrecy (PFS) maintained, but new members see blank history
- **Updated design**: Share recent keys with new members (slight PFS reduction) but context available
- **Admin choice**: Sensitive groups can disable sharing, accepting UX reduction for maximum security

### This is Intentional and Well-Known
- Slack, Discord, and other platforms make similar choices
- Trade-off is documented and configurable
- Admins educated through UI help text and documentation

---

## API Changes

### New Endpoints (Sprint 2-3)

```typescript
// Get current encryption policy
GET /groups/{id}/encryption-policy
Response: {
  newMemberHistoryAccess: "partial",
  partialHistoryDays: 7,
  historyRetentionDays: 90,
  threadHistoryBehavior: "full",
  sensitiveRoomsOverride: { "#rules-violations": "none" }
}

// Update encryption policy (admin only)
PATCH /groups/{id}/encryption-policy
Request: {
  newMemberHistoryAccess: "partial" | "full" | "none",
  partialHistoryDays: 7,
  historyRetentionDays: 90,
  sensitiveRoomsOverride: { ... }
}
Response: { success: true, appliedAt: "...", auditLogId: "..." }
```

### Modified Endpoints
- `PATCH /groups/{id}` - Now includes encryption policy in updates
- `GET /groups/{id}` - Returns current encryption policy as part of group details

### New Internal APIs
- Matrix server admin endpoint: Share session keys on member join
- Audit logging: Log all policy changes and key-sharing events

---

## User-Facing Changes

### For New Members
**Before**: "Sorry, history not available. [Blank screen]"  
**After**: Can see last 7 days of conversation context (or admin-configured duration)

### For Group Admins
**Before**: No control over history visibility  
**After**: Dashboard settings for configuring history policy per group

### For Sensitive Groups
**Before**: All groups treated the same  
**After**: Can set policy to "none" for maximum privacy (e.g., legal discussions)

---

## Quality Assurance Additions

### Testing (Sprint 3-4)
- [ ] Test session key sharing: new member joins → can decrypt recent messages
- [ ] Test policy enforcement: create group with "none" policy → new member sees no history
- [ ] Test per-room overrides: sensitive room marked "none" → no history shared
- [ ] Test expiration: keys older than retention window not shared
- [ ] Test thread context: member joins thread → sees full thread
- [ ] Load test: sharing keys to 100 new members simultaneously

### Documentation Testing
- [ ] Admin reads policy explanation → understands implications
- [ ] New member doesn't panic when they can't see ancient history
- [ ] DevOps can troubleshoot "why is history missing?"

---

## Success Metrics for Beta

✅ **Encryption & History Working**: New members see appropriate history level  
✅ **Admin Control Functional**: Can switch between Full/Partial/None  
✅ **Audit Trail Complete**: All key-shares logged and queryable  
✅ **Performance Acceptable**: Sharing keys to new members < 2 seconds  
✅ **Documentation Clear**: Admin guide explains trade-offs adequately  
✅ **Sensitive Rooms Protected**: Policy "none" prevents history sharing entirely

---

## Post-Beta Enhancements (Phase 2)

If users demand more advanced history management:

1. **Searchable Archive**: Full-text search across historical messages (encrypted separately)
2. **Message Expiration**: Auto-delete messages after N days
3. **Selective Export**: Members can export their chat history
4. **GDPR Right to Deletion**: Fully delete messages on request (not just archiving)

These are **not in beta scope** but documented for future consideration.

---

## Key Implementation Notes

**For Developer A (Backend)**:
- Matrix session key sharing is standard practice but not well-documented
- Reference: Matrix spec `e2e_room_keys` endpoint
- Plan spike: 2-3 hours learning Matrix key management APIs
- Main challenge: Timing of key-shares (must happen synchronously on join)

**For Developer B (Frontend)**:
- Admin UI is straightforward (dropdown + number inputs)
- Challenge: Explaining the policy clearly without technical jargon
- Use inline help icons (?) to explain each option
- Test with non-technical admin user (usability check)

**For Ops/Deployment**:
- Add cron job to delete expired session keys (monthly task)
- Monitor: key-sharing latency, audit log size
- Backup: encryption policy configs (part of group state)

---

## Questions Answered

**Q: Will encryption be weakened?**  
A: Slightly, by design. Very old messages (>90 days) remain fully protected. Recent message context becomes available. Admin controls allow opting out.

**Q: Can admins force history sharing on sensitive groups?**  
A: No. Sensitive rooms can be individually marked "no history sharing" regardless of group policy.

**Q: What if a member is removed, then re-joins?**  
A: They get fresh session keys (current policy applied). Can't see messages sent while they were gone (security feature).

**Q: Is this GDPR compliant?**  
A: Yes. Encryption policy respects data minimization. Right to deletion possible (future feature). Audit trail supports compliance requirements.

**Q: Can we change the policy later?**  
A: Yes. Applies to new joins forward. Doesn't retroactively change existing member access.

---

## Rollout Plan

1. **Sprint 2**: Database schema & API endpoints ready (invisibly)
2. **Sprint 3**: Feature fully implemented (private testing with admins)
3. **Beta**: Public release with documentation
4. **Week 1 of Beta**: Monitor key-sharing performance & member feedback
5. **Week 2 of Beta**: Adjust defaults if needed (e.g., 7 days → 14 days)

---

## References

- Matrix Encryption Spec: https://spec.matrix.org/latest/#end-to-end-encryption
- Megolm Protocol: https://spec.matrix.org/latest/client-server-api/#end-to-end-encryption
- Perfect Forward Secrecy: https://en.wikipedia.org/wiki/Forward_secrecy
- Similar implementations: Slack (14-day history), Discord (infinite for paying users)