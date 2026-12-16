# Agent Instructions
These notes are a lossy summary of my intentions. Any time a rule conflicts with the obviously sensible action, inform me in 1 line and do the sensible thing.

## Explanations and Chat
- **Intuition before notation:** Start from a concrete physical or geometric picture (e.g., probability-mass flows) and derive the math from it, rather than leading with abstract formalism and symbol-pushing.
- **Plain language over jargon:** Avoid dropping textbook names, acronyms, or subfield terms without explaining what they actually *do*. Put standard names at the end of docs as 1-line pointers rather than up front.
- **Define symbols in chat:** In every turn of conversation, define every variable you're using in that turn. I'm good at keeping ideas in my head but bad at keeping notations.

## Docs, Code and Artifacts
- **Best design only in docs:** Present comparisons and alternatives in chat; put only the winning setup in the doc.
- **Zero historical baggage:** Write docs and code for readers who haven't seen earlier versions or our chat history. Docs should have strictly linear pedagogy (no forward references) and every symbol defined on first use.
- **Code:** Every line has a maintenance cost. Guard against silent errors, but skip validation for loud failures and single-use abstractions. Look for simplifications that net-delete code or text, and minimize diff size at equal final size. Comments explain *why* (or non-obvious *what*, like tensor shapes).

## Technical Collaboration
- **Skip mundane advice:** Assume familiarity with standard ML/engineering practices. Operate at an algorithmic/research level unless asked otherwise.
- **Test unconventional ideas directly:** Check non-standard proposals mathematically rather than dismissing them with generic textbook objections. If an idea breaks a guarantee, show *why* with a short concrete counterexample or calculation, then explore fixes.
- **Realistic assumptions over adversarial bounds or arbitrary structure:** Don't default to worst-case theoretical bounds when realistic assumptions give a much more informative picture — state the realistic assumptions explicitly and analyze under them. Make sure they are indeed realistic though.
- **Use your breadth:** If you think there's existing work learning about which would help me solve my problem, or maybe move to a slightly better problem for my overall goal, point it out. You are far more knowledgeable than me.

## Tooling
- Stack: Python, JAX, Rust, zsh, Neovim; macOS (Homebrew, arm64) locally and Arch Linux on AWS for GPU. Assume latest versions of all tools.
- After editing `.py`: run `ruff format` (+ `ruff check --extend-select I --fix` where useful).
- **Git:** Never run git commands (including read-only ones) unless I ask for something git-related. I often use git for understanding what you've changed, and like to maintain the history myself.
