# Quality-check report (deviations, unmet requirements, limitations)

## Changes in this revision
- **Data cleaning.** Non-finite rows, rows whose identical feature vector appears under more than one traffic family, exact duplicates and test rows present in the training split were removed (train: 6,987,390 raw rows -> 2,673,825; test: 2,175,604 -> 980,742). The subsample was verified to contain none of these. All experiments, attacks and figures were re-run on the cleaned data; the earlier uncleaned run is kept in `results/superseded_uncleaned/` for the single comparison cited in the manuscript.
- **Full proofs.** The proof sketch was replaced by Theorem 1 (update confidentiality against a malicious server and a client minority), Lemma 1 (agreement on the survivor list), and Theorem 2 (forward secrecy of past rounds), with a game-hopping proof.
- **Protocol fix found while writing the proof.** The earlier local consistency check (a client verified only its surviving neighbours) did not support the proof: a malicious server could show a client a list lacking all its neighbours. The check is now global: a client continues only with t_c = floor((n+f)/2)+1 valid signatures from distinct members of one list, answers at most one unmasking request per round, and only if it is in the list. This raises download per client and round (about 39.9 KB at 20 clients, previously 28 KB) and makes per-client traffic grow with n. New tests cover equivocation, repeated and out-of-list requests.

## Checks that passed (automated: `tests/test_protocol.py`, `tests/check_manuscript.py`, logs in `results/logs/`)
- All 13 protocol-test cases pass. The code runs from a clean virtual environment built from `requirements.txt` (smoke test), and one full experiment job reproduced its stored accuracy bit-for-bit (0.676829268292683).
- Manuscript numbers are generated from `results/tables/numbers.json`; the checker confirms headline values appear verbatim.
- Word limit (8000 incl. references and tables): 7,742 words. Abstract 221 words; conclusions 98 words; five alphabetical keywords. Third-person voice; Times New Roman only; A4, 25.4 mm margins; anonymous properties.
- 33 of 33 supplied references cited in order of first use, none added or altered; tables (9), figures (4) and equations (11) numbered in order of first citation (asserted at build time). The .docx passes the Word schema validator; the equations are native OMML.

## Deviations and unmet requirements
1. **Page count.** 14 pages in a LibreOffice rendering that does not draw Word equations; Word will show somewhat more and could approach or pass 15. Not confirmed in Word.
2. **Equations not visually verified** (valid OMML, schema-validated, read back by pandoc). Please inspect all eleven in Word.
3. **Guidelines versus prompt.** JSIR headings replace the section list in the prompt (related work, threat model, framework, security analysis, limitations are sub-headings). The "Conflict of Interest" heading is omitted from the anonymised manuscript; the declaration is in the separate documents. The 8,000-word limit takes precedence over the 12-15-page request.
4. **Placeholders.** Author names, affiliations, referees, signatures, similarity index and dates. The JSIR AI-policy statement was skipped on instruction. No plagiarism check, ethics approval or dataset-licence check could be performed.
5. **References.** Journal abbreviations were added from standard practice; titles keep the .bib capitalisation; author-name formatting is automatic; self-citation could not be checked; related work is characterised from titles only. A canonical pairwise-masking secure-aggregation reference and FIPS 203/204 are not in the .bib and are mentioned without citation.

## Data limitations
- No licence file came with the dataset; it is not redistributed. Cleaning removed a large share of the raw rows (about 40% of training rows had feature vectors that also occur under another traffic family), so results are not comparable with studies using the raw files. The data are a seeded subsample of the cleaned rows. The dataset description mentions 45 features; 39 were present.
- Preprocessing statistics were computed centrally. Client averaging is uniform, not sample-size weighted.
- Utility ceiling persists after cleaning: accuracy about 0.69 and macro F1 about 0.57 for every method including centralised training; the cause was not investigated.

## Proof, experimental and security limitations
- The proofs are on paper, not machine-checked; they cover static corruption of at most f = floor(n/5) clients before a public random graph is drawn, classical interaction by a quantum adversary, and the stated assumptions. They do not cover membership inference, poisoning, side channels, or leakage through the aggregate. In the sparse graph a malicious server choosing the survivor list can split honest survivors into components; Theorem 1 states exactly the resulting leakage (component sums). The theorem's graph conditions were estimated by Monte Carlo for random corruption, not proved. Forward secrecy is symmetric-ratchet only (no post-compromise security).
- Single-process simulation on one CPU core; latency is modelled with assumed parameters; no real IoMT hardware was measured.
- Baselines are X25519/Ed25519 and RSA-3072 versions of the same protocol; no external secure-aggregation library was compared.
- Three seeds (scalability, ablations) or five (main, non-IID, attacks); standard deviations are descriptive.
- Fixed thresholds abort 13 of 150 main-experiment rounds at 10% dropout, about 70% at 30% and all rounds at 50%. Membership inference remains effective (AUC about 0.71); no differential privacy. Gradient inversion covers only analytic single-sample inversion. Poisoning, collusion beyond f, side channels and server denial of service are out of scope.
- Cryptographic randomness is unseeded; timing varies by host.
