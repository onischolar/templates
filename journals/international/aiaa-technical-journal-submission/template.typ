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
  let journal = true
  let authors = if meta.is_blind { () } else { meta.authors }
  let aff(a) = a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup().join("; ")
  let groups = ()
  for (i, a) in authors.enumerate() {
    if groups.len() > 0 and groups.last().unit == aff(a) {
      let g = groups.pop()
      g.members.push((i, a))
      groups.push(g)
    } else { groups.push((unit: aff(a), members: ((i, a),))) }
  }
  let roles = meta.at("author_role", default: "").split(";")
  let grades = meta.at("author_grade", default: "").split(";")
  let labels = ("*", "†", "‡", "§", "¶")
  let leading = if journal { 10pt } else { 2pt }
  let part(k, title, numbered: false) = {
    if k in slots {
      if k=="conclusion"{let section-content=slots.at(k)
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      for it in section-nodes {
        if it.func()==heading and it.depth==1 { {set heading(outlined:false);it} } else {it}
      }
    } else { heading(level:1,outlined:false,title);section-content }}else{if numbered {
        heading(level: 1, outlined: false, title)
      } else {
        heading(level: 1, numbering: none, outlined: false, title)
      }
      slots.at(k)}
    }
  }
  let num(..ns) = {
    let a = ns.pos()
    numbering(("I.", "A.", "1.", "a.").at(calc.min(a.len(), 4) - 1), a.last())
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, size: 10pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 15pt, all: false), leading: leading, spacing: leading, justify: true)
  set heading(numbering: num)
  show heading: set block(sticky: true, above: 12pt, below: 5pt)
  show heading: set text(size: 11pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  set math.equation(numbering: "(1)", number-align: right)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): f => {
    show figure.caption: it => block(sticky: true, it)
    f
  }
  show figure.where(kind: image): set figure(supplement: [Fig.])
  set figure.caption(separator: h(6pt))
  show figure.caption: set text(size: 10pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, justify: false)
  show figure.caption: set align(center)
  set table(inset: (x: 3pt, y: 3pt), stroke: (_,y)=>if y==0{(top:.4pt,bottom:.4pt)})
  show table: set text(size: 10pt)
  show table: it=>align(center,block(breakable:true,stroke:(top:.4pt,bottom:.4pt),inset:(top:1.5pt,bottom:1.5pt),block(breakable:true,stroke:(bottom:.4pt),it)))
  show regex("[!-~]{58,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  align(center, {
    set par(first-line-indent: 0pt, leading: 3pt)
    block(sticky: true, below: 19pt, text(size: 17pt, weight: "bold", meta.title))
    for g in groups {
      block(below: 3pt, g.members.map(((i, a)) => {
        let addr=a.at("address",default:"")
        let present=a.at("present_address",default:"")
        let email=a.at("email",default:"")
        let info=(roles.at(i,default:""),grades.at(i,default:""),if addr==aff(a){""}else{addr},a.at("note",default:""),if present!=""{"Present address: "+present}else{""},if a.at("corresponding",default:false){"Corresponding author"}else{""},email).filter(x=>x!="").dedup()
        if info.len() > 0 {
          let m = fn => labels.at(calc.rem(fn - 1,5)) * (calc.floor((fn - 1)/5)+1)
          [#a.name#footnote(info.join(", ") + ".", numbering: m)]
        } else { a.name }
      }).join(", ", last: " and "))
      if g.unit != "" { block(below: 13pt, emph(g.unit)) }
    }
  })
  if not meta.is_blind and "author-notes" in slots { slots.at("author-notes") }
  if "abstract" in slots {
    block(above: if journal { 16pt } else { 11pt }, below: 14pt, pad(x: .5in, strong(slots.abstract)))
  }
  if meta.keywords_list.len()>0 { block([#strong[Keywords:] #meta.keywords_list.join(", ")]) }
  part("nomenclature", [Nomenclature], numbered: not journal)
  slots.body
  part("conclusion", [Conclusion], numbered: true)
  if "appendix" in slots {
    heading(numbering: none, outlined: false)[Appendix]
    set heading(numbering: none)
    slots.appendix
  }
  if not meta.is_blind {
    part("author-contributions",[Author Contributions])
    part("funding", [Funding Sources])
  }
  part("data-availability", [Data Availability])
  let ai=slots.at(if meta.is_blind{"ai-declaration-blind"}else{"ai-declaration"},default:[])
  let acknowledgment=if meta.is_blind{[]}else{slots.at("acknowledgements",default:[])}
  if acknowledgment!=[] or ai!=[]{
    heading(numbering:none,outlined:false)[Acknowledgments]
    acknowledgment
    if ai!=[]{block(ai)}
  }
  if slots.at("bibliography",default:none) not in (none,[]){
    heading(numbering: none, outlined: false)[References]
    render-bib(slots.bibliography, size: if journal { 10pt } else { 9pt }, leading: 10pt, entry-spacing: 4pt)
  }
}
