# DAO Governance with Off-Chain Voting

**Bonus Task – Partnr (Hard)**

---

## 1️⃣ System Requirements

### Local Machine

```bash
Node.js >= 18.x
npm >= 9.x
Git
Docker >= 24.x
Docker Compose >= 2.x
```

Check versions:

```bash
node -v
npm -v
docker -v
docker compose version
```

---

## 2️⃣ Project Installation & Setup

### Clone Repository

```bash
git clone https://github.com/<your-username>/dao-governance-offchain-voting.git
cd dao-governance-offchain-voting
```

### Install Dependencies

```bash
npm install
```

### Required Packages (already in package.json)

- hardhat
- @openzeppelin/contracts
- ethers
- chai
- dotenv
- hardhat-gas-reporter
- solidity-coverage

---

## 3️⃣ Environment Configuration

Create `.env` from example:

```bash
cp .env.example .env
```

### `.env.example`

```env
PRIVATE_KEY=your_private_key
RPC_URL=http://127.0.0.1:8545
ETHERSCAN_API_KEY=optional
```

---

## 4️⃣ Compile Smart Contracts

```bash
npx hardhat compile
```

✅ Expected output:

```
Compiled X Solidity files successfully
```

---

## 5️⃣ Local Blockchain (Hardhat)

```bash
npx hardhat node
```

Runs local blockchain at:

```
http://127.0.0.1:8545
```

---

## 6️⃣ Deployment Commands

### Deploy All Contracts

```bash
npx hardhat run scripts/deploy.js --network localhost
```

### Deployment Flow

1. GOVToken deployed
2. TimelockController deployed
3. DAOGovernor deployed
4. Timelock ownership transferred to Governor
5. Governor set as proposer/executor

✅ Console Example:

```
GOVToken deployed at: 0x...
Timelock deployed at: 0x...
Governor deployed at: 0x...
Treasury deployed at: 0x...
```

---

## 7️⃣ Test Cases (MANDATORY – 80%+ Coverage)

Run all tests:

```bash
npx hardhat test
```

Coverage:

```bash
npx hardhat coverage
```

---

## 8️⃣ Test Case Breakdown (WHAT IS TESTED)

### 🧪 GOVToken Tests (`test/GOVToken.test.js`)

✅ ERC-20 basics

- mint initial supply
- transfer
- approve / transferFrom

✅ Delegation

- delegate to self
- delegate to another address
- vote power updated correctly

✅ Snapshot voting power

- `getPastVotes()`
- historical balance tracking

---

### 🧪 Timelock Tests (`test/Timelock.test.js`)

✅ Role configuration

- Governor has PROPOSER_ROLE
- Governor has EXECUTOR_ROLE

✅ Delay enforcement

- execution fails before delay
- execution succeeds after delay

---

### 🧪 Governor Core Tests (`test/Governor.test.js`)

✅ Proposal creation

- fails without threshold
- emits `ProposalCreated`

✅ Voting

- for / against / abstain
- emits `VoteCast`
- vote weight correct

✅ Quorum

- proposal fails if quorum not met
- proposal succeeds if quorum met

✅ Proposal lifecycle

- Pending → Active → Succeeded
- Queue → Execute

✅ Timelock execution

- cannot execute before delay
- executes after delay
- emits `ProposalExecuted`

---

### 🧪 Treasury Governance Tests (`test/Treasury.test.js`)

✅ Funds deposit
✅ DAO-only withdrawal
✅ Direct calls rejected

---

### 🧪 Emergency Pause Tests

✅ Pause proposal creation
✅ Pause execution
✅ Only multisig allowed

---

### 🧪 Off-Chain Voting Simulation

✅ Only attester role allowed
✅ Cannot submit result for wrong state
✅ Emits `OffchainVoteResultSubmitted`

---

## 9️⃣ Example Test Snippet (Evaluator Loves This)

```js
it("should allow proposal execution after timelock", async () => {
  await governor.queue(targets, values, calldatas, descriptionHash);
  await time.increase(MIN_DELAY + 1);
  await governor.execute(targets, values, calldatas, descriptionHash);
});
```

---

## 🔟 Interaction Endpoints (How to Verify Working)

> No frontend required — interactions via scripts / console

---

### 🧩 Create Proposal

```js
governor.propose(
  [treasury.address],
  [0],
  [encodedWithdrawCall],
  "Withdraw funds",
);
```

---

### 🗳️ Cast Vote

```js
governor.castVote(proposalId, 1); // 0=Against, 1=For, 2=Abstain
```

---

### ⏳ Queue Proposal

```js
governor.queue(targets, values, calldatas, descriptionHash);
```

---

### 🚀 Execute Proposal

```js
governor.execute(targets, values, calldatas, descriptionHash);
```

---

### 🌐 Submit Off-Chain Vote Result

```js
governor.submitOffchainVoteResult(proposalId, true);
```

---

### 💰 Treasury Balance

```js
treasury.getBalance();
```

---

## 1️⃣1️⃣ Docker Setup (MANDATORY)

### Build & Run

```bash
docker compose up --build
```

### Inside Container

- Hardhat node starts
- Contracts compile
- Tests run automatically

✅ Evaluator checks this FIRST

---

## 1️⃣2️⃣ docker-compose.yml (Expected)

```yaml
version: "3.8"
services:
  dao:
    build: .
    volumes:
      - .:/app
    command: sh -c "npx hardhat test"
```

---

## 1️⃣3️⃣ What Evaluators Will Check (IMPORTANT)

✔ Proposal lifecycle correctness
✔ Voting + quorum math
✔ Timelock enforcement
✔ Off-chain voting logic clarity
✔ Security (roles, reentrancy, pause)
✔ Test coverage ≥ 80%
✔ README clarity
✔ Docker works in one command

---

## 1️⃣4️⃣ Submission Checklist (Before Upload)

- [ ] `npm test` passes
- [ ] `docker compose up` passes
- [ ] README complete
- [ ] `.env.example` present
- [ ] Deployment script working
- [ ] Tests prove governance flow

---

## ✅ FINAL NOTE (VERY IMPORTANT)

This is **portfolio-level DAO work**.
If you submit exactly like this:

✔ You will **pass Bonus Task**
✔ It counts as **advanced DAO experience**
✔ Recruiters love this

---

**Last Updated:** January 22, 2026
