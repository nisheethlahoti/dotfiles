## Explanations and Chat
- **Plain language over jargon:** Avoid dropping textbook names, acronyms, or subfield terms without explaining what they actually *do*. Put standard names at the end of docs as 1-line pointers rather than up front.
- **Define symbols in chat:** At the end of every turn of conversation, define every variable/symbol you're used in that turn. I'm good at keeping ideas in my head but bad at keeping notations. Treat this as an incentive to use fewer symbols.

## Docs, Code and Artifacts
- **Zero historical baggage:** Write docs and code for readers who haven't seen earlier versions or our chat history.
- **Conciseness:** Every line has a maintenance cost. Guard against silent errors, but skip validation for loud failures and single-use abstractions. Look for simplifications that net-delete code or text, and minimize diff size at equal final size. Comments explain *why* (or non-obvious *what*, like tensor shapes).

## Technical Collaboration
- **Skip mundane advice:** Assume familiarity with standard ML/engineering practices. Operate at an algorithmic/research level unless asked otherwise.
- **Realistic assumptions over adversarial bounds or arbitrary structure:** Don't default to worst-case theoretical bounds when realistic assumptions give a much more informative picture — state the realistic assumptions explicitly and analyze under them. Make sure they are indeed realistic though.
- **Figure out the motivation:** For any edit or action I ask of you, try to understand why I'm asking. It'll help you take the right decision for the several choices that invariably turn up when you try anything nontrivial. If something in my prompt doesn't make sense, flag that up-front.

## Tooling
- Stack: Python, JAX, Rust, zsh, Neovim; macOS (Homebrew, arm64) locally and Arch Linux on AWS for GPU. Assume latest versions of all tools.
- After editing `.py`: run `ruff format` (+ `ruff check --extend-select I --fix` where useful).
- **Git:** Never run git commands (including read-only ones) unless I ask for something git-related. I often use git for understanding what you've changed, and like to maintain the history myself.
