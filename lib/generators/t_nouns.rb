# frozen_string_literal: true

require_relative "base"
require_relative "../declensions"

module Generators
  # Whole paradigms of the class 15 nouns, asked stem + cell -> form: "मरुत्,
  # instrumental plural" → मरुद्भिः. All five end in त् (takārānta), so they show
  # the basic endings joined straight on, with the few sandhi changes the class
  # pointed out: त् → द् before भ्, the nominative's स् dropping, and the neuter
  # plural's inserted न्. मरुत् and जगत् were declined in class; इन्द्रजित्, विद्युत्
  # and बृहत् (declined as a neuter) were the homework.
  #
  #   Front: the stem and the cell
  #   Back:  the form, its gender and meaning, stem + ending → form, the sandhi
  #          note when the join changed something, and other cells with the same form
  #
  # Every cell gets a card, vocative included. The cards are split into one
  # subdeck per case (त्-Ending Nouns::3. Instrumental, numbered by the case's
  # Sanskrit number), so each case can be practised on its own; every row names
  # its own deck. The front still names the case, so the cards read the same
  # when the whole paradigm is studied at once. A pure reader over
  # data/declensions.json. No audio, no JSON intermediate.
  class TNouns < Base
    KEY         = "t-nouns"
    DESCRIPTION = "Sanskrit Declensions — five त्-ending nouns in every case and number, one subdeck per case (stem + case -> form)"
    OUTPUT_TXT  = "sanskrit_declensions_1_t_nouns_anki.txt"

    def self.requires_letters? = false
    def deck = Anki::T_NOUNS_DECK

    def build
      @data = Declensions.load
      @data[nouns_key].flat_map { |noun| noun["forms"].map { |form| { "noun" => noun, "form" => form } } }
    end

    def card(entry)
      @data ||= Declensions.load
      noun = entry["noun"]
      form = entry["form"]
      kase = form["case"]
      number = form["number"]
      ending = Declensions.ending(@data, kase, number, noun["gender"])

      front = "<center>#{'<big>' * 3}#{noun['devanagari']}#{'</big>' * 3}" \
              "<br><br><big>#{Declensions.cell_label(kase, number)}</big></center>"

      same = noun["forms"].reject { |f| f.equal?(form) }.select { |f| f["devanagari"] == form["devanagari"] }
      back = +"<center>#{'<big>' * 3}<b>#{form['devanagari']}</b>#{'</big>' * 3}<br>#{form['iast']}"
      back << "<br><small>#{Declensions::GENDERS.fetch(noun['gender'])} · #{noun['meaning']}</small>"
      back << "<br><br>#{Declensions.working(noun, form, ending)}"
      notes(form).each { |text| back << "<br><small>#{text}</small>" }
      back << "<br><br>Same form: #{same.map { |f| Declensions.cell_name(f['case'], f['number']) }.join(', ')}" unless same.empty?
      back << "<br><br><small>#{noun['note']}</small>" if noun["note"]
      back << "</center>"
      ["#{key_prefix}:#{noun['iast']}:#{kase}:#{number}", front, back, case_deck(kase)]
    end

    private

    # What a sibling paradigm (ANouns) changes: which nouns, the card key
    # prefix, and the notes under a form's working.
    def nouns_key = "nouns"
    def key_prefix = "t_noun"
    def notes(form) = form["sandhi"] ? [@data["sandhi"].fetch(form["sandhi"])] : []

    # This case's subdeck: "…::1. त्-Ending Nouns::3. Instrumental".
    def case_deck(kase)
      c = Declensions.case_names.fetch(kase)
      Anki.case_subdeck(deck, c["number"], c["english"])
    end
  end
end
