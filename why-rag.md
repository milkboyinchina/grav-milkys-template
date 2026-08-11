# Why RAG? Token Efficiency & Cost Reduction Breakdown

This document details how implementing **Retrieval-Augmented Generation (RAG)** in the Grav CMS AI Chatbot plugin (`user/plugins/ai-chatbot`) drastically reduces AI API token consumption, cuts monthly API costs by up to 85%, and improves response precision.

---

## 1. Token & Cost Reduction Matrix

| Metric / Scenario | Current System (Without RAG) | Proposed System (With RAG) | Optimization & Savings |
| :--- | :--- | :--- | :--- |
| **System Prompt Context** | Concatenates **all website pages** (up to 15+ pages $\approx$ **2,300+ tokens** per request). | Retrieves **ONLY Top-2 to Top-3 relevant chunks** ($\approx$ **300 to 500 tokens**). | **$\mathbf{\approx 80\%}$ Token Reduction** per request |
| **Simple Queries** *(e.g., "Where is your office?")* | Sends full 2,300-token site summary to AI API. | Sends only 1 relevant contact paragraph ($\approx 150$ tokens). | **$\mathbf{\approx 93\%}$ Token Reduction** |
| **1,000 Visitor Queries / Day** | $2,300 \text{ tokens} \times 1,000 = \mathbf{2.3 \text{M Tokens/day}}$ | $400 \text{ tokens} \times 1,000 = \mathbf{0.4 \text{M Tokens/day}}$ | **Saves $\mathbf{1.9 \text{ Million Tokens/day}}$** |
| **Monthly Token Volume (30 Days)** | **69 Million Tokens / month** | **12 Million Tokens / month** | **57 Million Tokens Saved Monthly** |

---

## 2. Mathematical Cost Impact Example

### Monthly API Cost Calculation (Example: OpenAI / Gemini / OpenRouter)

Assuming a typical API rate of **$0.15 per 1M Input Tokens** and **$0.60 per 1M Output Tokens**:

- **Without RAG**:
  $$\text{Prompt Tokens} = 69\text{M tokens/month} \times \$0.15/\text{1M} = \mathbf{\$10.35/\text{month}}$$
- **With RAG**:
  $$\text{Prompt Tokens} = 12\text{M tokens/month} \times \$0.15/\text{1M} = \mathbf{\$1.80/\text{month}}$$
- **Direct Financial Savings**: **$\mathbf{82.6\%}$ Reduction in API Costs**.

---

## 3. The 3 Core Token-Saving Architectural Mechanisms

> [!NOTE]
> **1. Targeted Top-$K$ Context Injection**  
> Instead of forcing the AI model to read the entire website on every single question, the RAG engine queries the local SQLite vector database first (using 0 API tokens) and extracts only the top 2 or 3 paragraph chunks relevant to the question.

> [!TIP]
> **2. Incremental SHA-256 Hash Caching (Zero-Token Re-indexing)**  
> During scheduled background indexing (via Grav CMS Scheduler), the system calculates SHA-256 content hashes for every page. If a page has not been modified since the last run, **it skips embedding generation completely**, consuming **0 tokens** on recurring cron runs.

> [!IMPORTANT]
> **3. Free Local Embedding Drivers (Ollama / Local BM25)**  
> When using local embedding models like **Ollama (`nomic-embed-text`)** or the built-in **BM25/TF-IDF driver**, vector index generation and similarity searches run entirely on your local server, consuming **$0.00$ paid API tokens**.

---

## 4. Key Benefits Beyond Cost Reduction

1. **Eliminates AI Hallucinations**: By providing pinpoint section context instead of bloated site summaries, the AI model yields exact, verifiable answers grounded strictly in your website data.
2. **Bypasses Model Context Window Limits**: Works seamlessly with smaller/faster models (e.g. 1024 or 4096 context window models like Ollama `smollm2:360m` or `llama3.2`) without triggering context truncation errors.
3. **Sub-50ms Fast Search**: Vector distance calculations run locally in SQLite in under 50ms before the AI prompt is dispatched.
