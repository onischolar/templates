#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], (), [ ])
  let named = not meta.is_blind
  let authors = if named {meta.authors} else {()}
  let mode = m("document_mode", default: "main")
  let drug = m("article_type", default: "review") == "drug"
  let lead = 15.6pt
  let safe(k) = s(if named {k} else {k + "-blind"})
  set document(title: meta.title, author: authors.map(a=>a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, justify: false, first-line-indent: 0pt)
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: lead+4pt, below: lead, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(leading: lead)
  show table.cell: set par(leading: lead, spacing: lead)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 13pt)
  let title() = if has(meta.title) {
    block(sticky: true, text(size: 16pt, weight: "bold", meta.title))
  }
  let field(label, v) = if has(v) {
    [*#label* #v]
    parbreak()
  }
  let section(label, v, required: false) = if has(v) or required {
    heading(numbering: none, label)
    if has(v) {v}
  }
  let front() = {
    title()
    field([Article type:], if drug {[Drug Evaluation]} else {[Review]})
    if named {
      let affiliations(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let units=authors.map(affiliations).flatten().dedup()
      if authors.len()>0 {
        authors.map(a=>[#a.name#if affiliations(a).len()>0{super(affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}]).join([, ])
        parbreak()
      }
      for (i,u) in units.enumerate() {[#super(str(i+1)) #u];parbreak()}
      field([Academic qualifications and job titles:],m("author_designations"))
      for a in authors {
        field([Email (#a.name):],a.at("email",default:""))
        field([Present address (#a.name):],a.at("present_address",default:""))
      }
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0 {
        let e=authors.filter(a=>has(a.at("email",default:"")))
        c=e.slice(0,calc.min(e.len(),1))
      }
      if c.len()>0 or has(m("correspondence_address")) {
        heading(numbering:none,[Correspondence])
        for a in c {field([Author:],a.name);field([Email:],a.at("email",default:""))}
        field([Address:],m("correspondence_address"))
        field([Telephone:],m("correspondence_phone"))
        field([Fax:],m("correspondence_fax"))
      }
    }
  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering: none, [References])
    let raw=m("reference_annotations")
    if not has(raw) {
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
      else {s("bib_manual")}
    } else {
      if has(s("bib_manual")) {s("bib_manual");parbreak()}
      let notes=raw.split("\n").filter(has).map(x=>{
        let hit=x.match(regex("^\\s*([^|\\s]+)\\s*\\|\\s*(\\*{1,2})\\s*\\|\\s*(.*)$"))
        if hit==none {(raw:x,key:none,star:none,reason:none)}
        else {(raw:x,key:hit.captures.at(0),star:hit.captures.at(1),reason:hit.captures.at(2))}
      })
      let entries=slots.at("bib_entries",default:())
      let matches(n,e)=n.key in (e.key,str(e.index)) and n.star in ("*","**")
      let decorated=entries.map(e=>{
        let chosen=notes.filter(n=>matches(n,e))
        let body=e.body
        if chosen.len()>0 {
          body += linebreak()
          body += chosen.map(n=>[#n.star #n.reason]).join(linebreak())
        }
        (..e,body:body)
      })
      if decorated.len()>0 {oni-bib-default(mode:"hanging",entries:decorated,leading:lead,entry-spacing:lead,hanging-indent:24pt)}
      let remaining=notes.filter(n=>not entries.any(e=>matches(n,e)))
      if remaining.len()>0 {
        heading(numbering:none,[Reference annotations])
        for n in remaining {text(n.raw);parbreak()}
      }
    }
  }
  let supp() = {
    section([Supplementary material],s("supplementary"))
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
    }
  }
  if mode=="title" {front();return}
  if mode=="cover" {front();if named {section([Cover letter],s("cover-letter"))};return}
  if mode=="supplement" {title();supp();refs();return}
  if mode=="complete" {front();pagebreak(weak:true)}
  else {
    title()
    if named and authors.len()>0 {authors.map(a=>a.name).join(", ");parbreak()}
  }
  let pairs=(("abstract-introduction",[Introduction:]),("abstract-areas-covered",[Areas covered:]),("abstract-expert-opinion",[Expert opinion:]))
  let filled=has(s("abstract")) or pairs.any(p=>has(s(p.first())))
  if filled {
    heading(numbering:none,[Abstract])
    if has(s("abstract")) {s("abstract");parbreak()}
    for (k,l) in pairs {field(l,s(k))}
  }
  if meta.keywords_list.len()>0 {field([Keywords:],meta.keywords_list.sorted(key:lower).join("; "))}
  let body=s("body")
  let body-heads=if has(body){body.at("children",default:(body,)).filter(e=>e.func()==heading).map(e=>lower(number-text(e.body)))}else{()}
  section([Article highlights],s("highlights"),required:not drug and has(body) and "article highlights" not in body-heads)
  if has(body) {body}
  section([Conclusion],s("conclusion"),required:has(body) and "conclusion" not in body-heads and "conclusions" not in body-heads)
  section([Expert Opinion],s("expert-opinion"),required:has(body) and "expert opinion" not in body-heads)
  if drug or has(s("drug-summary")) {
    section([Drug summary box],s("drug-summary"),required:drug and has(body) and "drug summary box" not in body-heads)
  }
  if named {
    section([Acknowledgements],s("acknowledgements"))
    section([Funding],s("funding"))
    section([Author contributions],s("author-contributions"))
  }
  section([Declaration of interest],safe("competing-interests"))
  section([Ethics statement],safe("ethics"))
  section([Data availability statement],safe("data-availability"))
  section([Generative AI declaration],safe("ai-declaration"))
  refs()
  section([Tables],s("tables"))
  section([Figures],s("figures"))
  section([Figure legends],s("figure-legends"))
  if mode=="complete" {
    if has(s("appendix")) or has(s("supplementary")) {pagebreak(weak:true);supp()}
    if named and has(s("cover-letter")) {pagebreak(weak:true);section([Cover letter],s("cover-letter"))}
  } else if has(s("appendix")) or has(s("supplementary")) {
    block(width:100%,[Appendices and supplementary material are supplied as a separate file.])
  }
}
