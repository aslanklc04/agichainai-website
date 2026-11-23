// Sources flattened with hardhat v2.29.2 https://hardhat.org

// SPDX-License-Identifier: MIT

// File @openzeppelin/contracts/token/ERC20/IERC20.sol@v5.6.1

// Original license: SPDX_License_Identifier: MIT
// OpenZeppelin Contracts (last updated v5.4.0) (token/ERC20/IERC20.sol)

pragma solidity >=0.4.16;

/**
 * @dev Interface of the ERC-20 standard as defined in the ERC.
 */
interface IERC20 {
    /**
     * @dev Emitted when `value` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `value` may be zero.
     */
    event Transfer(address indexed from, address indexed to, uint256 value);

    /**
     * @dev Emitted when the allowance of a `spender` for an `owner` is set by
     * a call to {approve}. `value` is the new allowance.
     */
    event Approval(address indexed owner, address indexed spender, uint256 value);

    /**
     * @dev Returns the value of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the value of tokens owned by `account`.
     */
    function balanceOf(address account) external view returns (uint256);

    /**
     * @dev Moves a `value` amount of tokens from the caller's account to `to`.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(address to, uint256 value) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `owner` through {transferFrom}. This is
     * zero by default.
     *
     * This value changes when {approve} or {transferFrom} are called.
     */
    function allowance(address owner, address spender) external view returns (uint256);

    /**
     * @dev Sets a `value` amount of tokens as the allowance of `spender` over the
     * caller's tokens.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * IMPORTANT: Beware that changing an allowance with this method brings the risk
     * that someone may use both the old and the new allowance by unfortunate
     * transaction ordering. One possible solution to mitigate this race
     * condition is to first reduce the spender's allowance to 0 and set the
     * desired value afterwards:
     * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     *
     * Emits an {Approval} event.
     */
    function approve(address spender, uint256 value) external returns (bool);

    /**
     * @dev Moves a `value` amount of tokens from `from` to `to` using the
     * allowance mechanism. `value` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(address from, address to, uint256 value) external returns (bool);
}


// File contracts/noter/AgiNoter.sol

// Original license: SPDX_License_Identifier: MIT
pragma solidity ^0.8.20;

/// @title AgiNoter — belge parmak izini zamanla birlikte zincire kaydeder
/// @notice Bir dosyanın ya da metnin özeti (örneğin SHA-256) kaydedilir; belgenin kendisi asla zincire
///         yazılmaz. Her özet yalnızca bir kez kaydedilebilir, böylece ilk kayıt "bu belge en geç bu
///         tarihte vardı" kanıtı olur. Kayıt ücreti AGI olarak ödenir ve tamamı yakılır.
///         Sözleşmenin sahibi, yöneticisi, ücret alıcısı veya yükseltme yolu yoktur.
/// @dev Bir Merkle kökü kaydedilerek tek kayıtta çok sayıda belge kanıtlanabilir.
contract AgiNoter {
    address public constant YAKMA = 0x000000000000000000000000000000000000dEaD;
    IERC20 public immutable AGI;
    uint256 public immutable UCRET;
    uint256 public constant AZAMI_ETIKET = 100;

    struct Kayit {
        address kaydeden;
        uint64 zaman;
        uint64 blok;
        string etiket;
    }

    mapping(bytes32 => Kayit) private _kayitlar;
    uint256 public kayitSayisi;
    uint256 public toplamYakilan;

    event Kaydedildi(bytes32 indexed ozet, address indexed kaydeden, uint64 zaman, string etiket);

    error GecersizAdres();
    error BosOzet();
    error ZatenKayitli();
    error UzunEtiket();
    error YakmaBasarisiz();

    constructor(address agi, uint256 ucret) {
        if (agi == address(0)) revert GecersizAdres();
        AGI = IERC20(agi);
        UCRET = ucret;
    }

    /// @param ozet belgenin 32 baytlık özeti (SHA-256 ya da Merkle kökü)
    /// @param etiket isteğe bağlı kısa açıklama (en fazla 100 bayt, herkese açık)
    function kaydet(bytes32 ozet, string calldata etiket) external {
        if (ozet == bytes32(0)) revert BosOzet();
        if (_kayitlar[ozet].zaman != 0) revert ZatenKayitli();
        if (bytes(etiket).length > AZAMI_ETIKET) revert UzunEtiket();
        if (UCRET > 0) {
            uint256 once = AGI.balanceOf(YAKMA);
            if (!AGI.transferFrom(msg.sender, YAKMA, UCRET)) revert YakmaBasarisiz();
            if (AGI.balanceOf(YAKMA) - once != UCRET) revert YakmaBasarisiz();
            toplamYakilan += UCRET;
        }
        _kayitlar[ozet] = Kayit({ kaydeden: msg.sender, zaman: uint64(block.timestamp), blok: uint64(block.number), etiket: etiket });
        kayitSayisi += 1;
        emit Kaydedildi(ozet, msg.sender, uint64(block.timestamp), etiket);
    }

    /// @return k kayıt; zaman == 0 ise bu özet hiç kaydedilmemiştir
    function kayit(bytes32 ozet) external view returns (Kayit memory k) { return _kayitlar[ozet]; }
}
