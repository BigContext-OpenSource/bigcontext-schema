<!-- serves: F-056.l — How access statements are read is written once, and every reader gives the same verdict -->
# Reading access statements

Added in 1.8, provisional. A `HasAccess` statement says that a party can or cannot use a resource. This document says
how such statements are read together: whom one reaches, what it covers, what wins when two disagree, and what holds
when no statement grants or restricts. A reader that follows it answers one question, `may(privilege, object)`, for one party on one day,
and two readers given the same document give the same answer. A14 says what of the document that party may be shown.
`conformance.md` names the rules A1 to A14 ("A conforming access reader") and `tests/access/` holds cases for each. The rules are provisional in 1.8: a later 1.x version
may change them, and the changelog will list each change.

The graph's facts (`can_read`, `can_use` and the others of `graph.md`) and `queries/who_may_use.rq` give the direct,
unconditional access statements one by one. This reading also follows the teams, roles and groups a party is in, the
data placed inside a statement's object, the categories it names, column lineage, and denials.

## The example

The examples use one made-up organization on 1 October 2026.

| Id | What it is |
|---|---|
| `t.acme` | the organization Acme |
| `t.dana`, `t.lee` | the people Dana and Lee |
| `t.analyst` | the Analyst agent, an agent |
| `t.finance` | the team Finance; Dana is a member (`MemberOf`) |
| `c.report_reader` | the role report reader |
| `t.warehouse` | a system |
| `t.sales`, `t.staging` | two data sets (`data_container`); `t.sales` is part of `t.warehouse` |
| `t.sales.orders`, `t.sales.customers` | two tables, each part of `t.sales` |
| `t.sales.customers.email` | a column of `t.sales.customers` |
| `t.sql_runner` | a tool |
| `c.revenue` | a metric; its `ComputedAs` names `t.sales.orders` |

An access statement is written here as `subject, access, object`: `t.finance, read, t.sales`.

## A1 What is read

The reader reads one document: the organization's level of what a controlled channel wrote. In a repository
(`conformance.md`, "A conforming repository") that is the organization's files, as a load sends them. In a store it
is a view built over the messages a controlled channel sent, and over no others. A team's files are not read. Whoever
holds the context builds the document; the reader is given it.

The reader reads these statement types and no others: `HasAccess`; `MemberOf`, `HoldsRole`, `Heads`, `Groups`,
`PartOf`, `Contains`, `IsA`, `DerivedFrom`, `ImplementedBy` and `ComputedAs`; a `Rule`, for what it names and the
figures in its `scope` (A9), never for what it permits; and a `HasProperty` that gives `access_default`. Of them it reads
those in force on the day (`graph.md`, "Which statements become facts": dates, `currently`, `certainty`, `held_by`,
`decision_status`), with two differences. `negated` takes no statement out: A5 says what a negated access statement
closes, and a negated tie, placement or category (A3, A4) is none. And a statement is replaced when another of these
statements, in force on the day, negated or not, names it in `supersedes`. A statement that names itself in
`supersedes` replaces nothing by that.

Nothing else is read, but that A14 asks of every statement and procedure, whatever its standing, what it names. A
statement that is proposed, somebody's view, uncertain, ended or not yet started grants nothing, restricts nothing, ties
nobody, places nothing, defines nothing and sets no default.

Example. `s.1` is `t.analyst, none, t.sales.orders` with `decision_status: proposed`: it closes nothing. `s.2` is
`t.analyst, none, t.sales.customers`, and `s.3` is the same statement with `negated: true` and `supersedes: [s.2]`:
`s.2` is replaced and `s.3` closes nothing, so the Analyst agent reads both tables.

## A2 The question

The reader is given a party (the id of a thing), a day and the organization (the id of the organization the
repository's manifest names in `organization`). A reader given no organization, or an id that is not an organization
the document declares, refuses. For that party, `may(privilege, object)` gives a verdict:

- open or closed;
- one code of the table below;
- the party the code is about (A10 asks two);
- the statements it rests on, by id.

The privileges are `read` and `use`. Any other is an error. The document holds an object when it declares it as a
thing, a concept, a statement or a procedure.

| Code | Verdict | When | It rests on |
|---|---|---|---|
| `granted` | open | a grant covers the object and reaches the party, and no restriction does | the grant; of several, the one whose id sorts first |
| `default` | open | reading a table, a view or a column that nothing grants or restricts, under the open default (A8) | nothing |
| `shown` | open | reading any other kind that no restriction covers; a system, a data set or a data product under the open default (A8) | nothing |
| `denied` | closed | a `none`, or a negated grant (A5) | the statement; of several with the code given, the one whose id sorts first |
| `others-only` | closed | exclusive grants on an object, of which none that opens the privilege asked reaches the party (A5) | the grants of that set that open the privilege |
| `masked` | closed | a `masked`, read by a reader that does not mask (A11) | as `denied` |
| `narrowed` | closed | a grant with a condition, a scope, a period or row filters, read by a reader that does not apply them (A11) | as `denied` |
| `may-be-inside` | closed | a table, a view or a column that nothing places, while what holds data and has none inside is closed (A12) | the statement, or the grants of the set, that close the holder |
| `no-grant` | closed | using with no grant; reading a table, a view, a column, a system, a data set or a data product with no grant under the closed default (A8) | the statements that set the default to `closed`; nothing for using |
| `inputs-closed` | closed | a metric, a dimension or a segment computed from something closed, or bound by a rule that names something closed (A9); a procedure or a statement that names something closed (A14) | for a metric, a dimension or a segment, its definitions and rules that are left out; for a procedure or a statement, nothing |
| `not-described` | closed | an object the document does not hold | nothing |

Example. For the Analyst agent on 1 October 2026 in `t.acme`, with no access statement in the document:
`may(read, t.sales.orders)` is open, `default`; `may(use, t.sql_runner)` is closed, `no-grant`;
`may(read, t.sales.returns)` is closed, `not-described`.

## A3 Whom a statement reaches

A party is in what these statements in force, not negated, tie it to, through any number of steps:

- `MemberOf` and `HoldsRole`: the subject is in the object;
- `Heads` whose object is a team, a unit or an organization: the subject, its head, is in the object;
- `Groups` said of a party: each party in `members` is in it;
- `PartOf` whose object is a team, a unit or an organization: the subject is in the object;
- `IsA` from a party or a role to a role or a post: the subject is in the object.

Every party is also in the organization of A2, and in what that organization is in by the same ties. A party is
outside it when it is another organization, or any of these ties puts it in one, and no whole ties put it in the
organization of A2. A tie to the organization of A2 that is not whole does not put such a party inside.

A tie that is whole (A11) carries a grant and a restriction. A tie that is not whole (a membership "on weekdays", a
role with a scope) carries a restriction and no grant. `Represents` carries nothing.

A statement is said of its subject. A subject is a party (a thing whose type the schema marks `party`) or a concept
of type `role`.

- A grant reaches a party when it is said of the party, or of a party or a role the party is in by whole ties. For a
  party that is not outside the organization, that includes the organization and what it is in by whole ties. A grant
  said of an id the document does not hold, or of something that is no party and no role, reaches no one.
- A restriction reaches a party when it is said of the party, or of anything the party is in by any tie in force; of
  the organization or what the organization is in, for a party outside it too; of an id the document does not hold;
  or of something that is no party and no role.
- A party the document does not hold is reached by every restriction and by no grant.
- A party id that names something the document holds and that is not a party is refused.

Example. `t.finance, read, t.sales` reaches Dana, a member of Finance: `may(read, t.sales.orders)` is `granted` for
her. With `when: on weekdays` on her membership, the grant no longer reaches her; `t.finance, masked,
t.sales.customers.email` still does. A person of a partner organization (`MemberOf t.partner`) is outside Acme:
`t.acme, read, t.sales` does not reach that person, and `t.acme, masked, t.sales.customers.email` does. A second
membership, of `t.acme` "on weekdays", changes neither.

## A4 What a statement covers

A statement covers its object, and:

- the data placed inside it. A `PartOf` (the subject is inside the object) or a `Contains` (the object is inside the
  subject) is a placement when it puts a table, a view or a data set inside a system, a data set or a data product; a
  system inside a system; or a column inside a table, a view or a column. A `Groups` said of a data product places each
  table, view and data set in `members` inside it. A column is also inside the nearest table, view or column its id is
  under (`t.sales.customers.email` is inside `t.sales.customers`). Placement is followed through any number of steps. A
  `PartOf` or a `Contains` between two other kinds, or the other way up (a data set "part of" a table), places
  nothing: it carries no grant and no restriction, and A12 does not count it;
- what is of the category it names: the subject of an `IsA` whose object it is, through any number of steps, and what
  is placed inside that. The statement is read as if it were said of each such thing (A5, A6).

A placement or an `IsA` that is whole (A11) carries a grant and a restriction. One that is not whole carries a
restriction and no grant, and so does the placement of a data set in a data product and of a system in a system. A
negated one carries nothing.

A restriction covers two things more, and a grant covers neither.

- A `none` or a `masked`, not negated, said of a column itself or of a category the column is of, also covers each
  column a `DerivedFrom` in force derives from that column, through any number of steps. A `none` or a `masked` that
  reaches a column from its table, its data set or its system is not carried, and no other restriction is.
  `DerivedFrom` between tables is not followed.
- A restriction also covers the tables, views and columns an `ImplementedBy` in force gives a concept it covers, and
  what is placed inside them. An `ImplementedBy` with `filters` gives the whole table or column (A11). A metric is the
  exception: a restriction on it closes its figure, and the tables and columns the figure comes from stay as they are.

A grant to use covers its object alone.

Example. `t.analyst, none, t.warehouse` covers `t.sales`, its two tables and their columns. `t.analyst, masked,
t.sales.customers.email` also covers `t.reports.mailing.email` when a `DerivedFrom` says that column is derived from
it. `t.analyst, none, t.staging` does not cover `t.sales.orders.amount`, though that column is derived from a
column of a table in `t.staging`: the denial is said of the data set, not of the column.

## A5 What closes

A restriction closes, for each party it reaches (A3), what it covers (A4):

| Statement | Reading | Using | Code |
|---|---|---|---|
| `none` | closed | closed | `denied` |
| `masked` | closed by a reader that does not mask (A11) | not closed | `masked` |
| a negated `read` | closed | not closed | `denied` |
| a negated `granted` | closed | closed | `denied` |
| a negated `use` | closed when the thing it is said of is a table, a view, a column, a data set, a data product or a system | closed | `denied` |
| a negated `admin` | not closed | not closed | |
| a grant that is not whole (A11) | closed where its value would open it (A6) | closed where its value would open it (A6) | `narrowed` |

The exclusive grants on one object are one set: every `read`, `use`, `admin` or `granted` in force with `exclusive:
true`, not negated, said of that object, whole or not. The set closes one privilege at a time. On each thing it is
said of (its object, and each thing of the category its object names), the grants of the set that would open a
privilege there (A6) are that privilege's grants. A party that none of them reaches as a grant reaches (A3) is closed
that privilege: reading the thing and what is inside it, using the thing alone (`others-only`, resting on those
grants). A party one of them reaches is not closed that privilege by the set; a grant of the set that is not whole
still closes for it as `narrowed`. An agent acting with a person (A10) is admitted where a grant of the set reaches
the person.

A negated `none`, a negated `masked` and a negated exclusive grant close nothing.

Example. `t.finance, read, t.sales.orders` with `exclusive: true` leaves `may(read, t.sales.orders)` open for Dana
(`granted`) and closed for Lee (`others-only`). With `t.finance, read, t.warehouse` and `t.analyst, use, t.warehouse`,
both exclusive: the Analyst agent may use the system and is closed reading `t.sales.orders` (`others-only`), and Dana
reads the table and may not use the system. `t.analyst, use, t.sales.orders` with `negated: true` closes
`may(read, t.sales.orders)` for the Analyst agent (`denied`).

## A6 What opens

A grant is a `read`, `use`, `admin` or `granted` in force that is whole (A11) and not negated. It is read as if said
of its object and of each thing of the category its object names (A4). Said of a thing, for each party it reaches
(A3) it opens:

| Value | Reading the thing and what is placed inside it | Using the thing |
|---|---|---|
| `read` | opened | not opened |
| `use` | opened when the thing is a table, a view, a column, a data set, a data product or a metric | opened when the thing is a tool or a system |
| `admin` | opened | opened |
| `granted` | opened when the thing is a table, a view, a column, a data set, a data product or a metric | opened when the thing is a tool or a system |

So nothing said of a system opens reading what is inside it but `read` and `admin`. A `use` or a `granted` said of a
category opens reading each column of it and using each tool of it, and opens nothing when nothing of those kinds is
of the category.

Example. `t.analyst, granted, t.sales` opens reading `t.sales.orders`. `t.analyst, granted, t.warehouse` opens using
the system `t.warehouse` and reading no table inside it. `t.analyst, use, t.sql_runner` opens using the tool. With an
`IsA` from `t.sales.customers.email` to a category, `t.analyst, granted, <the category>` opens reading that column.

A grant said of a category opens a metric, a dimension or a segment of it only where what it is computed from is open:
A9 asks for a grant said of the metric itself.

## A7 What wins

A restriction wins over a grant, whatever each is said of; A9 gives the one exception. Of several restrictions on one
object, the code given is the first of `denied`, `others-only`, `masked`, `narrowed`, `may-be-inside`.

Example. `t.analyst, read, t.sales.orders` and `t.acme, none, t.sales` together: `may(read, t.sales.orders)` is
closed, `denied`. With `t.analyst, masked, t.sales.orders` beside the denial, the code is still `denied`.

## A8 The default

When no statement grants or restricts:

- reading a table, a view or a column is open (`default`), and reading a system, a data set or a data product is open
  (`shown`). Each is closed (`no-grant`) when a `HasProperty` in force, not negated, gives the organization of A2 the
  standard attribute `access_default` with the value `closed`. Of two such statements, one `open` and one `closed`,
  `closed` wins. One with any other value refuses the document (A12). An `access_default` said of anything else is
  not read;
- using is closed (`no-grant`);
- reading any other kind is open (`shown`): a document, a report, an entity, a category. A restriction that covers it
  closes it. A metric, a dimension and a segment are A9's; a procedure and a statement are A14's.

An object the document does not hold is closed (`not-described`), whatever is said of its id.

Example. With `t.acme, access_default: closed`, `may(read, t.sales.orders)` and `may(read, t.sales)` are `no-grant`
for Lee and `granted` for Dana through `t.finance, read, t.sales`. `may(read, t.warehouse)` is `no-grant` for both.

## A9 A metric's figure

A metric is closed with what it is computed from. Its definitions are the `ComputedAs` and the `ImplementedBy` in force,
not negated, whose subject it is, and each such `DerivedFrom` whose object is a table, a view, a column, something that
holds data, a metric, a dimension or a segment; its rules are the `Rule` statements in force, not negated, that name it in `scope`.
When A14 leaves one of them out, because it names something closed to the party, the metric is closed (`inputs-closed`).
A definition names what its fields name, and three things more:

- for a `ComputedAs`, the tables, views and columns an `ImplementedBy` in force gives a concept it names that is no metric,
  dimension or segment: a count of customers names the table that holds the customers;
- each table and view whose name is in its `expression`: the last two parts of its `physical_name`, or of its id without
  the `t.` when it has none. `FROM hr.staff` names the table `acme.hr.staff`. A name of one part is an ordinary word and
  names nothing;
- each column of a table it names, or of the table of a column it names, whose label or `physical_name`, or the last part
  of it (of its id when it has none), is in its `expression`: `expression: SUM(amount)` with `base: t.sales.orders` names
  `t.sales.orders.amount`.

A name is in a text when its words follow one another there, whatever the case, the quotes and the dots between them, and
whichever way Unicode writes their letters.

A metric another one is computed from is asked the same way, so a figure is closed through any number of steps. A rule
that binds two metrics closes both when one of them is closed: it is left out, and the other figure would be computed
without it. The definition is the one a controlled channel wrote.

One grant wins over that: one that opens reading (A6), reaches the party (A3) and is said of the metric itself. The
figure is then open (`granted`), whatever its definitions and rules name, and so is a metric computed from it alone. A
grant said of a category the metric is of does not. A restriction on the metric wins over both (A7).

A dimension and a segment are read the same way.

What a request adds (a breakdown, a filter, a column of dates the definition does not name) is asked under A2 to A8. A
metric whose definition names no table, no column and no metric is `shown`: the reader cannot tell what such a figure comes
from.

Example. `t.lee, none, t.sales.orders`: the `ComputedAs` of `c.revenue` names that table, so `may(read, c.revenue)` is
`inputs-closed` for Lee, resting on that `ComputedAs`. With `t.lee, read, c.revenue` as well it is `granted`, and the
table stays closed. With the grant said of a category `c.revenue` is of, it stays `inputs-closed`.

## A10 Acting with a person

An agent may act with a person: it answers for whoever asked. The question is then one for the two. It is open when
it is open for each, with the agent's verdict. It is closed with the code and the statements of the one it is closed
for, and with the person's when it is closed for both. The person is admitted to no exclusive set through the agent;
the agent is admitted where a grant of the set reaches the person (A5). The one acting is an agent and the other a
person: a reader given a thing of another type in either place refuses. An id the document does not hold is, in
either place, a party the document does not hold (A3).

Example. `t.analyst, masked, t.sales.customers.email`: for the Analyst agent acting with Dana,
`may(read, t.sales.customers.email)` is `masked`, about `t.analyst`. With `t.dana, none, t.sales.customers` as well,
it is `denied`, about `t.dana`.

## A11 Conditions, rows and masks

A statement is whole when it gives no field that limits when, for whom or on what it holds. These fields do not
limit it:

- its identity and its words: `id`, `predicate`, `label`, `note`, `evidence`, `extensions`;
- where it came from: `stated_by`, `proposed_by`, `decided_by`, `decided_in`, `decided_on`, `ratified_by`,
  `ratified_in`, `ratified_on`, `endorsed_by`, `informed`, `answers`, `because`, `so_that`, `importance`, `as_of`,
  `recorded_on`;
- its standing, which A1 reads: `valid_from`, `valid_to`, `decision_status`, `certainty`, `currently`, `negated`,
  `supersedes`, `held_by`, `disputed_by`;
- what it says: for a `HasAccess`, `subject`, `object`, `access`, `exclusive`; for a tie, a placement or an `IsA`,
  `subject`, `object`, `members`, `cardinality`, `complete`, `role`, `audience`, `data_role`, `partition`,
  `time_grain`, `divided_by`, `values`.

Any other field with a value makes the statement not whole: `when`, `when_any`, `unless`, `valid_while`, `scope`,
`period`, `filters`, `via`, `acting_for` and the rest. A field that is absent, `null`, `false` or an empty list or
mapping has no value.

A reader that does not apply a statement's condition, scope, period or row filters reads it as A3 to A5 say: a tie, a
placement or an `IsA` that is not whole carries a restriction and no grant, and a grant that is not whole closes
what it covers, for the parties a restriction said of its subject reaches (`narrowed`). A `none`, a `masked` or a
negated grant that is not whole closes as a whole one does. A reader that does not mask closes a masked column
(`masked`). A reader that applies them says so; this version gives it no rule.

Example. `t.analyst, read, t.sales.orders` with `filters` that keep the web orders: `may(read, t.sales.orders)` is
closed, `narrowed`, even beside `t.analyst, read, t.sales`. The same grant with `extensions: {acme:ticket: 4412}` and
no filters is whole.

## A12 What cannot be told

A document is refused whole, and no question is answered, when:

- its things, concepts, statements or procedures are not lists of elements each with an id;
- two of its things, concepts, statements and procedures have one id;
- a thing's type, a concept's type or a statement's `predicate` is outside the schema's lists;
- a statement the reader reads (A1) gives `negated`, `exclusive` or `currently` a value that is not true or false; a
  `decision_status` or a `certainty` outside its list; a `valid_from` or a `valid_to` that cannot be read; or a
  `supersedes` that is not a list of ids;
- statements the reader reads supersede one another in a circle (A names B and B names A, through any number);
- an access statement has an `access` outside the schema's list (`admin`, `read`, `none`, `masked`, `use`, `granted`),
  or a `subject` or an `object` that is not one id;
- an `access_default` of the organization of A2, in force and not negated, has a value that is not `open` or `closed`.

A statement the reader does not read is held to none of this but its id and its `predicate`.

A restriction that closes reading and is said of a system, a data set or a data product with no table, view or column
inside also closes reading each table, view and column that no placement in force places inside anything, and their
columns (`may-be-inside`): such a table may be inside what is closed. The restriction is a `none`, a `masked`, a negated
`read`, `granted` or `use`, or an exclusive set; a grant that is not whole (`narrowed`) does not do this. A table that
a placement puts anywhere is not closed by it.

A restriction that covers nothing read, used or shown (one said of a party or a role as its object, or of an id the
document does not hold) refuses nothing. A check of a repository reports it as a problem.

Example. `t.analyst, none, t.staging`, where no table is placed in `t.staging`, and a table `t.raw_orders` that no
statement places: `may(read, t.raw_orders)` is closed, `may-be-inside`; `may(read, t.sales.orders)` stays open.

## A13 The day

The day is required, and it is a date: the reader takes no time and no time zone, and never assumes today. Its caller
decides which day it is where the organization is. A reader given no day refuses.

Example. `t.analyst, none, t.sales.orders` with `valid_to: 2026-09-30`: `may(read, t.sales.orders)` is closed on 30
September 2026 and open on 1 October 2026.

## A14 What is shown

Whoever hands the document to a party, or to a person an agent acts with, leaves out what is closed to them:

- each thing and each concept reading is closed on;
- each statement that names something left out, in any of its fields, whatever its standing. What a statement names is
  every element and statement the schema says its fields name (`graph.md`, "Questions on the record graph"), and what A9
  adds: the data of a concept it computes over, and the tables and columns its `expression` names. A statement named only in `supersedes`, `answers` or `overrides` does not count:
  those give its id and nothing it says;
- each procedure that names something left out, in itself or in a step (`inputs-closed`). A grant does not open it.

These follow one another through any number of steps: a statement about a statement left out is left out, a metric whose
definition is left out is closed (A9), and what names that metric is left out. Reading a statement or a procedure asks
the same: `inputs-closed` when it is left out.

A party, a role and an id the document does not hold are closed to nobody here, and leave out nothing.

The same holds for a statement or a procedure a program keeps outside the document (an earlier version, a proposal): it is
left out when it names something left out. A metric only such statements define is closed with its definition; one the
document holds is as the document says. The reading says nothing of the document's other parts (`conflicts`, `unmapped`,
`skipped`, `revisions`): a program hands none of them to a party something is left out for.

A rule in force that is left out and binds no metric, dimension or segment closes no figure. Whoever answers from the
document says that such a rule was not applied, when it also names something the answer used.

An element, a statement or a procedure is limited when a statement in force closes it to any person, by a restriction said
of anything but an agent, or by an exclusive set, and by what follows from them. An answer that uses something limited is shown to a person only
after the reader is asked for that person.

Example. `t.finance, read, t.sales.customers.email` with `exclusive: true`. For Lee the column is left out, with the
`IsA` that puts it in personal data, a `Caveat` about it and a playbook whose second step reads it. For Dana nothing is
left out. The column is limited for both.

## What each kind carries

The schema marks the element types the reading asks something of, with the annotation `access` on the type's value
(beside `party`). A type with no value is only shown.

| `access` | Types | What the reading asks |
|---|---|---|
| `data` | thing types `table`, `view`, `field` | reading its values; the default of A8 applies to it |
| `holds_data` | thing types `system`, `data_container`, `data_product` | data is placed inside it (A4, A12); reading it needs a grant under the closed default (A8) |
| `used` | thing types `tool`, `system` | using it |
| `figure` | concept type `metric` | reading its figure (A9); a restriction on it does not cover the data it comes from (A4) |
| `computed` | concept types `dimension`, `segment` | reading its values, closed with what it is computed from (A9) |
| none | every other thing type and concept type | reading it is open unless a restriction covers it (`shown`) |

A party type (`party: true`) and the concept type `role` are subjects: a statement is said of one. As an object, one
is shown and never closed: a restriction covers no party and no role (A12).

## What the reading does not read

- What a `Rule` permits or forbids, and a `RuleSet`. A `Rule` is read for what it names (A9, A14).
- A `sensitivity` property, a `HasStatus`, a `Caveat` and a `Mapping`, but for what they name (A14).
- `Represents`, `ReportsTo` and `ResponsibleFor`: none of them ties a party to a grant or a restriction.
- The words of a statement, but for an `expression` (A9), and its `extensions`: a text that mentions a closed table by its
  name is not left out for it.
- `DerivedFrom` between tables, and the `ComputedAs` of a column: a column computed from a closed one stays open.
- A team's files in a repository, and any message a controlled channel did not send.
- Who may change or approve context.
- A product's own lists of who may ask it what, and its own screens of the values it shows. Those are other readings,
  made by that product.

The reader applies no condition, no row filter and no mask (A11).
