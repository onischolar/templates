#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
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
  show: oni-figures
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let title = meta.title
  let mode = get("output_part", default: "manuscript")
  let named = mode in ("title", "complete", "manuscript",) and not meta.is_blind
  let lead = 15.6pt
  let authors = if named { meta.authors } else { () }
  set document(title: title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en")
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
  set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, sticky: true, above: lead + 10pt, below: lead)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show heading.where(level: 5): set text(style: "italic", weight: "regular")
  show heading.where(level: 6): set text(style: "italic", weight: "regular")
  set figure(gap: 5pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top)
  show quote.where(block:true): set par(leading:1.8pt,spacing:1.8pt)
  show quote.where(block:true): set text(style:"normal")
  show table.cell: set par(first-line-indent: 0pt, leading: 2.4pt, spacing: 4pt)
  let graphic-alt(c) = {
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  show figure.where(kind:image): f=>{
    let p=oni-parts(f)
    let original=if p==none{f.body}else{p.body}
    let caption=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
    let alts=graphic-alt(original).filter(v=>has(v) and v!=number-text(caption))
    f
    block(width:100%)[Alt text: #if alts.len()>0{alts.join("; ")}else{[Not provided]}]
  }
  set math.equation(numbering: "(1)")
  let sec(k, label) = if has(slot(k)) {
    heading(numbering: none, label)
    slot(k)
    parbreak()
  }
  let title-page() = {
    if has(title) { align(center, text(size: 14pt, weight: "bold", title)) }
    if authors.len() > 0 {
      align(center, authors.map(a => a.name).join(", "))
      for a in authors {
        let units = a.affiliation_list.map(u => u.at("name", default: "")).filter(has).dedup()
        if units.len() > 0 { align(center, [#a.name — #units.join("; ")]) }
      }
      for a in authors {
        if a.at("corresponding", default: false) {
          let email = a.at("email", default: "")
          if has(email) { [#strong[Correspondence:] #a.name — #email]; parbreak() }
        }
        let orcid = a.at("orcid", default: "")
        if has(orcid) { [#a.name — ORCID: #orcid]; parbreak() }
        if has(a.at("present_address",default:"")) { [#a.name — Present address: #a.present_address]; parbreak() }
      }
    }
    if named and has(get("correspondence_phone")) { [*Telephone:* #get("correspondence_phone")]; parbreak() }
    if named and has(get("correspondence_address")) { [*Address:* #get("correspondence_address")]; parbreak() }
  }
  let print-bib() = if has(slot("bibliography")) or has(slot("bib_manual")) {
    heading(numbering: none)[References]
    if has(slot("bibliography")) {render-bib(slot("bibliography"), size: 12pt, leading: 1.8pt, entry-spacing: 15.6pt, hanging-indent: .5in)} else { set par(leading:1.8pt,spacing:15.6pt);slot("bib_manual") }
  }
  let appendix() = if has(slot("appendix")) {
      counter(heading).update(0)
      set heading(supplement: [Appendix], numbering: (..args) => {
        let ns = args.pos()
        if ns.len() == 1 { "Appendix " + numbering("A", ns.first()) } else { numbering("A.1", ..ns) }
      })
      let doc = slot("appendix")
      let nodes = doc.fields().at("children", default: (doc,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
      let part(body, letter) = {
        for k in (image, table) { counter(figure.where(kind: k)).update(0) }
        counter(math.equation).update(0)
        show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: n => letter + str(n))
        set math.equation(numbering: n => "(" + letter + str(n) + ")")
        body
      }
      if cuts.len() == 0 {
        heading(numbering: none)[Appendix A]
        counter(heading).update((1,))
        part(doc, "A")
      } else {
        for (i, start) in cuts.enumerate() {
          let stop = cuts.at(i + 1, default: nodes.len())
          nodes.at(start)
          let prefix = if i == 0 { nodes.slice(0, start) } else { () }
          part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
        }
      }
  }
  let private-fields()={
    sec("acknowledgements",[Acknowledgments])
    sec("author-contributions",[Author contributions])
    sec("funding",[Funding])
    sec("competing-interests",[Competing interests])
    sec("ethics-statement",[Ethics approval])
    sec("consent",[Consent to participate])
    sec("consent-publication",[Consent to publish])
    sec("data-availability",[Data availability])
    sec("ai-declaration",[AI disclosure])
    sec("cover-letter",[Originality and submission statement])
  }
  let declarations()={
    let pairs=(("funding",[Funding]),("competing-interests",[Competing interests]),("ethics-statement",[Ethics approval]),("consent",[Consent to participate]),("consent-publication",[Consent to publish]),("data-availability",[Data availability]),("code-availability",[Code availability]),("author-contributions",[Author contributions]),("ai-declaration",[AI disclosure]))
    let safe(k)=if named{slot(k)}else if k in ("data-availability","ai-declaration"){slot(k)}else{slot(k+"-blind")}
    if pairs.any(p=>has(safe(p.first()))) {
      heading(numbering:none)[Declarations]
      for (k,l) in pairs {
        if has(safe(k)){heading(level:2,numbering:none,l);safe(k);parbreak()}
      }
    }
  }
  if mode=="title" {
    title-page()
    if named { private-fields();sec("code-availability",[Code availability]);sec("permission",[Permission to reproduce material]) }
  } else if mode=="supplement" {
    if has(title){strong(title);parbreak()}
    sec("supplementary",[Supplementary material])
    print-bib()
  } else if mode=="cover" {
    title-page()
    if named{sec("cover-letter",[Originality and submission statement]);sec("permission",[Permission to reproduce material])}
  } else {
    if mode=="complete" and named {
      title-page()
      if has(get("article_type")) {[*Article type:* #get("article_type")];parbreak()}
      pagebreak(weak:true)
      if has(title){align(center,strong(title))}
    }else{title-page()}
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{[#emph[Keywords:] #meta.keywords_list.join("; ")];parbreak()}
    let body=slot("body")
    let children=if has(body){body.at("children",default:(body,))}else{()}
    let used=()
    for el in children{
      el
      if el.func()==heading and el.depth==1 {
        let key=lower(number-text(el.body))
        if key in ("introduction","methods","results","discussion","conclusions","conclusion"){
          let k=if key=="conclusion"{"conclusions"}else{key}
          if k not in used{if has(slot(k)){slot(k);parbreak()};used.push(k)}
        }
      }
    }
    for (k,l) in (("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions])){
      if k not in used and has(slot(k)){sec(k,l)}
    }
    slot("figures")
    slot("tables")
    appendix()
    if named {sec("acknowledgements",[Acknowledgments])}
    declarations()
    print-bib()
    if has(slot("supplementary")) {
      if mode=="complete"{sec("supplementary",[Supplementary material])}else{[Supplementary material is supplied separately.];parbreak()}
    }
    if named and (has(slot("cover-letter")) or has(slot("permission"))) {
      if mode=="complete"{sec("cover-letter",[Originality and submission statement]);sec("permission",[Permission to reproduce material])}
      else{[Author submission statements are supplied separately.];parbreak()}
    }
  }
}
