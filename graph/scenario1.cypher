// ─── Scenario 1: Pricing page → enterprise click → chatbot → SSO question → conversion ───

// ── Nodes ────────────────────────────────────────────────────────────────────

MERGE (u:User {user_id: 'sc1-user-001'})
SET u.customer_type = 'prospect',
    u.account_id    = 'sc1-acc-001',
    u.segment       = 'mid-market';

MERGE (s:Session {session_id: 'sc1-sess-001'})
SET s.started_at  = '2024-02-10T14:00:00Z',
    s.ended_at    = '2024-02-10T14:22:00Z',
    s.channel     = 'web',
    s.device_type = 'desktop',
    s.entry_url   = 'https://example.com/pricing';

// Step 1 – page view of /pricing
MERGE (e1:ClickEvent {event_id: 'sc1-evt-001'})
SET e1.ts           = '2024-02-10T14:00:05Z',
    e1.event_type   = 'page_view',
    e1.element_id   = 'pricing-root',
    e1.element_text = 'Pricing & Plans',
    e1.referrer     = 'https://google.com/search?q=enterprise+saas+pricing',
    e1.dwell_ms     = '45000',
    e1.position     = 'full-page';

// Step 2 – click on Enterprise plan card
MERGE (e2:ClickEvent {event_id: 'sc1-evt-002'})
SET e2.ts           = '2024-02-10T14:00:50Z',
    e2.event_type   = 'click',
    e2.element_id   = 'plan-card-enterprise',
    e2.element_text = 'Enterprise',
    e2.referrer     = 'https://example.com/pricing',
    e2.dwell_ms     = '0',
    e2.position     = 'pricing-grid-col-3';

// Step 7 – click Contact Sales CTA
MERGE (e3:ClickEvent {event_id: 'sc1-evt-003'})
SET e3.ts           = '2024-02-10T14:21:30Z',
    e3.event_type   = 'click',
    e3.element_id   = 'cta-contact-sales',
    e3.element_text = 'Contact Sales',
    e3.referrer     = 'https://example.com/pricing',
    e3.dwell_ms     = '0',
    e3.position     = 'sticky-footer';

MERGE (p1:Page {page_id: 'sc1-page-001'})
SET p1.url       = 'https://example.com/pricing',
    p1.page_type = 'pricing',
    p1.title     = 'Pricing & Plans',
    p1.category  = 'commercial';

// Step 3 – chatbot opened
MERGE (c:Conversation {conversation_id: 'sc1-conv-001'})
SET c.started_at        = '2024-02-10T14:01:10Z',
    c.conversation_type = 'chatbot',
    c.surface           = 'modal';

// Step 4 – user asks about SSO
MERGE (t1:Turn {turn_id: 'sc1-turn-001'})
SET t1.ts          = '2024-02-10T14:01:15Z',
    t1.role        = 'user',
    t1.text        = 'Which plan supports SSO?',
    t1.token_count = '6',
    t1.model_name  = 'n/a',
    t1.latency_ms  = '0',
    t1.status      = 'success';

MERGE (i1:Intent {name: 'pricing_question'})
SET i1.confidence = '0.97';

// Step 5 – assistant triggers pricing tool
MERGE (tc1:ToolCall {tool_call_id: 'sc1-tc-001'})
SET tc1.tool_name   = 'pricing_lookup',
    tc1.input_json  = '{"query":"SSO","plan_filter":"all"}',
    tc1.started_at  = '2024-02-10T14:01:16Z',
    tc1.ended_at    = '2024-02-10T14:01:17Z',
    tc1.latency_ms  = '320',
    tc1.success     = 'true';

MERGE (tr1:ToolResult {result_id: 'sc1-tr-001'})
SET tr1.output_json = '{"plans":["Enterprise"],"feature":"SSO","details":"SAML 2.0 and OIDC supported"}',
    tr1.summary     = 'SSO is available on the Enterprise plan (SAML 2.0, OIDC)',
    tr1.success     = 'true';

// Step 6 – assistant answers
MERGE (t2:Turn {turn_id: 'sc1-turn-002'})
SET t2.ts          = '2024-02-10T14:01:18Z',
    t2.role        = 'assistant',
    t2.text        = 'SSO (SAML 2.0 and OIDC) is supported on the Enterprise plan. Would you like to talk to our sales team?',
    t2.token_count = '28',
    t2.model_name  = 'claude-3-sonnet-20240229',
    t2.latency_ms  = '1850',
    t2.status      = 'success';

// Step 8 – session ends in conversion
MERGE (o1:Outcome {outcome_id: 'sc1-outcome-001'})
SET o1.type  = 'conversion',
    o1.value = 'contact_sales_form_submitted',
    o1.ts    = '2024-02-10T14:22:00Z';

// ── Relationships ─────────────────────────────────────────────────────────────

MATCH (u:User {user_id: 'sc1-user-001'}), (s:Session {session_id: 'sc1-sess-001'})
MERGE (u)-[:HAS_SESSION]->(s);

MATCH (s:Session {session_id: 'sc1-sess-001'}), (e1:ClickEvent {event_id: 'sc1-evt-001'})
MERGE (s)-[:HAS_EVENT]->(e1);

MATCH (e1:ClickEvent {event_id: 'sc1-evt-001'}), (p1:Page {page_id: 'sc1-page-001'})
MERGE (e1)-[:ON_PAGE]->(p1);

MATCH (s:Session {session_id: 'sc1-sess-001'}), (e2:ClickEvent {event_id: 'sc1-evt-002'})
MERGE (s)-[:HAS_EVENT]->(e2);

MATCH (e1:ClickEvent {event_id: 'sc1-evt-001'}), (e2:ClickEvent {event_id: 'sc1-evt-002'})
MERGE (e1)-[:NEXT_EVENT]->(e2);

MATCH (s:Session {session_id: 'sc1-sess-001'}), (c:Conversation {conversation_id: 'sc1-conv-001'})
MERGE (s)-[:HAS_CONVERSATION]->(c);

MATCH (c:Conversation {conversation_id: 'sc1-conv-001'}), (t1:Turn {turn_id: 'sc1-turn-001'})
MERGE (c)-[:HAS_TURN]->(t1);

MATCH (e2:ClickEvent {event_id: 'sc1-evt-002'}), (t1:Turn {turn_id: 'sc1-turn-001'})
MERGE (e2)-[:LED_TO]->(t1);

MATCH (t1:Turn {turn_id: 'sc1-turn-001'}), (p1:Page {page_id: 'sc1-page-001'})
MERGE (t1)-[:REFERS_TO_PAGE]->(p1);

MATCH (t1:Turn {turn_id: 'sc1-turn-001'}), (i1:Intent {name: 'pricing_question'})
MERGE (t1)-[:EXPRESSES]->(i1);

MATCH (t1:Turn {turn_id: 'sc1-turn-001'}), (tc1:ToolCall {tool_call_id: 'sc1-tc-001'})
MERGE (t1)-[:TRIGGERED_TOOL]->(tc1);

MATCH (tc1:ToolCall {tool_call_id: 'sc1-tc-001'}), (tr1:ToolResult {result_id: 'sc1-tr-001'})
MERGE (tc1)-[:RETURNED]->(tr1);

MATCH (c:Conversation {conversation_id: 'sc1-conv-001'}), (t2:Turn {turn_id: 'sc1-turn-002'})
MERGE (c)-[:HAS_TURN]->(t2);

MATCH (t1:Turn {turn_id: 'sc1-turn-001'}), (t2:Turn {turn_id: 'sc1-turn-002'})
MERGE (t1)-[:NEXT_TURN]->(t2);

MATCH (s:Session {session_id: 'sc1-sess-001'}), (e3:ClickEvent {event_id: 'sc1-evt-003'})
MERGE (s)-[:HAS_EVENT]->(e3);

MATCH (e2:ClickEvent {event_id: 'sc1-evt-002'}), (e3:ClickEvent {event_id: 'sc1-evt-003'})
MERGE (e2)-[:NEXT_EVENT]->(e3);

MATCH (s:Session {session_id: 'sc1-sess-001'}), (o1:Outcome {outcome_id: 'sc1-outcome-001'})
MERGE (s)-[:ENDED_WITH]->(o1);

MATCH (t2:Turn {turn_id: 'sc1-turn-002'}), (o1:Outcome {outcome_id: 'sc1-outcome-001'})
MERGE (t2)-[:CONTRIBUTED_TO]->(o1);

MATCH (e3:ClickEvent {event_id: 'sc1-evt-003'}), (o1:Outcome {outcome_id: 'sc1-outcome-001'})
MERGE (e3)-[:CONTRIBUTED_TO]->(o1);
