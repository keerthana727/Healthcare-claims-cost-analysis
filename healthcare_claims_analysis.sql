select top 10 *
from claims

select top 10 *
from members

--1. Claim Type Cost Breakdown

SELECT
    claim_type,
    ROUND(SUM(billed_amount),2) AS total_billed_amount,
    ROUND(SUM(paid_amount),2)  AS total_paid_amount,
    COUNT(*)           AS number_of_claims
FROM claims
GROUP BY claim_type
ORDER BY total_paid_amount DESC;


--2.  CPT & ICD Cost Drivers

SELECT
    cpt_code,
    SUM(paid_amount) AS total_paid_amount,
    COUNT(*) AS number_of_claims
FROM claims
GROUP BY cpt_code
ORDER BY total_paid_amount DESC;


SELECT
    icd_code,
    SUM(paid_amount) AS total_paid_amount,
    COUNT(*) AS number_of_claims
FROM claims
GROUP BY icd_code
ORDER BY total_paid_amount DESC;

--A. Avg cost per claim

SELECT
    cpt_code,
    AVG(paid_amount) AS avg_paid_per_claim,
    COUNT(*) AS number_of_claims
FROM claims
GROUP BY cpt_code
HAVING COUNT(*) >= 5
ORDER BY avg_paid_per_claim DESC;

--B.Top 10 CPT codes by total paid amount

SELECT TOP 10
    cpt_code,
    ROUND(SUM(paid_amount), 2) AS total_paid_amount,
    COUNT(*) AS claim_count
FROM claims
GROUP BY cpt_code
ORDER BY total_paid_amount DESC;

--C. Top 10 ICD codes by total paid amount

SELECT TOP 10
    icd_code,
    ROUND(SUM(paid_amount), 2) AS total_paid_amount,
    COUNT(*) AS claim_count
FROM claims
GROUP BY icd_code
ORDER BY total_paid_amount DESC;

-- 3.Member-Level Analysis

--A.Calculate total paid amount per member.

SELECT
    member_id,
    ROUND(SUM(paid_amount), 2) AS total_paid_amount,
    COUNT(*) AS claim_count
FROM claims
GROUP BY member_id
ORDER BY total_paid_amount DESC;

--B. Identify the top 5–10 highest-cost members.

SELECT TOP 10
    member_id,
    ROUND(SUM(paid_amount), 2) AS total_paid_amount,
    COUNT(*) AS claim_count
FROM claims
GROUP BY member_id
ORDER BY total_paid_amount DESC;

--C. Cost breakdown by claim type for high-cost members.

WITH top_members AS (
    SELECT TOP 10
        member_id,
        SUM(paid_amount) AS total_paid_amount
    FROM claims
    GROUP BY member_id
    ORDER BY total_paid_amount DESC
)
SELECT
    c.member_id,
    c.claim_type,
    ROUND(SUM(c.paid_amount), 2) AS paid_by_claim_type
FROM claims c
JOIN top_members tm
    ON c.member_id = tm.member_id
GROUP BY
    c.member_id,
    c.claim_type
ORDER BY
    c.member_id,
    paid_by_claim_type DESC;

--4. Billed vs Paid Ratio

--A. Calculate paid_ratio (row-level)

SELECT
    claim_id,
    billed_amount,
    paid_amount,
    ROUND(paid_amount / NULLIF(billed_amount, 0), 3) AS paid_ratio
FROM claims;

--B. Compare paid ratios by claim_type

SELECT
    claim_type,
    ROUND(SUM(paid_amount), 2)   AS total_paid_amount,
    ROUND(SUM(billed_amount), 2) AS total_billed_amount,
    ROUND(SUM(paid_amount) / NULLIF(SUM(billed_amount), 0),3) AS paid_ratio
FROM claims
GROUP BY claim_type
ORDER BY paid_ratio DESC;

--C. Compare paid ratios by provider.

SELECT
    provider_id,
    ROUND(SUM(paid_amount), 2)   AS total_paid_amount,
    ROUND(SUM(billed_amount), 2) AS total_billed_amount,
    ROUND(SUM(paid_amount) / NULLIF(SUM(billed_amount), 0),3) AS paid_ratio
FROM claims
GROUP BY provider_id
ORDER BY paid_ratio DESC;

--D. Compare paid ratios by CPT code.

SELECT
    cpt_code,
    ROUND(SUM(paid_amount), 2)   AS total_paid_amount,
    ROUND(SUM(billed_amount), 2) AS total_billed_amount,
    ROUND(SUM(paid_amount) / NULLIF(SUM(billed_amount), 0),3) AS paid_ratio
FROM claims
GROUP BY cpt_code
ORDER BY paid_ratio DESC;

