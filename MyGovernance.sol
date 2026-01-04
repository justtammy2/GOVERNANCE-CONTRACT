// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MyGovernance {
    address public owner;
    uint256 public proposalCounter;

    struct Proposal {
        string description;
        uint256 yesVotes;
        uint256 noVotes;
        bool executed;
    }

    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;

    // EVENTS
    event ProposalCreated(uint256 indexed proposalId, string description);
    event Voted(
        uint256 indexed proposalId,
        address indexed voter,
        bool support
    );
    event ProposalExecuted(uint256 indexed proposalId);

    // ERRORS
    error Unauthorized();
    error AlreadyVoted(uint256 proposalId, address voter);
    error ProposalDoesNotExist(uint256 proposalId);

    // MODIFIER
    modifier onlyOwner() {
        if (msg.sender != owner) revert Unauthorized();
        _;
    }

    // CONSTRUCTOR
    constructor() {
        owner = msg.sender;
        proposalCounter = 0;
    }

    // FUNCTIONS
    // Parameters are always the data the function needs from the caller.
    // Return values are the data the function gives back to the caller.
    // Strings and arrays must usually specify memory in functions. e.g string memory descriptiom

    function createProposal(
        string memory description
    ) public onlyOwner returns (uint256) {
        uint256 proposalId = proposalCounter;
        proposals[proposalId] = Proposal({
            description: description,
            yesVotes: 0,
            noVotes: 0,
            executed: false
        });
        proposalCounter += 1;
        emit ProposalCreated(proposalId, description);
        return proposalId;
    }

    function vote(uint256 proposalId, bool support) public {
        // No returns because the function’s purpose is to update the blockchain state, not send data back to the cal
        Proposal storage proposal = proposals[proposalId];
        if (proposal.executed) revert Unauthorized();
        if (hasVoted[proposalId][msg.sender])
            revert AlreadyVoted(proposalId, msg.sender);

        if (support) proposal.yesVotes += 1;
        else proposal.noVotes += 1;

        hasVoted[proposalId][msg.sender] = true;
        emit Voted(proposalId, msg.sender, support);
    }

    // Tally is just checking the vote result.
    function tally(uint256 proposalId) public view returns (string memory) {
        Proposal storage proposal = proposals[proposalId];
        if (proposal.executed) revert Unauthorized();

        if (proposal.yesVotes > proposal.noVotes) return "Proposal Passed";
        else if (proposal.yesVotes == proposal.noVotes) return "Proposal Tied";
        else return "Proposal Failed";
    }

    // Simply marks the proposal as executed
    function executeProposal(uint256 proposalId) public onlyOwner {
        Proposal storage proposal = proposals[proposalId];
        if (proposal.executed) revert Unauthorized();

        proposal.executed = true;
        emit ProposalExecuted(proposalId);
    }
}
