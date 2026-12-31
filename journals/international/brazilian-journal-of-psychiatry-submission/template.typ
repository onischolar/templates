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
  let kind=g("article_type",d:"original")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:[])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  show footnote.entry:e=>context{
    if mode!="tables" and mode!="figures" and not query(<bjp-art-note>).any(m=>m.value==e.note.location()){e}
  }
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k)}
  let titlepage()={
    block(width:100%,align(center,strong(meta.title)))
    if has(g("short_title")){block(width:100%)[#strong[Running title:] #g("short_title")]}
    if named{
      for a in authors{
        block(width:100%)[#strong(a.name)
          #if a.affiliation_list.len()>0{linebreak();a.affiliation_list.map(u=>u.name).filter(has).join("; ")}
          #if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
          #if a.at("corresponding",default:false) and has(a.at("email",default:"")){linebreak();[Correspondence: #a.email]}
        ]
      }
      if has(g("correspondence_address")){block(width:100%)[#strong[Correspondence address:] #g("correspondence_address")]}
      if has(g("correspondence_phone")){block(width:100%)[#strong[Telephone:] #g("correspondence_phone")]}
      section("previous-presentation",[Previous presentation])
    }
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
  }
  let record-art(f,prompt:false)=context{
    let p=oni-parts(f)
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let item=(kind:f.kind,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},n:n,numbering:f.numbering,supplement:f.supplement)
    pdf.artifact([#metadata(item)<bjp-art>])
    if prompt{
      block(width:100%,text(style:"italic")[#item.supplement #numbering(item.numbering,item.n) — #if item.kind==table{[at the end of the manuscript.]}else if mode=="complete" or g("figures_end",d:"separate")=="included"{[the figure and its legend are at the end of the manuscript.]}else{[the figure legend is at the end of the manuscript; the original figure may be uploaded separately.]}])
    }
  }
  let collect-art(content,prompt:true)={
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>record-art(f,prompt:prompt)
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,footnotes:none,n:none,numbering:none,supplement:[Table]))<bjp-art>])
    if prompt{content}
    else{
      place(top+left,{
        show selector(text).or(heading,math.equation,raw,link):_=>[]
        show footnote:f=>context [#metadata(f.location())<bjp-art-note>]
        content
      })
    }
  }
  let print-art(kind)=context{
    for (i,item) in query(<bjp-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if mode in ("main","complete") or i>0{pagebreak(weak:true)}
      set par.line(numbering:none)
      set par(leading:15.6pt,spacing:15.6pt)
      let cap=if item.n!=none{
        block(width:100%,above:6pt,below:6pt,sticky:kind==table)[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none{item.title}]
      }
      if kind==table{
        cap
        let seq=counter("bjp-table-note-seq")
        seq.update(0)
        let symbol(n)={
          let chars=("†","‡","§","||","¶")
          chars.at(calc.rem(n - 1,5))*calc.floor((n - 1)/5+1)
        }
        {
          show footnote:f=>{
            seq.step()
            context{
              let n=seq.get().first()
              pdf.artifact([#metadata(f.location())<bjp-art-note>])
              pdf.artifact([#metadata((i:i,n:n,body:f.body))<bjp-table-note>])
              super(symbol(n))
            }
          }
          item.body
        }
        context for m in query(<bjp-table-note>).map(x=>x.value).filter(v=>v.i==i){
          block(width:100%,text(size:10pt)[#super(symbol(m.n)) #m.body])
        }
      }else{
        align(center,item.body)
        if mode in ("main","complete"){block(width:100%)[#strong[#item.supplement #numbering(item.numbering,item.n).]]}
        else{cap}
      }
      if kind==table or mode=="figures"{
        if item.translated!=none{block(item.translated)}
        if item.note!=none{block(item.note)}
      }
      item.footnotes
    }
  }

  let legends()=context{
    let items=query(<bjp-art>).map(m=>m.value).filter(x=>x.kind==image)
    if items.len()>0{
      pagebreak(weak:true)
      heading(numbering:none)[Figure legends]
      for item in items{
        block(width:100%)[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none{item.title}]
        if item.note!=none{block(item.note)}
        if item.translated!=none{block(item.translated)}
      }
    }
  }

  let supplement()={
    heading(numbering:none)[Supplementary material]
    context{
      let end=query(<bjp-supplement-end>).at(0,default:none)
      let headings=if end==none{()}else{query(selector(heading).after(here()).before(end.location())).filter(h=>h.level==1)}
      let displays=if end==none{()}else{query(selector(figure).after(here()).before(end.location())).filter(f=>f.kind in (table,image))}
      if headings.len()>0 or displays.len()>0{
        block(width:100%)[#strong[Contents]]
        for (i,h) in headings.enumerate(){block(width:100%)[#numbering("S1",i+1). #h.body]}
        for f in displays{
          if f.caption!=none{block(width:100%)[#f.supplement #numbering("S1",counter(figure.where(kind:f.kind)).at(f.location()).first()). #f.caption.body]}
        }
      }
    }
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:table):set figure(numbering:"S1")
    show figure.where(kind:image):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"S1.1",supplement:[Supplementary material])
      s("appendix")
    }
    [#metadata(none)<bjp-supplement-end>]
  }
  if mode in ("tables","figures"){
    collect-art({s("body");s("tables");s("figures")},prompt:false)
    print-art(if mode=="tables"{table}else{image})
    return
  }
  if mode=="title"{titlepage();return}
  if mode=="cover"{
    heading(numbering:none)[Cover letter]
    titlepage()
    if named{s("cover-letter")}
    return
  }
  if mode=="supplement"{supplement();refs();return}
  titlepage()
  if has(s("abstract")) or meta.keywords_list.len()>0 or has(s("clinical-trial-registration")){
    pagebreak(weak:true)
    if kind in ("letter","editorial"){
      if (has(s("abstract")) or meta.keywords_list.len()>0) and mode!="complete"{
        block(width:100%,text(style:"italic")[This article type does not accept an abstract or keywords. They are retained in the Complete proof export.])
      }else{
        section("abstract",[Abstract])
        if meta.keywords_list.len()>0{block(width:100%)[#strong[Keywords:] #meta.keywords_list.join("; ")]}
      }
      section("clinical-trial-registration",[Clinical trial registration])
    }else{
      section("abstract",[Abstract])
      if meta.keywords_list.len()>0{block(width:100%)[#strong[Keywords:] #meta.keywords_list.join("; ")]}
      section("clinical-trial-registration",[Clinical trial registration])
    }
    pagebreak(weak:true)
  }
  context{
    if query(<bjp-art>).any(m=>m.value.kind==table and m.value.n==none){
      block(width:100%,text(style:"italic")[Uncaptioned tables are at the end of this manuscript.])
    }
  }
  collect-art({
    {
      show heading:h=>{
        h
        if lower(number-text(h.body)) in ("methods","material and methods","materials and methods"){
          if named{s("ethics")}else{s("anonymous-ethics")}
        }
      }
      s("body")
    }
    s("tables");s("figures")
  })
  context{
    if not query(heading).any(h=>lower(number-text(h.body)) in ("methods","material and methods","materials and methods")){
      section(if named{"ethics"}else{"anonymous-ethics"},[Ethics approval])
    }
  }
  if named{section("acknowledgements",[Acknowledgments]);section("funding",[Funding])}
  if has(s("body")) or has(s("competing-interests")) or has(s("anonymous-competing-interests")){
    heading(numbering:none)[Disclosure]
    let value=if named{s("competing-interests")}else{s("anonymous-competing-interests")}
    if has(value){value}else{[Disclosure statement not provided.]}
  }
  if has(s("body")) or has(s("data-availability")) or has(s("anonymous-data-availability")){
    heading(numbering:none)[Data availability]
    let data=if named{s("data-availability")}else{s("anonymous-data-availability")}
    if has(data){data}else{[Statement not provided.]}
  }
  if named{
    if has(s("body")) or has(s("author-contributions")){
      heading(numbering:none)[Author contributions]
      if has(s("author-contributions")){s("author-contributions")}else{[Statement not provided.]}
    }
  }else{section("anonymous-author-contributions",[Author contributions])}
  section("ai-use",[Use of artificial intelligence])
  if has(s("appendix")) or has(s("supplementary")){
    if mode=="complete"{supplement()}
    else{block(width:100%,text(style:"italic")[Supplementary material and appendices are in the Supplementary material export.])}
  }
  if mode=="complete" and named{section("cover-letter",[Cover letter])}
  else if named and has(s("cover-letter")){block(width:100%,text(style:"italic")[Cover letter is in the separate Cover letter export.])}
  refs()
  legends()
  print-art(table)
  if mode=="complete" or g("figures_end",d:"separate")=="included"{print-art(image)}
}
