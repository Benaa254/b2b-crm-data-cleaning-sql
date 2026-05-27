-- ADVANCED DATA CLEANING & ANALYTICS PIPELINE
WITH scrubbed_crm_data AS (
    SELECT DISTINCT -- Removes exact row duplicates
        TRIM(UPPER(lead_id)) AS clean_lead_id,
        COALESCE(TRIM(customer_name), 'Unknown Corporation') AS company_name,
        LOWER(TRIM(contact_email)) AS validated_email,
        CASE 
            WHEN TRIM(UPPER(country_location)) IN ('US', 'USA', 'UNITED STATES') THEN 'United States'
            WHEN TRIM(UPPER(country_location)) IN ('KE', 'KENYA') THEN 'Kenya'
            ELSE COALESCE(TRIM(country_location), 'Global Market')
        END AS standardized_country,
        COALESCE(NULLIF(TRIM(lead_source), ''), 'Cold Call') AS fallback_lead_source,
        TRIM(allocated_agent) AS sales_agent,
        COALESCE(TRIM(deal_stage), 'Lead Ingested') AS clear_deal_stage,
        CAST(
            REPLACE(REPLACE(COALESCE(NULLIF(TRIM(raw_revenue_value), ''), '0'), '$', ''), ',', '') 
            AS DECIMAL(10,2)
        ) AS standardized_revenue,
        STR_TO_DATE(created_timestamp, '%Y-%m-%d %H:%i:%s') AS parsed_created_at
    FROM raw_crm_leads
    WHERE contact_email LIKE '%@%.%' -- Enforces structure data integrity
),

performance_analytics AS (
    SELECT 
        clean_lead_id,
        company_name,
        standardized_country,
        sales_agent,
        clear_deal_stage,
        standardized_revenue,
        parsed_created_at,
        SUM(standardized_revenue) OVER(
            PARTITION BY standardized_country 
            ORDER BY parsed_created_at
        ) AS country_running_revenue,
        DENSE_RANK() OVER(
            PARTITION BY standardized_country 
            ORDER BY standardized_revenue DESC
        ) AS agent_revenue_rank_in_region
    FROM scrubbed_crm_data
    WHERE clear_deal_stage = 'Closed Won'
)

-- EXECUTE THE FINAL REPORT SUMMARY
SELECT 
    pa.sales_agent,
    pa.standardized_country AS market_region,
    COUNT(pa.clean_lead_id) AS total_deals_closed,
    SUM(pa.standardized_revenue) AS total_revenue_generated,
    ROUND(AVG(pa.standardized_revenue), 2) AS average_deal_size,
    MAX(pa.country_running_revenue) AS total_regional_market_value
FROM performance_analytics pa
GROUP BY pa.sales_agent, pa.standardized_country
ORDER BY total_revenue_generated DESC;