# frozen_string_literal: true

RSpec.describe Cathy do
  it "has a version number" do
    expect(Cathy::VERSION).not_to be nil
  end

  it "picks nil when empty" do
    expect(Cathy.new.pick).to be_nil
    expect(Cathy.from_counts({}).pick).to be_nil
  end

  it "has empty counts when new" do
    expect(Cathy.new.counts).to eq({})
  end

  it "always picks the only item added" do
    picker = Cathy.new
    5.times { picker.add :foo }
    100.times { expect(picker.pick).to eq(:foo) }
    expect(picker.counts).to eq({foo: 5})
  end

  it "picks things with the expected frequences" do
    picker = Cathy.new
    4.times { picker.add :foo }
    picker.add :bar
    map = Hash.new(0)
    5000.times { map[picker.pick] += 1 }
    expect((map[:foo] / 1000.0).round).to eq(4)
    expect((map[:bar] / 1000.0).round).to eq(1)
  end

  it "picks from a larger distribution with the expected frequencies" do
    picker = Cathy.new
    counts = {a: 1, b: 2, c: 3, d: 4, e: 5, f: 6, g: 7}
    counts.each { |item, n| n.times { picker.add item } }
    map = Hash.new(0)
    28_000.times { map[picker.pick] += 1 }
    counts.each do |item, n|
      expect((map[item] / 1000.0).round).to eq(n)
    end
  end

  it "reflects updates on the fly" do
    picker = Cathy.new
    10.times { picker.add :foo }
    10.times { picker.add :bar }
    map = Hash.new(0)
    10_000.times { map[picker.pick] += 1 }
    expect(map[:foo]).to be_within(500).of(5000)
    expect(map[:bar]).to be_within(500).of(5000)

    30.times { picker.add :bar }
    map = Hash.new(0)
    10_000.times { map[picker.pick] += 1 }
    expect(map[:bar]).to be_within(500).of(7500)
    expect(map[:foo]).to be_within(500).of(2500)
  end

  it "handles non-symbol items, including nil" do
    picker = Cathy.new
    picker.add nil
    picker.add "string"
    2.times { picker.add 42 }
    expect(picker.counts).to eq({nil => 1, "string" => 1, 42 => 2})
    100.times { expect([nil, "string", 42]).to include(picker.pick) }
  end

  it "serializes and deserializes properly" do
    picker = Cathy.new
    %i[a b c d e f g].each_with_index { |c, i| (i + 1).times { picker.add c } }
    counts = {a: 1, b: 2, c: 3, d: 4, e: 5, f: 6, g: 7}
    expect(picker.counts.to_a.sort_by(&:first).to_h).to eq(counts)
    expect(Cathy.from_counts(counts).counts).to eq(picker.counts)
    expect(Cathy.from_counts(counts.to_a.reverse.to_h).counts).to eq(picker.counts)
  end

  it "can keep adding to a deserialized distribution" do
    counts = {a: 1, b: 2, c: 3}
    picker = Cathy.from_counts(counts)
    picker.add :a
    picker.add :d
    expect(picker.counts).to eq({a: 2, b: 2, c: 3, d: 1})
  end
end
