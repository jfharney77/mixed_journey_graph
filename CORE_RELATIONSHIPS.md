# CORE_RELATIONSHIPS.md

(:User)-[:HAS_SESSION]->(:Session)

(:Session)-[:HAS_EVENT]->(:ClickEvent)
(:ClickEvent)-[:ON_PAGE]->(:Page)
(:ClickEvent)-[:NEXT_EVENT]->(:ClickEvent)

(:Session)-[:HAS_CONVERSATION]->(:Conversation)
(:Conversation)-[:HAS_TURN]->(:Turn)
(:Turn)-[:NEXT_TURN]->(:Turn)

(:Turn)-[:MENTIONS]->(:Entity)
(:Turn)-[:EXPRESSES]->(:Intent)
(:Turn)-[:ABOUT_GOAL]->(:Goal)

(:Turn)-[:INVOKED_AGENT]->(:Agent)
(:Turn)-[:TRIGGERED_TOOL]->(:ToolCall)
(:ToolCall)-[:RETURNED]->(:ToolResult)

(:ClickEvent)-[:LED_TO]->(:Turn)
(:Turn)-[:REFERS_TO_PAGE]->(:Page)

(:Session)-[:ENDED_WITH]->(:Outcome)
(:Turn)-[:CONTRIBUTED_TO]->(:Outcome)
(:ClickEvent)-[:CONTRIBUTED_TO]->(:Outcome)