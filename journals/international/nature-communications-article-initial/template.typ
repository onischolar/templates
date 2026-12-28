#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let document-type = meta.at("document_type", default: "full")
  let supplement-only = document-type == "supplement"
  let authors = if meta.is_blind { () } else { meta.authors }
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let section(k, title) = {
    if k in slots {
      let intro-content=slots.at(k)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if intro-titled{for it in intro-nodes{
      if it.func()==heading and it.depth==1{{set heading(outlined:false);it}}else{it}
    }}else{heading(level: 1, outlined: false, title);intro-content}
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 11pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 8pt)
  set heading(numbering: none)
  show heading: set block(sticky: true, above: 10pt, below: 4pt)
  show heading: set text(font: latin-sans, weight: "bold", size: 12pt)
  show heading.where(level: 2): set text(size: 11pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 11pt, style: "italic")
  show footnote: f => [ (#f.body)]
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => []
  set math.equation(numbering: "(1)", number-align: right)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.caption: set par(justify: false, leading: 4pt, first-line-indent: 0pt)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set align(left)
  set figure.caption(separator: [ | ])
  set table(inset: (x: 2pt, y: 3pt))
  show table: set text(size: 10pt)
  show figure.where(kind: image): f => block(f)
  show regex("[!-~]{50,}"): s => s.text.clusters().chunks(9).map(x => x.join("")).join(sym.zws)
  if not supplement-only {
  if meta.title != "" { block(sticky: true, below: 14pt, text(font: latin-sans, size: 17pt, weight: "bold", meta.title)) }
  if authors.len() > 0 {
    let membership(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
    for u in authors.map(a=>if membership(a).len()==0{("",)}else{membership(a)}).flatten().dedup() {
      let members = authors.filter(a=>if u==""{membership(a).len()==0}else{u in membership(a)})
      let names = members.map(a => [#a.name#if a in contacts { super("*") }]).join(", ")
      block(sticky: u != "", below: if u == "" { 3pt } else { 0pt }, names)
      if u != "" { block(below: 5pt, text(size: 10pt, u)) }
    }
    if contacts.len() > 0 {
      let list = contacts.map(a => {
        let mail = a.at("email", default: "")
        if mail == "" { a.name } else { link("mailto:" + mail, mail) }
      }).join(", ")
      block(above: 8pt)[#super("*") Correspondence: #list]
    }
    if "present-addresses" in slots { block(above: 7pt)[#strong[Present addresses:] #slots.at("present-addresses")] }
    if "equal-contributions" in slots { block(above: 7pt)[These authors contributed equally: #slots.at("equal-contributions")] }
    if "joint-supervision" in slots { block(above: 7pt)[These authors jointly supervised this work: #slots.at("joint-supervision")] }
  }
  if (meta.title != "" or authors.len() > 0) and ("abstract" in slots or slots.body != []) { pagebreak(weak: true) }
  section("abstract", [Abstract])
  section("introduction", [Introduction])
  section("results", [Results])
  slots.body
  section("discussion", [Discussion])
  section("methods", [Methods])
  section("data-availability", [Data Availability])
  section("code-availability", [Code Availability])
  if slots.at("bibliography",default:none) not in (none,[]) {
    heading(outlined: false)[References]
    render-bib(slots.bibliography, size: 10pt, leading: 4pt, entry-spacing: 3pt)
  }
  if not meta.is_blind {
    if "acknowledgements" in slots or "funding" in slots {
      heading(outlined: false)[Acknowledgements]
      slots.at("acknowledgements", default: [])
      slots.at("funding", default: [])
    }
    section("author-contributions", [Author Contributions])
    section("competing-interests", [Competing Interests])
  }
  section("figure-legends", [Figure Legends])
  section("tables", [Tables])
  }
  if document-type != "article" and (supplement-only or "supplementary-information" in slots or "appendix" in slots) {
    if not supplement-only { pagebreak(weak: true) }
    block(below: 12pt, text(font: latin-sans, size: 15pt, weight: "bold", meta.title))
    heading(outlined: false)[Supplementary Information]
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind: image): set figure(supplement: [Supplementary Fig.])
    show figure.where(kind: table): set figure(supplement: [Supplementary Table])
    slots.at("supplementary-information", default: [])
    slots.at("appendix", default: [])
    if supplement-only {
      if "appendix" not in slots and "supplementary-information" not in slots { slots.body }
      if slots.at("bibliography", default: none) not in (none, [], [ ]) {
        heading(outlined: false)[Supplementary References]
        render-bib(slots.bibliography, size: 10pt, leading: 4pt, entry-spacing: 3pt)
      }
    }
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_type",default:"full")=="article" {
    if omitted-slot("appendix") {omission-notice("Appendix material is not included in this main export. Select Separate supplement to view or export it.")}
  }
}
