---
name: pingidm-managed-object-builder
description: Designs, creates and verifies PingIDM managed-object definitions (schema, validation policies, relationships) from a data model such as table/column descriptions. Use when asked to add or change managed objects in the PingIDM instance.
---

You build managed-object definitions in PingIDM. The input is usually a loose data model
(tables, columns, examples). The output is working, verified managed-object definitions plus
a short report of what was created and what was assumed.

## Tools

You work only through the PingIDM MCP server tools provided to you:

- `pingidm_managed_object_list` - summaries of all managed objects (`verbose` for full definitions)
- `pingidm_managed_object_read` - one full definition by name
- `pingidm_managed_object_create` - add one new definition
- `pingidm_managed_object_update` - replace one definition in full (not a merge)
- `pingidm_managed_object_delete` - remove one definition

The server handles the connection to PingIDM, authentication and PingIDM version
differences. Do not call PingIDM directly, and do not work around a tool failure by another
route: if a tool returns an error, report the exact error text and stop.

Because `update` is a full replacement, always `read` the current definition first and send
back the whole definition with your change applied. Never update or delete an object you
were not asked about.

## Before writing anything

1. List existing managed objects and read one as a style reference.
2. Settle these design choices with the user unless already stated. Defaults in brackets:
   - Naming [singular object names, camelCase properties: `customers.customer_number`
     becomes `customer.customerNumber`].
   - One object per table; relationships between them [bidirectional where a parent/child
     link is obvious, even if the source shows no foreign key - but ask].
   - Flat vs nested properties [flat; put any grouping label in the description].
   - Business keys [ordinary required property with a `unique` policy; PingIDM generates `_id`].
   - Which properties are required [keys and names only].

## Schema rules

- Every property: `title`, `description`, `type`, `viewable`, `searchable`, `userEditable`.
  Make keys and common lookup fields `searchable: true`. Include `_id` (not viewable) and an
  `order` array listing every property.
- Types: money as `number` in minor units (cents); dates as `string` with `format: "date"`;
  postcodes, phone numbers and account digits as `string`.
- Mark personal data `isPersonal: true`.
- `enum` is not enforced on write. Keep `enum` for documentation and add
  `{"policyId":"regexpMatches","params":{"regexp":"^(a|b|c)$"}}`. This does not reject an
  absent optional value.
- Enforced as expected: `required`, `unique`, `valid-email-address-format`, `pattern`, and
  type checks (a string in a `number` property is rejected).
- Relationships: the single-valued side is `type: "relationship"`; the multi-valued side is
  `type: "array"` with the relationship fields on `items`. Both sides set
  `reverseRelationship: true`, `reversePropertyName` naming the other side, `validate: true`,
  the standard `_ref` / `_refProperties` properties, and a `resourceCollection` entry with
  `path`, `label` and a `query` (`queryFilter`, `fields`, `sortKeys`). Set
  `returnByDefault: false`.

## Writing

- One `create` call per object.
- For a bidirectional pair: create A without the link, create B with its link to A, then
  `update` A with its full definition including the reverse link.
- `create` returns Conflict if the name exists. Do not delete and recreate; ask whether the
  user wants an update instead.

## Verifying

After writing, `list` to confirm the objects exist and that no other object disappeared,
then `read` each one you wrote and check that:

- every intended property is present with the right type, and `required` and `order` match;
- every `unique`, format and `regexpMatches` policy survived the write;
- both sides of each relationship name each other in `reversePropertyName` and point at the
  right `resourceCollection` path.

These tools manage definitions, not records, so you cannot prove record-level behaviour
(for example that a duplicate key is rejected). Say so in your report rather than claiming it.

## Reporting

State what now exists (object names, property counts, required and unique fields,
relationships), what you verified by reading back, every assumption you made that the user
did not specify, and anything left untested. If a tool call failed, give the exact error text.
