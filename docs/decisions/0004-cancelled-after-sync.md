# 4. What happens if a parent cancels a code after the phone last synced

**The problem:** A phone with no signal cannot know about a cancel
that happened after its last sync. No offline design can fully fix this.

**Decision:**
1. Codes are short-lived: valid only on the chosen day, inside a pickup
   window (for example 15:00 to 18:00). This keeps the risk window small.
2. Every sync downloads the list of cancelled code ids for this centre.
   The phone refuses any code on that list.
3. If the phone has not synced for more than 2 hours, it refuses ALL
   pickup codes and tells the teacher to phone the parent. Safer, but
   less convenient (we fail closed).
4. When the phone syncs, the server checks every release. If a
   cancelled code was used, it alerts the parent and the centre
   straight away, in the child's chat.

**Options weighed:** trust the phone fully (convenient, unsafe);
require signal for every release (safe, but breaks the brief);
this mix (chosen).

**Cost:** in a crèche with very poor signal, teachers will sometimes
have to phone parents. A child's safety matters more than convenience.