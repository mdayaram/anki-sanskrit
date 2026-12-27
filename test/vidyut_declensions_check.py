#!/usr/bin/env python3
"""Check every stored noun paradigm form against Vidyut's Paninian generator."""

import json
import sys
from pathlib import Path

from vidyut.lipi import Scheme, transliterate
from vidyut.prakriya import (
    Linga,
    Pada,
    Pratipadika,
    Vacana,
    Vibhakti,
    Vyakarana,
)


DATA_PATH = Path(__file__).resolve().parents[1] / "data" / "declensions.json"
IAST = Scheme.Iast
SLP1 = Scheme.Slp1

GENDERS = {
    "m": Linga.Pum,
    "f": Linga.Stri,
    "n": Linga.Napumsaka,
}
CASES = {
    "nominative": Vibhakti.Prathama,
    "accusative": Vibhakti.Dvitiya,
    "instrumental": Vibhakti.Trtiya,
    "dative": Vibhakti.Caturthi,
    "ablative": Vibhakti.Panchami,
    "genitive": Vibhakti.Sasthi,
    "locative": Vibhakti.Saptami,
    "vocative": Vibhakti.Sambodhana,
}
NUMBERS = {
    "singular": Vacana.Eka,
    "dual": Vacana.Dvi,
    "plural": Vacana.Bahu,
}


def noun_collections(data):
    """Find the shared and any future paradigm arrays in declensions.json."""
    collections = []
    for name, value in data.items():
        if not isinstance(value, list):
            continue
        has_noun_shape = bool(value) and all(
            isinstance(noun, dict) and {"iast", "gender", "forms"} <= noun.keys()
            for noun in value
        )
        if name == "nouns" or name.endswith("_nouns") or has_noun_shape:
            collections.append((name, value))

    if not collections:
        raise ValueError("No noun paradigm collections found in data/declensions.json")
    return collections


def main():
    data = json.loads(DATA_PATH.read_text(encoding="utf-8"))
    collections = noun_collections(data)
    grammar = Vyakarana()
    failures = []
    noun_count = 0
    form_count = 0

    for collection_name, nouns in collections:
        for noun in nouns:
            noun_count += 1
            stem = transliterate(noun["iast"], IAST, SLP1)
            pratipadika = Pratipadika.basic(stem)
            try:
                gender = GENDERS[noun["gender"]]
            except KeyError as error:
                raise ValueError(
                    f"{collection_name}: unsupported gender {noun['gender']!r} "
                    f"for {noun['iast']}"
                ) from error

            for form in noun["forms"]:
                form_count += 1
                try:
                    case = CASES[form["case"]]
                    number = NUMBERS[form["number"]]
                except KeyError as error:
                    raise ValueError(
                        f"{collection_name}: unsupported cell {form['case']} "
                        f"{form['number']} for {noun['iast']}"
                    ) from error

                generated = grammar.derive(
                    Pada.Subanta(
                        pratipadika=pratipadika,
                        linga=gender,
                        vibhakti=case,
                        vacana=number,
                    )
                )
                generated_iast = {
                    transliterate(item.text, SLP1, IAST) for item in generated
                }
                if form["iast"] not in generated_iast:
                    failures.append(
                        f"{collection_name}: {noun['iast']} "
                        f"{form['case']} {form['number']}: expected {form['iast']!r}; "
                        f"Vidyut generated {sorted(generated_iast)!r}"
                    )

    if failures:
        print(
            f"Vidyut rejected {len(failures)} of {form_count} declension forms:",
            file=sys.stderr,
        )
        print("\n".join(f"- {failure}" for failure in failures), file=sys.stderr)
        return 1

    print(
        f"Vidyut validated {form_count} forms across {noun_count} nouns "
        f"in {len(collections)} declension collections."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
