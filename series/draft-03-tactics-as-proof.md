# Draft

# Designing a Language for Formal Verification: Tactics as Proof

In [Core Elements](https://github.com/BebeSparkelSparkel/designing-a-language-for-formal-verification/blob/master/series/01-core-elements.md)
and [Propositions from Subjects and Predicates](https://github.com/BebeSparkelSparkel/designing-a-language-for-formal-verification/blob/master/series/02-propositions-from-subjects-and-predicates.md),
I established the foundation of our verification framework:
Subjects, Predicates, Propositions, and Tactics.
Now I explore how these elements work together to create actual proofs through tactical transformation and algebraic equivalence.

This article focuses on explicit, unidirectional tactics that require user specification for each application.
I purposefully do not address smart tactics - automated systems that select and apply tactics without user direction.
This foundational approach is deliberate: smart tactics can be built upon these explicit foundations with minimal effort, while the reverse is not true.
By establishing clear, predictable tactical primitives, I create a solid base for future automation while maintaining full user control over the verification process.

The central insight is that **proof construction becomes a systematic process of transforming propositions until they match patterns of known truth**.
Rather than constructing proofs from scratch, I leverage tactical operations to reshape complex claims into forms that can be verified against our knowledge base of established theorems and refutations.

## The Tactical Goal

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

## Knowledge Base as Unified Reference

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

## Proof by Algebraic Equivalence

**Algebraic Equivalence** allows tactics to preserve semantic meaning while transforming proposition structure.
Two propositions are algebraically equivalent when the knowledge base $B$ contains an Axiom or Theorem
(e.g. distributive, associative, and commutative properties)
that defines a mapping from one proposition to the other.

Our cryptographic example demonstrates this principle:

**Original Form**: $(E \land K) : (L \land V)$

**Algebraically Equivalent Form**: $(E : L) \land (E : V) \land (K : L) \land (K : V)$

Both forms make identical claims about the same entities and are semantically equivalent.
The second form, however, consists of atomic SPPs that can be matched against individual theorems in our knowledge base.

### Success: Boolean Evaluation Yields True

Proof succeeds when tactical transformation produces a canonical form that, after Boolean substitution and evaluation, yields $true$. 

For our example: if
$B(E : L) = true \land B(K : L) = true \land B(E : V) = true \land B(K : V) = true$,
then Boolean substitution gives us
$true \land true \land true \land true$,
which evaluates to $true$.

### Failure: Boolean Evaluation Yields False  

Proof fails when Boolean evaluation yields $false$.
This can happen when any SPP maps to false (due to conjunction properties).

If $B(K : L) = false$ while other SPPs map to $true$,
then Boolean substitution yields
$true \land false \land true \land true$,
which evaluates to $false$.

The same tactical transformation sequence, proof, can lead to either a Theorem or Refutation depending solely on the truth values stored in the knowledge base map.
This symmetry demonstrates that tactics are agnostic to proof outcome;
meaning they simply seek forms that can be definitively resolved through knowledge base lookup.

## Tactical Operations

Tactical operations implement the equivalence transformations that reshape propositions into canonical forms.
Each operation is derived from axioms that should guarantee equivalence preservation.
Knowledge base axiom correctness is your responsibility since the system has no means to verify axiom correctness,
which is standard for axioms.

### Axiom-Derived Transformations

Consider these foundational axioms:

- **Subject Distribution**: $(S_1 \land S_2) : P ≡ (S_1 : P) \land (S_2 : P)$
- **Predicate Distribution**: $S : (P_1 \land P_2) ≡ (S : P_1) \land (S : P_2)$

Each axiom generates explicit, unidirectional tactics:

- **Tactic**: $distribute_predicate_conjunction$
  - **Pattern**: Matches proposition forms where $pattern_dp(S : (P_1 \land P_2)) = \langle S, P_1, P_2 \rangle$
  - **Transformation**: $distribute_predicates(x) = \exists \langle S, P_1, P_2 \rangle = pattern_dp(x) . (S : P_1) \land (S : P_2)$
- **Tactic**: $distribute_subject_conjunction$  
  - **Pattern**: Matches proposition forms where $pattern_ds((S_1 \land S_2) : P) = \langle S_1, S_2, P \rangle$
  - **Transformation**: Produces $distribute_subjects(x) = \exists \langle S_1, S_2, P \rangle = pattern_ds(x) . (S_1 : P) \land (S_2 : P)$

CONTINUE UPDATES BELOW
NOTE THE UPDATED PATTERNS AND TRANSFORMATIONS ABOVE

### Tactical Sequence Example

Transforming our cryptographic proposition requires a specific sequence of tactical applications:

**Step 1**: Apply $distribute_predicate_conjunction$ to root

- $Input_1 = (E \land K) : (L \land V)$
- $Transform_1 = B(distribute_predicate_conjunction) = distribute_predicates$
- $Output_1 = Transform_1(Input) = ((E \land K) : L) \land ((E \land K) : V)$

**Step 2**: Apply $distribute_subject_conjunction$ to left operand

- $Input_2 = left(Output_1) = (E \land K) : L$
- $Transform_2 = B(distribute_subject_conjunction) = distribute_subjects$
- $Lens_2 = B(left) = left_operand_lens$
- $Output_2 = Transform_2(Input_2) = $(E : L) \land (K : L)$

**Step 3**: Apply $distribute_subject_conjunction$ to right operand

- $Input_3 = right(Output_1) = (E \land K) : V$
- $Transform_3 = B(distribute_subject_conjunction) = distribute_subjects$
- $Lens_3 = B(right) = right_operand_lens
- $Output_3 = Transform_3(Input_3) = (E : V) \land (K : V)$

**Final Canonical Form**:

1. $x_0 = Output_1 = Transform_1(Input_1) = ((E \land K) : L) \land ((E \land K) : V)$
1. $x_1 = modify(Lens_2, Transform_2, x_0) = modify(left_operand_lens, distribute_subjects, x_0)$
1. $x_2 = modify(Lens_3, Transform_3, x_1) = modify(right_operand_lens, distribute_subjects, x_1)$
1. $x_2 \equiv Output_2 \land Output_3 = (E : L) \land (K : L) \land (E : V) \land (K : V)$

### Boolean Substitution and Evaluation

Once I reach canonical form, verification proceeds through **Boolean substitution**:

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

## Systematic Approach to Verification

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

## Design Implications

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

## Conclusion

Tactics as proof construction provides a principled approach to formal verification that bridges human-readable propositions and machine-checkable atomic claims.
By systematically transforming propositions through equivalence-preserving operations, I can verify complex system properties while maintaining clear traceability from original claims to final proof results.

The cryptographic key management example demonstrates how this framework handles real verification challenges: compound subjects with multiple predicates that must be decomposed into individually verifiable claims.
The tactical approach scales naturally to more complex scenarios while preserving the fundamental principle that **verification succeeds when transformed propositions match patterns of established truth**.

In our next article, I'll explore how this tactical framework applies to concrete verification challenges, examining how function properties can be proven through systematic proposition transformation and theorem matching.

What verification challenges would you like to see addressed through this tactical approach? Share your thoughts and questions in the comments below!

**License**: This article is licensed under
[Creative Commons Attribution-ShareAlike 4.0 International](https://creativecommons.org/licenses/by-sa/4.0/)
(CC BY-SA 4.0). You are free to share and adapt this material, provided you
give appropriate credit, provide a link to the license, and indicate if changes
were made. If you remix, transform, or build upon the material, you must
distribute your contributions under the same license as the original.

#FormalVerification #ProgrammingLanguages #ProofAssistants #LanguageDesign #Tactics
