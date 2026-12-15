# 7. Practitioners manage parents and children; users only see names and App IDs

**Decision:** Signing up makes a plain user with no role anywhere. Only
staff at a centre can link people to it:
- A practitioner or admin adds a child for a user. That makes the user a
  Parent at the centre, in the same transaction as the child and the link.
  They can also link another parent, or remove a parent from the centre
  (the children stay; the parent's valid pickup codes are cancelled).
- Only an admin can make someone staff (Practitioner) or remove staff. An
  admin cannot remove their own roles, so a centre is never locked out.
- Anyone else gets 404 on these routes (rule: 404, never 403).

The user list shows only name, App ID, roles at this centre and how many
children they have there. Never email or phone. The parent tells the
crèche their App ID (shown large on the "Not linked yet" screen).

**Options weighed:**
- Staff link families (chosen): the crèche already knows who the parents
  are, so a stranger cannot claim a child.
- Parents choose their crèche and child at sign-up: easier for parents,
  but anyone could claim to be a parent. Unsafe for children's data.
- Search by email: more familiar, but shares contact details with every
  staff member (POPIA). The App ID is enough to find someone.

**Cost:** a parent cannot use Kito until the crèche adds them, and
everything in Manage needs signal (it does not go through the outbox).
Staff can see the names and App IDs of every Kito user, not only their
centre's, so they can find a new parent.
