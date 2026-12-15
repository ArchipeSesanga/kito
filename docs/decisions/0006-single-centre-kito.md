# 6. Single centre (Kito) for the capstone, with a multi-centre data model

**Decision:** For now there is one centre, called "Kito". Its id is fixed
in `api/Kito.Api/appsettings.json` (`Kito:CentreId`), so it is the same on
every machine, and the dev seed creates it with that id. The app never
hardcodes the id: it reads it from `GET /api/v1/me` (the user's memberships).

Every table that belongs to a centre keeps its `CentreId`, and every centre
route keeps `{centreId}` in its path. Adding a second centre later needs
data, not a redesign.

**Options weighed:**
- One centre, but keep centre ids everywhere (chosen).
- Remove centre ids entirely: less code now, but adding a second crèche
  would mean changing every table, route and query.
- Full multi-centre now (sign-up picks a crèche, admins per crèche):
  more screens and tests than the capstone needs.

**Cost:** the API still checks the centre on every call, and the app still
carries a centre id around, although there is only one. A user who belongs
to no centre sees "Not linked yet" until staff add them (decision 7).
