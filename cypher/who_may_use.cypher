// Who may use or see the subject, and how.
// These are the access facts said directly of the subject. They follow no team, role, data set or denial: whether a
// party may read or use an element is the reading of access.md (added in 1.7).
MATCH (who:Element)-[r]->(s:Element {id: $subject}) WHERE type(r) IN ['CAN_USE', 'CAN_READ', 'CAN_ADMIN', 'CAN_SEE_MASKED', 'ACCESS_GRANTED'] RETURN DISTINCT who.id AS who, type(r) AS access
