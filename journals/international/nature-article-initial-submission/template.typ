#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 11pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 8pt)
  block(sticky: true, below: 10pt, text(font: latin-sans, size: 17pt, weight: "bold", meta.title))
  if authors.len() > 0 {
    let unit(a) = a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup().join("; ")
    for u in authors.map(unit).dedup() {
      let members = authors.filter(a => unit(a) == u)
      let names = members.map(a => [#a.name#if a in contacts { super("*") }]).join(", ")
      block(sticky: u != "", below: if u == "" { 3pt } else { 0pt }, names)
      if u != "" { block(below: 5pt, text(size: 10pt, u)) }
    }
    if "present-addresses" in slots {
      block(below: 4pt, text(size: 10pt, slots.at("present-addresses")))
    }
    v(5pt)
  }
  if authors.len()==0 and not meta.is_blind and slots.at("present-addresses",default:none) not in (none,[],[ ]) {
    block(below: 4pt, text(size:10pt, slots.at("present-addresses")))
  }
  if "abstract" in slots {
    block(below: 10pt, text(weight: "bold", slots.abstract))
  }
  let section(k, title, level: 1) = {
    if k in slots {
      if k=="methods"{let section-content=slots.at(k)
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      for it in section-nodes {
        if it.func()==heading and it.depth==1 { {set heading(numbering:none,outlined:false);it} } else {it}
      }
    } else { heading(level:level,numbering:none,outlined:false,title);section-content }}else{heading(level: level, numbering: none, outlined: false, title)
      slots.at(k)}
    }
  }
  set heading(numbering: none)
  show heading: set block(sticky: true, above: 10pt, below: 4pt)
  show heading: set text(font: latin-sans, weight: "bold", size: 12pt)
  show heading.where(level: 3): set text(style: "italic")
  set math.equation(numbering: "(1)", number-align: right)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(justify: false, leading: 4pt, first-line-indent: 0pt)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set align(left)
  set figure.caption(separator: [ | ])
  set table(inset: (x: 2pt, y: 3pt))
  show table: set text(size: 10pt)
  show figure.where(kind: image): f => block(f)
  show figure.where(kind: "oni-subfigure"): f => {show grid: g => block(breakable:false,sticky:true,g);f}
  show regex("[!-~]{50,}"): s => s.text.clusters().chunks(9).map(x => x.join("")).join(sym.zws)
  slots.body
  section("methods", [Methods])
  section("data-availability", [Data availability], level: 2)
  section("code-availability", [Code availability], level: 2)
  if slots.at("bibliography",default:none) not in (none,[]){
    heading(numbering: none, outlined: false)[References]
    render-bib(slots.bibliography, size: 10pt, leading: 4pt, entry-spacing: 3pt)
  }
  if not meta.is_blind {
    section("acknowledgements", [Acknowledgements])
    section("funding", [Funding])
    section("author-contributions", [Author contributions])
    section("competing-interests", [Competing interests])
  }
  if "additional-information" in slots or (not meta.is_blind and ("correspondence" in slots or contacts.len() > 0)) {
    heading(numbering: none, outlined: false)[Additional information]
    slots.at("additional-information", default: [])
    if not meta.is_blind {
      if "correspondence" in slots { slots.correspondence }
      else if contacts.len() > 0 {
        let line = contacts.map(a => {
          let mail = a.at("email", default: "")
          if mail == "" { a.name } else { link("mailto:" + mail, a.name) }
        })
        [Correspondence should be addressed to #line.join(", ", last: " or ").]
      }
    }
  }
  section("extended-data", [Extended Data])
  section("appendix", [Appendix])
}
