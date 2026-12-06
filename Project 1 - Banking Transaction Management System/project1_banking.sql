CREATE TABLE CUSTOMERS (
    customer_id   NUMBER PRIMARY KEY,
    customer_name VARCHAR2(50) NOT NULL,
    phone         VARCHAR2(15)
);

CREATE TABLE ACCOUNTS (
    account_id   NUMBER PRIMARY KEY,
    customer_id  NUMBER,
    account_type VARCHAR2(20),
    balance      NUMBER(10, 2),
    CONSTRAINT fk_customer FOREIGN KEY (customer_id) REFERENCES CUSTOMERS(customer_id)
);

CREATE TABLE TRANSACTIONS (
    transaction_id   NUMBER PRIMARY KEY,
    account_id       NUMBER,
    transaction_type VARCHAR2(20),
    amount           NUMBER(10, 2),
    CONSTRAINT fk_account FOREIGN KEY (account_id) REFERENCES ACCOUNTS(account_id)
);

CREATE SEQUENCE txn_seq START WITH 1 INCREMENT BY 1;

INSERT INTO CUSTOMERS VALUES (1, 'Rahul Sharma', '9876543210');
INSERT INTO CUSTOMERS VALUES (2, 'Priya Patel',  '9876543211');
INSERT INTO CUSTOMERS VALUES (3, 'Amit Verma',   '9876543212');

INSERT INTO ACCOUNTS VALUES (101, 1, 'Savings', 5000.00);
INSERT INTO ACCOUNTS VALUES (102, 2, 'Savings', 8000.00);
INSERT INTO ACCOUNTS VALUES (103, 3, 'Current', 12000.00);

COMMIT;

SELECT * FROM CUSTOMERS;

SELECT * FROM ACCOUNTS;

CREATE OR REPLACE FUNCTION get_balance (
    p_account_id IN NUMBER
) RETURN NUMBER
IS
    v_balance NUMBER(10, 2);
BEGIN
    SELECT balance INTO v_balance
    FROM ACCOUNTS
    WHERE account_id = p_account_id;

    RETURN v_balance;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN -1;
END;
/

CREATE OR REPLACE TRIGGER trg_prevent_negative_balance
BEFORE UPDATE OF balance ON ACCOUNTS
FOR EACH ROW
BEGIN
    IF :NEW.balance < 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Transaction Denied: Account balance cannot be negative!');
    END IF;
END;
/

CREATE OR REPLACE PROCEDURE deposit_money (
    p_account_id IN NUMBER,
    p_amount     IN NUMBER
)
IS
BEGIN
    UPDATE ACCOUNTS
    SET balance = balance + p_amount
    WHERE account_id = p_account_id;

    INSERT INTO TRANSACTIONS (transaction_id, account_id, transaction_type, amount)
    VALUES (txn_seq.NEXTVAL, p_account_id, 'DEPOSIT', p_amount);

    COMMIT;
END;
/

CREATE OR REPLACE PROCEDURE withdraw_money (
    p_account_id IN NUMBER,
    p_amount     IN NUMBER
)
IS
    v_current_bal NUMBER(10, 2);
BEGIN
    SELECT balance INTO v_current_bal
    FROM ACCOUNTS
    WHERE account_id = p_account_id;

    IF v_current_bal < p_amount THEN
        RAISE_APPLICATION_ERROR(-20002, 'Insufficient balance for withdrawal!');
    END IF;

    UPDATE ACCOUNTS
    SET balance = balance - p_amount
    WHERE account_id = p_account_id;

    INSERT INTO TRANSACTIONS (transaction_id, account_id, transaction_type, amount)
    VALUES (txn_seq.NEXTVAL, p_account_id, 'WITHDRAWAL', p_amount);

    COMMIT;
END;
/

BEGIN
    deposit_money(101, 2000);
END;
/

SELECT * FROM ACCOUNTS WHERE account_id = 101;

BEGIN
    withdraw_money(101, 1500);
END;
/

SELECT * FROM ACCOUNTS WHERE account_id = 101;

SELECT get_balance(101) AS current_balance FROM DUAL;

SELECT * FROM TRANSACTIONS;

UPDATE ACCOUNTS SET balance = -500 WHERE account_id = 103;

SELECT c.customer_name, c.phone, a.account_id, a.account_type, a.balance
FROM CUSTOMERS c
JOIN ACCOUNTS a ON c.customer_id = a.customer_id
ORDER BY a.account_id;
