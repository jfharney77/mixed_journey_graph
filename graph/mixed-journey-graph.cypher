// ─── Reset ────────────────────────────────────────────────────────────────────
MATCH (n) DETACH DELETE n;

// ─── Constraints ──────────────────────────────────────────────────────────────
CREATE CONSTRAINT user_id          IF NOT EXISTS FOR (n:User)         REQUIRE n.user_id         IS UNIQUE;
CREATE CONSTRAINT session_id       IF NOT EXISTS FOR (n:Session)      REQUIRE n.session_id      IS UNIQUE;
CREATE CONSTRAINT page_id          IF NOT EXISTS FOR (n:Page)         REQUIRE n.page_id         IS UNIQUE;
CREATE CONSTRAINT event_id         IF NOT EXISTS FOR (n:ClickEvent)   REQUIRE n.event_id        IS UNIQUE;
CREATE CONSTRAINT conversation_id  IF NOT EXISTS FOR (n:Conversation) REQUIRE n.conversation_id IS UNIQUE;
CREATE CONSTRAINT turn_id          IF NOT EXISTS FOR (n:Turn)         REQUIRE n.turn_id         IS UNIQUE;
CREATE CONSTRAINT agent_id         IF NOT EXISTS FOR (n:Agent)        REQUIRE n.agent_id        IS UNIQUE;
CREATE CONSTRAINT tool_call_id     IF NOT EXISTS FOR (n:ToolCall)     REQUIRE n.tool_call_id    IS UNIQUE;
CREATE CONSTRAINT result_id        IF NOT EXISTS FOR (n:ToolResult)   REQUIRE n.result_id       IS UNIQUE;
CREATE CONSTRAINT intent_name      IF NOT EXISTS FOR (n:Intent)       REQUIRE n.name            IS UNIQUE;
CREATE CONSTRAINT entity_id        IF NOT EXISTS FOR (n:Entity)       REQUIRE n.entity_id       IS UNIQUE;
CREATE CONSTRAINT goal_id          IF NOT EXISTS FOR (n:Goal)         REQUIRE n.goal_id         IS UNIQUE;
CREATE CONSTRAINT outcome_id       IF NOT EXISTS FOR (n:Outcome)      REQUIRE n.outcome_id      IS UNIQUE;

// ─── Sample Record 1 ──────────────────────────────────────────────────────────
// (User)-[:HAS_SESSION]->(Session)
// (Session)-[:HAS_EVENT]->(ClickEvent)-[:NEXT_EVENT]->(ClickEvent)
// (Session)-[:HAS_CONVERSATION]->(Conversation)-[:HAS_TURN]->(Turn)-[:NEXT_TURN]->(Turn)

MERGE (u1:User {user_id: 'user-001'})
SET u1.customer_type = 'enterprise',
    u1.account_id    = 'acc-001',
    u1.segment       = 'high-value';

MERGE (s1:Session {session_id: 'sess-001'})
SET s1.started_at  = '2024-01-15T09:00:00Z',
    s1.ended_at    = '2024-01-15T09:45:00Z',
    s1.channel     = 'web',
    s1.device_type = 'desktop',
    s1.entry_url   = 'https://example.com/pricing';

MERGE (e1:ClickEvent {event_id: 'evt-001'})
SET e1.ts           = '2024-01-15T09:01:00Z',
    e1.event_type   = 'page_view',
    e1.element_id   = 'pricing-hero',
    e1.element_text = 'Compare Plans',
    e1.referrer     = 'https://google.com',
    e1.dwell_ms     = '12000',
    e1.position     = 'above-the-fold';

MERGE (e2:ClickEvent {event_id: 'evt-002'})
SET e2.ts           = '2024-01-15T09:05:30Z',
    e2.event_type   = 'click',
    e2.element_id   = 'chat-widget-btn',
    e2.element_text = 'Talk to an expert',
    e2.referrer     = 'https://example.com/pricing',
    e2.dwell_ms     = '270000',
    e2.position     = 'bottom-right';

MERGE (conv1:Conversation {conversation_id: 'conv-001'})
SET conv1.started_at         = '2024-01-15T09:06:00Z',
    conv1.conversation_type  = 'copilot',
    conv1.surface            = 'sidebar';

MERGE (t1:Turn {turn_id: 'turn-001'})
SET t1.ts          = '2024-01-15T09:06:05Z',
    t1.role        = 'user',
    t1.text        = 'What is included in the enterprise plan?',
    t1.token_count = '12',
    t1.model_name  = 'n/a',
    t1.latency_ms  = '0',
    t1.status      = 'success';

MERGE (t2:Turn {turn_id: 'turn-002'})
SET t2.ts          = '2024-01-15T09:06:08Z',
    t2.role        = 'assistant',
    t2.text        = 'The enterprise plan includes unlimited seats, SSO, dedicated support, and SLA guarantees.',
    t2.token_count = '148',
    t2.model_name  = 'claude-3-sonnet-20240229',
    t2.latency_ms  = '2800',
    t2.status      = 'success';

MATCH (u1:User {user_id: 'user-001'}),      (s1:Session {session_id: 'sess-001'})
MERGE (u1)-[:HAS_SESSION]->(s1);

MATCH (s1:Session {session_id: 'sess-001'}), (e1:ClickEvent {event_id: 'evt-001'})
MERGE (s1)-[:HAS_EVENT]->(e1);

MATCH (e1:ClickEvent {event_id: 'evt-001'}), (e2:ClickEvent {event_id: 'evt-002'})
MERGE (e1)-[:NEXT_EVENT]->(e2);

MATCH (s1:Session {session_id: 'sess-001'}), (conv1:Conversation {conversation_id: 'conv-001'})
MERGE (s1)-[:HAS_CONVERSATION]->(conv1);

MATCH (conv1:Conversation {conversation_id: 'conv-001'}), (t1:Turn {turn_id: 'turn-001'})
MERGE (conv1)-[:HAS_TURN]->(t1);

MATCH (t1:Turn {turn_id: 'turn-001'}), (t2:Turn {turn_id: 'turn-002'})
MERGE (t1)-[:NEXT_TURN]->(t2);

// ─── Sample Record 2 ──────────────────────────────────────────────────────────
// (ClickEvent)-[:LED_TO]->(Turn)
// (Turn)-[:REFERS_TO_PAGE]->(Page)
// (Turn)-[:MENTIONS]->(Entity)
// (ClickEvent)-[:ON_PAGE]->(Page)

MERGE (p1:Page {page_id: 'page-001'})
SET p1.url       = 'https://example.com/pricing',
    p1.page_type = 'pricing',
    p1.title     = 'Pricing & Plans',
    p1.category  = 'commercial';

MERGE (ent1:Entity {entity_id: 'ent-001'})
SET ent1.entity_type    = 'product',
    ent1.canonical_name = 'Enterprise Plan';

// e2 (the chat-widget click) led to the first user turn
MATCH (e2:ClickEvent {event_id: 'evt-002'}), (t1:Turn {turn_id: 'turn-001'})
MERGE (e2)-[:LED_TO]->(t1);

// The assistant's reply refers to the pricing page and mentions the product
MATCH (t2:Turn {turn_id: 'turn-002'}), (p1:Page {page_id: 'page-001'})
MERGE (t2)-[:REFERS_TO_PAGE]->(p1);

MATCH (t2:Turn {turn_id: 'turn-002'}), (ent1:Entity {entity_id: 'ent-001'})
MERGE (t2)-[:MENTIONS]->(ent1);

// The click that opened the chat happened on the pricing page
MATCH (e2:ClickEvent {event_id: 'evt-002'}), (p1:Page {page_id: 'page-001'})
MERGE (e2)-[:ON_PAGE]->(p1);
