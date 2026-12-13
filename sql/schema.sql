CREATE TABLE claims (claim_id INTEGER PRIMARY KEY, payer_id INTEGER NOT NULL REFERENCES payers(payer_id), service_date TEXT NOT NULL, drug_code TEXT NOT NULL, pharmacy_id INTEGER NOT NULL, quantity INTEGER NOT NULL, ingredient_basis REAL NOT NULL, claim_status TEXT NOT NULL CHECK(claim_status IN ('PAID','REVERSED','DENIED')));

CREATE TABLE contracts (contract_id INTEGER PRIMARY KEY, payer_id INTEGER NOT NULL REFERENCES payers(payer_id), effective_from TEXT NOT NULL, effective_to TEXT NOT NULL, ingredient_multiplier REAL NOT NULL, dispensing_fee REAL NOT NULL, CHECK(ingredient_multiplier>0));

CREATE TABLE payers (payer_id INTEGER PRIMARY KEY, payer_name TEXT NOT NULL);

CREATE TABLE payments (payment_id INTEGER PRIMARY KEY, claim_id INTEGER NOT NULL UNIQUE REFERENCES claims(claim_id), paid_amount REAL NOT NULL, payment_date TEXT NOT NULL);

