# Projekt MDAP

## 1. Uruchomienie
Projekt można uruchomić przy użyciu Snakemake i Conda. Wszystkie zależności są zarządzane w środowiskach Conda.

```bash
# Uruchomienie całego workflow z wykorzystaniem Conda i 8 rdzeni CPU
snakemake --use-conda --cores 8
```

## 2. Struktura katalogów

```
projek_MDAP/
├── input/
│   └── raw/           # Pliki wejściowe FASTQ
├── output/
│   ├── trimmed/       # Pliki po filtracji i przycięciu adapterów
│   ├── qc/            # Raporty FastQC
│   ├── aligned/       # Pliki BAM po wyrównaniu do referencji
│   └── multiqc/       # Zbiorczy raport MultiQC
├── config/            # Pliki konfiguracyjne Snakemake
├── Snakefile          # Główny plik workflow
└── README.md          # Dokumentacja projektu
```

## 3. Pliki konfiguracyjne i wejściowe

- `config/config.yaml` – definiuje ścieżki wejściowe, parametry filtracji i referencyjne pliki genomu.
- Pliki FASTQ w `input/raw/` – surowe dane sekwencyjne dla każdego próbki.

## 4. Pliki wyjściowe

- `output/trimmed/` – zawiera przefiltrowane i przycięte pliki FASTQ.
- `output/qc/` – raporty jakości FastQC w formacie HTML.
- `output/aligned/` – pliki BAM po wyrównaniu przy pomocy BWA.
- `output/multiqc/` – zbiorczy raport jakości MultiQC w formacie HTML.

## 5. Raport przykładowego wykonania
- `output/multiqc/multiqc_report.html` – pokazuje podsumowanie jakości wszystkich próbek.
- DAG workflow można wygenerować poleceniem:

```bash
snakemake --dag | dot -Tpdf > dag_workflow.pdf
```
- Plik `dag_workflow.pdf` zawiera graficzną reprezentację zadań i ich zależności.