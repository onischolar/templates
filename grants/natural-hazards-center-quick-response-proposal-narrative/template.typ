#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let title = meta.at("title", default: "")
  let sl(k) = slots.at(k, default: none)
  let has(k) = sl(k) != none and sl(k) != []
  let footer(title, appendix: false) = {
    set par(first-line-indent: 0pt, leading: 6pt, justify: false)
    align(right, move(dy: if appendix { 2pt } else { 16pt },
      text(size: 11pt, top-edge: 11pt, bottom-edge: 0pt, weight: "bold", {
        if appendix { [Quick Response Proposal Appendices] }
        else { context [Quick Response Proposal Narrative | #counter(page).display("1")] }
        if title != "" { linebreak(); title }
      })))
  }
  set document(title: title, author: ())
  set page(paper: "us-letter", margin: 1in, header: none, footer-descent: 0pt, footer: footer(title))
  set text(font: ("Aptos",)+latin-sans, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en", region: "US")
  set par(leading: 4.35pt, spacing: 20.7pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none)
  show heading: it => block(width: 100%, sticky: true, above: 20.7pt, below: if it.level==1 {10.35pt} else {4.35pt}, strong(it.body))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): it => context {
    if it.placement == none { block(above: 16.35pt, below: 16.35pt, it) }
    else { set place(clearance: calc.max(16.35pt, place.clearance.to-absolute())); it }
  }
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, justify: false)
  let centered(c) = block(width: 100%, sticky: true, above: 0pt, below: 20.7pt, align(center, strong(c)))
  let part(k, name, level: 1) = {
    if k=="introduction" and has(k){
      let intro-content=sl(k)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
      if intro-titled{
        for item in intro-nodes{
      if item.func()==heading and item.depth==1{{set heading(outlined:false);item}}else{item}
    }
      }else{heading(level:level,outlined:false,name);intro-content}
    }else{heading(level:level,outlined:false,name);if has(k){sl(k)}}
  }
  centered([Proposal Narrative])
  if title != "" { centered(title) }
  part("introduction", [Introduction])
  part("literature-review", [Literature Review])
  part("research-questions", [Research Question(s)])
  heading(level: 1, outlined: false)[Research Design]
  if has("body") { sl("body") }
  pad(left: 18pt, {
    part("research-setting", [1. Research Setting and Access], level: 2)
    part("local-partnerships", [2. Local Partnerships], level: 2)
    part("data-collection", [3. Data Collection and Analysis Methods], level: 2)
    part("perishable-data", [4. Perishable Data Statement], level: 2)
    part("ethics-statement", [5. Ethics Statement], level: 2)
  })
  part("implications", [Key Implications for Research and Practice])
  part("dissemination-plan", [Dissemination Plan])
  let extras = ("bibliography", "project-timeline", "data-management-plan", "appendix")
  if extras.any(has) {
    pagebreak(weak: true)
    set page(footer: footer(title, appendix: true))
    centered([Appendices])
    let populated = false
    for (k, label) in (("bibliography", [References]), ("project-timeline", [Project Timeline]), ("data-management-plan", [Data Management Plan]), ("appendix", [Research Instruments])) {
      if has(k) {
        if populated { pagebreak(weak: true) }
        heading(level: 1, outlined: false, label)
        if k == "bibliography" {
          render-bib(sl(k), size: 12pt, leading: 4.35pt, entry-spacing: 4.35pt, hanging-indent: .5in)
        } else { sl(k) }
        populated = true
      }
    }
  }
}
