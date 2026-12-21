package Model;

public class Customer {
    private int customerId;
    private String customerName;
    private String customerEmail;
    private String mobile; 
    private String customerPasswordHash;
    private String transactionPin;

    public Customer(){

    }

    public Customer(int customerId, String customerName, String customerEmail, String mobile,String customerPasswordHash, String transactionPin) {
        this.customerId = customerId;
        this.customerName = customerName;
        this.customerEmail = customerEmail;
        this.mobile = mobile;
        this.customerPasswordHash = customerPasswordHash;
        this.transactionPin = transactionPin;
    }

    public int getCustomerId() {
        return customerId;
    }

    public void setCustomerId(int customerId) {
        this.customerId = customerId;
    }

    public String getCustomerName() {
        return customerName;
    }

    public void setCustomerName(String customerName) {
        this.customerName = customerName;
    }

    public String getCustomerEmail() {
        return customerEmail;
    }

    public void setCustomerEmail(String customerEmail) {
        this.customerEmail = customerEmail;
    }

    public String getMobile() {
		return mobile;
	}

	public void setMobile(String mobile) {
		this.mobile = mobile;
	}

	public String getCustomerPasswordHash() {
        return customerPasswordHash;
    }

    public void setCustomerPasswordHash(String customerPasswordHash) {
        this.customerPasswordHash = customerPasswordHash;
    }

    public String getTransactionPin() {
        return transactionPin;
    }

    public void setTransactionPin(String transactionPin) {
        this.transactionPin = transactionPin;
    }
}
