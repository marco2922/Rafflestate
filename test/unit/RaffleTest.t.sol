// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.19;

import {Test} from "forge-std/Test.sol";
import {DeployRaffle} from "script/DeployRaffle.s.sol";
import {Raffle} from "src/Raffle.sol";
import {HelperConfig} from "script/HelperConfig.s.sol";


contract RaffleTest is Test{
    Raffle public raffle;
    HelperConfig public helperConfig;

        uint256 entrancefee;
        uint256 interval;
        address vrfCoordinator;
        bytes32 gaslane;
        uint32 callbackGasLimit;
        uint256 subscriptionId;

        event RaffleEntered(address indexed player);
        event WinnerPicked(address indexed Winner);


    address public PLAYER = makeAddr("player");
    uint256 public constant STARTING_PLAYER_BALANCE = 10 ether;


    function setUp() external {
        DeployRaffle deployer = new DeployRaffle();
        (raffle, helperConfig) = deployer.deployContract();
        HelperConfig.NetworkConfig memory config = helperConfig.getConfig();
        entrancefee = config.entrancefee;
        interval = config.interval;
        vrfCoordinator = config.vrfCoordinator;
        gaslane = config.gaslane;
        callbackGasLimit = config.callbackGasLimit;
        subscriptionId = config.subscriptionId;

        vm.deal(PLAYER,STARTING_PLAYER_BALANCE);


    }
    function testRaffleInitializesInOpenState() public view {
        assert(raffle.getRaffleState() == Raffle.RaffleState.OPEN);
    }
    function testRaffleRevertsWhenYouDontPayEnough() public{
        vm.prank(PLAYER);
        vm.expectRevert(Raffle.Raffle_SendMoreToEnterRaffle.selector);
        raffle.enterraffle();
    }
    function testRaffleRecordsPlayersWhenTheyEnter() public{
        vm.prank(PLAYER);
        raffle.enterraffle{value: entrancefee}();
        address playerRecorded = raffle.getPlayer(0);
        assert(playerRecorded == PLAYER);
    }
    function testEnteringRaffleEmitsEvent() public {
        vm.prank(PLAYER);
        vm.expectEmit(true,false,false,false, address(raffle));
        emit RaffleEntered(PLAYER);
        raffle.enterraffle{value: entrancefee};

    }
    function testDontAllowPlayersToEnterWhileRaffleIsCalculating() public{
        vm.prank(PLAYER);
        raffle.enterraffle{value: entrancefee}();
        vm.warp(block.timestamp + interval +1);
        vm.roll(block.number +1);
        raffle.performUpkeep("");
        vm.expectRevert(Raffle.Raffle_RaffleNotOpen.selector);
        vm.prank(PLAYER);
        raffle.enterraffle{value: entrancefee}();
        
    }
}
