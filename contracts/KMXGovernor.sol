// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract KMXGovernor {
    IERC20 public immutable token;
    uint256 public constant PROPOSAL_THRESHOLD = 100 * 10 ** 18; // 100 Tokens to propose

    struct Proposal {
        uint256 tokenId;
        uint256 buyoutPrice;
        uint256 votes;
        bool executed;
    }

    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;
    uint256 public proposalCount;

    event ProposalCreated(
        uint256 indexed proposalId,
        uint256 tokenId,
        uint256 price
    );
    event Voted(uint256 indexed proposalId, address indexed voter);

    constructor(address _token) {
        require(_token != address(0), "Invalid token");
        token = IERC20(_token);
    }

    function proposeBuyout(uint256 tokenId, uint256 price) external {
        require(
            token.balanceOf(msg.sender) >= PROPOSAL_THRESHOLD,
            "Insufficient tokens to propose"
        );

        proposalCount++;
        proposals[proposalCount] = Proposal(tokenId, price, 0, false);
        emit ProposalCreated(proposalCount, tokenId, price);
    }

    function vote(uint256 proposalId) external {
        require(
            proposalId > 0 && proposalId <= proposalCount,
            "Invalid proposal"
        );
        require(!hasVoted[proposalId][msg.sender], "Already voted");
        require(token.balanceOf(msg.sender) > 0, "Must hold tokens to vote");

        hasVoted[proposalId][msg.sender] = true;
        proposals[proposalId].votes += 1;
        emit Voted(proposalId, msg.sender);
    }
}
