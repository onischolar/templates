#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  show: oni-academic-defaults
  let get(k, d) = meta.at(k, default: d)
  let part(k) = slots.at(k, default: [])
  let present(k) = part(k) not in (none, [])
  let blind = get("is_blind", false)
  let team = if blind { () } else { get("authors", ()) }
  let title = get("title", "")
  let date = get("report_date", "")
  let units(a) = a.at("affiliation_list", default: ()).map(u => {
    let en = u.at("name_en", default: "")
    if en in (none, "") { u.at("name", default: "") } else { en }
  }).filter(u => u not in ("", none)).dedup()
  let lead = 1.8pt
  set document(title: title, author: team.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, footer: context {
    if counter(page).get().first() > 1 { align(center, counter(page).display("1")) }
  })
  set text(font: latin-serif, lang: "en", size: 12pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, first-line-indent: 0pt, justify: false)
  set heading(numbering: none)
  show heading: set text(weight: "bold", size: 12pt)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  set table(align: left + top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.caption.where(kind: table): it => block(width: 100%, sticky: true, align(center, it))
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { block(above: gap, below: gap, it) }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  let section(label, key, level: 1) = if present(key) {
    if key in ("results","conclusion"){let section-content=part(key)
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not section-titled{heading(level:level,label)};section-content}else{heading(level: level, label)
    part(key)}
  }
  v(1.35in)
  align(center, {
    block(width: 100%, [Bob Cardoza CLASS Fund Research Grant])
    v(18pt)
    block(width: 100%, [Final Research Report])
    v(12pt)
    block(width: 100%, text(size: 18pt, weight: "bold", title))
    if team.len() > 0 {
      v(18pt)
      for a in team {
        let affs = units(a)
        block(width: 100%, [#a.name#if affs.len() > 0 { [ · #affs.join("; ")] }])
      }
    }
    if date not in (none, "") { v(18pt); block(width: 100%, date) }
  })
  pagebreak(weak: true)
  outline(title: [Table of Contents], depth: 2, indent: auto)
  context {
    if query(figure.where(kind: table)).len() > 0 {
      outline(title: [List of Tables], target: figure.where(kind: table))
    }
    if query(figure.where(kind: image)).len() > 0 {
      outline(title: [List of Figures and Images], target: figure.where(kind: image))
    }
  }
  pagebreak(weak: true)
  section([Executive Summary], "abstract")
  if present("introduction") or present("prior-research") or present("problem-statement") {
    if present("introduction"){
      let intro-content=part("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if not intro-titled{heading[Introduction]};intro-content
    }else{heading[Introduction]}
    section([Prior Research], "prior-research", level: 2)
    section([Problem Statement], "problem-statement", level: 2)
  }
  section([Data Collection and Analysis], "body")
  section([Results], "results")
  section([Discussion], "discussion")
  section([Application to Practice], "application")
  section([Recommendations for Future Research], "future-research")
  section([Conclusion], "conclusion")
  if not blind {
    heading(outlined: false)[Funding]
    [This research was supported by the California Landscape Architectural Student Scholarship Fund (CLASS Fund) through the Bob Cardoza CLASS Fund Research Grant.]
  }
  if present("bibliography") and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading[References]
    render-bib(part("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: 0.25in)
  }
  if present("appendix") {
    let data = part("appendix")
    let parts = if data.func() == [].func() { data.children } else { (data,) }
    let top(p) = p.func() == heading and p.fields().at("depth", default: p.fields().at("level", default: 1)) == 1
    let count = parts.filter(top).len()
    pagebreak(weak: true)
    if count == 0 {
      heading[Appendix]
      data
    } else {
      let i = 0
      for p in parts {
        if top(p) {
          if i > 0 { pagebreak(weak: true) }
          i += 1
          heading(if count == 1 { [Appendix] } else { [Appendix #numbering("A", i)] })
          labelled-heading(p,heading(level: 2, p.body))
        } else { p }
      }
    }
  }
}
