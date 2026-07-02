CREATE TABLE IF NOT EXISTS loans (
    id                    INT AUTO_INCREMENT PRIMARY KEY,
    principal_amount      DECIMAL(10,2) NOT NULL,
    interest_rate_annual  DECIMAL(5,2)  NOT NULL,
    tenor_months          INT           NOT NULL,
    emi_amount            DECIMAL(10,2) NOT NULL,
    disbursement_date     DATE          NOT NULL,
    status                VARCHAR(10)   NOT NULL,
    created_at            TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at            TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS loan_schedule(
    id                     INT AUTO_INCREMENT PRIMARY KEY,
    loan_id                INT        NOT NULL,
    installment_number     INT           NOT NULL,
    due_date               DATE          NOT NULL,
    opening_balance        DECIMAL(15,2) NOT NULL,
    emi_amount             DECIMAL(15,2) NOT NULL,
    principal_component    DECIMAL(15,2) NOT NULL,
    interest_component     DECIMAL(15,2) NOT NULL,
    closing_balance        DECIMAL(15,2) NOT NULL,
    status                 VARCHAR(20)   NOT NULL,
    schedule_version       INT           NOT NULL,
    paid_amount            DECIMAL(15,2),
    paid_date              TIMESTAMP,
    payment_source         VARCHAR(20),
    CONSTRAINT fk_schedule_loan FOREIGN KEY (loan_id) REFERENCES loans(id),
    CONSTRAINT uq_loan_installment_version UNIQUE (loan_id, installment_number, schedule_version)
);

CREATE INDEX idx_schedule_loan_version ON loan_schedule (loan_id, schedule_version);

CREATE TABLE IF NOT EXISTS loan_transactions(
    id                              BIGINT AUTO_INCREMENT PRIMARY KEY,
    loan_id                         BIGINT        NOT NULL,
    transaction_type                VARCHAR(20)   NOT NULL,
    prepayment_option               VARCHAR(30),
    amount                          DECIMAL(15,2) NOT NULL,
    installment_number_at_event     INT           NOT NULL,
    outstanding_before              DECIMAL(15,2) NOT NULL,
    outstanding_after               DECIMAL(15,2) NOT NULL,
    transaction_date                TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    metadata                        JSON,
    CONSTRAINT fk_transaction_loan FOREIGN KEY (loan_id) REFERENCES loans(id)
);

CREATE INDEX idx_transactions_loan ON loan_transactions (loan_id);
