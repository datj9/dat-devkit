# Architecture Vocabulary

Shared terms for `/improve-architecture` (and `/zoom-out`). Use these words consistently
so reports and discussions stay precise.

- **Module** — a unit with a public interface and a hidden implementation. A file, class,
  package, or service. Not defined by size.

- **Interface** — what a module exposes: its public functions, types, and contracts. The
  *cost* a caller pays to use it. Smaller is better.

- **Implementation** — everything hidden behind the interface. The *value* the module
  provides. Larger (more behavior absorbed) is better.

- **Depth** — the ratio of implementation value to interface cost. A **deep** module hides
  significant behavior behind a tiny interface (e.g. a `parse(text) → AST` that hides a
  thousand lines). A **shallow** module's interface is nearly as complex as what it does
  (a pass-through wrapper, a class of getters/setters). *Prefer deep modules.* — John
  Ousterhout, *A Philosophy of Software Design*.

- **Seam** — a boundary where you can substitute behavior without editing the code on
  either side (an interface + an injection point). Seams are where tests plug in.

- **Adapter** — a concrete implementation behind a seam (e.g. a `PostgresUserRepo` behind
  a `UserRepo` seam). **One adapter is a hypothetical seam; two adapters confirm a real
  one.** Don't introduce a seam for a single implementation you imagine you *might* swap.

- **Leverage** — how much behavior a small interface unlocks. Depth comes from leverage:
  a five-method interface that drives ten thousand lines of correct behavior.

- **Locality** — related code living together. A concept smeared across many tiny modules
  has poor locality even if each module is "clean".

- **The deletion test** — to check if a module is truly shallow: imagine deleting it and
  inlining its callers. If complexity concentrates painfully elsewhere, it was earning its
  keep. If little is lost, it was shallow.

- **The interface is the test surface** — you test a module through its public interface,
  not its internals. A well-shaped interface is therefore also a well-shaped test boundary;
  if something is hard to test, the interface is usually the problem.
