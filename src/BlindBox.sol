// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "lib/openzeppelin-contracts/contracts/token/ERC721/ERC721.sol";
import "lib/openzeppelin-contracts/contracts/access/Ownable.sol";

contract BlindBox is ERC721, Ownable {
    uint256 private constant _MAX_BOXES = 1000;
    uint256 private constant _BOX_PRICE = 0.1 ether;
    uint256 private constant _MAX_BOXES_PER_ADDRESS = 5;

    uint256 public boxesSold;
    mapping(address => uint256) public boxesPurchased;

    bool public saleActive;

    event BoxPurchased(address indexed buyer, uint256 quantity);
    
    constructor() ERC721("BlindBox", "BBX") {

    }

    modifier whenSaleActive() {
        require(saleActive, "Sale is not active");
        _;
    }

    // 开始销售
    function startSale() external onlyOwner {
        saleActive = true;
    }

    // 停止销售
    function stopSale() external onlyOwner {
        saleActive = false;
    }

    // 购买盲盒方法
    function purchaseBoxes(uint256 quantity) external payable whenSaleActive {
        require(quantity > 0, "Quantity must be greater than zero");
        require(boxesSold + quantity <= _MAX_BOXES, "Exceeds maximum boxes available");
        require(boxesPurchased[msg.sender] + quantity <= _MAX_BOXES_PER_ADDRESS, "Exceeds maximum boxes per address");
        require(msg.value >= _BOX_PRICE * quantity, "Insufficient payment");

        for (uint256 i = 0; i < quantity; i++) {
            uint256 tokenId = boxesSold + 1;
            _safeMint(msg.sender, tokenId);
            boxesSold++;
        }

        boxesPurchased[msg.sender] += quantity;

        emit BoxPurchased(msg.sender, quantity);
    }


    // 提取方法，仅 owner 调用
    function withdraw() external onlyOwner {
        payable(owner()).transfer(address(this).balance);
    }

    

}