# Lead attribution pipeline: GTM, GA4, BigQuery and Tableau

Which source and campaign did each website lead come from? This project answers that for my own site, adslabsolutions.com.

**Flow:** lead form → GTM → GA4 → BigQuery → Tableau

## How it works

1. **Form:** a GTM tag adds the visitor's GA4 client ID to every lead form when it is submitted.
2. **Lead event:** on the pricing pages, the site pushes `generate_lead` only after the form service confirms the lead.
3. **Consent:** a second GTM tag waits for the visitor's cookie choice, then pushes `lead_ready`. The GA4, Google Ads, Meta and Segment lead tags fire from that event.
4. **BigQuery:** GA4 exports daily. A SQL view turns raw events into sessions and leads by source, campaign and landing page.
5. **Join key:** `ga_client_id` in the lead matches `user_pseudo_id` in GA4. I confirmed this with test leads.

## The problem worth reading about

Meta and Segment lead tags were being blocked for visitors who had accepted cookies. The thank-you page fired the lead event before the consent tool had restored the saved choice. The consent tool's own "saved" event also fired too early, so waiting for that did not help. Tag 2 checks the actual consent state instead.

## Files

| File | What it is |
|---|---|
| `gtm_tags.html` | The two custom GTM tags |
| `leads_by_source.sql` | BigQuery view: sessions and leads by source |
| `als_lead_dashboard.png` | Tableau dashboard design |

## Dashboard

![Lead dashboard](als_lead_dashboard.png)

Built in Tableau with LOD expressions, a parameter to switch metric, table calculations and a click-to-filter action. The dashboard is a design built on simulated data. The tracking pipeline is live.
