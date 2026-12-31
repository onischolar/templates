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
  let numbered=g("line_numbers",d:"on")=="on" and mode in ("main","complete")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(left:3.5cm,right:2.5cm,top:2.5cm,bottom:2.5cm))
  set text(font:("Cambria",)+latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:6pt) if numbered
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:center+horizon,inset:4pt)
  show table:set par.line(numbering:none)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set footnote.entry(separator:[])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:e=>context{
    if mode!="tables" and mode!="figures" and not query(<rbz-art-note>).any(m=>m.value==e.note.location()){e}
  }
  let sect(k,label)=if has(s(k)){heading(numbering:none,label);s(k)}
  let authors-block()=if named{
    for a in authors{
      block(width:100%,align(center)[
        #strong(a.name)#if a.at("corresponding",default:false){text("*")}
        #if a.affiliation_list.len()>0{linebreak();a.affiliation_list.map(u=>u.name).filter(has).join("; ")}
        #if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
        #if has(a.at("email",default:"")){linebreak();a.email}
      ])
    }
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
  }
  let supplement()={
    heading(numbering:none)[Supplementary material]
    s("supplementary")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
    }
  }
  let record-art(f,prompt:false)=context{
    let p=oni-parts(f)
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let item=(kind:f.kind,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},n:n,numbering:f.numbering,supplement:f.supplement)
    pdf.artifact([#metadata(item)<rbz-art>])
    if prompt{
      block(width:100%,text(style:"italic")[#item.supplement #numbering(item.numbering,item.n) — #if item.kind==table{[in the separate Tables export.]}else{[in the Figures proof export; submit the original figure file.]}])
    }
  }
  let collect-art(prompt)={
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>record-art(f,prompt:prompt)
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,footnotes:none,n:none,numbering:none,supplement:[Table]))<rbz-art>])
    if prompt{
      {
        show heading:h=>{
          h
          if h.body in ([Material and methods],[Materials and methods],[Material and Methods],[Materials and Methods],[Methodology]) and has(s("ethics")){
            block(width:100%)[#s("ethics")]
          }
        }
        s("body")
      }
      s("tables");s("figures")
      context{
        if has(s("ethics")) and not query(heading).any(h=>h.body in ([Material and methods],[Materials and methods],[Material and Methods],[Materials and Methods],[Methodology])) {
          sect("ethics",[Ethics approval])
        }
      }
    }
    else{
      place(top+left,{
        show selector(text).or(heading,math.equation,raw,link):_=>[]
        show footnote:f=>context [#metadata(f.location())<rbz-art-note>]
        s("body");s("tables");s("figures")
      })
    }
  }
  let print-art(kind)=context{
    for (i,item) in query(<rbz-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if mode=="complete" or i>0{pagebreak(weak:true)}
      set par.line(numbering:none)
      set par(leading:8.7pt,spacing:8.7pt)
      let cap=if item.n!=none{
        block(width:100%,above:6pt,below:6pt,sticky:kind==table)[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none{item.title}]
      }
      if kind==table{
        cap
        {
          show footnote:f=>context{
            let n=counter(footnote).at(f.location()).first()
            pdf.artifact([#metadata(f.location())<rbz-art-note>])
            pdf.artifact([#metadata((i:i,n:n,body:f.body))<rbz-table-note>])
            super(str(n))
          }
          item.body
        }
        context for m in query(<rbz-table-note>).map(x=>x.value).filter(v=>v.i==i){
          block(width:100%,text(size:10pt)[#super(str(m.n)) #m.body])
        }
      }else{align(center,item.body);cap}
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(item.note)}
      item.footnotes
    }
  }
  if mode in ("tables","figures"){
    collect-art(false)
    print-art(if mode=="tables"{table}else{image})
    return
  }
  if mode=="cover"{
    heading(numbering:none)[Cover letter]
    block(width:100%,strong(meta.title))
    authors-block()
    if named{s("cover-letter");sect("competing-interests",[Conflict of interest])}
    sect("ai-use",[Declaration of generative AI in scientific writing])
    return
  }
  if mode=="supplement"{supplement();refs();return}
  let kind=g("article_type",d:"research")
  if kind in ("short","note"){block(width:100%,align(center,strong(if kind=="short"{[Short communication]}else{[Technical note]})))}
  block(width:100%,align(center,strong(meta.title)))
  authors-block()
  if has(s("abstract")){
    {
      set par(leading:8.7pt,spacing:8.7pt)
      heading(numbering:none)[ABSTRACT]
      s("abstract")
    }
  }
  if meta.keywords_list.len()>0{block(width:100%)[#strong[Keywords:] #meta.keywords_list.sorted(key:lower).join(", ")]}
  collect-art(true)
  context{
    if query(<rbz-art>).any(m=>m.value.kind==table and m.value.n==none){
      block(width:100%,text(style:"italic")[Uncaptioned tables are in the separate Tables export.])
    }
  }
  if has(s("body")) or has(s("bibliography")) or has(s("data-availability")) or has(s("anonymous-data-availability")){
    heading(numbering:none)[Data availability]
    let data=if named{s("data-availability")}else{s("anonymous-data-availability")}
    if has(data){data}else{[No data availability statement provided.]}
  }
  if named and (has(s("body")) or has(s("author-contributions"))){
    heading(numbering:none)[Author contributions]
    if has(s("author-contributions")){s("author-contributions")}else{[No author contribution statement provided.]}
  }
  if has(s("body")) or has(s("competing-interests")) or has(s("anonymous-competing-interests")){
    heading(numbering:none)[Conflict of interest]
    let conflict=if named{s("competing-interests")}else{s("anonymous-competing-interests")}
    if has(conflict){conflict}else{[No conflict of interest statement provided.]}
  }
  if named{
    sect("acknowledgements",[Acknowledgments])
    sect("funding",[Financial support])
  }
  sect("ai-use",[Declaration of generative AI in scientific writing])
  if has(s("appendix")) or has(s("supplementary")){
    if mode=="complete"{supplement()}
    else{block(width:100%,text(style:"italic")[Appendices and supplemental material are in the Supplementary material export.])}
  }
  if mode=="complete" and named{sect("cover-letter",[Cover letter])}
  else if named and has(s("cover-letter")){block(width:100%,text(style:"italic")[The cover letter is in its separate export.])}
  refs()
  if mode=="complete"{print-art(table);print-art(image)}
}
