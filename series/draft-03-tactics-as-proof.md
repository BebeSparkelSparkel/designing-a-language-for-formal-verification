---
title: DRAFT Tactics as Proof
---

In {{01_core_elements}}
and {{02_propositions_from_subjects_and_predicates}},
I established the foundation of our verification framework:
Subjects, Predicates, Propositions, and Tactics.
Now I explore how these elements work together to create actual proofs through tactical transformation and algebraic equivalence.

This article focuses on explicit, unidirectional tactics that require user specification for each application.
I purposefully do not address smart tactics - automated systems that select and apply tactics without user direction.
This foundational approach is deliberate: smart tactics can be built upon these explicit foundations with minimal effort, while the reverse is not true.
By establishing clear, predictable tactical primitives, I create a solid base for future automation while maintaining full user control over the verification process.

The central insight is that **proof construction becomes a systematic process of transforming propositions until they match patterns of known truth**.
Rather than constructing proofs from scratch, I leverage tactical operations to reshape complex claims into forms that can be verified against our knowledge base of established theorems and refutations.

# The Tactical Goal

Tactics serve a specific purpose in our verification system:
transform propositions through equivalence-preserving operations to match patterns of known truth.
This transformation process bridges the gap between complex, user-written propositions and the atomic claims that can be definitively verified.

Consider a cryptographic system where I need to verify that both an Encryption Module ($E$) and Key Store ($K$) prevent key leakage and validate input lengths.
Let's define our elements:

Subjects: $E$ (Encryption Module), $K$ (Key Store)

Predicates: $L$ (prevents_key_leakage), $V$ (validates_input_length)

Our initial proposition might be:

$(E \land K) : (L \land V)$

This compound structure cannot be directly verified.
However, through tactical transformation, I can reshape it into a form where each atomic claim can be checked against our knowledge base.

The key principle is **equivalence preservation**:
every tactical operation must maintain the logical meaning of the original proposition.
If the transformed proposition is true, the original must also be true, and vice versa.

# Knowledge Base as Unified Reference

The knowledge base serves as a unified repository that stores both patterns of established truth and the rules that define valid transformations.
Rather than maintaining separate systems for theorems and transformation rules, I use a single generalized mapping structure.

Formally, the knowledge base can be represented as a mapping of $B : Pattern \rightarrow Knowledge_Object$ where for example:

- $B(spp_pattern) = truth_value$ for Subject-Predicate Pair (SPP) verification
- $B(transformation_pattern) = transformation_rule$ for tactical operations

For Subject-Predicate Pair (SPP) verification:

- $B(E : L) = true$ indicates a proven theorem
- $B(K : L) = false$ indicates an established refutation  
- $B(X : Y) = incomplete$ indicates an unresolved proposition

For transformation rules:

- $B((S_1 \land S_2) : P) = distribute_subjects$ provides the tactical operation
- $B(S : (P_1 \land P_2)) = distribute_predicates$ enables predicate distribution

The domain of $B$ represents the set of all known patterns; both resolved propositions and valid transformation rules.
This unified approach enables consistent pattern matching across verification and transformation operations.

When tactics encounter a proposition pattern that matches a transformation rule in the knowledge base, they can apply the corresponding operation.
When verification encounters an SPP pattern that matches a truth value in the knowledge base, definitive resolution becomes possible.

This separation ensures that verification logic (Tactics) remains independent from domain knowledge (Theorems, Refutations, and Axioms).
The same tactical framework can verify cryptographic systems, distributed networks, or any other domain by simply changing the knowledge base content.

# Proof by Algebraic Equivalence

**Algebraic Equivalence** allows tactics to preserve semantic meaning while transforming proposition structure.
Two propositions are algebraically equivalent when the knowledge base $B$ contains an Axiom or Theorem
(e.g. distributive, associative, and commutative properties)
that defines a mapping from one proposition to the other.

Our cryptographic example demonstrates this principle:

**Original Form**: $(E \land K) : (L \land V)$

**Algebraically Equivalent Form**: $(E : L) \land (E : V) \land (K : L) \land (K : V)$

Both forms make identical claims about the same entities and are semantically equivalent.
The second form, however, consists of atomic SPPs that can be matched against individual theorems in our knowledge base.

## Success: Boolean Evaluation Yields True

Proof succeeds when tactical transformation produces a canonical form that, after Boolean substitution and evaluation, yields $true$. 

For our example: if
$B(E : L) = true \land B(K : L) = true \land B(E : V) = true \land B(K : V) = true$,
then Boolean substitution gives us
$true \land true \land true \land true$,
which evaluates to $true$.

## Failure: Boolean Evaluation Yields False  

Proof fails when Boolean evaluation yields $false$.
This can happen when any SPP maps to false (due to conjunction properties).

If $B(K : L) = false$ while other SPPs map to $true$,
then Boolean substitution yields
$true \land false \land true \land true$,
which evaluates to $false$.

The same tactical transformation sequence, proof, can lead to either a Theorem or Refutation depending solely on the truth values stored in the knowledge base map.
This symmetry demonstrates that tactics are agnostic to proof outcome;
meaning they simply seek forms that can be definitively resolved through knowledge base lookup.

# Tactical Operations

Tactical operations implement the equivalence transformations that reshape propositions into canonical forms.
Each operation is derived from axioms that should guarantee equivalence preservation.
Knowledge base axiom correctness is your responsibility since the system has no means to verify axiom correctness,
which is standard for axioms.

## Axiom-Derived Transformations

Consider these foundational axioms in $\hat{B}$ (domain of $B$) with explicit unidirectional tactics ($T$ is the set of tactics in $\hat{B}$):

- **Predicate Distribution**: $S : (P_1 \land P_2) ≡ (S : P_1) \land (S : P_2)$
  - **Tactic**: $B(distribute_predicate_conjunction) = \forall x \in \Pi . distribute_predicates(x)$ where $\Pi$ is the set values that matches pattern
  - **Pattern**: Matches proposition forms where $pattern_dp(S : (P_1 \land P_2)) = \langle S, P_1, P_2 \rangle$
  - **Transformation**: $distribute_predicates(x) = \exists \langle S, P_1, P_2 \rangle = pattern_dp(x) . (S : P_1) \land (S : P_2)$
- **Subject Distribution**: $(S_1 \land S_2) : P ≡ (S_1 : P) \land (S_2 : P)$
  - **Tactic**: $B(distribute_subject_conjunction) = \forall x \in \Pi . distribute_subjects(x)$
  - **Pattern**: Matches proposition forms where $pattern_ds((S_1 \land S_2) : P) = \langle S_1, S_2, P \rangle$
  - **Transformation**: Produces $distribute_subjects(x) = \exists \langle S_1, S_2, P \rangle = pattern_ds(x) . (S_1 : P) \land (S_2 : P)$

- **Boolean And True**: $true \land true = true$
  - **Tactic**: $B(and_true) = lookup$
  - **Pattern**: $pattern_and_true(true \land true) = \langle \rangle$
  - **Transformation**: Produces $lookup(true \land true) = true$

- **Apply Tactic Left**: $left_{T}(f)(g)(x,y) = g(f(x), y)$
  - **Tactic**: $B(\forall t \in T . left_{T}(t)) = \forall x \in A^2 . left_{t}(B(t))(x)$ where $A^2$ is the set of all binary functions (arity 2) in $\hat{B}$
  - **Pattern**: $pattern_left_tatic(left_{T}(t)) = \langle t \rangle$
  - **Transformation**: $B(left_{T}(t)) = \exists (\langle t \rangle = pattern_left_tatic(t)), (f = B(t)) . \forall g x y. left_{t}(f)(g(x,y)) = g(f(x),y)$

- **Apply Right**: $right(f)(g)(x,y) = g(x, f(y))$
- **Lookup**: $lookup(x) = B(x)$

Each axiom generates explicit, unidirectional tactics:



## Tactical Sequence Example

Transforming our cryptographic proposition requires a specific sequence of tactical applications:

**Step 1**: Apply $distribute_predicate_conjunction$ to root

- $Input_1 = (E \land K) : (L \land V)$
- $Tactic_1 = distribute_predicate_conjunction$
- $Transform_1(x) = B(distribute_predicate_conjunction)(x) = distribute_predicates(x)$
- $Output_1 = Transform_1(Input_1) = ((E \land K) : L) \land ((E \land K) : V)$

**Step 2**: Apply $distribute_subject_conjunction$ to left operand

- $Tactic_2 = left_{T}(distribute_subject_conjunction)$
- $Transform_2(x) = B(Tactic_2)(x) = left_{t}(distribute_subjects)(x)$
- $Output_2 = Transform_2(Output_1) = ((E : L) \land (K : L)) \land ((E \land K) : V)$

**Step 3**: Apply $distribute_subject_conjunction$ to right operand

- $Tactic_3 = right_{T}(distribute_subject_conjunction)$
- $Transform_3(x) = B(Tactic_3)(x) = right_{t}(distribute_subjects)(x)$
- $Output_3 = Transform_3(Output_2) = ((E : L) \land (K : L)) \land ((E : V) \land (K : V))$

## Boolean Substitution and Evaluation

Once I reach canonical form, verification proceeds through **Boolean substitution**
with the tatics:

1. $left_{T}(left_{T}(lookup))$
1. $left_{T}(right_{T}(lookup))$
1. $right_{T}(left_{T}(lookup))$
1. $right_{T}(right_{T}(lookup))$

The above $lookup$s are resolving the SPPs $E : L$, $K : L$, $E : V$, and $K : V$.

Then reduce the Boolean expression with the tactics:
1. $left_{T}(lookup)$
1. $right_{T}(lookup)$
1. $lookup$
**Operation**: Replace each SPP with its truth value from the knowledge base map $B$

- $B(spp) \rightarrow true$ (a Theorem)
- $B(spp) \rightarrow false$ (a Refutation)
- $B(spp) \rightarrow incomplete$ (a non-proof state where the $spp$ has not be proven nor refuted)

**Example substitution**:

Original canonical form: $(E : L) \land (K : L) \land (E : V) \land (K : V)$

Knowledge base lookups:

- $B(E : L) \rightarrow true$ 
- $B(K : L) \rightarrow true$
- $B(E : V) \rightarrow true$
- $B(K : V) \rightarrow true$

After Boolean substitution: $true \land true \land true \land true$

Boolean evaluation result: $true$

The final Boolean evaluation applies propositional logic rules (themselves derived from axioms) to determine the overall proof status.

# Systematic Approach to Verification

This tactical framework provides a **systematic approach to reaching recognizable patterns** in our knowledge base.

The process is:

1. **User specifies proposition** in natural subject-predicate form
2. **User specifies tactical sequence** choosing which tactics to apply and where
3. **Knowledge base verification** for each tactical step:
   - Verify tactic exists: `B(tactic_name) = transformation_rule`
   - Verify lens exists (if needed): `B(lens_name) = lens_function`
4. **Tactical transformation** applies verified transformations using lens composition to preserve structural integrity
5. **Iterative application** until canonical SPP form is reached
6. **Pattern matching** checks each SPP against knowledge base for truth values
7. **Boolean substitution** replaces SPPs with truth values  
8. **Propositional evaluation** determines final proof status

# Design Implications

This tactical proof system demonstrates several key principles for verification language design:

**Explicit User Control**:
Users specify each tactical application rather than relying on automation.
This ensures predictable, understandable proof construction.

**Unidirectional Operations**:
Each tactic transforms in one direction only, eliminating ambiguity about transformation behavior.
Higher-level bidirectional operations can be defined as pairs of complementary unidirectional tactics.

**Knowledge Base Independence**:
Tactical logic remains separate from domain-specific theorems, enabling reuse across different verification contexts.

**Meaning Preservation**:
All transformations preserve logical meaning through formal algebraic equivalences, guaranteeing that proof results reflect the truth value of the original proposition.

**Cycle Prevention Through Atomization**:
The tactical system avoids infinite transformation cycles through its fundamental design. Since all tactics work toward **atomizing propositions into SPPs**, the transformation process has a natural termination point.
The knowledge base mapping $B : Pattern \Rightarrow Object$ contains only unidirectional transformation rules, preventing bidirectional cycles.
Once propositions are fully atomized into SPPs, no further tactical transformation is possible and the system can only perform knowledge base lookup for truth value resolution.

**Tactic Cycle Detection**:
While the atomization principle prevents most cycles, practical implementations should include cycle detection mechanisms.
Since each tactic application should move propositions closer to atomic form, any sequence that returns to a previously seen proposition state indicates either a logical error in the transformation rules or an implementation bug.
Cycle detection can be implemented by tracking proposition states during tactical sequences and terminating when repetition occurs.

# Conclusion

Tactics as proof construction provides a principled approach to formal verification that bridges human-readable propositions and machine-checkable atomic claims.
By systematically transforming propositions through equivalence-preserving operations, I can verify complex system properties while maintaining clear traceability from original claims to final proof results.

The cryptographic key management example demonstrates how this framework handles real verification challenges: compound subjects with multiple predicates that must be decomposed into individually verifiable claims.
The tactical approach scales naturally to more complex scenarios while preserving the fundamental principle that **verification succeeds when transformed propositions match patterns of established truth**.

In our next article, I'll explore how this tactical framework applies to concrete verification challenges, examining how function properties can be proven through systematic proposition transformation and theorem matching.

What verification challenges would you like to see addressed through this tactical approach? Share your thoughts and questions in the comments below!

# License

This article is licensed under
[Creative Commons Attribution-ShareAlike 4.0 International](https://creativecommons.org/licenses/by-sa/4.0/)
(CC BY-SA 4.0). You are free to share and adapt this material, provided you
give appropriate credit, provide a link to the license, and indicate if changes
were made. If you remix, transform, or build upon the material, you must
distribute your contributions under the same license as the original.

#FormalVerification #ProgrammingLanguages #ProofAssistants #LanguageDesign #Tactics

# Note for Article 04

This would make Article 04's function verification work by transforming the proposition about source code until it matches established patterns that define "being a function."

# Notes for Article 03: Tactically Utilizing Theorems in Proofs

Consider these notes highly speculative and unreliable.

## Tactical Architecture Findings

**Tactic Responsibility vs. Predicate Responsibility:**
- **Key Decision**: Whether tactics manipulate structure before predicate evaluation, or predicates handle their own complexity internally
- **Power vs. Responsibility Trade-off**: Structural representation gives tactics more power but puts more logical responsibility on them
- **Hybrid Approach**: Tactics handle syntactic transformation (operator distribution), predicates handle semantic requirements (subject decomposition)

**Predicate-Embedded Tactics:**
- **Smart Predicates**: Predicates can contain `⟨pre_tactics, core_predicate, post_tactics⟩`
- **User Interface Benefit**: Users write simple propositions, predicates handle tactical complexity internally
- **System Role**: Proposition-predicate system acts as facilitator, executing tactical pipelines reliably
- **System Responsibilities**: Execute tactic sequences, provide composition rules, maintain structural integrity
- **NOT System Responsibilities**: Predicate design quality, user comprehension, debugging ease

**Functional vs. Structural Representation:**
- **Isomorphism Challenge**: `T(P(S))` requires `P(S)` to be isomorphic with `⟨S, P(x)⟩` for tactics to manipulate both components
- **Alternative**: `T'(s, p)` avoids isomorphism but complicates proposition construction
- **Delayed Application**: Keep propositions as structures that tactics manipulate before evaluation happens

## Mutual Dependencies in Verification

**Cross-Proposition Dependencies:**
- Functions with mutual termination dependencies
- Bidirectional implications (A ↔ B)
- Proof steps that reference each other cyclically

**Critical Question**: Can mutual dependencies be entirely encapsulated in predicates, or do they require structural representation?

**Practical Constraint**: If predicates must handle cycles internally, they need their own cyclic data structures, creating architectural inconsistency with tree-based main structure


## Implementation Notes (Technical)

### Data Structure Strategy

**Type Aliasing Approach**: 
- Use `type Tree<N, E> = Graph<N, E>` with restricted operations for proposition structure
- Allow full `Graph<N, E>` access for predicates requiring cyclic logic
- Maintains architectural consistency while enforcing usage constraints

**Key Insight**: Implementation details (graph vs tree) are separate from conceptual design - the system can support both tree-like structural manipulation and graph-like predicate internals using the same underlying infrastructure

These findings should inform the design decisions in each article while keeping implementation concerns separate from conceptual framework development.

# Equivalence in Theorem Prover Tactics: A Comprehensive Technical Analysis

Major computer theorem provers have converged on remarkably similar fundamental approaches to handling equivalence in proof construction, despite their diverse logical foundations. This convergence reveals universal principles that can inform the design of new verification languages, with **definitional equality serving as the computational core** while tactical transformations provide flexible proof automation through sophisticated unification and pattern matching mechanisms.

## Foundational approaches to equivalence preservation

Theorem provers operate with a **hierarchical understanding of equivalence** that determines which transformations preserve truth during tactical proof construction. At the foundation lies **definitional equality**, implemented through reduction rules (, , , , -conversion) that establish when terms are computationally identical. Coq's Calculus of Inductive Constructions and Lean's dependent type theory both rely on this convertibility relation as their core mechanism, automatically recognizing when expressions reduce to structurally identical forms.

**Propositional equality** forms the next layer, requiring explicit proof objects to establish relationships between terms. This distinction enables systems to handle both automatic computational steps and user-directed logical reasoning. Agda's approach through Martin-Löf type theory exemplifies this pattern, where definitional equality drives unification while propositional equality (the identity type `__`) enables proof transport and transformation.

Higher-order systems like Isabelle/HOL extend this foundation with **logical equivalence** based on classical logic, supporting proof by contradiction and extensive automation. The system's higher-order unification handles both syntactic and semantic matching, integrating with external automated theorem provers through sophisticated translation mechanisms.

**Semantic equivalence** emerges through **setoid rewriting** and generalized equivalence relations, allowing systems to work with mathematical structures that have non-trivial equality definitions. All major systems support this through rewrite tactics that can operate modulo arbitrary equivalence relations, not just syntactic equality.

## Recognition mechanisms for theorem matching

The **unification and pattern matching infrastructure** forms the core of how theorem provers recognize when transformed propositions match established results. Modern systems employ **higher-order pattern unification** with careful restrictions to maintain decidability while providing sufficient power for practical proof automation.

**Coq and Lean** implement sophisticated elaboration engines that generate unification constraints during type checking, resolving metavariables through constraint solving. Coq's canonical structures and Lean's type class resolution provide additional mechanisms for automatic theorem selection based on type-directed search. The systems maintain **hint databases** that organize theorems by topic and application strategy, enabling tactics like `auto` to systematically explore relevant lemmas.

**Agda's approach** centers on dependent pattern matching, where unification of indices forces equality constraints during elaboration. The system's termination and coverage checkers ensure that all pattern matching is exhaustive and terminating, providing strong guarantees about proof construction. **Rewrite rules** extend definitional equality with user-defined computation rules, integrated through a confluence checker that ensures consistency.

**Isabelle/HOL** employs extensive automation through its simplifier and classical reasoner, combined with **Sledgehammer** integration that interfaces with external first-order theorem provers. The system's resolution-based approach combines forward and backward reasoning, with **higher-order resolution** providing flexible theorem matching against large libraries.

**Type-directed search** emerges as a universal pattern, where systems use type signatures to narrow the space of potentially applicable theorems. This approach scales effectively to large libraries while maintaining relevance to current proof goals.

## Core tactical transformation mechanisms

**Backward reasoning through goal decomposition** represents the fundamental tactical approach across all systems. Tactics transform complex goals into simpler subgoals through systematic application of logical rules. The **LCF heritage** provides the architectural foundation: tactics as programs that transform goal states while maintaining soundness through a trusted kernel.

**Rewrite tactics** form the core of equational reasoning, implementing **term rewriting systems** with confluence and termination properties. Systems provide both basic rewriting (`rewrite`, `rw`) and sophisticated automation (`simp`, `ring`, `field`) that handles domain-specific algebraic structures. **Conditional rewriting** extends this capability to handle premises and context-dependent transformations.

**Unification-based substitution** drives the tactical machinery, where higher-order pattern matching enables flexible application of theorems to goals. The systems must balance **power and predictability**: more sophisticated unification provides greater automation but potentially less predictable behavior. Lean 4's elaboration engine exemplifies this trade-off, providing aggressive automation while maintaining user control through explicit tactic specification.

**Proof search strategies** combine tactical primitives into powerful automation. **Resolution-based approaches** (particularly in Isabelle) systematically explore proof spaces through goal decomposition and hypothesis application. **Simplification engines** provide ordered rewriting with sophisticated control mechanisms for managing large sets of simplification rules.

**Meta-programming capabilities** enable users to construct domain-specific tactics, extending the systems' automation capabilities. Coq's Ltac, Lean's tactic programming, and Isabelle's ML interface provide increasingly sophisticated meta-theoretic reasoning capabilities.

## Proposition-tactic-theorem relationships

The **architectural separation** between propositions, tactics, and established theorems follows consistent patterns across systems. **Propositions** exist as types in the system's type theory, with **proof terms** as inhabitants of these types. **Tactics** manipulate proof terms indirectly through goal-directed construction, while **theorems** serve as reusable proof components stored in organized libraries.

**Library organization** follows hierarchical principles: foundational logic, basic data types, mathematical structures, and domain-specific theories. **Naming conventions** have converged across systems (e.g., `add_comm`, `mul_assoc`) reflecting the mathematical content rather than system-specific implementation details.

**Theorem databases** provide sophisticated indexing mechanisms supporting multiple search strategies: type-based search, pattern matching, and semantic content analysis. **Hint systems** organize theorems by application strategy rather than just mathematical content, enabling effective automation in specific domains.

**Module systems** provide namespace management and theory instantiation, enabling **generic programming** with mathematical structures. Type classes (Lean, Coq) and canonical structures provide additional organization principles that combine mathematical content with computational behavior.

The **proof state management** maintains clear separation between current goals, available hypotheses, and accessible theorems. **Context-sensitive resolution** ensures that local hypotheses take precedence over library results while maintaining access to the full mathematical development.

## Universal patterns in tactical theorem proving

**Convergent evolution** has produced remarkably similar tactical primitives across different systems despite diverse foundational commitments. **Goal decomposition tactics** (`intros`, `split`, `left`/`right`) reflect the natural structure of logical reasoning. **Hypothesis management** (`assumption`, `apply`) provides backward reasoning capabilities that mirror mathematical practice.

**Automation hierarchies** emerge consistently: basic tactics for manual proof construction, mid-level automation for routine reasoning, and high-level automation for complex search. The **hammer pattern** (external ATP integration) has become standard across systems, providing powerful proof search while maintaining soundness guarantees.

**Performance optimization** follows similar patterns: **incremental compilation** for large developments, **parallel processing** for concurrent proof checking, and **proof compression** to manage memory overhead. These optimizations reflect the common computational challenges of interactive theorem proving.

**User interface convergence** includes goal-oriented display, syntax highlighting for mathematical notation, and interactive development environments. **Error reporting** has evolved toward type-directed messages that guide users toward valid proof constructions.

**Interoperability** represents an emerging convergence trend, with systems developing translation mechanisms and shared library formats. The **Archive of Formal Proofs** model (pioneered by Isabelle) influences library development across multiple systems.

## Design implications for new verification languages

The **foundational architecture** should separate definitional equality (computational core) from propositional equality (proof-directed reasoning) while providing unified tactical interfaces. **Higher-order pattern unification** with careful decidability restrictions provides the optimal balance between automation power and predictable behavior.

**Library organization** should prioritize mathematical content over implementation details, with **type-directed search** and **semantic indexing** for theorem discovery. **Hint systems** should organize automation by proof strategy rather than mathematical topic alone.

**Tactical design** should provide clear **automation hierarchies** from basic primitives to sophisticated proof search, with **meta-programming capabilities** for domain-specific extension. **External tool integration** through the hammer pattern provides scalable automation while maintaining system soundness.

The **convergent evolution** observed across theorem provers provides strong evidence for these design principles, suggesting that certain approaches represent fundamental solutions to the challenges of interactive theorem proving. Future verification languages can leverage these insights to provide both powerful automation and predictable behavior for practical formal verification applications.

