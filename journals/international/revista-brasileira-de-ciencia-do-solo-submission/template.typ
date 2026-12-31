#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:2.54cm)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:10pt,below:8.7pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set math.equation(numbering:n=>[Eq. #n])
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  set footnote.entry(separator:[])
  show footnote.entry:e=>context {
    if mode!="tables" and not query(<rbcs-art-note>).any(m=>m.value==e.note.location()) {e}
  }
  let sect(k,label)=if has(s(k)){heading(numbering:none,label);s(k)}
  let title-page()={
    block(width:100%,strong(meta.title))
    if named{
      let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      let all=authors.map(units).flatten().dedup()
      block(width:100%)[
        #for (i,a) in authors.enumerate(){
          if i>0{[; ]}
          a.name
          let us=units(a)
          if us.len()>0{super("(" + us.map(u=>str(all.position(x=>x==u)+1)).join(",") + ")")}
          if a.at("corresponding",default:false){text("*")}
        }
      ]
      for (i,u) in all.enumerate(){block(width:100%)[#super("(" + str(i+1) + ")") #u]}
      for a in authors {
        if has(a.at("orcid",default:"")){block(width:100%)[#a.name — ORCID: #a.orcid]}
      }
      if has(g("corresponding_author")){block(width:100%)[#strong[Corresponding author:] #g("corresponding_author")]}
      sect("funding",[Funding])
      sect("acknowledgements",[Acknowledgements])
      sect("author-contributions",[Author contributions (CRediT)])
    }
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)
  }
  let supplement()={
    heading(numbering:none)[Supplementary data]
    s("supplementary")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
    }
  }
  let record-art(f,prompt:false)=context {
    let p=oni-parts(f)
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let item=(kind:f.kind,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},n:n,numbering:f.numbering,supplement:f.supplement)
    pdf.artifact([#metadata(item)<rbcs-art>])
    if prompt and item.kind==table{
      block(width:100%,text(style:"italic")[#item.supplement #numbering(item.numbering,item.n) — included in the separate Tables export.])
    }
  }
  let collect-art(prompt)={
    show selector(figure.where(kind:table)).or(figure.where(kind:image)): f=>record-art(f,prompt:prompt)
    show table:t=>{
      pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,footnotes:none,n:none,numbering:none,supplement:[Table]))<rbcs-art>])
    }
    if prompt {s("body")}
    else{
      place(top+left,{
        show selector(text).or(heading,math.equation,raw,link):_=>[]
        show footnote:f=>context [#metadata(f.location())<rbcs-art-note>]
        s("body")
      })
    }
    if prompt {s("tables");s("figures")}
    else{
      place(top+left,{
        show selector(text).or(heading,math.equation,raw,link):_=>[]
        show footnote:f=>context [#metadata(f.location())<rbcs-art-note>]
        s("tables");s("figures")
      })
    }
  }
  let print-art(kind)=context {
    let items=query(<rbcs-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,item) in items.enumerate(){
      if mode!="tables" or i>0{pagebreak(weak:true)}
      let cap=if item.n!=none{
        block(width:100%,above:6pt,below:6pt,sticky:kind==table)[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none{item.title}]
      }
      if kind==table{
        cap
        {
          show footnote:f=>context {
            let n=counter(footnote).at(f.location()).first()
            pdf.artifact([#metadata(f.location())<rbcs-art-note>])
            pdf.artifact([#metadata((i:i,n:n,body:f.body))<rbcs-table-note>])
            super("(" + str(n) + ")")
          }
          item.body
        }
        context for m in query(<rbcs-table-note>).map(x=>x.value).filter(v=>v.i==i){
          block(width:100%,text(size:10pt)[#super("(" + str(m.n) + ")") #m.body])
        }
      }else{align(center,item.body);cap}
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(item.note)}
      item.footnotes
    }
  }
  if mode=="title"{title-page();return}
  if mode=="cover"{
    heading(numbering:none)[Cover letter]
    block(width:100%,strong(meta.title))
    if named{s("cover-letter");sect("competing-interests",[Competing interests])}
    return
  }
  if mode=="tables"{collect-art(false);print-art(table);return}
  if mode=="supplement"{supplement();refs();return}
  if mode=="complete"{title-page();if has(s("body")){pagebreak(weak:true)}}
  block(width:100%,strong(meta.title))
  if mode=="main" and named and (authors.len()>0 or ("funding","acknowledgements","author-contributions").any(k=>has(s(k)))){
    block(width:100%,text(style:"italic")[Author details, funding, acknowledgements, and CRediT contributions are included in the separate Title page export.])
  }
  sect("highlights",[Highlights])
  sect("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%)[#strong[Keywords:] #meta.keywords_list.join("; ")]}
  collect-art(true)
  if mode=="main" {
    context {if query(<rbcs-art>).any(m=>m.value.kind==table and m.value.n==none){
      block(width:100%,text(style:"italic")[Uncaptioned tables are included in the separate Tables export.])
    }}
  }
  if named{sect("data-availability",[Availability of research data]);sect("competing-interests",[Competing interests])}
  else{sect("anonymous-data-availability",[Availability of research data]);sect("anonymous-competing-interests",[Competing interests])}
  sect("ai-use",[Use of artificial intelligence])
  if has(s("appendix")) or has(s("supplementary")){
    if mode=="complete"{supplement()}
    else{
      heading(numbering:none)[Supplementary data]
      if has(g("supplement_doi")){[Supplementary data to this article can be found online at #link(g("supplement_doi")).]}
      else{[The supplementary material, including appendices, is in the separate Supplementary material export.]}
    }
  }
  if mode=="complete" and named{sect("cover-letter",[Cover letter])}
  else if named and has(s("cover-letter")){block(width:100%,text(style:"italic")[The cover letter is included in its separate export.])}
  refs()
  print-art(image)
  if mode=="complete"{print-art(table)}
}
