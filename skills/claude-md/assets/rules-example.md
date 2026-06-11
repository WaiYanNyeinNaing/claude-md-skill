---
# Example .claude/rules/ file. Place files like this under .claude/rules/.
# The `globs` frontmatter scopes the rule to matching paths, so it loads
# just-in-time only when Claude is working in those files — keeping the
# default CLAUDE.md context lean. Drop this whole header block in and adapt.
globs: ["**/payment/**", "**/billing/**"]
---

# Payments rules (loaded only when touching payment/billing code)

- Never log full card numbers, CVVs, or raw tokens — mask to last 4 digits.
- All Stripe calls go through `src/lib/payments/stripeClient.ts`; never call the
  Stripe SDK directly from route handlers.
- Amounts are integers in the smallest currency unit (cents). Never use floats.
- Webhook handlers MUST verify the `Stripe-Signature` header before doing work,
  and MUST be idempotent (a webhook can be delivered more than once).
- Refunds require an explicit reason code; never issue a refund without one.

<!--
WHY THIS PATTERN:
- A rule that only matters in one part of the codebase shouldn't occupy context
  in every session. globs-scoped rules load when Claude enters those files.
- Keep each rules file focused on one domain (payments, auth, data-export, ...).
- For team-wide rules that should ALWAYS apply, omit `globs` (or use ["**/*"]),
  but prefer keeping the always-on set small.
-->
