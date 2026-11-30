-- US20: Payment methods (masked) and simulated billing transaction history
CREATE TABLE payment_methods (
    id             UUID PRIMARY KEY,
    restaurant_id  UUID         NOT NULL UNIQUE REFERENCES restaurants (id) ON DELETE CASCADE,
    brand          VARCHAR(30)  NOT NULL,
    last4          VARCHAR(4)   NOT NULL,
    holder_name    VARCHAR(120) NOT NULL,
    exp_month      INTEGER      NOT NULL,
    exp_year       INTEGER      NOT NULL,
    updated_at     TIMESTAMP WITH TIME ZONE NOT NULL
);

CREATE TABLE billing_transactions (
    id             UUID PRIMARY KEY,
    restaurant_id  UUID           NOT NULL REFERENCES restaurants (id) ON DELETE CASCADE,
    plan_code      VARCHAR(30)    NOT NULL,
    amount_pen     NUMERIC(10, 2) NOT NULL,
    currency       VARCHAR(10)    NOT NULL,
    status         VARCHAR(20)    NOT NULL,
    card_brand     VARCHAR(30),
    card_last4     VARCHAR(4),
    created_at     TIMESTAMP WITH TIME ZONE NOT NULL
);
CREATE INDEX ix_billing_tx_restaurant ON billing_transactions (restaurant_id, created_at DESC);

-- T12.2: Optional restaurant logo URL for printable QR PDF templates
ALTER TABLE restaurants ADD COLUMN logo_url VARCHAR(500);
