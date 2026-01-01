// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract NftLottery {
    IERC721 public immutable nft;
    IERC20 public immutable token;

    address public owner;

    uint256 public constant MIN_REWARD = 100;
    uint256 public constant MAX_REWARD = 1000;

    event Deposited(address indexed user, uint256 tokenId, uint256 reward);

    constructor(address _nft, address _token) {
        nft = IERC721(_nft);
        token = IERC20(_token);
        owner = msg.sender;
    }

    function deposit(uint256 tokenId) external {
        require(nft.ownerOf(tokenId) == msg.sender, "Not NFT owner");

        nft.transferFrom(msg.sender, address(this), tokenId);

        uint256 random = uint256(
            keccak256(
                abi.encodePacked(
                    block.timestamp,
                    block.prevrandao, 
                    msg.sender,
                    tokenId
                )
            )
        );

        uint256 reward = MIN_REWARD + (random % (MAX_REWARD - MIN_REWARD + 1));

        require(
            token.transfer(msg.sender, reward),
            "Token transfer failed"
        );

        emit Deposited(msg.sender, tokenId, reward);
    }

    function withdrawNFT(uint256 tokenId, address to) external {
        require(msg.sender == owner, "Not owner");
        nft.transferFrom(address(this), to, tokenId);
    }

    function withdrawTokens(uint256 amount) external {
        require(msg.sender == owner, "Not owner");
        token.transfer(owner, amount);
    }
}
