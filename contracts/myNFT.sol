// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

// Import the OpenZeppelin contracts
import "@openzeppelin/contracts/token/ERC721/ERC721.sol";

contract myNFT is ERC721 {
    
    /* 기능 구현을 위한 mapping */
    /* 토큰의 가격 저장 */
    mapping (uint256 => uint256) public tokenPrice;
    /* 토큰의 판매 여부 저장 */
    mapping (uint256 => bool) public isForSale;

    struct Image {
        string name;
        string url;
    }

    Image[] public images;
    
    constructor(
        string memory _name,
        string memory _symbol
    ) ERC721(_name, _symbol) {}

    /*
      ERC721.sol에서 _isApprovedOrOwner로 유효성 확인
      _isApprovedOrOwner은 internal 함수로, 컨트랙트 내부 또는 상속받은 컨트랙트에서 사용 가능:
      1) 빈 주소로 민팅되지는 않는지 2) 민팅하려는 tokenId가 이미 존재하지 않는지
      따라서 우리의 메인 코드에서는 유효성 검사가 불필요
    */
    function mint(
        address _to,
        string memory _name,
        string memory _url
    ) public {
        uint _tokenId = images.length;
        images.push(
            Image(_name, _url)
        );
        isForSale[_tokenId] = false;
        _mint(_to, _tokenId);
    }

    function onSale(uint256 _tokenId, bool _forSale) public {
        isForSale[_tokenId] = _forSale;
    }

    /*
      ERC721.sol에서 _isApprovedOrOwner로 유효성 확인
    */
    function sellToken(uint256 _tokenId) public {
        require(_isApprovedOrOwner(msg.sender, _tokenId), "Validation Failed: Only owner of approved address can start sale");
        require(_exists(_tokenId), "Validation Failed: Token Id is not exist");
        onSale(_tokenId, true);
        /* 토큰을 소유했던 소유주가 많을 수록 가격은 감소 */
        /* polygon에서 matic으로 테스트해야 하기 때문에, 그를 감안하여 가격을 낮춤 */
        uint256 defaultPrice = 10**16;  // 기본 가격은 0.01 MATIC에서 시작한다
        tokenPrice[_tokenId] = defaultPrice;
    }

    function isOnSale(uint256 _tokenId) public view returns (bool) {
        return isForSale[_tokenId];
    }

    /*
      ERC721.sol 내 transferFrom 함수에서 _isApprovedOrOwner 함수를 호출하여
      판매자에 대한 유효성을 확인
    */
    function buyToken(uint256 _tokenId) public payable {
        require(isForSale[_tokenId], "Validation failed: Token is not on sale");
        require(msg.value >= tokenPrice[_tokenId], "Validation failed: Not enough ETH");
        /*
          _isApprovedOrOwner에서 확인하지 못하는 유효성을 확인:
          1 토큰이 판매중인가 2 전송한 이더량이 토큰을 살 수 있는 양인가
        */
        
        address owner = ownerOf(_tokenId);

        /* 단 ETH 전송 전에 transferFrom에서의 유효성 검사가 우선이 되어야 함 */
        _transfer(owner, msg.sender, _tokenId);
        payable(owner).transfer(tokenPrice[_tokenId]);

        payable(msg.sender).transfer(msg.value - tokenPrice[_tokenId]);
        // 잔액 재전송
        
        isForSale[_tokenId] = false;
        tokenPrice[_tokenId] = 0;
        // 토큰 판매 여부 초기화
    }

}