#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left)
  show: oni-figures
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let part = m("document_part", default: "Blinded main document")
  let title-file = part == "Full title page"
  let supplement-file = part == "Supplement"
  let revised = m("submission_stage", default: "Initial") == "Revised"
  let named=title-file and not m("is_blind",default:false)
  let authors=if named{m("authors",default:())}else{()}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let article=m("article_type",default:"Original Article")
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:m("paper_size",default:"a4"),margin:30mm,numbering:none)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:20pt,all:true),justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:n=>{
    let signs=("*","†","‡","§","||","¶")
    signs.at(calc.rem(n - 1,signs.len()))*calc.ceil(n / signs.len())
  })
  // A deferred figure keeps its original counter and reference target. The actual
  // image or table is rendered only at its required position after references.
  let display-target(kind, n) = label("kjr-display-" + (if kind == table { "table" } else { "image" }) + "-" + str(n))
  let source-number(f) = counter(figure.where(kind: f.kind)).at(f.location()).first()
  let stash(f) = context {
    let p = oni-parts(f)
    // Ordinary native figures have no parts metadata, but still retain their body and caption.
    let n = source-number(f)
    let item = (
      origin: f.location(),
      kind: f.kind,
      n: n,
      body: if p == none { f.body } else { p.body },
      title: if p == none { if f.caption == none { none } else { f.caption.body } } else { p.title },
      translated: if p == none { none } else { p.translated },
      note: if p == none { none } else { p.note },
    )
    [#metadata(item)<kjr-deferred>]
  }
  show ref: r => context {
    let f = r.element
    if f != none and f.func() == figure and f.kind in (image, table) and query(<kjr-deferred>).any(x => x.value.origin == f.location()) {
      let n = source-number(f)
      let prefix = if r.supplement == auto { f.supplement } else { r.supplement }
      link(display-target(f.kind, n), [#if prefix != none { [#prefix ] }#numbering(f.numbering, n)])
    } else { r }
  }
  let anchor(item) = [#metadata(none)#display-target(item.kind, item.n)]
  let legend(item) = {
    if item.title != none {
      block(width: 100%, sticky: true, [Fig. #item.n. #item.title])
    }
    if item.translated != none { block(width: 100%, sticky: true, item.translated) }
    if item.note != none { block(width: 100%, sticky: true, item.note) }
  }
  let image-content(item) = {
    if not revised { align(center, item.body) }
    else { [Source artwork is not included in the revised main document. Submit the figure file separately; choose Submission stage → Initial to view the figure with its legend.] }
  }
  let tail-tables() = context {
    let tables = query(<kjr-deferred>).map(x => x.value).filter(x => x.kind == table)
    for item in tables {
      pagebreak(weak: true)
      set par(first-line-indent: 0pt)
      anchor(item)
      // Retain the real table semantics; no surrounding unbreakable block.
      show figure.where(kind: table): set block(breakable: true)
      figure(item.body, kind: table, supplement: [Table], caption: item.title, numbering: _ => str(item.n), placement: none)
      if item.translated != none { item.translated }
      if item.note != none { item.note }
    }
  }
  let paragraphs(x) = {
    if x == none { return () }
    let nodes = if x.has("children") { x.children } else { (x,) }
    let parts = ()
    let current = []
    for n in nodes {
      if n.func() == parbreak().func() {
        if has(current) { parts.push(current) }
        current = []
      } else {
        current += n
      }
    }
    if has(current) { parts.push(current) }
    parts
  }
  let tail-figures() = context {
    let images = query(<kjr-deferred>).map(x => x.value).filter(x => x.kind == image)
    let manual = s("figure-legends")
    if images.len() > 0 or has(manual) {
      pagebreak(weak: true)
      heading(numbering: none, [Figure Legends])
      set par(first-line-indent: 0pt)
      let entries = paragraphs(manual)
      if has(manual) and entries.len() != images.len() {
        manual
        for item in images {
          anchor(item)
          image-content(item)
        }
      } else {
        for (i, item) in images.enumerate() {
          anchor(item)
          if has(manual) { block(width: 100%, sticky: true, entries.at(i)) }
          else { legend(item) }
          image-content(item)
        }
      }
    }
  }
  let refs(header: true) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      if header { pagebreak(weak: true); heading(numbering: none, [References]) }
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { s("bib_manual") }
    }
  }
  if title-file{
    set par(first-line-indent:0pt,leading:3.6pt,spacing:12pt)
    if has(m("title")){
      block(width:100%,below:27.6pt,align(center,{set par(leading:15.6pt);strong(m("title"))}))
    }
    if named and has(m("running_head")){
      block(width:100%,below:27.6pt,align(center,[#strong([Running head:]) #m("running_head")]))
    }
    if authors.len()>0{
      block(width:100%,authors.enumerate().map(((i,a))=>{
        let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
        [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}]
      }).join([, ]))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1))#u])}
    }
    if named{
      if has(s("equal-contribution")){s("equal-contribution")}
      let os=authors.filter(a=>has(a.at("orcid",default:"")))
      if os.len()>0 or has(s("orcid-ids")){
        block(above:12pt,sticky:true,strong([ORCID:]))
        for a in os{block(above:0pt,below:0pt,[#a.at("name",default:""): #a.orcid])}
        if has(s("orcid-ids")){s("orcid-ids")}
      }
      if contacts.len()>0 or has(m("correspondence_address")) or has(m("correspondence_phone")) or has(m("correspondence_fax")){
        block(above:12pt,sticky:true,strong([Corresponding Author:]))
        for a in contacts{
          block(above:0pt,below:0pt,[#a.at("name",default:"")#if has(m("correspondence_degree")){[, #m("correspondence_degree")]}])
        }
        if has(m("correspondence_address")){block(above:0pt,below:0pt,m("correspondence_address"))}
        if has(m("correspondence_phone")){block(above:0pt,below:0pt,[Tel: #m("correspondence_phone")])}
        if has(m("correspondence_fax")){block(above:0pt,below:0pt,[Fax: #m("correspondence_fax")])}
        for a in contacts{if has(a.at("email",default:"")){block(above:0pt,below:0pt,[E-mail: #a.email])}}
      }
      if has(s("author-contributions")){block(above:12pt,sticky:true,strong([Author contribution:]));s("author-contributions")}
    }
    if has(m("title")) or authors.len()>0{block(above:12pt,[#strong([Type of Manuscript:]) #article])}
    if has(m("abstract_word_count")){block([#strong([Word count (abstract):]) #m("abstract_word_count")])}
    if has(m("main_word_count")){block([#strong([Word count (main text):]) #m("main_word_count")])}
    if named{
      for (k,label) in (("acknowledgements","Acknowledgments"),("funding","Funding"),("conflict-of-interest","Conflicts of interest statement"),("data-availability","Data availability statement")){
        if has(s(k)){block(sticky:true,strong(label+":"));s(k)}
      }
    }
  } else if supplement-file {
    // Supplemental material uses an independent document, and its own references.
    heading(numbering: none, [Supplement])
    if has(m("title")) { block(width: 100%, below: 15.6pt, strong(m("title"))) }
    show figure.where(kind: image): set figure(supplement: [Supplementary Fig.], numbering: "1")
    show figure.where(kind: table): set figure(supplement: [Supplementary Table], numbering: "1")
    let supplied = has(s("supplementary")) or has(s("appendix"))
    if supplied {
      if has(s("supplementary")) { s("supplementary") }
      if has(s("appendix")) {
        heading(numbering: none, [Appendix])
        s("appendix")
      }
    } else {
      if has(s("body")) { s("body") }
      if has(s("tables")) { s("tables") }
      if has(s("figures")) { s("figures") }
    }
    if has(s("supplementary-references")) {
      heading(numbering: none, [References])
      s("supplementary-references")
    }
    refs(header: not has(s("supplementary-references")))
  } else {
    if has(m("title")){
      block(width:100%,align(center,{set par(first-line-indent:0pt);strong(m("title"))}))
      block(width:100%,align(center,article))
    }
    let aks=("abstract-objective","abstract-materials-methods","abstract-results","abstract-conclusion")
    let als=("Objective","Materials and Methods","Results","Conclusion")
    let abs=has(s("abstract")) or aks.any(k=>has(s(k)))
    let kw=m("keywords_list",default:())
    if abs or kw.len()>0{
      if has(m("title")){pagebreak(weak:true)}
      if abs{
        heading(numbering:none,[Abstract])
        if has(s("abstract")){s("abstract")}
        for (i,k) in aks.enumerate(){if has(s(k)){block([#strong(als.at(i)+":") #s(k)])}}
      }
      if kw.len()>0{block([#strong([Keywords:]) #kw.join("; ")])}
    }
    if has(s("body")) {
      if has(m("title")) or abs or kw.len() > 0 { pagebreak(weak: true) }
      {
        show figure.where(kind: image): set figure(alt: "The figure legend is presented after the references.")
        show figure.where(kind: image): stash
        show figure.where(kind: table): set figure(alt: "The table is presented after the references.")
        show figure.where(kind: table): stash
        s("body")
      }
    }
    if has(s("supplementary")) or has(s("appendix")) {
      heading(numbering:none,[Supplementary material])
      [Appendices and supplementary material are not included in this main document. Choose Document part → Supplement to export them separately. For independent automatic references, create a new Supplement manuscript.]
    }
    refs()
    // Figure/table slots use the same collection and numbering as inline figures.
    {
      show figure.where(kind: image): set figure(alt: "The figure legend is presented after the references.")
      show figure.where(kind: image): stash
      show figure.where(kind: table): set figure(alt: "The table is presented after the references.")
      show figure.where(kind: table): stash
      if has(s("tables")) { s("tables") }
      if has(s("figures")) { s("figures") }
    }
    tail-tables()
    tail-figures()
  }
}
