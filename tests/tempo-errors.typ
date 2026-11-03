#import "../jianpu.typ": jianpu
#let cases = (
  unit: "1 tempo[3=96]",
  zero: "1 tempo[4=0]",
  syntax: "1 tempo[4:96]",
  before-note: "tempo[4=96] 1",
  after-bar: "1 | tempo[4=96] 2",
)
#jianpu(cases.at(sys.inputs.at("case")))
