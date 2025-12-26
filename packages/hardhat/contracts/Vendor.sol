pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable {
    YourToken public yourToken;

    uint256 public constant tokensPerEth = 100;

    event BuyTokens(
        address buyer,
        uint256 amountOfETH,
        uint256 amountOfTokens
    );

    event SellTokens(
        address seller,
        uint256 amountOfTokens,
        uint256 amountOfETH
    );

    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    // BUY TOKENS
    function buyTokens() external payable {
        require(msg.value > 0, "Send ETH");

        uint256 amountOfTokens = msg.value * tokensPerEth;

        require(
            yourToken.balanceOf(address(this)) >= amountOfTokens,
            "Vendor has insufficient tokens"
        );

        yourToken.transfer(msg.sender, amountOfTokens);

        emit BuyTokens(msg.sender, msg.value, amountOfTokens);
    }

    //SELL TOKENS (BUYBACK)
    function sellTokens(uint256 amount) external {
        require(amount > 0, "Amount must be > 0");

        uint256 ethToReturn = amount / tokensPerEth;

        require(
            address(this).balance >= ethToReturn,
            "Vendor has insufficient ETH"
        );

        yourToken.transferFrom(msg.sender, address(this), amount);
        payable(msg.sender).transfer(ethToReturn);

        emit SellTokens(msg.sender, amount, ethToReturn);
    }

    //WITHDRAW ETH (OWNER ONLY)
    function withdraw() external onlyOwner {
        payable(owner()).transfer(address(this).balance);
    }
}
