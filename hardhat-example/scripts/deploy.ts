import hre from "hardhat";
import { ethers } from "ethers";

const BENEFICIARY_ADDRESS = "0xdb52d5dc4f497c9c8fac874842f29c5067ffa248";
const DONATION_GOAL_CELO = 100;

async function main() {
  console.log("--- Bắt đầu Triển khai (TypeScript) ---");

  const provider = new ethers.JsonRpcProvider("https://alfajores-forno.celo-testnet.org");

  const goalInWei = ethers.parseEther(DONATION_GOAL_CELO.toString());
  console.log(`Người thụ hưởng: ${BENEFICIARY_ADDRESS}`);
  console.log(`Mục tiêu quyên góp: ${DONATION_GOAL_CELO} CELO (${goalInWei.toString()} Wei)`);

  const [signer] = await hre.ethers.getSigners(); // Dùng Hardhat signer

  const DonationFactory = await hre.ethers.getContractFactory("Donation", signer);
  console.log("Đang triển khai hợp đồng Donation...");

  const donation = await DonationFactory.deploy(BENEFICIARY_ADDRESS, goalInWei);
  await donation.waitForDeployment();

  console.log("-----------------------------------------");
  console.log(`✅ Hợp đồng Donation đã triển khai thành công!`);
  console.log(`📜 Địa chỉ Hợp đồng: ${await donation.getAddress()}`);
  console.log(`🌐 Mạng đã triển khai: ${hre.network.name}`);
  console.log("-----------------------------------------");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
