# Skill Bridge 🌉

A revolutionary decentralized skills marketplace and verification protocol on Stacks that connects skilled professionals with opportunities through blockchain-verified credentials, smart escrow payments, and reputation-based matching.

![Stacks](https://img.shields.io/badge/Stacks-2.0-purple)
![Clarity](https://img.shields.io/badge/Clarity-Smart%20Contract-blue)
![Marketplace](https://img.shields.io/badge/Skills-Marketplace-orange)
![Status](https://img.shields.io/badge/Status-Production%20Ready-success)
![Verification](https://img.shields.io/badge/Credentials-Blockchain%20Verified-green)

## 🚀 Overview

Skill Bridge revolutionizes the gig economy by creating a trustless marketplace where skills are verified on-chain, payments are secured through smart escrow, and reputations are immutable. No more fake credentials, payment disputes, or platform monopolies.

### Core Innovation

- **🎓 Verified Skills**: Multi-validator skill verification system
- **💼 Smart Escrow**: Automated milestone-based payments
- **⭐ Immutable Reputation**: On-chain reviews and ratings
- **🔒 Dispute Resolution**: Decentralized arbitration system
- **🏆 Premium Features**: Enhanced visibility for verified professionals
- **🌐 Global Access**: Borderless talent marketplace

## 🌟 Key Features

### 1. Professional Profiles
- **Skills Portfolio**: Up to 20 verified skills per profile
- **Experience Tracking**: Years of experience per skill
- **Portfolio Links**: IPFS-stored work samples
- **Reputation Score**: Aggregate rating from completed gigs

### 2. Skill Verification System
| Level | Validators Required | Trust Score |
|-------|-------------------|-------------|
| Unverified | 0 | 0% |
| Basic | 1-2 validators | 40% |
| Verified | 3+ validators | 100% |
| Expert | 5 validators | Premium Badge |

### 3. Gig Lifecycle
```
Post Gig → Receive Proposals → Accept Freelancer → Escrow Funds → Work Completed → Release Payment → Exchange Reviews
    ↓            ↓                   ↓                ↓              ↓                ↓                  ↓
 Define skills  Review profiles  Smart contract  Milestone track  Approve work  Auto-transfer  Build reputation
```

### 4. Fee Structure
| Service | Fee | Purpose |
|---------|-----|---------|
| Platform Fee | 2% | Sustain platform |
| Skill Verification | 5 STX | Validator incentives |
| Dispute Opening | 1 STX | Prevent spam |
| Premium Membership | 10 STX/month | Enhanced features |

## 💻 Smart Contract Interface

### Profile Management

#### `create-profile`
```clarity
(create-profile 
    (username "john_developer")
    (bio "Full-stack developer with 10 years experience"))
```

#### `add-skill`
```clarity
(add-skill 
    (skill-id u1) ;; Solidity Development
    (experience-years u5)
    (portfolio-uri "ipfs://QmPortfolio..."))
```

#### `request-verification`
```clarity
(request-verification (skill-id u1))
;; Pay 5 STX for verification process
```

### Gig Operations

#### `create-gig`
```clarity
(create-gig 
    (title "Smart Contract Development")
    (description "Need Clarity smart contract for DeFi protocol")
    (budget u50000000) ;; 50 STX
    (deadline u4320) ;; 30 days
    (skills-required (list u1 u2 u3))) ;; Required skill IDs
```

#### `submit-proposal`
```clarity
(submit-proposal 
    (gig-id u1)
    (amount u40000000) ;; 40 STX bid
    (timeline u2880) ;; 20 days
    (message "I have 5 years Clarity experience..."))
```

#### `accept-proposal`
```clarity
(accept-proposal 
    (gig-id u1)
    (freelancer 'SP2_FREELANCER))
;; Funds automatically moved to escrow
```

#### `complete-gig`
```clarity
(complete-gig (gig-id u1))
;; Releases payment minus 2% platform fee
```

### Reviews & Disputes

#### `submit-review`
```clarity
(submit-review 
    (gig-id u1)
    (reviewee 'SP2_FREELANCER)
    (rating u5)
    (comment "Excellent work, delivered on time"))
```

#### `open-dispute`
```clarity
(open-dispute 
    (gig-id u1)
    (reason "Work not delivered as specified"))
```

## 📊 Usage Examples

### For Freelancers
```clarity
;; Set up professional profile
(contract-call? .skill-bridge create-profile "alice_designer" "UI/UX Designer")

;; Add skills
(contract-call? .skill-bridge add-skill u5 u7 "ipfs://portfolio")

;; Get verified
(contract-call? .skill-bridge request-verification u5)

;; Browse and bid on gigs
(contract-call? .skill-bridge submit-proposal u10 u30000000 u1440 "Perfect fit for your needs")
```

### For Clients
```clarity
;; Post a gig
(contract-call? .skill-bridge create-gig 
    "Website Redesign" 
    "Modern redesign for e-commerce site"
    u100000000 ;; 100 STX budget
    u2880 ;; 20 days
    (list u5 u6)) ;; UI/UX and Frontend skills

;; Review proposals and hire
(contract-call? .skill-bridge accept-proposal u1 'SP_BEST_FREELANCER)

;; Complete and review
(contract-call? .skill-bridge complete-gig u1)
(contract-call? .skill-bridge submit-review u1 'SP_FREELANCER u5 "Great work!")
```

### For Validators
```clarity
;; Register as validator (admin only)
(contract-call? .skill-bridge add-validator tx-sender "Industry Expert")

;; Verify user skills
(contract-call? .skill-bridge verify-skill 'SP_USER u1)
;; Earn reputation points for validations
```

## 🎯 Skill Categories

### Technical Skills
- Blockchain Development (Clarity, Solidity, Rust)
- Web Development (React, Node.js, Python)
- Mobile Development (iOS, Android, Flutter)
- Data Science (ML, AI, Analytics)

### Creative Skills
- Graphic Design
- UI/UX Design
- Content Writing
- Video Production

### Business Skills
- Project Management
- Marketing
- Sales
- Consulting

## 🏆 Premium Membership Benefits

### For Freelancers
- ✅ Verified badge on profile
- ✅ Priority in search results
- ✅ Reduced platform fees (1% instead of 2%)
- ✅ Access to premium gigs
- ✅ Advanced analytics

### For Clients
- ✅ Access to verified talent pool
- ✅ Priority support
- ✅ Advanced filtering options
- ✅ Bulk posting capabilities
- ✅ Team collaboration features
