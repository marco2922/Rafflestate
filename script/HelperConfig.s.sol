// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {LinkToken} from "test/mocks/LinkToken.sol";

abstract contract CodeConstants {
    /* VRF Mock values*/
    uint96 public MOCK_BASE_FEE = 0.25 ether;
    uint96 public MOCK_GAS_PRICE_LINK = 1e9;
    //link/ETH price
    int256 public MOCK_WEI_PER_UNIT_LINK = 4e15;

    uint256 public constant ETH_SEPOLIA_CHAIN_ID = 11155111;
    uint256 public constant LOCAL_CHAIN_ID = 31337;
}

contract HelperConfig is CodeConstants,Script{
    /*Errors */
    error HelperConfig_InvalidChainId();
    /*Type Declarations */
    struct NetworkConfig {
        uint256 entrancefee;
        uint256 interval;
        address vrfCoordinator;
        bytes32 gaslane;
        uint32 callbackGasLimit;
        uint256 subscriptionId;
        address link;
        address account;
    }

    NetworkConfig public localNetworkConfig;
    mapping (uint256 chainId => NetworkConfig)
public networkConfigs;

constructor () {
    networkConfigs[ETH_SEPOLIA_CHAIN_ID]=getSepoliaEthConfig();
}
function getConfigByChainId(uint256 chainId) public  returns (NetworkConfig memory) {
    if (networkConfigs[chainId].vrfCoordinator != address(0)){
        return networkConfigs[chainId];
    } else if (chainId == LOCAL_CHAIN_ID){
        return getOrCreateAnvilEthConfig();
  
    }else {
        revert HelperConfig_InvalidChainId();
    }
}
function getConfig() public returns (NetworkConfig memory) {
    return getConfigByChainId(block.chainid);
}

function getSepoliaEthConfig() public pure returns (NetworkConfig memory){
    return NetworkConfig({
        entrancefee: 0.005 ether,
        interval: 30,
        vrfCoordinator:0x5CE8D5A2BC84beb22a398CCA51996F7930313D61,
        gaslane:0x1770bdc7eec7771f7ba4ffd640f34260d7f095b79c92d34a5b2551d6f6cfd2be,
        callbackGasLimit:50000,
        subscriptionId: 0,
        link:0x779877A7B0D9E8603169DdbD7836e478b4624789
        account:
    });
}
function getOrCreateAnvilEthConfig() public returns (NetworkConfig memory){
    if (localNetworkConfig.vrfCoordinator != address(0)){
        return localNetworkConfig;
    }
    vm.startBroadcast();
    VRFCoordinatorV2_5Mock vrfCoordinatorMock = new VRFCoordinatorV2_5Mock(
        MOCK_BASE_FEE,
        MOCK_GAS_PRICE_LINK,
        MOCK_WEI_PER_UNIT_LINK
    );
    LinkToken linkToken = new LinkToken();
    vm.stopBroadcast();
    localNetworkConfig = NetworkConfig({        
        entrancefee: 0.005 ether,
        interval: 30,
        vrfCoordinator:address(vrfCoordinatorMock),
        gaslane:0x1770bdc7eec7771f7ba4ffd640f34260d7f095b79c92d34a5b2551d6f6cfd2be,
        callbackGasLimit:50000,
        subscriptionId: 0,
        link: address(linkToken)
    });
    return localNetworkConfig;
}
}