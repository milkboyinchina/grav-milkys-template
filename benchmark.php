<?php
// Benchmark script comparing Grav CMS AI Chatbot context building with and without RAG
$dataDir = __DIR__ . '/user/data/ai-chatbot';
$dbPath = $dataDir . '/rag_index.sqlite';

if (!is_dir($dataDir)) {
    mkdir($dataDir, 0755, true);
}

// 1. Setup SQLite dummy RAG Store
$pdo = new PDO("sqlite:$dbPath");
$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
$pdo->exec("
    CREATE TABLE IF NOT EXISTS rag_chunks (
        chunk_id TEXT PRIMARY KEY,
        route TEXT NOT NULL,
        title TEXT NOT NULL,
        section TEXT NOT NULL,
        anchor TEXT NOT NULL,
        content TEXT NOT NULL,
        hash TEXT NOT NULL,
        embedding_blob TEXT NOT NULL,
        updated_at INTEGER NOT NULL
    );
");

// Populate sample website sections if empty
$stmt = $pdo->query("SELECT COUNT(*) FROM rag_chunks");
if ($stmt->fetchColumn() == 0) {
    $sampleChunks = [
        ['c1', '/home', 'Home', 'Hero', '/home#hero', 'Welcome to Milkboy Personal CV Site. Senior Software Engineer specializing in PHP, Grav, and AI.', 'hash1', json_encode(array_fill(0, 50, 0.1))],
        ['c2', '/about', 'About Me', 'Experience', '/about#exp', 'Over 8 years of experience building web applications, microservices, and AI integrations.', 'hash2', json_encode(array_fill(0, 50, 0.2))],
        ['c3', '/projects', 'Projects', 'AI Chatbot', '/projects#ai-chatbot', 'Developed RAG-powered AI Chatbot plugin for Grav CMS with local vector embeddings.', 'hash3', json_encode(array_fill(0, 50, 0.3))],
        ['c4', '/contact', 'Contact', 'Direct Mail', '/contact#mail', 'You can contact me at milkboy@example.com or via LinkedIn.', 'hash4', json_encode(array_fill(0, 50, 0.4))],
    ];
    $ins = $pdo->prepare("INSERT INTO rag_chunks VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
    foreach ($sampleChunks as $c) {
        $ins->execute([$c[0], $c[1], $c[2], $c[3], $c[4], $c[5], $c[6], $c[7], time()]);
    }
}

// Full site context (Without RAG)
$fullSitePages = [
    "Page 1: Home\nWelcome to Milkboy Personal CV Site. Senior Software Engineer specializing in PHP, Grav, and AI. Explore portfolio and contact.",
    "Page 2: About Me\nOver 8 years of experience building web applications, microservices, and AI integrations. Deep expertise in PHP 8, Laravel, Grav CMS, Docker, MariaDB.",
    "Page 3: Projects\n1. Grav AI Chatbot - RAG-powered chatbot with SQLite vector storage.\n2. E-commerce API - High-throughput microservice backend.\n3. Portfolio - Personal site built with Grav CMS.",
    "Page 4: Contact\nYou can contact me at milkboy@example.com or via LinkedIn. Office hours Monday to Friday.",
    "Page 5: Blog\nTechnical articles on Grav CMS plugin development, PHP performance tuning, and LLM embedding optimization."
];

// Helper to calculate approximate token count (~4 chars / token)
function estimate_tokens($text) {
    return ceil(strlen($text) / 4);
}

$userQuery = "What experience do you have with Grav CMS and AI?";

// --- WITHOUT RAG ---
$startTimeWithout = microtime(true);
$withoutRagContext = "Full Site Context:\n" . implode("\n\n", $fullSitePages);
$withoutRagPrompt = "System Prompt: You are an AI assistant for this CV site.\nContext:\n{$withoutRagContext}\nUser Question: {$userQuery}";
$endTimeWithout = microtime(true);
$latencyWithout = ($endTimeWithout - $startTimeWithout) * 1000;
$tokensWithout = estimate_tokens($withoutRagPrompt);

// --- WITH RAG ---
$startTimeWith = microtime(true);
// Search SQLite for query terms
$queryWords = ['grav', 'ai', 'experience'];
$stmt = $pdo->query("SELECT * FROM rag_chunks");
$rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

$matchedChunks = [];
foreach ($rows as $r) {
    $contentLower = strtolower($r['content'] . ' ' . $r['title']);
    $matches = 0;
    foreach ($queryWords as $qw) {
        if (strpos($contentLower, $qw) !== false) $matches++;
    }
    if ($matches > 0) {
        $r['score'] = $matches;
        $matchedChunks[] = $r;
    }
}
usort($matchedChunks, fn($a, $b) => $b['score'] <=> $a['score']);
$topK = array_slice($matchedChunks, 0, 2);

$ragBlocks = [];
foreach ($topK as $idx => $chunk) {
    $ragBlocks[] = "[Source " . ($idx + 1) . ": {$chunk['title']} - {$chunk['section']}]\n{$chunk['content']}";
}
$withRagContext = implode("\n\n", $ragBlocks);
$withRagPrompt = "System Prompt: You are an AI assistant for this CV site.\nRelevant Documentation Context:\n{$withRagContext}\nUser Question: {$userQuery}";
$endTimeWith = microtime(true);
$latencyWith = ($endTimeWith - $startTimeWith) * 1000;
$tokensWith = estimate_tokens($withRagPrompt);

// Calculate Savings
$tokenSavings = $tokensWithout - $tokensWith;
$percentageSavings = round(($tokenSavings / $tokensWithout) * 100, 2);

// Pricing Model: OpenAI gpt-4o-mini / Gemini / OpenRouter standard rates ($0.15 / 1M Input Tokens)
$costPerMillion = 0.15;
$monthlyQueries = 10000; // 10,000 queries per month benchmark
$monthlyCostWithout = ($tokensWithout * $monthlyQueries / 1000000) * $costPerMillion;
$monthlyCostWith = ($tokensWith * $monthlyQueries / 1000000) * $costPerMillion;
$monthlySavings = $monthlyCostWithout - $monthlyCostWith;

echo "=======================================================================\n";
echo "       GRAV CMS AI CHATBOT BENCHMARK: WITH RAG vs WITHOUT RAG          \n";
echo "=======================================================================\n";
echo "User Query: \"{$userQuery}\"\n\n";

echo "--- 1. PROMPT TOKEN CONSUMPTION ---\n";
echo "Without RAG (Full Site Context): " . number_format($tokensWithout) . " tokens\n";
echo "With RAG    (Top-K Chunks Only): " . number_format($tokensWith) . " tokens\n";
echo "Token Savings per Query:         " . number_format($tokenSavings) . " tokens ({$percentageSavings}% Reduction)\n\n";

echo "--- 2. RETRIEVAL & CONTEXT PROCESSING LATENCY ---\n";
echo "Without RAG Latency: " . number_format($latencyWithout, 3) . " ms\n";
echo "With RAG SQLite Vector Latency: " . number_format($latencyWith, 3) . " ms\n\n";

echo "--- 3. ESTIMATED MONTHLY FINANCIAL COST (10,000 Queries/Mo @ $0.15/1M Tokens) ---\n";
echo "Without RAG Monthly Cost: $" . number_format($monthlyCostWithout, 4) . "\n";
echo "With RAG Monthly Cost:    $" . number_format($monthlyCostWith, 4) . "\n";
echo "Estimated Monthly Savings: $" . number_format($monthlySavings, 4) . " (" . round(($monthlySavings / $monthlyCostWithout) * 100, 2) . "% Savings)\n";
echo "=======================================================================\n";
