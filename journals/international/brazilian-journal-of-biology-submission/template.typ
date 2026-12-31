#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(v) = v not in (none, "", [], [ ], ())
  let s(k) = slots.at(k, default: none)
  let g(k,d:"") = meta.at(k, default:d)
  let mode = g("document_part",d:"main")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  set document(title: meta.title, author: authors.map(a=>a.name), keywords: meta.keywords_list)
  set page(paper:"a4",margin:2.54cm,header:context {
    if counter(page).get().first()>1 and has(g("short_title")) and mode in ("main","complete") {
      align(center,text(size:10pt,g("short_title")))
    }
  })
  set text(font:("Times New Roman",)+latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  set footnote.entry(separator:[])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  show footnote.entry:e=>context {
    if not query(<bjb-art-note>).any(m=>m.value==e.note.location()) {e}
  }
  let sect(k,label)=if has(s(k)) { heading(numbering:none,label);s(k) }
  let byline()=if named {
    for a in authors {
      block(width:100%,align(center)[
        #strong(a.name)
        #if a.affiliation_list.len()>0 {linebreak();a.affiliation_list.map(u=>u.name).filter(has).join("; ")}
        #if has(a.at("orcid",default:"")) {linebreak();[ORCID: #a.orcid]}
        #if has(a.at("email",default:"")) {linebreak();a.email}
      ])
    }
  }
  let disclosures()={
    heading(numbering:none)[Data Availability Statement]
    let data=if named {s("data-availability")}else{s("anonymous-data-availability")}
    if has(data) {data}else{[No data availability statement provided.]}
    sect("ethics",[Ethics approval])
    heading(numbering:none)[Conflict of Interest]
    let conflict=if named{s("competing-interests")}else{s("anonymous-competing-interests")}
    if has(conflict){conflict}else{[No conflict of interest statement provided.]}
    sect("ai-use",[Use of artificial intelligence])
  }
  let refs()=if has(s("bibliography")) {
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
  }
  let record-art(f)=context {
    let p=oni-parts(f)
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let item=(kind:f.kind,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},n:n,numbering:f.numbering,supplement:f.supplement)
    pdf.artifact([#metadata(item)<bjb-art>])
    block(width:100%,text(style:"italic")[Insert #item.supplement #numbering(item.numbering,item.n) here.])
  }
  let collect-art(body)={
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):record-art
    show table:t=>{
      pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,footnotes:none,n:none,numbering:none,supplement:[Table]))<bjb-art>])
    }
    body
  }
  let print-art()=context {
    let items=query(<bjb-art>).map(m=>m.value)
    for kind in (table,image) {
      for (i,item) in items.filter(x=>x.kind==kind).enumerate() {
        pagebreak(weak:true)
        let cap=if item.n!=none {
          block(width:100%,above:6pt,below:6pt,sticky:kind==table)[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none{item.title}]
        }
        if kind==table {
          cap
          {
            show footnote:f=>context {
              let n=counter(footnote).at(f.location()).first()
              pdf.artifact([#metadata(f.location())<bjb-art-note>])
              pdf.artifact([#metadata((i:i,n:n,body:f.body))<bjb-table-note>])
              super(str(n))
            }
            item.body
          }
          context for m in query(<bjb-table-note>).map(x=>x.value).filter(v=>v.i==i){
            block(width:100%,text(size:10pt)[#super(str(m.n)) #m.body])
          }
        } else {align(center,item.body);cap}
        if item.translated!=none{block(item.translated)}
        if item.note!=none{block(item.note)}
        item.footnotes
      }
    }
  }
  if mode=="cover" or mode=="declarations" {
    heading(numbering:none,if mode=="cover"{[Cover letter]}else{[Declarations]})
    block(width:100%,strong(meta.title))
    byline()
    if mode=="cover" {
      if named {s("cover-letter");sect("author-contributions",[Author contributions])}
    }else{disclosures()}
    return
  }
  block(width:100%,align(center,strong(meta.title)))
  byline()
  context {
    let n=query(<bjb-art>).filter(x=>x.value.kind==image).len()
    if n>0 {block(width:100%)[Number of figures: #n]}
  }
  if meta.keywords_list.len()>0{block(width:100%)[#strong[Keywords:] #meta.keywords_list.join("; ")]}
  if has(g("keywords_pt")){block(width:100%,text(lang:"pt")[#strong[Palavras-chave:] #g("keywords_pt")])}
  if has(g("short_title")){block(width:100%)[#strong[Running title:] #g("short_title")]}
  if named and has(g("corresponding_author")){
    v(1fr)
    block(width:100%,breakable:false)[#strong[Corresponding author:] #g("corresponding_author")]
  }
  if ("abstract","abstract-pt","body","bibliography","appendix","tables","figures").any(k=>has(s(k))) {pagebreak(weak:true)}
  if has(s("abstract")) {s("abstract");parbreak()}
  if has(g("title_pt")){block(width:100%,text(lang:"pt",weight:"bold",g("title_pt")))}
  if has(s("abstract-pt")){block(width:100%,text(lang:"pt")[#strong[Resumo.] #s("abstract-pt")])}
  collect-art({
    s("body")
    if has(s("appendix")) {
      counter(heading).update(0)
      {
        set heading(numbering:"A.1",supplement:[Appendix])
        s("appendix")
      }
    }
    s("tables");s("figures")
  })
  context {
    if query(<bjb-art>).any(m=>m.value.kind==table and m.value.n==none){
      block(width:100%,text(style:"italic")[Uncaptioned tables are included with the tables at the end of the manuscript.])
    }
  }
  if named {
    sect("acknowledgements",[Acknowledgments])
    sect("funding",[Funding])
    sect("author-contributions",[Author contributions])
  }
  if has(s("body")) or has(s("bibliography")) or ("data-availability","anonymous-data-availability","ethics","competing-interests","anonymous-competing-interests","ai-use").any(k=>has(s(k))) {disclosures()}
  if named and has(s("cover-letter")) {
    if mode=="complete"{sect("cover-letter",[Cover letter])}
    else{block(width:100%,text(style:"italic")[The cover letter is in its separate Cover letter export.])}
  }
  if has(s("bibliography")){pagebreak(weak:true);refs()}
  print-art()
}
