# Draft

# Designing a Language for Formal Verification: Tactics as Proof

In [Core Elements](https://github.com/BebeSparkelSparkel/designing-a-language-for-formal-verification/blob/master/series/01-core-elements.md) and [Propositions from Subjects and Predicates](https://github.com/BebeSparkelSparkel/designing-a-language-for-formal-verification/blob/master/series/02-propositions-from-subjects-and-predicates.md), we established the foundation of our verification framework: Subjects, Predicates, Propositions, and Tactics. Now we explore how these elements work together to create actual proofs through tactical transformation and algebraic equivalence.

This article focuses on **explicit, unidirectional tactics** that require user specification for each application. We purposefully do not address smart tactics - automated systems that select and apply tactics without user direction. This foundational approach is deliberate: smart tactics can be built upon these explicit foundations with minimal effort, while the reverse is not true. By establishing clear, predictable tactical primitives, we create a solid base for future automation while maintaining full user control over the verification process.

The central insight is that **proof construction becomes a systematic process of transforming propositions until they match patterns of known truth**. Rather than constructing proofs from scratch, we leverage tactical operations to reshape complex claims into forms that can be verified against our knowledge base of established theorems and refutations.

## The Tactical Goal

Tactics serve a specific purpose in our verification system: **transform propositions through equivalence-preserving operations to match patterns of known truth**. This transformation process bridges the gap between complex, user-written propositions and the atomic claims that can be definitively verified.

Consider a cryptographic system where we need to verify that both an Encryption Module (E) and Key Store (K) prevent key leakage and validate input lengths. Let's define our elements:

**Subjects**: E (Encryption Module), K (Key Store)
**Predicates**: L (prevents_key_leakage), V (validates_input_length)

Our initial proposition might be:

```
(E ∧ K) : (L ∧ V)
```

This compound structure cannot be directly verified. However, through tactical transformation, we can reshape it into a form where each atomic claim can be checked against our knowledge base.

The key principle is **equivalence preservation**: every tactical operation must maintain the logical meaning of the original proposition. If the transformed proposition is true, the original must also be true, and vice versa.

## Knowledge Base as Unified Reference

The knowledge base serves as a **unified repository** that stores both patterns of established truth and the rules that define valid transformations. Rather than maintaining separate systems for theorems and transformation rules, we use a single generalized mapping structure.

Formally, the knowledge base can be represented as **K : Pattern → Object** where:
- **K(spp_pattern) = truth_value** for Subject-Predicate Pair verification
- **K(transformation_pattern) = transformation_rule** for tactical operations

For SPP verification:
- **K(E : L) = true** indicates a proven theorem
- **K(K : L) = false** indicates an established refutation  
- **K(X : Y) = incomplete** indicates an unresolved proposition

For transformation rules:
- **K((S₁ ∧ S₂) : P) = distribute_subjects** provides the tactical operation
- **K(S : (P₁ ∧ P₂)) = distribute_predicates** enables predicate distribution

The **domain of K** represents the set of all known patterns - both resolved propositions and valid transformation rules. This unified approach enables consistent pattern matching across verification and transformation operations.

When tactics encounter a proposition pattern that matches a transformation rule in the knowledge base, they can apply the corresponding operation. When verification encounters an SPP pattern that matches a truth value in the knowledge base, definitive resolution becomes possible.

This separation ensures that verification logic (tactics) remains independent from domain knowledge (theorems). The same tactical framework can verify cryptographic systems, distributed networks, or any other domain by simply changing the knowledge base content.

## Proof by Algebraic Equivalence

**Algebraic Equivalence** allows tactics to preserve logical meaning while transforming proposition structure. Two propositions are algebraically equivalent when they follow the same distributive, associative, and commutative properties that govern logical operations.

Our cryptographic example demonstrates this principle:

**Original Form**: `(E ∧ K) : (L ∧ V)`

**Algebraically Equivalent Form**: `(E : L) ∧ (E : V) ∧ (K : L) ∧ (K : V)`

Both forms make identical claims about the same entities - they are structurally equivalent. The second form, however, consists of atomic Subject-Predicate Pairs (SPPs) that can be matched against individual theorems in our knowledge base.

### Success: Boolean Evaluation Yields True

Proof succeeds when tactical transformation produces a canonical form that, after Boolean substitution and evaluation, yields **true**. 

For our example: if K(E : L) = true, K(K : L) = true, K(E : V) = true, and K(K : V) = true, then Boolean substitution gives us `true ∧ true ∧ true ∧ true`, which evaluates to **true**.

### Failure: Boolean Evaluation Yields False  

Proof fails when Boolean evaluation yields **false**. This can happen when any SPP maps to false (due to conjunction properties).

If K(K : L) = false while other SPPs map to true, then Boolean substitution yields `true ∧ false ∧ true ∧ true`, which evaluates to **false**.

The same tactical transformation sequence can lead to either proof or refutation depending solely on the truth values stored in the knowledge base map. This symmetry demonstrates that tactics are **agnostic to proof outcome** - they simply seek forms that can be definitively resolved through knowledge base lookup.

## Tactical Operations

Tactical operations implement the equivalence transformations that reshape propositions into canonical forms. Each operation is derived from logical axioms that guarantee equivalence preservation.

### Axiom-Derived Transformations

Consider these foundational axioms:

- **Subject Distribution**: `(S₁ ∧ S₂) : P ≡ (S₁ : P) ∧ (S₂ : P)`
- **Predicate Distribution**: `S : (P₁ ∧ P₂) ≡ (S : P₁) ∧ (S : P₂)`

Each axiom generates explicit, unidirectional tactics:

**Tactic**: `distribute_predicate_conjunction`
- **Pattern**: Matches proposition forms where K(S : (P₁ ∧ P₂)) returns distribute_predicates
- **Transformation**: Produces `(S : P₁) ∧ (S : P₂)`
- **Direction**: Left-to-right only

**Tactic**: `distribute_subject_conjunction`  
- **Pattern**: Matches proposition forms where K((S₁ ∧ S₂) : P) returns distribute_subjects
- **Transformation**: Produces `(S₁ : P) ∧ (S₂ : P)`
- **Direction**: Left-to-right only

### Tactical Sequence Example

Transforming our cryptographic proposition requires a specific sequence of tactical applications:

**Step 1**: Apply `distribute_predicate_conjunction` to root
- **Input**: `(E ∧ K) : (L ∧ V)`
- **Output**: `((E ∧ K) : L) ∧ ((E ∧ K) : V)`

**Step 2**: Apply `distribute_subject_conjunction` to first operand
- **Input**: `(E ∧ K) : L`
- **Output**: `(E : L) ∧ (K : L)`

**Step 3**: Apply `distribute_subject_conjunction` to second operand
- **Input**: `(E ∧ K) : V`
- **Output**: `(E : V) ∧ (K : V)`

**Final Canonical Form**: `(E : L) ∧ (K : L) ∧ (E : V) ∧ (K : V)`

### Boolean Substitution and Evaluation

Once we reach canonical form, verification proceeds through **Boolean substitution**:

**Operation**: Replace each SPP with its truth value from the knowledge base map K
- **K(spp) = true** → substitute `true`
- **K(spp) = false** → substitute `false`  
- **K(spp) = incomplete** → remain unresolved

**Example substitution**:

Original canonical form: `(E : L) ∧ (K : L) ∧ (E : V) ∧ (K : V)`

Knowledge base lookups:
- K(E : L) = true  
- K(K : L) = true
- K(E : V) = true
- K(K : V) = true

After Boolean substitution: `true ∧ true ∧ true ∧ true`

Boolean evaluation result: `true`

The final Boolean evaluation applies propositional logic rules (themselves derived from axioms) to determine the overall proof status.

## Systematic Approach to Verification

This tactical framework provides a **systematic approach to reaching recognizable patterns** in our knowledge base. The process is:

1. **User specifies proposition** in natural subject-predicate form
2. **Tactical transformation** converts to canonical SPPs through equivalence-preserving operations
3. **Pattern matching** checks each SPP against knowledge base
4. **Boolean substitution** replaces SPPs with truth values
5. **Propositional evaluation** determines final proof status

The beauty of this approach lies in its **separation of concerns**: tactical logic handles structural transformation, while domain knowledge determines truth values. The same tactical framework works across all verification domains.

## Design Implications

This tactical proof system demonstrates several key principles for verification language design:

**Explicit User Control**: Users specify each tactical application rather than relying on automation. This ensures predictable, understandable proof construction.

**Unidirectional Operations**: Each tactic transforms in one direction only, eliminating ambiguity about transformation behavior. Higher-level bidirectional operations can be defined as pairs of complementary unidirectional tactics.

**Knowledge Base Independence**: Tactical logic remains separate from domain-specific theorems, enabling reuse across different verification contexts.

**Meaning Preservation**: All transformations preserve logical meaning through formal algebraic equivalences, guaranteeing that proof results reflect the truth value of the original proposition.

**Cycle Prevention Through Atomization**: The tactical system avoids infinite transformation cycles through its fundamental design. Since all tactics work toward **atomizing propositions into Subject-Predicate Pairs**, the transformation process has a natural termination point. The knowledge base mapping K : Pattern → Object contains only unidirectional transformation rules, preventing bidirectional cycles. Once propositions are fully atomized into SPPs, no further tactical transformation is possible - the system can only perform knowledge base lookup for truth value resolution.

**Tactic Cycle Detection**: While the atomization principle prevents most cycles, practical implementations should include cycle detection mechanisms. Since each tactic application should move propositions closer to atomic form, any sequence that returns to a previously seen proposition state indicates either a logical error in the transformation rules or an implementation bug. Cycle detection can be implemented by tracking proposition states during tactical sequences and terminating when repetition occurs.

## Conclusion

Tactics as proof construction provides a principled approach to formal verification that bridges human-readable propositions and machine-checkable atomic claims. By systematically transforming propositions through equivalence-preserving operations, we can verify complex system properties while maintaining clear traceability from original claims to final proof results.

The cryptographic key management example demonstrates how this framework handles real verification challenges: compound subjects with multiple predicates that must be decomposed into individually verifiable claims. The tactical approach scales naturally to more complex scenarios while preserving the fundamental principle that **verification succeeds when transformed propositions match patterns of established truth**.

In our next article, we'll explore how this tactical framework applies to concrete verification challenges, examining how function properties can be proven through systematic proposition transformation and theorem matching.

What verification challenges would you like to see addressed through this tactical approach? Share your thoughts and questions in the comments below!

**License**: This article is licensed under
[Creative Commons Attribution-ShareAlike 4.0 International](https://creativecommons.org/licenses/by-sa/4.0/)
(CC BY-SA 4.0). You are free to share and adapt this material, provided you
give appropriate credit, provide a link to the license, and indicate if changes
were made. If you remix, transform, or build upon the material, you must
distribute your contributions under the same license as the original.

#FormalVerification #ProgrammingLanguages #ProofAssistants #LanguageDesign #Tactics
