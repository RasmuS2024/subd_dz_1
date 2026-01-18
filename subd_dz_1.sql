-- 1. Найти активные счета в EUR, открытые после 2024-01-01, отсортировать по дате открытия

SELECT * FROM accounts
WHERE status = 'active'
	AND currency = 'EUR' 
	AND opened_at > '2024-01-01'
ORDER BY opened_at;

-- 2. Вывести ФИО клиента, тип счета, валюту и статус счета

SELECT 
	clients.full_name,
	accounts.account_type,
	accounts.currency,
	accounts.status 
FROM clients
LEFT JOIN accounts on accounts.client_id = clients.client_id;

-- 3. Вывести всех клиентов и количество их счетов (включая 0)

SELECT
	clients.client_id,
	clients.full_name, 
	COUNT(accounts.account_id) AS accounts_count
FROM clients
LEFT JOIN accounts on accounts.client_id = clients.client_id
GROUP BY clients.client_id, clients.full_name
ORDER BY full_name;


-- 4. Найти клиентов, у которых больше 2 активных счетов

SELECT
	clients.client_id,
	clients.full_name, 
	COUNT(accounts.account_id) AS accounts_count
FROM clients
INNER JOIN accounts on accounts.client_id = clients.client_id
WHERE accounts.status = 'active'
GROUP BY clients.client_id, clients.full_name
HAVING COUNT(accounts.account_id) > 2
ORDER BY clients.full_name;

-- 5. Найти счета, у которых сумма входящих операций (deposit + transfer_in) выше среднего по банку

SELECT
	accounts.account_id, 
	accounts.account_type,
	accounts.currency,
	accounts.opened_at,
	accounts.status,
	SUM(transactions.amount) AS transactions_sum
FROM accounts
LEFT JOIN transactions on transactions.account_id = accounts.account_id
	AND txn_type IN ('deposit', 'transfer_in')
GROUP BY accounts.account_id
HAVING SUM(transactions.amount) > (
	SELECT AVG(amount)
	FROM transactions
	WHERE txn_type IN ('deposit', 'transfer_in')
)
ORDER BY transactions_sum;

-- 6. Топ-5 клиентов по сумме всех операций (оборот) за 2025 год

SELECT
	clients.client_id,
	clients.full_name, 
	SUM(transactions.amount) AS transactions_sum_2025
FROM clients
INNER JOIN accounts on accounts.client_id = clients.client_id
INNER JOIN transactions on transactions.account_id = accounts.account_id
WHERE transactions.txn_date >= '2025-01-01' 
	AND transactions.txn_date <= '2025-12-31'
GROUP BY clients.client_id, clients.full_name
ORDER BY transactions_sum_2025 DESC
LIMIT 5;

/*
7. Определить “активность клиента” по количеству операций за последние 90 дней:
    0 операций → inactive
    1–5 → low
    6–20 → medium
    20 → high
*/

SELECT
	clients.client_id,
	clients.full_name,
	CASE
		WHEN COUNT(transactions.transaction_id) = 0 THEN 'inactive'
		WHEN COUNT(transactions.transaction_id) BETWEEN 1 AND 5 THEN 'low'
		WHEN COUNT(transactions.transaction_id) BETWEEN 6 AND 20 THEN 'medium'
		ELSE 'high'
	END AS client_activity
FROM clients
LEFT JOIN accounts on accounts.client_id = clients.client_id
LEFT JOIN transactions on transactions.account_id = accounts.account_id
	AND transactions.txn_date >= (NOW() - INTERVAL '90 days')
GROUP BY clients.client_id, clients.full_name
ORDER BY clients.full_name;

-- 8. Найти кредиты, по которым сумма успешных платежей < 50% от principal

SELECT
	loans.loan_id,
	loans.principal,
	SUM(loan_payments.amount) AS success_amount_sum
FROM loans
LEFT JOIN loan_payments ON loan_payments.loan_id = loans.loan_id
	AND loan_payments.status = 'success'
GROUP BY 
	loans.loan_id,loans.principal
HAVING SUM(loan_payments.amount) < loans.principal * 0.5
ORDER BY loans.principal;


-- 9. Показать все активные карты и кому они принадлежат (ФИО, account_id, срок действия)
-- В условии нет требования о проверке активности счета

SELECT
	cards.card_id,
	cards.card_type,
	clients.client_id,
	clients.full_name,
	cards.account_id,
	cards.issued_at,
	cards.expires_at
FROM cards
INNER JOIN accounts ON accounts.account_id = cards.account_id
INNER JOIN clients ON clients.client_id = accounts.client_id
WHERE cards.status = 'active'
ORDER BY clients.full_name, cards.expires_at;

-- 10. Для каждого счета посчитать: количество операций и сумму списаний (withdrawal + transfer_out + fee)

SELECT
	accounts.account_id, 
	accounts.account_type,
	accounts.currency,
	accounts.opened_at,
	accounts.status,
	COALESCE(SUM(transactions.amount), 0) AS transactions_sum,
	COUNT(transactions.transaction_id) AS transactions_count
FROM accounts
LEFT JOIN transactions ON transactions.account_id = accounts.account_id
	AND txn_type IN ('withdrawal', 'transfer_out', 'fee')
GROUP BY accounts.account_id
ORDER BY transactions_sum;
