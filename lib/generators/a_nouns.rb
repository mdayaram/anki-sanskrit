# frozen_string_literal: true

require_relative "t_nouns"

module Generators
  # The अ-ending (akārānta) paradigm: राम and फल from the Arsha Bodha handout,
  # देव and वन the video homework. Same cards and per-case subdecks as TNouns.
  # The working shows stem + BASIC ending → form; a-stems depart from those
  # endings often, so each form carries the tags of the notes that say how
  # (data/declensions.json: a_stem_nouns, a_stem_notes).
  class ANouns < TNouns
    KEY         = "a-nouns"
    DESCRIPTION = "Sanskrit Declensions — four अ-ending nouns in every case and number, one subdeck per case (stem + case -> form)"
    OUTPUT_TXT  = "sanskrit_declensions_2_a_nouns_anki.txt"

    def deck = Anki::A_NOUNS_DECK

    private

    def nouns_key = "a_stem_nouns"
    def key_prefix = "a_noun"
    def notes(form) = form["notes"].map { |tag| @data["a_stem_notes"].fetch(tag) }
  end
end
