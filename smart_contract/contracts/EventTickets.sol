// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721Enumerable.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract EventTickets is ERC721Enumerable, ERC721URIStorage, Ownable {
    using Strings for uint256;

    uint256 private _nextTokenId;
    uint256 public nextEventId;

    struct Event {
        uint256 id;
        string name;
        string date;
        string location;
        uint256 ticketPrice;
        uint256 maxTickets;
        uint256 ticketsMinted;
        bool isActive;
    }

    // Event ID -> Event Information
    mapping(uint256 => Event) public events;

    // Ticket ID (Token ID) -> Event ID
    mapping(uint256 => uint256) public ticketToEvent;

    // Ticket ID -> Check-in status (true = used)
    mapping(uint256 => bool) public isTicketUsed;

    // Trình kích hoạt sự kiện (Events logging)
    event EventCreated(uint256 indexed eventId, string name, uint256 maxTickets, uint256 ticketPrice);
    event TicketMinted(uint256 indexed eventId, uint256 indexed ticketId, address indexed buyer);
    event TicketUsed(uint256 indexed eventId, uint256 indexed ticketId, address owner);

    constructor() ERC721("EventTicketNFT", "ETKT") Ownable(msg.sender) {
        _nextTokenId = 1; // ID vé bắt đầu từ 1
        nextEventId = 1;  // ID sự kiện bắt đầu từ 1
    }

    // ================== 1. Quản lý sự kiện ==================

    function createEvent(
        string memory _name,
        string memory _date,
        string memory _location,
        uint256 _ticketPrice,
        uint256 _maxTickets
    ) external onlyOwner {
        events[nextEventId] = Event({
            id: nextEventId,
            name: _name,
            date: _date,
            location: _location,
            ticketPrice: _ticketPrice,
            maxTickets: _maxTickets,
            ticketsMinted: 0,
            isActive: true
        });
        emit EventCreated(nextEventId, _name, _maxTickets, _ticketPrice);
        nextEventId++;
    }

    function toggleEventStatus(uint256 _eventId) external onlyOwner {
        require(_eventId > 0 && _eventId < nextEventId, "Event does not exist");
        events[_eventId].isActive = !events[_eventId].isActive;
    }

    // ================== 2. Phát hành & Gán vé (NFT) ==================

    function buyTicket(uint256 _eventId, string memory _tokenURI) external payable {
        require(_eventId > 0 && _eventId < nextEventId, "Event does not exist");
        Event storage myEvent = events[_eventId];
        
        require(myEvent.isActive, "Event is closed");
        require(myEvent.ticketsMinted < myEvent.maxTickets, "Sold out");
        require(msg.value >= myEvent.ticketPrice, "Insufficient funds");

        uint256 ticketId = _nextTokenId++;
        myEvent.ticketsMinted++;
        ticketToEvent[ticketId] = _eventId;

        _safeMint(msg.sender, ticketId);
        _setTokenURI(ticketId, _tokenURI);

        emit TicketMinted(_eventId, ticketId, msg.sender);
    }

    // ================== 4 & 7. Quản lý & Hiển thị thông tin (Views) ==================

    // Lấy toàn bộ danh sách sự kiện
    function getAllEvents() external view returns (Event[] memory) {
        uint256 totalEvents = nextEventId - 1;
        Event[] memory allEvents = new Event[](totalEvents);
        for (uint256 i = 1; i <= totalEvents; i++) {
            allEvents[i - 1] = events[i];
        }
        return allEvents;
    }

    // Lấy danh sách ID vé theo địa chỉ một người dùng (ví kết nối)
    function getTicketsOfUser(address user) external view returns (uint256[] memory) {
        uint256 balance = balanceOf(user);
        uint256[] memory ticketIds = new uint256[](balance);
        for (uint256 i = 0; i < balance; i++) {
            ticketIds[i] = tokenOfOwnerByIndex(user, i);
        }
        return ticketIds;
    }

    // Lấy thông tin chi tiết một vé
    function getTicketDetails(uint256 ticketId) external view returns (
        uint256 eventId, 
        string memory eventName,
        bool isUsed, 
        string memory uri,
        address owner
    ) {
        require(_ownerOf(ticketId) != address(0), "Ticket does not exist");
        eventId = ticketToEvent[ticketId];
        eventName = events[eventId].name;
        isUsed = isTicketUsed[ticketId];
        uri = tokenURI(ticketId);
        owner = ownerOf(ticketId);
    }

    // ================== 6. Check-in sự kiện & Bảo mật ==================

    function useTicket(uint256 ticketId) external onlyOwner {
        // Chỉ admin/người check-in mới có quyền đánh dấu vé
        require(_ownerOf(ticketId) != address(0), "Ticket does not exist");
        require(!isTicketUsed[ticketId], "Ticket already used!");
        
        isTicketUsed[ticketId] = true; // Đánh dấu vé đã sử dụng 1 lần
        
        emit TicketUsed(ticketToEvent[ticketId], ticketId, ownerOf(ticketId));
    }

    // Rút tiền bán vé (dùng cho chủ sự kiện)
    function withdraw() external onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");
        payable(owner()).transfer(balance);
    }

    // ================== Overrides cần thiết cho Solidity ==================

    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721Enumerable, ERC721URIStorage)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }

    function _update(address to, uint256 tokenId, address auth) internal override(ERC721, ERC721Enumerable) returns (address) {
        return super._update(to, tokenId, auth);
    }

    function _increaseBalance(address account, uint128 value) internal override(ERC721, ERC721Enumerable) {
        super._increaseBalance(account, value);
    }
}
