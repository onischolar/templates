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
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+center,header:if has(g("short_title")){align(right,text(size:10pt,g("short_title")))})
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
    if mode!="tables" and mode!="figures" and not query(<abo-art-note>).any(m=>m.value==e.note.location()){e}
  }
  let section(k,label,new-page:true)=if has(s(k)){
    if new-page{pagebreak(weak:true)}
    heading(numbering:none,label)
    s(k)
  }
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
      section("funding",[Financial support],new-page:false)
      section("ethics",[Ethics approval],new-page:false)
      heading(numbering:none)[Conflicts of interest]
      if has(s("competing-interests")){s("competing-interests")}else{[Statement not provided.]}
      section("clinical-trial-registration",[Clinical trial registration],new-page:false)
    }else{section("anonymous-competing-interests",[Conflicts of interest],new-page:false)}
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
  }
  let record-art(f,prompt:false)=context{
    let p=oni-parts(f)
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let item=(kind:f.kind,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},n:n,numbering:f.numbering,supplement:f.supplement)
    pdf.artifact([#metadata(item)<abo-art>])
    if prompt{
      block(width:100%,text(style:"italic")[#item.supplement #numbering(item.numbering,item.n) — #if item.kind==table{[in the separate Tables export.]}else{[the figure is submitted separately; its legend is at the end of the main manuscript.]}])
    }
  }
  let collect-art(content,prompt:true)={
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>record-art(f,prompt:prompt)
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,footnotes:none,n:none,numbering:none,supplement:[Table]))<abo-art>])
    if prompt{content}
    else{
      place(top+left,{
        show selector(text).or(heading,math.equation,raw,link):_=>[]
        show footnote:f=>context [#metadata(f.location())<abo-art-note>]
        content
      })
    }
  }
  let print-art(kind)=context{
    for (i,item) in query(<abo-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if mode=="complete" or i>0{pagebreak(weak:true)}
      set par.line(numbering:none)
      set par(leading:15.6pt,spacing:15.6pt)
      let cap=if item.n!=none{
        block(width:100%,above:6pt,below:6pt,sticky:kind==table)[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none{item.title}]
      }
      if kind==table{
        cap
        {
          show footnote:f=>context{
            let n=counter(footnote).at(f.location()).first()
            pdf.artifact([#metadata(f.location())<abo-art-note>])
            pdf.artifact([#metadata((i:i,n:n,body:f.body))<abo-table-note>])
            super(str(n))
          }
          item.body
        }
        context for m in query(<abo-table-note>).map(x=>x.value).filter(v=>v.i==i){
          block(width:100%,text(size:10pt)[#super(str(m.n)) #m.body])
        }
      }else{align(center,item.body);cap}
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(item.note)}
      item.footnotes
    }
  }

  let legends()=context{
    let items=query(<abo-art>).map(m=>m.value).filter(x=>x.kind==image)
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
    section("supplementary",[Supplementary material],new-page:false)
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
    }
  }
  if mode in ("tables","figures"){
    collect-art({s("body");s("tables");s("figures")},prompt:false)
    print-art(if mode=="tables"{table}else{image})
    return
  }
  if mode=="title"{titlepage();return}
  if mode=="supplement"{supplement();refs();return}
  if mode=="complete"{titlepage();pagebreak(weak:true)}
  else{
    block(width:100%,align(center,strong(meta.title)))
    if named{block(width:100%,align(center,authors.map(a=>a.name).join(", ")))}
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{
    heading(numbering:none)[Abstract]
    s("abstract")
    if meta.keywords_list.len()>0{block(width:100%)[#strong[Keywords:] #meta.keywords_list.join("; ")]}
  }
  context{
    if query(<abo-art>).any(m=>m.value.kind==table and m.value.n==none){
      block(width:100%,text(style:"italic")[Uncaptioned tables are in the separate Tables export.])
    }
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{pagebreak(weak:true)}
  collect-art({
    {
      show heading:h=>{
        if kind=="original" and h.level==1{pagebreak(weak:true)}
        h
      }
      s("body")
    }
    s("tables");s("figures")
  })
  if named{
    section("acknowledgements",[Acknowledgments])
    if has(s("body")) or has(s("author-contributions")){
      pagebreak(weak:true)
      heading(numbering:none)[Author contributions]
      if has(s("author-contributions")){s("author-contributions")}else{[Statement not provided.]}
    }
  }else{section("anonymous-author-contributions",[Author contributions])}
  if has(s("appendix")) or has(s("supplementary")){
    if mode=="complete"{supplement()}
    else{block(width:100%,text(style:"italic")[Appendix and supplementary material are in the Supplementary material export.])}
  }
  section("ai-use",[Use of artificial intelligence],new-page:false)
  section(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability],new-page:false)
  if mode!="complete" and named and (has(s("funding")) or has(s("competing-interests")) or has(s("ethics")) or has(s("clinical-trial-registration"))){
    block(width:100%,text(style:"italic")[Financial support, ethics, conflicts and trial registration are in the Title page export.])
  }
  refs()
  if mode!="complete"{legends()}
  if mode=="complete"{print-art(table);print-art(image)}
}
