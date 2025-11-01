// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title Donation
 * @notice Hợp đồng thông minh này cho phép người dùng quyên góp Celo (hoặc CELO) 
 * cho một mục đích cụ thể (ở đây là "j97") và cho phép người thụ hưởng 
 * rút toàn bộ số tiền đã quyên góp.
 */
contract Donation {
    // Địa chỉ nhận tiền quyên góp cuối cùng.
    address payable public beneficiary;
    
    // Mục tiêu quyên góp (ví dụ: tính bằng Wei - đơn vị nhỏ nhất của CELO).
    uint256 public donationGoal;
    
    // Tổng số tiền đã được quyên góp cho đến nay.
    uint256 public totalRaised;

    // Sự kiện được phát ra khi có một khoản quyên góp mới.
    event DonationReceived(address donor, uint256 amount, uint256 newTotal);
    
    // Sự kiện được phát ra khi người thụ hưởng rút tiền.
    event Withdrawal(uint256 amount);

    /**
     * @notice Khởi tạo hợp đồng.
     * @param _beneficiary Địa chỉ sẽ nhận tiền quyên góp.
     * @param _goal Mục tiêu quyên góp mong muốn (tính bằng Wei).
     */
    constructor(address payable _beneficiary, uint256 _goal) {
        // Đảm bảo địa chỉ người thụ hưởng không phải là địa chỉ 0.
        require(_beneficiary != address(0), "Beneficiary cannot be zero address");
        beneficiary = _beneficiary;
        donationGoal = _goal;
        totalRaised = 0;
    }

    /**
     * @notice Chức năng quyên góp. Gửi CELO (hoặc cUSD/cEUR nếu tích hợp thêm) 
     * vào hợp đồng.
     * @dev Yêu cầu hàm là 'payable' để nhận tiền.
     */
    function donate() public payable {
        // Đảm bảo số tiền quyên góp lớn hơn 0.
        require(msg.value > 0, "Donation amount must be greater than zero");
        
        totalRaised += msg.value;
        
        // Phát ra sự kiện để theo dõi khoản quyên góp.
        emit DonationReceived(msg.sender, msg.value, totalRaised);
    }

    /**
     * @notice Chức năng rút tiền. Chỉ người thụ hưởng mới có thể gọi.
     * @dev Rút toàn bộ số dư CELO hiện có trong hợp đồng.
     */
    function withdraw() public {
        // Chỉ người thụ hưởng được phép rút.
        require(msg.sender == beneficiary, "Only beneficiary can withdraw");
        
        // Lấy số dư hiện tại của hợp đồng.
        uint256 balance = address(this).balance;
        
        // Đảm bảo có tiền để rút.
        require(balance > 0, "No funds to withdraw");
        
        // Thực hiện rút tiền.
        (bool success, ) = beneficiary.call{value: balance}("");
        
        // Kiểm tra xem giao dịch rút tiền có thành công hay không.
        require(success, "Withdrawal failed");

        // Phát ra sự kiện.
        emit Withdrawal(balance);
    }

    /**
     * @notice Cho phép người thụ hưởng cập nhật mục tiêu quyên góp (nếu cần).
     * @param _newGoal Mục tiêu quyên góp mới.
     */
    function updateGoal(uint256 _newGoal) public {
        require(msg.sender == beneficiary, "Only beneficiary can update the goal");
        donationGoal = _newGoal;
    }

    /**
     * @notice Hàm dự phòng (fallback) để cho phép gửi tiền mà không cần gọi hàm 'donate' 
     * (chỉ nhận CELO, không có logic bổ sung).
     */
    fallback() external payable {
        donate();
    }
}
