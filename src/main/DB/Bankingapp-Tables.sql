CREATE TABLE customers (

    customer_id INT NOT NULL AUTO_INCREMENT,

    customer_name VARCHAR(100) NOT NULL,

    customer_email VARCHAR(100) NOT NULL,

    mobile_number VARCHAR(15) NOT NULL,

    customer_password VARCHAR(255) NOT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (customer_id),

    UNIQUE KEY uq_customer_email (customer_email),

    UNIQUE KEY uq_mobile_number (mobile_number)

) auto_increment = 101
ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_0900_ai_ci;


-- ---
CREATE TABLE accounts (

    account_id INT NOT NULL AUTO_INCREMENT,

    customer_id INT NOT NULL,

    account_number VARCHAR(20) NOT NULL,

    account_type VARCHAR(20) NOT NULL,

    balance DECIMAL(15,2) NOT NULL DEFAULT 0.00,

    transaction_pin_hash VARCHAR(255) NOT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (account_id),

    UNIQUE KEY uq_account_number (account_number),

    UNIQUE KEY uq_customer_account_type
        (customer_id, account_type),

    CONSTRAINT fk_accounts_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),

    CONSTRAINT chk_account_type
        CHECK (account_type IN ('SAVINGS', 'CURRENT')),

    CONSTRAINT chk_account_balance
        CHECK (balance >= 0)

) ENGINE=InnoDB
AUTO_INCREMENT=5001
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_0900_ai_ci;
--
CREATE TABLE transfers (

    transfer_id BIGINT NOT NULL AUTO_INCREMENT,

    from_account_id INT NOT NULL,

    to_account_id INT NOT NULL,

    amount DECIMAL(15,2) NOT NULL,

    reference_id VARCHAR(50) NOT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (transfer_id),

    UNIQUE KEY uq_transfer_reference (reference_id),

    KEY idx_transfer_from (from_account_id),

    KEY idx_transfer_to (to_account_id),

    CONSTRAINT fk_transfer_from_account
        FOREIGN KEY (from_account_id)
        REFERENCES accounts(account_id),

    CONSTRAINT fk_transfer_to_account
        FOREIGN KEY (to_account_id)
        REFERENCES accounts(account_id),

    CONSTRAINT chk_transfer_amount
        CHECK (amount > 0),

    CONSTRAINT chk_transfer_accounts
        CHECK (from_account_id <> to_account_id)

)auto_increment = 6000
 ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_0900_ai_ci;
-- --- 
CREATE TABLE transactions (

    transaction_id BIGINT NOT NULL AUTO_INCREMENT,

    account_id INT NOT NULL,

    transfer_id BIGINT DEFAULT NULL,

    transaction_type VARCHAR(20) NOT NULL,

    transaction_direction VARCHAR(10) NOT NULL,

    amount DECIMAL(15,2) NOT NULL,

    balance_after DECIMAL(15,2) NOT NULL,

    reference_id VARCHAR(50) DEFAULT NULL,

    description VARCHAR(255) DEFAULT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (transaction_id),

    KEY idx_transaction_account_date
        (account_id, created_at, transaction_id),

    KEY idx_transaction_transfer (transfer_id),

    CONSTRAINT fk_transactions_account
        FOREIGN KEY (account_id)
        REFERENCES accounts(account_id),

    CONSTRAINT fk_transactions_transfer
        FOREIGN KEY (transfer_id)
        REFERENCES transfers(transfer_id),

    CONSTRAINT chk_transaction_amount
        CHECK (amount > 0),

    CONSTRAINT chk_transaction_balance
        CHECK (balance_after >= 0),

    CONSTRAINT chk_transaction_direction
        CHECK (transaction_direction IN ('DEBIT', 'CREDIT')),

    CONSTRAINT chk_transaction_type
        CHECK (
            transaction_type IN (
                'DEPOSIT',
                'WITHDRAWAL',
                'TRANSFER'
            )
        )

) ENGINE=InnoDB
AUTO_INCREMENT=10001
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_0900_ai_ci;