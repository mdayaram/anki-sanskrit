# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/declensions"
require_relative "../lib/iast_devanagari"

# Data-integrity check on the अ-ending nouns in data/declensions.json. They are
# curated rather than derived, so each noun is pinned to its verified table here
# and then checked against the a-stem pattern as an independent second guard.
class AStemDataTest < Minitest::Test
  # One row per case (nominative … vocative): singular dual plural.
  # राम and फल are the Arsha Bodha रामः/फलम् handout, cell by cell (its
  # ablative plural "ramebhyaḥ" is a typo for rāmebhyaḥ).
  TABLES = {
    "rāma" => <<~T,
      rāmaḥ rāmau rāmāḥ
      rāmam rāmau rāmān
      rāmeṇa rāmābhyām rāmaiḥ
      rāmāya rāmābhyām rāmebhyaḥ
      rāmāt rāmābhyām rāmebhyaḥ
      rāmasya rāmayoḥ rāmāṇām
      rāme rāmayoḥ rāmeṣu
      rāma rāmau rāmāḥ
    T
    # Whitney §330 and Wiktionary.
    "deva" => <<~T,
      devaḥ devau devāḥ
      devam devau devān
      devena devābhyām devaiḥ
      devāya devābhyām devebhyaḥ
      devāt devābhyām devebhyaḥ
      devasya devayoḥ devānām
      deve devayoḥ deveṣu
      deva devau devāḥ
    T
    "phala" => <<~T,
      phalam phale phalāni
      phalam phale phalāni
      phalena phalābhyām phalaiḥ
      phalāya phalābhyām phalebhyaḥ
      phalāt phalābhyām phalebhyaḥ
      phalasya phalayoḥ phalānām
      phale phalayoḥ phaleṣu
      phala phale phalāni
    T
    # Wiktionary and vidyut.
    "vana" => <<~T
      vanam vane vanāni
      vanam vane vanāni
      vanena vanābhyām vanaiḥ
      vanāya vanābhyām vanebhyaḥ
      vanāt vanābhyām vanebhyaḥ
      vanasya vanayoḥ vanānām
      vane vanayoḥ vaneṣu
      vana vane vanāni
    T
  }.freeze

  # What replaces the stem's final अ, masculine; neuter differs in three rows.
  MASCULINE = [
    %w[aḥ au āḥ], %w[am au ān], %w[ena ābhyām aiḥ], %w[āya ābhyām ebhyaḥ],
    %w[āt ābhyām ebhyaḥ], %w[asya ayoḥ ānām], %w[e ayoḥ eṣu], %w[a au āḥ]
  ].freeze
  NEUTER = [%w[am e āni], %w[am e āni], *MASCULINE[2..6], %w[a e āni]].freeze

  def data  = @data ||= Declensions.load
  def nouns = data["a_stem_nouns"]
  def cells = nouns.flat_map { |n| n["forms"].map { |f| [n, f] } }

  # ṇatva (the internal consonant sandhi deck's rule 2): after ṛ ṝ r ṣ, with only
  # vowels, k-varga, p-varga, y v h or ṃ between, an n followed by a vowel or
  # n m y v becomes ṇ.
  def natva(word)
    vowel = "aāiīuūṛṝeo"
    word.sub(/([ṛṝrṣ](?:[#{vowel}ṃyvh]|[kgpb]h?|[ṅm])*)n(?=[#{vowel}nmyv])/, '\1ṇ')
  end

  def test_natva_helper
    assert_equal "rāmeṇa", natva("rāmena")
    assert_equal "rāmān", natva("rāmān")
    assert_equal "devena", natva("devena")
    assert_equal "phalena", natva("phalena")
  end

  def test_the_four_nouns
    assert_equal [%w[rāma राम m], %w[deva देव m], %w[phala फल n], %w[vana वन n]],
                 nouns.map { |n| n.values_at("iast", "devanagari", "gender") }
    nouns.each do |n|
      refute_empty n["meaning"]
      refute_empty n["source"]
      assert_operator n["checked_against"].size, :>=, 2, n["iast"]
      assert_equal Declensions::CASES.product(Declensions::NUMBERS), n["forms"].map { |f| [f["case"], f["number"]] }
    end
  end

  def test_each_noun_matches_its_verified_table
    nouns.each do |n|
      assert_equal TABLES.fetch(n["iast"]).split, n["forms"].map { |f| f["iast"] }, n["iast"]
    end
  end

  def test_each_noun_follows_the_a_stem_pattern
    nouns.each do |n|
      suffixes = n["gender"] == "n" ? NEUTER : MASCULINE
      expected = suffixes.flatten.map { |s| natva(n["iast"].chomp("a") + s) }
      assert_equal expected, n["forms"].map { |f| f["iast"] }, n["iast"]
    end
  end

  def test_every_devanagari_reads_as_its_iast
    nouns.each { |n| assert IastDevanagari.valid_pair?(n["iast"], n["devanagari"]), n["iast"] }
    cells.each do |_n, f|
      assert IastDevanagari.valid_pair?(f["iast"], f["devanagari"]), "#{f['iast']} vs #{f['devanagari']}"
    end
  end

  def test_natva_notes_match_the_forms
    cells.each do |n, f|
      label = "#{n['iast']} #{f['case']} #{f['number']}"
      assert_equal f["iast"].include?("ṇ"), f["notes"].include?("natva"), label
      assert_equal f["iast"].match?(/n(a|ām)\z/) && %w[instrumental genitive].include?(f["case"]),
                   f["notes"].include?("dental_n"), label
    end
  end

  def test_note_tags_all_exist_and_are_used
    assert_equal data["a_stem_notes"].keys.sort, cells.flat_map { |_n, f| f["notes"] }.uniq.sort
  end
end
