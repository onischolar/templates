#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    if p.kind!=table{
      if p.above{p.captions;v(4pt);p.body}else{p.body;v(4pt);p.captions}
      if p.note!=none{block(width:100%,above:4pt,align(left,text(size:10pt,p.note)))}
      p.footnotes
    }
    else{
      p.words
      p.captions
      v(4pt)
      context{
        let key=here()
        let seq=counter("babt-table-note-seq")
        seq.update(0)
        {
          show footnote:f=>{
            seq.step()
            context{
              let n=seq.get().first()
              pdf.artifact([#metadata(f.location())<babt-note-suppress>])
              pdf.artifact([#metadata((key:key,n:n,body:f.body))<babt-table-note>])
              super(str(n))
            }
          }
          p.body
        }
        context for m in query(<babt-table-note>).map(x=>x.value).filter(v=>v.key==key){
          block(width:100%,above:3pt,align(left,text(size:10pt)[#super(str(m.n)) #m.body]))
        }
      }
      if p.note!=none{block(width:100%,above:4pt,align(left,text(size:10pt,p.note)))}
      p.footnotes
    }
  })
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let kind=g("article_type",d:"article")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:12.7mm,header:context{
    if counter(page).get().first()>1{align(right,text(size:8pt,counter(page).display("1")))}
  })
  set text(font:("Arial",)+latin-sans,lang:"en",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.65pt,spacing:1.65pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular")
  set math.equation(numbering:"(1)")
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set figure(gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(sticky:true,width:100%)
  show figure.caption:set align(left)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt)
  set footnote.entry(separator:[])
  show footnote.entry:e=>context{
    if not query(<babt-note-suppress>).any(m=>m.value==e.note.location()){e}
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  let section(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let statement(k,l)={
    block(width:100%,above:12pt)[#text(size:10pt)[#strong(l) #if has(s(k)){s(k)}else{[Statement not provided.]}]]
  }
  let author-info()=if named{
    let units=authors.map(a=>a.affiliation_list.map(u=>u.name).filter(has)).flatten().dedup()
    for a in authors{
      block(width:100%)[#strong(a.name)
        #for u in a.affiliation_list.map(u=>u.name).filter(has){super(str(units.position(x=>x==u)+1))}
        #if a.at("corresponding",default:false){super("*")}
      ]
      if has(a.at("orcid",default:"")){block(width:100%,below:12pt,text(size:10pt,a.orcid))}
    }
    for (i,u) in units.enumerate(){block(width:100%,text(size:10pt)[#super(str(i+1)) #u])}
    for a in authors.filter(a=>a.at("corresponding",default:false)){
      if has(a.at("email",default:"")) or has(g("correspondence_phone")){
        block(width:100%,text(size:10pt)[#strong[Correspondence:] #a.at("email",default:"") #if has(g("correspondence_phone")){[; Tel.: #g("correspondence_phone")]}])
      }
    }
  }
  let supplementary()={
    heading(numbering:none)[Supplementary material]
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    show figure.where(kind:table):set figure(numbering:"S1")
    show figure.where(kind:image):set figure(numbering:"S1")
    s("supplementary")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
    }
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:21.25pt)
  }
  let cover()={
    set page(margin:2cm,header:none)
    set par(leading:8pt,spacing:8pt,first-line-indent:0pt)
    if has(g("cover_date")){block(width:100%,g("cover_date"))}
    block(width:100%,strong([Dear Editor-in-Chief of Brazilian Archives of Biology and Technology]))
    block(width:100%,par(justify: false, first-line-indent: 0pt, strong(meta.title)))
    if named{
      block(width:100%,authors.map(a=>a.name).join(", "))
      section("cover-letter",[Submission letter])
      statement("author-contributions",[Author contributions:])
      statement("ethics",[Ethics statement:])
      statement("competing-interests",[Conflicts of interest:])
      section("permissions",[Image permissions])
      section("data-availability",[Supplementary material and data])
    }
  }
  if mode=="cover"{cover();return}
  if mode=="supplement"{supplementary();refs();return}
  block(width:100%,text(style:"italic",if kind=="review"{[Review]}else{[Article]}))
  block(width:100%,below:12pt,par(justify: false, first-line-indent: 0pt, text(size:20pt,weight:"bold",hyphenate:false,meta.title)))
  author-info()
  if has(s("highlights")) or has(s("body")){
    heading(numbering:none)[Highlights]
    if has(s("highlights")){s("highlights")}else{[Highlights not provided.]}
  }
  if has(s("abstract")){block(width:100%,above:12pt)[#strong[Abstract:] #s("abstract")]}
  if meta.keywords_list.len()>0{block(width:100%)[#strong[Keywords:] #meta.keywords_list.join("; ")]}
  if has(s("graphical-abstract")){
    heading(numbering:none)[Graphical abstract]
    {
      show figure.where(kind:image):set figure(numbering:none)
      show figure.where(kind:table):set figure(numbering:none)
      s("graphical-abstract")
    }
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
  }
  {
    set par(first-line-indent:(amount:21.25pt,all:true))
    show heading:h=>{
      h
      if lower(number-text(h.body)) in ("methods","material and methods","materials and methods"){
        if named{s("ethics")}else{s("anonymous-ethics")}
      }
    }
    s("body")
  }
  s("tables");s("figures")
  context{
    if not query(heading).any(h=>lower(number-text(h.body)) in ("methods","material and methods","materials and methods")){
      section(if named{"ethics"}else{"anonymous-ethics"},[Ethics approval])
    }
  }
  section("patents",[Patents])
  if named{
    if has(s("body")) or has(s("author-contributions")){statement("author-contributions",[Author contributions:])}
    if has(s("body")) or has(s("funding")){statement("funding",[Funding:])}
    if has(s("acknowledgements")){statement("acknowledgements",[Acknowledgments:])}
  }else{
    section("anonymous-author-contributions",[Author contributions])
  }
  if has(s("body")) or has(s("competing-interests")) or has(s("anonymous-competing-interests")){
    statement(if named{"competing-interests"}else{"anonymous-competing-interests"},[Conflicts of interest:])
  }
  if has(s("body")) or has(s("data-availability")) or has(s("anonymous-data-availability")){
    statement(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability statement:])
  }
  section("ai-use",[Use of artificial intelligence])
  if named{section("responsibility",[Declaration of responsibility and license]);section("permissions",[Permissions])}
  if has(s("appendix")) or has(s("supplementary")){
    if mode=="complete"{supplementary()}
    else{block(width:100%,text(style:"italic")[Appendix and supporting files are in the Supplementary material export.] )}
  }
  if named and has(s("cover-letter")){
    if mode=="complete"{section("cover-letter",[Cover letter])}
    else{block(width:100%,text(style:"italic")[The cover letter is in the Cover letter export.] )}
  }
  refs()
}
