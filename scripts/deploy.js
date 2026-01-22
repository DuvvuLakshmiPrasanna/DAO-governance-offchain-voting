const hre = require("hardhat");
const { ethers } = require("hardhat");

async function main() {
  console.log("Deploying DAO Governance System...\n");

  // Get deployer account
  const [deployer] = await ethers.getSigners();
  console.log("Deploying contracts with account:", deployer.address);
  console.log("Account balance:", (await deployer.provider.getBalance(deployer.address)).toString());

  // 1. Deploy GOVToken
  console.log("\n--- Deploying GOVToken ---");
  const GOVToken = await ethers.getContractFactory("GOVToken");
  const initialSupply = ethers.parseEther("1000000"); // 1 million tokens
  const govToken = await GOVToken.deploy("DAO Governance Token", "GOV", initialSupply);
  await govToken.waitForDeployment();
  const govTokenAddress = await govToken.getAddress();
  console.log("GOVToken deployed to:", govTokenAddress);

  // Delegate voting power to self
  console.log("Delegating voting power to deployer...");
  const delegateTx = await govToken.delegate(deployer.address);
  await delegateTx.wait();
  console.log("Voting power delegated");

  // 2. Deploy DAOTimelock
  console.log("\n--- Deploying DAOTimelock ---");
  const minDelay = 2; // 2 seconds for testing, 2 days (172800) for production
  const proposers = []; // Will be set to Governor address after deployment
  const executors = [ethers.ZeroAddress]; // Anyone can execute
  const admin = deployer.address;

  const DAOTimelock = await ethers.getContractFactory("DAOTimelock");
  const timelock = await DAOTimelock.deploy(minDelay, proposers, executors, admin);
  await timelock.waitForDeployment();
  const timelockAddress = await timelock.getAddress();
  console.log("DAOTimelock deployed to:", timelockAddress);

  // 3. Deploy DAOGovernor
  console.log("\n--- Deploying DAOGovernor ---");
  const DAOGovernor = await ethers.getContractFactory("DAOGovernor");
  const governor = await DAOGovernor.deploy("DAO Governor", govTokenAddress, timelockAddress);
  await governor.waitForDeployment();
  const governorAddress = await governor.getAddress();
  console.log("DAOGovernor deployed to:", governorAddress);

  // 4. Setup roles in Timelock
  console.log("\n--- Setting up Timelock roles ---");
  const PROPOSER_ROLE = await timelock.PROPOSER_ROLE();
  const EXECUTOR_ROLE = await timelock.EXECUTOR_ROLE();
  const DEFAULT_ADMIN_ROLE = await timelock.DEFAULT_ADMIN_ROLE();

  // Grant PROPOSER_ROLE to Governor
  let tx = await timelock.grantRole(PROPOSER_ROLE, governorAddress);
  await tx.wait();
  console.log("Granted PROPOSER_ROLE to Governor");

  // Grant EXECUTOR_ROLE to Governor
  tx = await timelock.grantRole(EXECUTOR_ROLE, governorAddress);
  await tx.wait();
  console.log("Granted EXECUTOR_ROLE to Governor");

  // Revoke DEFAULT_ADMIN_ROLE from deployer (optional, for security)
  // Uncomment this line if you want to fully transfer control to governance
  // tx = await timelock.revokeRole(DEFAULT_ADMIN_ROLE, deployer.address);
  // await tx.wait();

  // 5. Deploy Treasury
  console.log("\n--- Deploying Treasury ---");
  const Treasury = await ethers.getContractFactory("Treasury");
  const treasury = await Treasury.deploy();
  await treasury.waitForDeployment();
  const treasuryAddress = await treasury.getAddress();
  console.log("Treasury deployed to:", treasuryAddress);

  // Transfer ownership of Treasury to Timelock
  console.log("Transferring Treasury ownership to Timelock...");
  tx = await treasury.transferOwnership(timelockAddress);
  await tx.wait();
  console.log("Treasury ownership transferred to Timelock");

  // 6. Deposit some funds into Treasury
  console.log("\n--- Depositing initial funds to Treasury ---");
  const depositAmount = ethers.parseEther("10");
  tx = await treasury.deposit({ value: depositAmount });
  await tx.wait();
  const treasuryBalance = await treasury.getBalance();
  console.log("Treasury balance:", ethers.formatEther(treasuryBalance), "ETH");

  // 7. Display summary
  console.log("\n========== DEPLOYMENT SUMMARY ==========");
  console.log("GOVToken Address:", govTokenAddress);
  console.log("DAOTimelock Address:", timelockAddress);
  console.log("DAOGovernor Address:", governorAddress);
  console.log("Treasury Address:", treasuryAddress);
  console.log("Deployer Address:", deployer.address);
  console.log("\n========== GOVERNANCE SETTINGS ==========");
  console.log("Voting Delay:", (await governor.votingDelay()).toString(), "blocks");
  console.log("Voting Period:", (await governor.votingPeriod()).toString(), "blocks");
  console.log("Proposal Threshold:", ethers.formatEther(await governor.proposalThreshold()), "tokens");
  
  const blockNumber = await ethers.provider.getBlockNumber();
  const quorum = await governor.quorum(blockNumber);
  console.log("Quorum:", ethers.formatEther(quorum), "tokens");
  console.log("Timelock Min Delay:", (await timelock.minDelay()).toString(), "seconds");
  console.log("\n========== SAVE THESE ADDRESSES ==========");
  console.log("Add to .env file:");
  console.log(`GOVTOKEN_ADDRESS=${govTokenAddress}`);
  console.log(`TIMELOCK_ADDRESS=${timelockAddress}`);
  console.log(`GOVERNOR_ADDRESS=${governorAddress}`);
  console.log(`TREASURY_ADDRESS=${treasuryAddress}`);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
