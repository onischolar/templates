#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let mode=meta.at("export_part",default:"manuscript")
  let book=meta.at("article_type",default:"research")=="book-review"
  let blind=meta.at("is_blind",default:false)
  let names=meta.authors.map(a=>a.name)
  set document(title:meta.title,author:if blind {()}else{names})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:21.6pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#h(0.5in)*#it.body.*#h(.3em)]
  show heading.where(level:5):it=>[#h(0.5in)*_#it.body._*#h(.3em)]
  set table(align:left+top,inset:4pt)
  let table-note(n)={
    let notes=query(footnote.entry).map(it=>it.note)
    let own=notes.position(it=>it.numbering==table-note and counter(footnote).at(it.location()).first()==n)
    let k=if own==none{n}else{notes.slice(0,own+1).filter(it=>it.numbering==table-note).len()}
    numbering("a",k)
  }
  let main-note(n)={
    let notes=query(footnote.entry).map(it=>it.note)
    let own=notes.position(it=>it.numbering==main-note and counter(footnote).at(it.location()).first()==n)
    let k=if own==none{n}else{notes.slice(0,own+1).filter(it=>it.numbering==main-note).len()}
    numbering("1",k)
  }
  set footnote(numbering:main-note)
  show table:set footnote(numbering:table-note)
  show table:set text(size:9pt)
  show table:set par(leading:3pt,spacing:3pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.number!=none or p.title!=none{
      block(width:100%,sticky:true,above:12pt,below:6pt,{
        set text(size:12pt,style:"normal")
        set align(left)
        set par(leading:15.6pt,spacing:0pt,first-line-indent:0pt)
        if p.number!=none{strong(p.number)}
        if p.title!=none{if p.number!=none{linebreak()};emph(p.title)}
        if p.translated!=none{linebreak();emph(p.translated)}
      })
    }
    p.body
    if p.note!=none{block(width:100%,above:6pt,p.note)}
    p.footnotes
  })
  let field(key,title)={
    let v=meta.at(key,default:"")
    if has(v) { parbreak(); strong(title); parbreak(); v; parbreak() }
  }
  let slot(key,title)={
    if has(s(key)){heading(level:1,title);s(key)}
  }
  let conflicts()={
    if has(s("competing-interests")){slot("competing-interests","Conflict of interest")}
    else if meta.at("conflict_status",default:"not-specified")=="none"{
      heading(level:1,[Conflict of interest]); [The authors declare no conflicts of interest.]
    }
  }
  let title-page()={
    align(center,strong(meta.title))
    if not blind{
      for a in meta.authors {
        parbreak()
        strong(a.name)
        if has(a.at("affiliation",default:"")){linebreak();a.affiliation}
        if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
        if has(a.at("email",default:"")){linebreak();a.email}
        if a.at("corresponding",default:false){linebreak();[Corresponding author]}
      }
      field("correspondence_address","Correspondence address")
      field("phone","Telephone")
    }
    field("submission_date","Submission date")
    if not blind{
      slot("ethics-statement","Ethical considerations")
      slot("funding","Funding sources")
      slot("acknowledgements","Acknowledgement")
      conflicts()
      slot("author-biographies","About the author(s)")
      slot("author-contributions","Author contributions")
      slot("ai-declaration","Declaration of Generative AI and AI-assisted technologies in the writing process")
    }
  }
  if mode=="title-page" {title-page()}
  else {
    if mode=="complete" {title-page(); pagebreak()}
    align(center,strong(meta.title))
    if not blind and mode=="manuscript" and names.len()>0{
      align(center,names.join(", "))
    }
    if book {
      if has(meta.at("reviewed_book",default:"")){meta.reviewed_book;parbreak()}
    }
    if has(s("abstract")) {
      block(sticky:true,above:21.6pt,below:15.6pt,strong[Abstract])
      s("abstract")
    }
    if meta.keywords_list.len()>0 {
      parbreak()
      [*Keywords:* #meta.keywords_list.join(", ")]
    }
    if not book and (has(s("abstract")) or meta.keywords_list.len()>0) and has(s("body")) {pagebreak()}
    if has(s("introduction")) {heading(level:1,[Introduction]); s("introduction")}
    oni-run-in-headings(s("body"))
    slot("conclusion","Conclusion")
    slot("data-availability","Data availability")
    if mode=="manuscript" and not blind {
      slot("ethics-statement","Ethical considerations")
      slot("funding","Funding sources")
      slot("acknowledgements","Acknowledgement")
      conflicts()
      slot("author-biographies","About the author(s)")
      slot("author-contributions","Author contributions")
      slot("ai-declaration","Declaration of Generative AI and AI-assisted technologies in the writing process")
    }
    if has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{
      heading(level:1,[References])
      s("bib_manual")
      oni-bib-default(entries:slots.at("bib_entries",default:()),mode:"hanging")
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())])
      show heading.where(level:1):it=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }
      let num(n)=[#numbering("A",calc.max(counter(heading).get().first(),1)).#n]
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>[(#num(n))])
      s("appendix")
    }
  }
}
