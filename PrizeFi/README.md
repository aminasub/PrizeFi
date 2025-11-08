# PrizeFi Smart Contract

A prize-linked savings protocol built on the Stacks blockchain using Clarity smart contracts. PrizeFi allows users to deposit STX tokens and earn tickets for prize drawings while maintaining their principal deposits.

## 🎯 Overview

PrizeFi combines the security of savings with the excitement of winning prizes. Users deposit STX tokens, which remain accessible for withdrawal, while earning tickets that make them eligible for periodic prize drawings. A percentage of deposits automatically funds the prize pool, creating a sustainable reward system.

## ✨ Key Features

- **Prize-Linked Savings**: Deposit STX and keep your principal while competing for prizes
- **Ticket System**: Earn 1 ticket per 1 STX deposited
- **Flexible Withdrawals**: Withdraw your deposits anytime (pool active)
- **Automated Prize Pool**: 10% of each deposit contributes to the prize pool
- **Multiple Rounds**: Support for continuous prize drawings across rounds
- **Transparent Winners**: On-chain verification of all winners and prize amounts
- **Secure Claims**: Winners must claim prizes themselves with verification

## 🔄 How It Works

### For Users

1. **Deposit**: Users deposit STX (minimum 1 STX) into the contract
2. **Earn Tickets**: Receive tickets proportional to deposit amount (1 ticket per 1 STX)
3. **Prize Pool Growth**: 10% of each deposit goes to the prize pool
4. **Winner Selection**: Contract owner draws winners periodically
5. **Claim Prize**: Winners claim their prizes for their winning rounds
6. **Withdraw**: Users can withdraw their principal deposits anytime

### Prize Pool Mechanics

- **Contribution Rate**: 10% of every deposit
- **Accumulation**: Prize pool grows with each deposit
- **Distribution**: Winner receives the accumulated prize pool amount
- **Reset**: Prize pool resets to zero after each drawing
- **Additional Funding**: Owner can add extra funds to prize pool

### Ticket System

- **1 STX = 1 Ticket**: Simple 1:1 ratio
- **Cumulative**: Tickets accumulate with each deposit
- **Proportional Reduction**: Withdrawals reduce tickets proportionally
- **Eligibility**: Only users with tickets can win

## 📚 Contract Functions

### Public Functions (User)

#### `deposit`
Deposit STX tokens and receive tickets.

```clarity
(deposit (amount uint))
```

**Parameters:**
- `amount`: Amount of STX to deposit (minimum 1,000,000 micro-STX = 1 STX)

**Returns:** `(ok true)` on success

**Effects:**
- Transfers STX to contract
- Credits user account with deposit amount
- Assigns tickets (1 per STX)
- Adds 10% to prize pool
- Updates total deposits

**Example:**
```clarity
(contract-call? .prizefi deposit u5000000) ;; Deposit 5 STX
```

---

#### `withdraw`
Withdraw deposited STX tokens.

```clarity
(withdraw (amount uint))
```

**Parameters:**
- `amount`: Amount of STX to withdraw (minimum 1 STX)

**Returns:** `(ok true)` on success

**Requirements:**
- User must have sufficient deposited balance
- Amount must be at least minimum deposit

**Effects:**
- Reduces user's deposit balance
- Reduces user's tickets proportionally
- Transfers STX back to user
- Updates total deposits

**Example:**
```clarity
(contract-call? .prizefi withdraw u2000000) ;; Withdraw 2 STX
```

---

#### `claim-prize`
Claim prize winnings from a specific round.

```clarity
(claim-prize (round uint))
```

**Parameters:**
- `round`: The round number to claim prize from

**Returns:** `(ok true)` on success

**Requirements:**
- Caller must be the winner of specified round
- Prize must not have been claimed already
- Prize amount must be greater than zero

**Effects:**
- Marks prize as claimed
- Transfers prize amount to winner
- Updates total prizes distributed

**Example:**
```clarity
(contract-call? .prizefi claim-prize u5) ;; Claim prize from round 5
```

---

### Public Functions (Admin Only)

#### `draw-winner`
Select a winner for the current round.

```clarity
(draw-winner (winner principal))
```

**Parameters:**
- `winner`: Principal address of the winner

**Returns:** `(ok round)` - Returns the round number

**Requirements:**
- Only contract owner can call
- Winner must have at least 1 ticket
- Prize pool must be greater than zero

**Effects:**
- Records winner for current round
- Records prize amount for current round
- Increments to next round
- Resets prize pool to zero

**Example:**
```clarity
(contract-call? .prizefi draw-winner 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

---

#### `toggle-pool-status`
Enable or disable deposits.

```clarity
(toggle-pool-status)
```

**Returns:** `(ok true)` on success

**Requirements:**
- Only contract owner can call

**Effects:**
- Toggles pool active status
- When inactive, deposits are blocked
- Withdrawals still allowed when inactive

---

#### `fund-prize-pool`
Add additional funds to the prize pool.

```clarity
(fund-prize-pool (amount uint))
```

**Parameters:**
- `amount`: Amount of STX to add to prize pool

**Returns:** `(ok true)` on success

**Requirements:**
- Only contract owner can call
- Amount must be greater than zero

**Effects:**
- Transfers STX from owner to contract
- Increases prize pool

---

### Read-Only Functions

#### `get-user-deposit`
Get a user's total deposited amount.

```clarity
(get-user-deposit (user principal))
```

**Returns:** `uint` - Deposit amount in micro-STX

---

#### `get-user-tickets`
Get a user's ticket count.

```clarity
(get-user-tickets (user principal))
```

**Returns:** `uint` - Number of tickets

---

#### `get-total-deposits`
Get total deposits in the contract.

```clarity
(get-total-deposits)
```

**Returns:** `uint` - Total deposit amount

---

#### `get-prize-pool`
Get current prize pool amount.

```clarity
(get-prize-pool)
```

**Returns:** `uint` - Prize pool amount

---

#### `get-current-round`
Get the current round number.

```clarity
(get-current-round)
```

**Returns:** `uint` - Current round number

---

#### `get-round-winner`
Get the winner of a specific round.

```clarity
(get-round-winner (round uint))
```

**Returns:** `(optional principal)` - Winner's address or none

---

#### `get-prize-amount`
Get the prize amount for a specific round.

```clarity
(get-prize-amount (round uint))
```

**Returns:** `uint` - Prize amount

---

#### `is-pool-active`
Check if the pool is accepting deposits.

```clarity
(is-pool-active)
```

**Returns:** `bool` - Pool status

---

#### `has-claimed-prize`
Check if a user has claimed their prize for a round.

```clarity
(has-claimed-prize (user principal) (round uint))
```

**Returns:** `bool` - Claim status

---

#### `get-contract-balance`
Get the contract's STX balance.

```clarity
(get-contract-balance)
```

**Returns:** `uint` - Contract balance

---

## 🚀 Installation & Deployment

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet with STX tokens
- Basic understanding of Clarity and Stacks blockchain

### Local Development

1. **Clone or create project:**
```bash
clarinet new prizefi
cd prizefi
```

2. **Add the contract:**
```bash
# Copy the contract code to contracts/prizefi.clar
```

3. **Test locally:**
```bash
clarinet test
clarinet console
```

### Deployment to Testnet

1. **Configure deployment:**
```bash
# Edit Clarinet.toml with your testnet configuration
```

2. **Deploy:**
```bash
clarinet deploy --testnet
```

### Deployment to Mainnet

1. **Verify contract thoroughly**
2. **Audit security**
3. **Deploy:**
```bash
clarinet deploy --mainnet
```

**Important:** Test extensively on testnet before mainnet deployment!

---

## 💡 Usage Examples

### Example 1: User Deposits and Gets Tickets

```clarity
;; User deposits 10 STX
(contract-call? .prizefi deposit u10000000)

;; Check user's tickets (should be 10)
(contract-call? .prizefi get-user-tickets tx-sender)

;; Check user's deposit (should be 10000000)
(contract-call? .prizefi get-user-deposit tx-sender)
```

### Example 2: Drawing a Winner

```clarity
;; Owner draws winner
(contract-call? .prizefi draw-winner 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Check round winner
(contract-call? .prizefi get-round-winner u0)

;; Check prize amount
(contract-call? .prizefi get-prize-amount u0)
```

### Example 3: Winner Claims Prize

```clarity
;; Winner claims their prize from round 0
(contract-call? .prizefi claim-prize u0)

;; Verify claim
(contract-call? .prizefi has-claimed-prize tx-sender u0)
```

### Example 4: User Withdraws Deposit

```clarity
;; User withdraws 5 STX
(contract-call? .prizefi withdraw u5000000)

;; Check updated balance
(contract-call? .prizefi get-user-deposit tx-sender)

;; Check updated tickets (should be reduced)
(contract-call? .prizefi get-user-tickets tx-sender)
```

---

## 🔒 Security Considerations

### Access Control
- **Owner-only functions**: `draw-winner`, `toggle-pool-status`, `fund-prize-pool`
- **Winner-only functions**: `claim-prize` (only designated winner can claim)
- **User functions**: Protected by balance checks and validations

### Validation Checks
- Minimum deposit enforcement (1 STX)
- Sufficient balance verification before withdrawals
- Prize claim prevention after already claimed
- Winner eligibility verification (must have tickets)

### Potential Risks

1. **Centralization Risk**: Owner controls winner selection
   - **Mitigation**: Implement transparent selection process off-chain
   - **Future Enhancement**: Consider VRF (Verifiable Random Function) for on-chain randomness

2. **Winner Selection Bias**: Owner could favor specific addresses
   - **Mitigation**: Document selection methodology publicly
   - **Future Enhancement**: Implement provably fair random selection

3. **Prize Pool Timing**: Owner controls when drawings occur
   - **Mitigation**: Establish and publicize regular drawing schedule
   - **Future Enhancement**: Implement time-based automatic drawings

### Best Practices

- **Test Thoroughly**: Run comprehensive tests before mainnet deployment
- **Start Small**: Begin with lower deposit limits on mainnet
- **Monitor Activity**: Track deposits, withdrawals, and prize distributions
- **Communicate Clearly**: Inform users about drawing schedules and rules
- **Audit Contract**: Consider professional security audit before significant use

---

## 🧪 Testing

### Unit Tests

Create test file `tests/prizefi_test.ts`:

```typescript
import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.0.0/index.ts';
import { assertEquals } from 'https://deno.land/std@0.90.0/testing/asserts.ts';

Clarinet.test({
    name: "User can deposit STX and receive tickets",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get('deployer')!;
        const wallet1 = accounts.get('wallet_1')!;
        
        let block = chain.mineBlock([
            Tx.contractCall('prizefi', 'deposit', [types.uint(5000000)], wallet1.address)
        ]);
        
        block.receipts[0].result.expectOk();
        
        // Check tickets
        let tickets = chain.callReadOnlyFn('prizefi', 'get-user-tickets', 
            [types.principal(wallet1.address)], wallet1.address);
        tickets.result.expectUint(5);
    },
});

Clarinet.test({
    name: "Owner can draw winner and winner can claim prize",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const deployer = accounts.get('deployer')!;
        const wallet1 = accounts.get('wallet_1')!;
        
        // Deposit first
        let block = chain.mineBlock([
            Tx.contractCall('prizefi', 'deposit', [types.uint(10000000)], wallet1.address),
            Tx.contractCall('prizefi', 'draw-winner', [types.principal(wallet1.address)], deployer.address)
        ]);
        
        block.receipts[1].result.expectOk();
        
        // Claim prize
        let claimBlock = chain.mineBlock([
            Tx.contractCall('prizefi', 'claim-prize', [types.uint(0)], wallet1.address)
        ]);
        
        claimBlock.receipts[0].result.expectOk();
    },
});
```

### Running Tests

```bash
clarinet test
```

---

## ❓ FAQ

### General Questions

**Q: What is PrizeFi?**
A: PrizeFi is a prize-linked savings protocol where users can deposit STX tokens, earn tickets for prize drawings, and maintain access to their deposits.

**Q: Is my deposit safe?**
A: Yes, your deposit remains in the contract and can be withdrawn at any time (when pool is active). Only you can withdraw your deposit.

**Q: How are winners selected?**
A: Currently, the contract owner selects winners. Users with more tickets have conceptually higher chances, but selection is off-chain.

**Q: Can I lose my deposit?**
A: No, your principal deposit is never at risk. You can withdraw it anytime.

### Deposits & Withdrawals

**Q: What is the minimum deposit?**
A: The minimum deposit is 1 STX (1,000,000 micro-STX).

**Q: How many tickets do I get?**
A: You receive 1 ticket for every 1 STX deposited.

**Q: Can I deposit multiple times?**
A: Yes, deposits and tickets accumulate.

**Q: Can I withdraw partially?**
A: Yes, you can withdraw any amount (minimum 1 STX) up to your total deposit.

**Q: Do I lose tickets when I withdraw?**
A: Yes, tickets are reduced proportionally to your withdrawal.

### Prizes

**Q: How is the prize pool funded?**
A: 10% of every deposit goes to the prize pool. The owner can also add additional funds.

**Q: When are prizes drawn?**
A: Drawing schedule is determined by the contract owner. Check with the specific deployment for timing.

**Q: What happens if I win?**
A: You must call the `claim-prize` function with your winning round number to receive the prize.

**Q: Can I claim old prizes?**
A: Yes, prizes don't expire. You can claim anytime after winning.

**Q: What if I don't claim my prize?**
A: The prize remains in the contract until you claim it. It doesn't go to anyone else.

### Technical

**Q: Which Stacks network is this for?**
A: The contract works on both testnet and mainnet. Always test on testnet first.

**Q: Can I verify the contract?**
A: Yes, the contract is written in Clarity and is fully transparent on the Stacks blockchain.

**Q: What happens if the pool is deactivated?**
A: Deposits are blocked, but withdrawals and prize claims still work.

**Q: Is the contract upgradeable?**
A: No, Clarity contracts are immutable once deployed. Any changes require a new deployment.

---

## 📊 Contract Statistics Functions

Monitor your PrizeFi contract with these statistics:

```clarity
;; Total value locked
(get-total-deposits)

;; Current prize amount
(get-prize-pool)

;; Total prizes given out
(get-total-prizes-distributed)

;; Contract's total STX balance
(get-contract-balance)

;; Current round number
(get-current-round)
```

---

## 🛣️ Roadmap

### Phase 1 (Current)
- ✅ Basic deposit/withdraw functionality
- ✅ Ticket system
- ✅ Prize pool management
- ✅ Winner selection and claiming

### Phase 2 (Planned)
- ⏳ Implement VRF for provably fair random selection
- ⏳ Automated time-based drawings
- ⏳ Multiple prize tiers
- ⏳ Referral system

### Phase 3 (Future)
- ⏳ Integration with DeFi protocols for yield generation
- ⏳ Multi-token support
- ⏳ DAO governance for parameter adjustments
- ⏳ Mobile app integration

---

## 🤝 Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request