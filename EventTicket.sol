// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract EventTicket {

    address public organizer;
    string public eventName;
    uint public eventDate;
    uint public ticketPrice;
    uint public totalTickets;
    uint public availableTickets;
    bool public isActive;

    uint public ticketCounter;

    bool private locked;

    struct Ticket {
        address owner;
        bool isUsed;
    }

    mapping(uint => Ticket) public tickets;

    
    event TicketPurchased(uint ticketId, address buyer);
    event TicketValidated(uint ticketId);
    event EventClosed();
    event FundsWithdrawn(uint amount);

    
    modifier onlyOrganizer() {
        require(msg.sender == organizer, "Only organizer can perform this action");
        _;
    }

    modifier nonReentrant() {
        require(!locked, "Reentrant call detected");
        locked = true;
        _;
        locked = false;
    }

    constructor(
        string memory _eventName,
        uint _eventDate,
        uint _ticketPrice,
        uint _totalTickets
    ) {
        require(_totalTickets > 0, "Total tickets must be greater than 0");
        require(_ticketPrice > 0, "Ticket price must be greater than 0");

        organizer = msg.sender;
        eventName = _eventName;
        eventDate = _eventDate;
        ticketPrice = _ticketPrice;
        totalTickets = _totalTickets;
        availableTickets = _totalTickets;
        isActive = true;
    }

    function buyTicket() public payable nonReentrant {
        require(isActive, "Event is not active");
        require(block.timestamp < eventDate, "Event already occurred");
        require(availableTickets > 0, "No tickets available");
        require(msg.value == ticketPrice, "Incorrect ticket price");

       
        ticketCounter++;
        tickets[ticketCounter] = Ticket({
            owner: msg.sender,
            isUsed: false
        });
        availableTickets--;

        emit TicketPurchased(ticketCounter, msg.sender);
    }

    function validateTicket(uint _ticketId) public onlyOrganizer {
        require(tickets[_ticketId].owner != address(0), "Ticket does not exist");
        require(!tickets[_ticketId].isUsed, "Ticket already used");

        tickets[_ticketId].isUsed = true;

        emit TicketValidated(_ticketId);
    }

    function closeEvent() public onlyOrganizer {
        require(isActive, "Event already closed");
        isActive = false;

        emit EventClosed();
    }

    function withdrawFunds() public onlyOrganizer nonReentrant {
        uint balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");

        (bool success, ) = payable(organizer).call{value: balance}("");
        require(success, "Transfer failed");

        emit FundsWithdrawn(balance);
    }

    function getTicketOwner(uint _ticketId) public view returns (address) {
        return tickets[_ticketId].owner;
    }
}