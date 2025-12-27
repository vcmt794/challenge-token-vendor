# 🪙 Token Vendor – Hướng dẫn chạy theo từng Checkpoint

Tài liệu này hướng dẫn **từng bước chạy và hoàn thành các checkpoint** của challenge **Token Vendor** sử dụng **Scaffold-ETH 2** trong SpeedRunEthereum.

---

## 📦 Yêu cầu môi trường

Cài sẵn các công cụ sau:

* **Node.js >= v18**
* **Yarn**
* **Git**

Kiểm tra nhanh:

```bash
node -v
yarn -v
git --version
````

---

## 🚀 Khởi động dự án

Clone repo và cài dependencies:

```bash
git clone <repo-url>
cd <repo-name>
yarn install
```

---

## ✅ Checkpoint 0 – Environment

### Mục tiêu

* Chạy blockchain local
* Deploy contracts
* Chạy frontend

### Các bước

Mở **3 terminal**:

**Terminal 1 – Blockchain local**

```bash
yarn chain
```

**Terminal 2 – Deploy contracts**

```bash
yarn deploy --reset
```

**Terminal 3 – Frontend**

```bash
yarn start
```

Mở trình duyệt:

```
http://localhost:3000
```

> Khi sửa contract: dừng `yarn chain` → chạy lại `yarn chain` → `yarn deploy --reset`

---

## ✅ Checkpoint 1 – YourToken (ERC20)

### Mục tiêu

* Tạo ERC20 token bằng OpenZeppelin
* Mint `1000 * 10^18` token cho **deployer**
* Transfer token giữa các account

### File cần sửa

```
packages/hardhat/contracts/YourToken.sol
```

### Nội dung chính

```solidity
contract YourToken is ERC20 {
    constructor() ERC20("Gold", "GLD") {
        _mint(msg.sender, 1000 * 10 ** 18);
    }
}
```

### Kiểm tra

* Vào **Debug Contracts → YourToken**
* Gọi `balanceOf(frontendAddress)`
* Thử `transfer()` sang account khác

---

## ✅ Checkpoint 2 – Vendor (Buy Tokens)

### Mục tiêu

* Người dùng mua token bằng ETH
* Tỷ giá cố định: `100 token = 1 ETH`
* Vendor giữ token và ETH

### File cần sửa

* `packages/hardhat/contracts/Vendor.sol`
* `packages/hardhat/deploy/01_deploy_vendor.ts`
* `packages/nextjs/app/token-vendor/page.tsx` (uncomment UI)

### Yêu cầu

* `tokensPerEth = 100`
* `buyTokens()` là `payable`
* Emit event `BuyTokens`

### Lưu ý quan trọng

Vendor **ban đầu không có token** → cần transfer token khi deploy:

```ts
await yourToken.transfer(vendorAddress, hre.ethers.parseEther("1000"));
```

### Kiểm tra

* Vendor có `1000 token`
* Mua `10 token` bằng `0.1 ETH`
* Transfer token sang ví khác

---

## ✅ Checkpoint 3 – Ownership & Withdraw

### Mục tiêu

* Vendor có owner
* Chỉ owner được rút ETH

### Việc cần làm

* Vendor kế thừa `Ownable`
* Set owner là frontend address
* Thêm `withdraw()` để rút ETH

```solidity
function withdraw() public onlyOwner {
    payable(owner()).transfer(address(this).balance);
}
```

### Kiểm tra

* Chỉ owner gọi được `withdraw`
* ETH được chuyển về owner

---

## ✅ Checkpoint 4 – Vendor Buyback (Sell Tokens)

### Mục tiêu

* Người dùng bán token lại cho Vendor
* Áp dụng approve pattern của ERC20

### Quy trình

1. User gọi `approve(vendorAddress, amount)`
2. User gọi `sellTokens(amount)`
3. Vendor:

   * `transferFrom()` token
   * Trả ETH cho user

### File cần sửa

```
packages/hardhat/contracts/Vendor.sol
```

### Event

```solidity
event SellTokens(address seller, uint256 amountOfTokens, uint256 amountOfETH);
```

### Kiểm tra

* Approve thành công
* Sell token → nhận đúng ETH
* Event hiển thị trên frontend

---

## 🧪 Chạy test

```bash
yarn test
```

Tất cả test phải **PASS (green)**.

---

## 🛰️ Checkpoint 5 – Deploy Testnet

### Cấu hình network

```
packages/hardhat/hardhat.config.ts
```

```ts
defaultNetwork: "sepolia"
```

### Tạo deployer

```bash
yarn generate
yarn account
```

### Deploy

```bash
yarn deploy --network sepolia
```

---

## 🚢 Checkpoint 6 – Deploy Frontend (Optional)

### Cấu hình frontend

```
packages/nextjs/scaffold.config.ts
```

```ts
targetNetwork: chains.sepolia
```

### Deploy Vercel

```bash
yarn vercel
yarn vercel --prod
```
* Url đã được deploy:
  ```
  https://challenge2-9o3nuz04t-lab01s-projects.vercel.app
  ```

---

## 📜 Checkpoint 7 – Verify Contract

### Verify

```bash
yarn verify --network sepolia
```

### Submit

* Mở **Sepolia Etherscan**
  ```
  https://sepolia.etherscan.io/address/0x355725a60e0e2aF6650FDBeD3108Ca74406dA6f1
  ```
* Copy **Vendor contract URL**
* Submit link lên **SpeedRunEthereum.com**

---

## 🎯 Hoàn thành 🎉
