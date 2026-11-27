select count(*) total, count(*)-count(on_time) excluded, count(*)-count(purchased_at) missing_purchase,
count(*)-count(estimated_at) missing_estimate, count(*)-count(delivered_at) missing_delivery,
count(*)-count(handed_at) missing_handoff,
count(*) filter(where handed_at<purchased_at or delivered_at<handed_at or delivered_at<purchased_at or estimated_at<purchased_at) invalid_sequence
from {{ ref('fct_orders') }}
