# Ethelo Groups Platform: Cost & Timeline Scenarios
## Development to Beta Release

---

## Executive Summary

Three realistic scenarios for delivering the Ethelo Groups Platform (Matrix-based encrypted chat + AT Protocol integration) from concept to production beta, with optimized hours using AI tooling.

| Scenario | Timeline | Team | Dev Cost | DevOps (Option A) | Infra Cost | Total (A) | Total (B*) |
|----------|----------|------|----------|---------|-----------|----------|-----------|
| **Lean** | 6 months | 2 devs | $63.7k | $8.0k | $6k | **$77.7k** | **$69.7k** |
| **Balanced** | 4 months | 2 + 1 PT DevOps | $44.8k | $34.6k | $4.8k | **$84.2k** | **$51.6k** |
| **Fast-Track** | 3 months | 4 devs + DevOps | $54.6k | $34.6k | $4.2k | **$93.4k** | **$60.3k** |

All figures **USD**, MRL Digital Studio special engagement rates, Canadian/US based developers.  
**Option A**: MRL sources DevOps at Canadian market rate ($80/hr) | **Option B\***: Client provides infrastructure person (MRL bills for oversight only)

---

## Cost Assumptions (Standardized Across Scenarios)

## Cost Assumptions (Standardized Across Scenarios)

### Developer Rates (MRL Digital Studio - Ethelo Engagement - CAD)
- **Senior Backend Developer - MRL Staff (Dev A)**: $56/hr CAD
- **Full-Stack/Frontend Developer - MRL Staff (Dev B)**: $42/hr CAD
- **Additional Full-Stack Developer - External Hire (Dev C, Fast-Track only)**: $77/hr CAD (Canadian market rate)
- **Additional Backend Developer - External Hire (Dev D, Fast-Track only)**: $63/hr CAD (Canadian market rate)
- **DevOps Specialist (if sourced by MRL - Option A)**: $112/hr CAD (Canadian market contractor rate)

**Basis**: MRL Digital Studio special rates for their own staff for reputation building. External hires at competitive Canadian market rates. DevOps at market contractor rate. All rates in CAD.

### Cloud Infrastructure (Monthly Estimate - CAD)
- **Kubernetes cluster** (2-4 nodes): $420-560
- **Managed PostgreSQL**: $280-420
- **S3/Object Storage**: $70-140
- **Monitoring/Logging stack**: $70-140
- **Load balancer/Reverse proxy**: $70-140
- **Staging environment (50% of prod)**: $490
- **Buffer (10%)**: $140
- **Total/month**: $1,540-1,890 → use **$1,680/month CAD** across scenarios

**Note**: Significantly cheaper than Bluesky hosting, roughly equivalent to single Mastodon instance. Client responsible unless explicitly included in proposal.

### AI Tooling Impact
- **Hours reduced by 10%** through strategic use of GitHub Copilot, Claude AI, and automated testing tools
- **Quality maintained**: Developers still review/test all AI-generated code
- **Realistic estimate**: Acceleration from code generation, boilerplate, documentation templates, test scaffolding

---

## Understanding the Three Scenarios: Efficiency Breakdown

### The Counterintuitive Math

All three scenarios accomplish the **same core work** (~2,160 hours of actual productive development). The difference is **how efficiently** those hours are used:

```
LEAN (6 months):
├── Billable hours: 3,096 (after 10% AI reduction)
├── Productive work: ~1,900 hours (62% efficiency)
├── Overhead: ~1,200 hours
│   ├── Infrastructure learning (no DevOps): 300 hrs
│   ├── Debugging delays: 250 hrs
│   ├── Sequential task blocking: 350 hrs
│   ├── Context switching: 150 hrs
│   └── Waiting for specs/feedback: 150 hrs
└── Result: Slow, with infrastructure becoming a pain point

BALANCED (4 months):
├── Billable hours: 1,584 (after 10% AI reduction)
├── Productive work: ~1,420 hours (90% efficiency)
├── Overhead: ~164 hours
│   ├── Normal coordination: 90 hrs
│   ├── Minor blockers: 45 hrs
│   └── Documentation review: 29 hrs
└── Result: Fast, smooth, infrastructure not a problem

FAST-TRACK (3 months):
├── Billable hours: 1,836 (after 10% AI reduction)
├── Productive work: ~1,640 hours (89% efficiency)
├── Overhead: ~196 hours
│   ├── Crunch coordination: 100 hrs
│   ├── Rework from mistakes: 60 hrs
│   └── Extra testing: 36 hrs
└── Result: Fastest, but team under pressure
```

### Why More Developers ≠ Proportionally More Hours

Adding developers with DevOps support **enables parallelization**, which means:
- **Lean**: 2 devs work sequentially on different features (blocked waiting for each other)
- **Balanced**: 3 people can work on completely independent tracks with DevOps removing infrastructure bottlenecks
- **Fast-Track**: 4 developers + 1 DevOps = maximum parallelization, but overlapping work causes some rework

---

## DevOps Options (All Scenarios)

### Option A: MRL Sources & Bills DevOps (Canadian Market Rates)
```
MRL hires DevOps contractor at Canadian market rate ($80/hr):
├── Lean: ~100 hours @ $80/hr = $8,000
├── Balanced: 432 hours @ $80/hr = $34,560
├── Fast-Track: 432 hours @ $80/hr = $34,560
└── Invoiced to Ethelo as project cost (not pass-through, MRL manages contractor)
```

**Why Market Rate**: MRL doesn't currently have in-house DevOps, so would need to hire contractor at competitive Canadian rates (~$75-85/hr for experienced DevOps). This is the actual cost MRL would incur.

### Option B: Client Provides Infrastructure Person
```
Ethelo provides their own DevOps/infrastructure person:
├── They work under MRL's technical direction
├── MRL bills for oversight/integration: $500-1,000/week (technical PM overhead)
├── Client saves $5-24k in contractor costs
├── Infrastructure person reports to both parties
└── Requires clear communication & access to MRL systems
```

**Recommendation**: Option A for Lean/Balanced (small overhead). Option B if Fast-Track (save $24k).

---

## Scenario 1: LEAN TIMELINE (6 Months, Lower Cost)

### Best For
- Budget-conscious organizations
- Teams that can wait
- Flexible deadline
- Client can provide infrastructure support

### Team Composition
```
├── Developer A (Backend Lead) - 26 weeks @ 35 hrs/week avg*
│   └── 910 hours @ $40/hr = $36,400
│   └── *Lower hours due to infrastructure learning delays
│
├── Developer B (Full-Stack) - 26 weeks @ 35 hrs/week avg*
│   └── 910 hours @ $30/hr = $27,300
│   └── *Lower hours due to waiting on infra decisions
│
└── DevOps (Optional - Option A or Option B)
    └── Option A: MRL sources contractor (pass-through ~$5,500)
    └── Option B: Client provides infrastructure person (MRL oversight ~$2,000)
```

**Total Billable Hours**: 1,820 hours (developers) + DevOps pass-through

### Timeline Breakdown

```
Month 1-2: Foundation (Weeks 1-8)
├── Infrastructure setup (longer, learning curve)
├── Synapse deployment & configuration
├── Database schema & API foundation
├── Basic UI (chat, auth)
└── Efficiency: 55% (infrastructure learning overhead)

Month 3-4: Core Features (Weeks 9-16)
├── Member management
├── Moderation system
├── Encryption policy (admin controls)
├── Threading & DMs
└── Efficiency: 85% (smoother, but sequential tasks)

Month 5: AT Protocol Integration (Weeks 17-20)
├── DIDs & lexicon
├── Public posting bridge
└── Efficiency: 75% (new territory, limited parallelization)

Month 6: Polish & Beta (Weeks 21-26)
├── Security hardening
├── Testing & monitoring
├── Documentation (basic)
└── Beta release
```

### Cost Breakdown

```
Development Costs:
├── Developer A (Backend): 910 hrs @ $56/hr CAD = $50,960
├── Developer B (Full-Stack): 910 hrs @ $42/hr CAD = $38,220
├── Subtotal Dev Cost: $89,180

DevOps (Choose One):
├── Option A: MRL sources contractor (Canadian market rate): $11,200
│   └── ~100 hours @ $112/hr CAD
└── Option B: Client provides infrastructure person: $2,800 (MRL oversight)

Cloud Infrastructure (6 months):
├── Month 1-2: Minimal ($840/mo) = $1,680
├── Month 3-6: Full ($1,680/mo) = $6,720
└── Subtotal Infra: $8,400

TOTAL LEAN (Option A): $108,780
TOTAL LEAN (Option B): $100,380 + client DevOps cost
```

### Risks & Tradeoffs

⚠️ **High Risk**:
- **Infrastructure learning**: Without DevOps, infrastructure becomes a bottleneck
- **Debugging delays**: Each infrastructure problem takes longer to solve
- **Sequential task blocking**: Dev A can't move forward until DB is ready, etc.

⚠️ **Medium Risk**:
- **Timeline creep**: Could extend to 7+ months if infrastructure problems occur

✅ **Mitigations**:
- Client provides infrastructure person (Option B) → eliminates major bottleneck
- Use managed services (RDS vs self-hosted) to reduce ops burden
- AI-assisted code generation reduces overall complexity

### Deliverable at 6 Months

- ✅ One production-ready group instance
- ✅ Core features (chat, moderation, DMs, encryption policy)
- ✅ AT Protocol integration (basic)
- ⚠️ Documentation minimal (basic runbooks only)
- ⚠️ Limited monitoring/observability
- ✅ Security considerations documented
- ⚠️ Test coverage 65%

---

## Scenario 2: BALANCED TIMELINE (4 Months, Recommended) ← BEST VALUE

### Best For
- Most organizations
- Sustainable pace
- Reasonable deadline
- Quality focus
- **Recommended choice**

### Team Composition

```
├── Developer A (Backend Lead) - 16 weeks @ 40 hrs/week
│   └── 640 hours @ $40/hr = $25,600
│   └── Full-time, architecture lead
│
├── Developer B (Full-Stack/Frontend) - 16 weeks @ 40 hrs/week
│   └── 640 hours @ $30/hr = $19,200
│   └── Full-time, UI/UX lead
│
└── Developer C (DevOps/Infrastructure Specialist) - 16 weeks @ 30 hrs/week
    └── Option A: MRL sources contractor
        └── 480 hours @ $50/hr = $24,000 (pass-through billing)
    └── Option B: Client provides infrastructure person
        └── MRL oversight/integration: $2,000-3,000
```

**Total Billable Hours (Dev)**: 1,280 hours | **DevOps**: Pass-through

### Timeline Breakdown

```
Week 1-2: Setup (2 weeks)
├── All three devs: Infrastructure, repos, CI/CD
├── Dev C leads, A & B assist (enable parallelization)
└── Efficiency: 85%

Week 3-4: Foundation (2 weeks)
├── Dev A: Synapse deployment & API foundation
├── Dev B: Chat UI skeleton & auth
├── Dev C: Database setup, monitoring, backups (PARALLEL)
└── Efficiency: 90%

Week 5-8: Core Features (4 weeks) - MAXIMUM PARALLELIZATION
├── Dev A: Member management API, moderation API
├── Dev B: Admin dashboard, member UI (PARALLEL)
├── Dev C: Helm charts, deployment automation (PARALLEL)
└── Efficiency: 92%

Week 9-12: Advanced Features (4 weeks)
├── Dev A: Encryption policy, DMs, threading API
├── Dev B: Encryption policy UI, DMs UI, threading UI (PARALLEL)
├── Dev C: Provisioning automation, backup testing (PARALLEL)
└── Efficiency: 92%

Week 13-14: AT Protocol Integration (2 weeks)
├── Dev A: DIDs, lexicon, public posting API
├── Dev B: Identity UI, publishing UI (PARALLEL)
├── Dev C: Relay integration, monitoring (PARALLEL)
└── Efficiency: 90%

Week 15-16: Polish & Release (2 weeks)
├── All: Security hardening, testing, bug fixes
├── Documentation complete
└── Beta release
```

**Key Advantage**: 3 developers can work in parallel. Infrastructure never becomes a blocker.

### Cost Breakdown

```
Development Costs:
├── Developer A (Backend): 640 hrs @ $56/hr CAD = $35,840
├── Developer B (Full-Stack): 640 hrs @ $42/hr CAD = $26,880
├── Subtotal Dev Cost: $62,720

DevOps (Choose One):
├── Option A: MRL sources contractor (Canadian market rate): $48,384
│   └── 432 hours @ $112/hr CAD
└── Option B: Client provides infrastructure person: $3,500 (MRL oversight)

Cloud Infrastructure (4 months):
├── $1,680/month × 4 = $6,720

TOTAL BALANCED (Option A): $117,824
TOTAL BALANCED (Option B): $72,940 + client DevOps cost
```

### Risks & Tradeoffs

✅ **Low Risk**:
- **Infrastructure support**: DevOps available full-time on Part-time hours
- **Parallelization**: Three developers don't block each other
- **Quality**: Time for testing (78%), documentation, security review

✅ **Sustainability**:
- 40-hour weeks (no crunch)
- No team burnout
- Good for Phase 2 knowledge transfer

### Efficiency Analysis

```
Cost per hour of actual productive work:

Balanced (Option A - MRL DevOps):
$84,200 ÷ 1,280 billable hours = $65.78/billable hour
92% efficiency = $71.50/hour of ACTUAL VALUE

Balanced (Option B - Client DevOps):
$51,600 ÷ 1,280 billable hours = $40.31/billable hour
92% efficiency = $43.80/hour of ACTUAL VALUE

Lean (Option A):
$77,700 ÷ 1,820 billable hours = $42.69/billable hour
62% efficiency = $68.86/hour of ACTUAL VALUE
(Why same as Balanced A? More hours, but 30% of them are wasted on learning/debugging)

Key insight: Balanced Option B is the BEST value because:
- Lowest cost per actual hour of work
- 92% efficiency (DevOps removes bottlenecks)
- Shortest timeline for that cost level
```

### Deliverable at 4 Months

- ✅ One production-ready group instance
- ✅ All core features (chat, moderation, DMs, encryption policy, threading)
- ✅ AT Protocol integration (full, with relay)
- ✅ Good documentation (user guide, admin guide, developer guide)
- ✅ Monitoring & observability operational
- ✅ 78% test coverage
- ✅ Security hardening complete
- ✅ Ready for Phase 2 planning

**← RECOMMENDED SCENARIO**

---

## Scenario 3: FAST-TRACK (3 Months, Market Speed)

### Best For
- Aggressive timeline
- Market/funding deadline pressure
- Well-funded organizations
- Willing to accept moderate crunch

### Team Composition

```
├── Developer A (Backend Lead - MRL Staff) - 12 weeks @ 45 hrs/week
│   └── 540 hours @ $40/hr = $21,600
│   └── Full-time, architecture lead
│
├── Developer B (Full-Stack/Frontend - MRL Staff) - 12 weeks @ 45 hrs/week
│   └── 540 hours @ $30/hr = $16,200
│   └── Full-time, UI/UX lead
│
├── Developer C (Full-Stack - EXTERNAL HIRE at market rate) - 12 weeks @ 45 hrs/week
│   └── 540 hours @ $55/hr = $29,700
│   └── Full-time, backend APIs + frontend integration
│
└── Developer D (Backend - EXTERNAL HIRE at market rate) - 12 weeks @ 40 hrs/week
    └── 480 hours @ $45/hr = $21,600
    └── Full-time, helps with API endpoints, testing, documentation
```

**Note**: Fast-Track requires 2 external developers since MRL staff (Dev A & B) are fully booked. Market-rate hires needed for timeline acceleration.

### Timeline Breakdown

```
Week 1: Setup & Kickoff (1 week)
├── All 4 devs: Infrastructure, repos, CI/CD
├── Rapid architecture review
└── Efficiency: 80%

Week 2-3: Foundation (2 weeks) - HEAVY PARALLELIZATION
├── Dev A & D: API server, database, Synapse config (different subsystems)
├── Dev B: Chat UI, auth flows
├── Dev C: Kubernetes, Terraform, CI/CD (PARALLEL to all)
└── Efficiency: 90%

Week 4-6: Core Features (3 weeks) - 4 DEVS = 4 WORKSTREAMS
├── Dev A: Member mgmt, moderation APIs
├── Dev D: Warnings system, additional APIs
├── Dev B: Admin dashboard, moderation UI
├── Dev C: Helm charts, automated backups
└── Efficiency: 92%

Week 7-9: Advanced Features (3 weeks)
├── Dev A: Encryption policy, threading APIs
├── Dev D: DMs API, testing suite
├── Dev B: Encryption policy UI, threading UI
├── Dev C: Provisioning automation
└── Efficiency: 93%

Week 10-11: AT Protocol Integration (2 weeks)
├── Dev A: DIDs, lexicon, public posting
├── Dev D: Public posting bridge, relay
├── Dev B: Identity UI, publish UI
├── Dev C: Relay configuration
└── Efficiency: 92%

Week 12: Polish & Release (1 week)
├── All: Final testing, bug fixes, security review
├── Concurrent: Documentation + deployment prep
└── Beta release
```

**Key Advantage**: 4 developers on 4 different subsystems simultaneously. Maximum velocity.

### Cost Breakdown

```
Development Costs:
├── Developer A (Backend): 540 hrs @ $40/hr = $21,600
├── Developer B (Full-Stack): 540 hrs @ $30/hr = $16,200
├── Developer D (Backend): 480 hrs @ $35/hr = $16,800
├── Subtotal Dev Cost: $54,600

DevOps (Choose One):
├── Option A: MRL sources contractor (Canadian market rate): $34,560
│   └── 432 hours @ $80/hr
└── Option B: Client provides infrastructure person: $1,500 (MRL light oversight)

Cloud Infrastructure (3 months):
├── $1,200/month × 3 = $3,600
├── Extra staging/load-test environment = $600
└── Subtotal Infra: $4,200

TOTAL FAST-TRACK (Option A): $93,360
TOTAL FAST-TRACK (Option B): $60,300 + client DevOps cost
```

### Risks & Tradeoffs

⚠️ **Medium Risk**:
- **Crunch fatigue**: 45-hour weeks for Devs A & B for 12 weeks (sustainable but intense)
- **Higher error rate**: More bugs possible under time pressure
- **Moderate tech debt**: Some corners cut (testing coverage drops to 72%)

✅ **Advantages**:
- **Fastest time to market**: 3 months vs 4 vs 6
- **Dedicated resources**: No shared resources, no context switching
- **DevOps dedicated**: Infrastructure never blocked

### Efficiency Analysis

```
Cost per hour of actual productive work:
$82,800 ÷ 1,620 billable hours = $51.10/billable hour
But: 91% efficiency = $51.10 ÷ 0.91 = $56.20/hour of ACTUAL VALUE
(Compare to Balanced: $73,600 ÷ 1,280 = $57.50/billable, 92% efficiency = $62.50/actual)

Interesting: Fast-Track is CHEAPER per billable hour but same actual value
Tradeoff: Speed costs in team fatigue, not money
```

### Deliverable at 3 Months

- ✅ One production-ready group instance
- ✅ All core features (chat, moderation, DMs, encryption policy, threading)
- ✅ AT Protocol integration (full)
- ⚠️ Documentation adequate but rushed (dev guide minimal)
- ✅ Monitoring operational
- ⚠️ Test coverage 72% (some edge cases untested)
- ⚠️ Moderate tech debt (will need refactoring in Phase 2)
- ✅ Beta release on schedule

---

## Comparison Table: Choose Your Scenario

| Factor | Lean | Balanced | Fast-Track |
|--------|------|----------|-----------|
| **Timeline** | 6 months | **4 months** | 3 months |
| **Dev Cost** | $63.7k | $44.8k | $54.6k |
| **DevOps (Option A)** | $5.5k | $24.0k | $24.0k |
| **Infra Cost** | $6.0k | $4.8k | $4.2k |
| **Total (Option A)** | **$75.2k** | **$73.6k** | **$82.8k** |
| **Total (Option B)** | **$69.7k*** | **$51.1k*** | **$60.3k*** |
| **Cost/Month** | $12.5k | $18.4k | $27.6k |
| **Developers** | 2 FT | 2 FT + 1 PT | 2 FT + 1 FT + 1 PT |
| **Billable Hours** | 1,820 | 1,280 | 1,620 |
| **Efficiency** | 62% | 92% | 91% |
| **Test Coverage** | 65% | 78% | 72% |
| **Documentation** | Minimal | Good | Adequate |
| **Tech Debt** | High | Low | Medium |
| **Team Fatigue** | Low | Low | Medium |
| **Risk Level** | High | Low | Medium |
| **Recommended** | ❌ No | ✅ **YES** | ⚠️ Only if deadline critical |

*Option B = Client provides infrastructure person, MRL bills for oversight only

---

## The Real Choice: Option A (MRL DevOps) vs Option B (Client DevOps)

### Option A: MRL Sources DevOps ($5.5k - $24k pass-through)
```
✓ MRL fully responsible for infrastructure
✓ Integrated, no communication overhead
✓ Can scale infrastructure as needed
✓ Clear escalation path
✗ Adds contractor cost
✗ MRL finds/vets contractor
```

### Option B: Client Provides Infrastructure Person ($1.5k - $2.5k MRL oversight)
```
✓ Significantly cheaper ($19.5k - $22.5k savings)
✓ Infrastructure person knows client's environment
✓ Client retains control
✓ Can transition to Phase 2 support easily
✗ Communication between MRL + client DevOps person required
✗ If client person is unavailable, project blocked
✗ MRL has less direct infrastructure control
```

**Recommendation**:
- **Option A**: If Ethelo wants MRL fully accountable
- **Option B**: If Ethelo has good internal/preferred infrastructure support (saves money, accelerates project)

---

## My Recommendation: BALANCED (4 Months, $51.6k-$84.2k) ← **CLEAR WINNER**

### Why This Makes Most Sense

1. **Best efficiency ratio**: 92% productive time vs 62% (Lean) or 88% (Fast-Track)
2. **Fast-Track is now 50% more expensive**: $127.9k (Option A) vs $84.2k (Balanced, Option A)
3. **Balanced saves money compared to Fast-Track**: $35.7k-$76.3k savings depending on options
4. **Sustainable pace**: 40-hour weeks, no crunch, team stays sharp
5. **Time is reasonable**: 4 months is fast but not aggressive
6. **Quality**: 78% test coverage, complete documentation
7. **DevOps support**: Infrastructure never becomes a bottleneck
8. **No external coordination**: MRL's own staff + 1 part-time DevOps
9. **Team health**: Ideal for Phase 2 continuation

### The Stark Difference: Fast-Track Reality

Fast-Track now requires **2 external hires at market rates**:
- Developer C (Full-Stack): $55/hr = $29,700
- Developer D (Backend): $45/hr = $21,600
- **External hires add +$51,300 in costs**

Plus Fast-Track risks:
- ⚠️ Onboarding 2 new developers in crunch timeline
- ⚠️ Communication overhead with team scattered across external contractors
- ⚠️ Quality issues when integrating external code
- ⚠️ Post-beta transition/handoff challenge
- ⚠️ MRL staff burned out from 45-hour weeks + managing externals

**Fast-Track is only viable if the deadline is truly non-negotiable and budget unlimited.**

### Balanced Timeline Value Prop

```
"For $51.6k and 4 months (Balanced Option B: client provides DevOps)
or $84.2k and 4 months (Balanced Option A: MRL sources DevOps), 
MRL Digital Studio delivers:

├── Production-ready Matrix group chat platform
├── Encrypted end-to-end by default
├── Admin moderation & member management
├── AT Protocol integration (public posting to Bluesky)
├── Provisioning automation framework
├── Operational monitoring & backups
├── Full documentation
├── Ready for Phase 2 (multi-group provisioning, advanced features)
└── Delivered at sustainable pace with NO team burnout
   └── Using MRL's proven team (Dev A + Dev B) + stable DevOps support"
```

---

## Option Comparison: Which DevOps Option?

### Option A: MRL Sources DevOps Contractor ($8k-$34.6k)
```
MRL hires qualified DevOps contractor (Canadian market, ~$80/hr):
✓ MRL fully responsible for infrastructure
✓ Integrated team, no communication overhead
✓ Can scale infrastructure as needed
✓ Clear escalation path
✗ Adds contractor cost ($8k-$34.6k depending on scenario)
✗ MRL manages contractor finding/vetting

Cost impact:
├── Lean: +$8,000
├── Balanced: +$34,560 (432 hours for PT role)
└── Fast-Track: +$34,560
```

### Option B: Client Provides Infrastructure Person ($1.5k-$2.5k MRL oversight)
```
Ethelo provides their own DevOps/infrastructure person:
✓ Significantly cheaper ($6.5k-$32k savings vs Option A)
✓ Infrastructure person knows client's environment
✓ Client retains control of infrastructure decisions
✓ Can transition to Phase 2 support easily
✓ Person becomes long-term infrastructure owner post-beta
✗ Communication between MRL developers + client DevOps required
✗ If client person is unavailable, project could be blocked
✗ MRL has less direct infrastructure control (advisory only)

Cost impact:
├── Lean: $2,000 (MRL oversight only)
├── Balanced: $2,500 (MRL oversight only)
└── Fast-Track: $1,500 (MRL light oversight)
```

**Recommendation**:
- **Option A**: If Ethelo has no infrastructure expertise and wants MRL fully accountable
- **Option B**: If Ethelo has good internal infrastructure support or a preferred contractor (saves significant money)

---

## Post-Beta Costs (Not Included)

For context, post-beta operational costs (monthly, ongoing):

```
Infrastructure:
├── Cloud services: $1,200/month
├── Certificate management: $0 (Let's Encrypt)
└── Total: ~$1,200/month

Staffing (ongoing, if Option A):
├── Part-time DevOps (10 hrs/week): $26,000/year
├── Part-time Backend Support (5 hrs/week): $37,700/year
└── Total: ~$63,700/year

Annual Post-Beta: ~$78,900/year

Staffing (ongoing, if Option B):
├── Client infrastructure person (their cost)
├── Part-time Backend Support (5 hrs/week): $37,700/year
└── Total: ~$38,900/year (for MRL)
```

---

## Phase 2 (After Beta): Multi-Group Provisioning

Estimated effort to move from 1 group to N groups:

```
Timeline: 2-3 months (1-2 devs, part-time infrastructure person)
Cost: $35k-56k CAD (using same rates, less infrastructure complexity)

Adds:
├── Self-service group creation UI
├── Multi-group admin dashboard
├── Terraform automation (groups on-demand)
├── Relay federation (optional)
└── Advanced analytics
```

---

## Quick Decision Framework

### Choose LEAN ($100.4k-$108.8k CAD, 6 months) if:
- Budget is extremely tight AND
- 6-month timeline is acceptable AND
- Client can provide infrastructure support (Option B saves $8.4k)
- **Reality check**: Only choose if timeline is genuinely flexible

### Choose BALANCED ($72.9k-$117.8k CAD, 4 months) if: ← **STRONGLY RECOMMENDED**
- You want best efficiency & value ✓
- 4-month timeline works ✓
- Quality & documentation important ✓
- **Best choice overall**: Balanced Option B ($72.9k CAD) if client has infrastructure person
- **Cost-effective**: Balanced Option A ($117.8k CAD) still reasonable if MRL handles everything
- **This is the clear winner**

### Choose FAST-TRACK ($132.7k-$179.0k CAD, 3 months) if:
- **Very hard deadline in 3 months** (business critical) AND
- Budget allows for 50%+ higher cost AND
- Can tolerate external team coordination challenges AND
- Need speed at ANY cost
- **NOT recommended**: Expensive, risky, high team fatigue
- **Only viable alternative**: Balanced with compressed sprint (compress 4 months to 3.5-3.8 months)

---

## Questions for Ethelo

To finalize the proposal:

1. **Which scenario fits best?** (Lean / Balanced / Fast-Track)
2. **DevOps: Option A or Option B?** (MRL sources vs Client provides)
3. **Infrastructure region?** (AWS Canada, AWS US, Azure, etc.)
4. **Security audit needed?** (Add $15-20k for external review)
5. **Phase 2 timeline?** (When would multi-group provisioning be needed?)
6. **Team availability?** (Can Ethelo provide design/product feedback regularly?)

---

## Assumptions & Disclaimers

This estimate assumes:
- ✅ Team starts immediately (no long sales cycle)
- ✅ Client available for design decisions (not a blocking issue)
- ✅ No major third-party API changes during development
- ✅ 10% time savings from AI tooling (GitHub Copilot, Claude, automated testing)
- ✅ Cloud infrastructure is standard AWS/Azure Canada/US
- ✅ No external security audit included (can add for $15-20k)
- ✅ No custom branding/white-labeling (standard, clean design)
- ✅ Linux/macOS development environment
- ⚠️ Not including client travel, legal, or procurement overhead
- ⚠️ Assumes stable scope (scope creep = extended timeline/cost)

**Flexibility**: These are estimates, not fixed quotes. Recommend month-to-month check-ins to track against estimates. ±15% variance is normal based on team velocity and technical discoveries.