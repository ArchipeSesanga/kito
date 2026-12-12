# 5. Split the API into Clean Architecture layers

**Decision:** Four projects: Domain, Application, Infrastructure and Api.
Dependencies point inwards. Use cases reach the database through repository
interfaces, so Application has no EF Core or ASP.NET code.

**Why:** the controllers held the access rules, the queries and the HTTP
handling together. Now each rule can be read (and tested) on its own.

**Options weighed:** keep one project with folders (less code, but nothing
stops a controller querying the database); let Application use the DbContext
directly (fewer files, but EF Core leaks inwards); MediatR (an extra package
for something plain classes do).

**Cost:** more files, and a new query means changing an interface as well as
its repository.
