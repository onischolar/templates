#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let title = meta.at("title", default: "")
  let present(k) = has(s(k))
  let put(k) = if present(k) { s(k); parbreak() }
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()) }
  let author = if authors.len() > 0 { authors.first().at("name", default: "") } else { "" }
  let bib = present("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  set document(title: if has(title) { title } else { "Research proposal" })
  let fontsize=12pt
  let fontset=("Times New Roman",)+latin-serif
  let blind=meta.at("is_blind",default:false)
  let id=meta.at("application_id",default:"")
  let surname=meta.at("cia_surname",default:"")
  let visible=("abstract","project-impact","body","methodology","variables","milestones","team-capacity","ci-capacity","risk-table","risk-monitoring","contributions","consumer-involvement","success-measures","appendix","bibliography").any(present)
  let header = {
    set text(font:fontset,size:10pt)
    set par(leading:1.5pt,spacing:0pt)
    text(weight:"bold",[MRFF – Clinical Trials Activity Initiative – 2026 International Clinical Trial Collaborations – Grant Proposal])
    v(7pt)
    if not blind {
      align(right,[Application ID: #id])
      align(right,[CIA Surname: #surname])
    }
  }
  set page(paper:"a4",margin:(top:27mm,bottom:20mm,x:20mm),header:header,header-ascent:20%,footer:context align(right,text(font:fontset,size:10pt,[Page #counter(page).display("1")])))
  set text(font: fontset, size: fontsize, lang: "en", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: fontsize, weight: "bold")
  show heading: set block(above: 10pt, below: 5pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set par(leading: 2pt, spacing: 3pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: fontsize)
  show footnote.entry: set text(size: fontsize)
  set math.equation(numbering: "(1)")
  let h1(label) = heading(level: 1, label)
  let h2(label) = heading(level: 2, label)
  let sec(k, label) = if present(k) { h2(label); put(k) }
  let refs() = if bib { h2("References"); render-bib(slots.bibliography, size: fontsize, leading: 2pt, entry-spacing: 3pt) }
  show link: it=>it.body
  let next(label) = h1(label)
  let form(key, headers) = if present(key) { put(key) } else {
    table(columns: headers.len(), table.header(..headers.map(h=>text(weight:"bold",h))), ..(headers.len()*([ ],)))
    parbreak()
  }
  h1("A. Project Impact")
  if not visible and title!="" { text(weight:"bold",title); parbreak() }
  put("abstract")
  put("project-impact")
  next("B. Project Methodology")
  put("methodology")
  put("body")
  sec("variables","Relevant variables")
  // Additional research text remains inside the methodology page allowance, not a forbidden extra annex.
  put("appendix")
  next("C. Milestones and Performance Indicators")
  form("milestones",("Milestone","Performance indicator","Date"))
  next("D. Capacity, Capability and Resources to Deliver the Project")
  h2("D1: Team Capacity and Capability Relevant to this Application")
  put("team-capacity")
  h2("D2: Chief Investigator Capacity and Capability")
  put("ci-capacity")
  next("E. Overall Value and Risk of the Project")
  h2("E1: Risk Management Plan")
  form("risk-table",("Risk theme","Risk","How risk is mitigated / managed"))
  put("risk-monitoring")
  h2("E2: Contributions (Cash and In-Kind)")
  form("contributions",("Name of partner organisation providing the contribution","Value of contribution (cash)","Value of contribution (in-kind)"))
  next("F. Consumer Involvement Statement")
  put("consumer-involvement")
  next("G. MRFF Measures of Success Statement")
  form("success-measures",("Measure of success","How the project will contribute towards the measure of success","Description of outcome or result"))
  next("H. References")
  if bib { render-bib(slots.bibliography,size:12pt,leading:2pt,entry-spacing:3pt) }
}
