#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let mode=meta.at("document_part",default:"initial")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"")
  let aff(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup()
  let units=authors.map(aff).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:16pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,c)
  set figure(gap:5pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt)
  let title(supp:false)={
    if supp{align(center,text(weight:"bold",size:14pt,[Supplementary material to]))}
    align(center,block(width:100%,sticky:true,{
      set text(weight:"bold",size:14pt)
      set par(leading:4pt,spacing:4pt,justify:false)
      meta.title
    }))
    if authors.len()>0 {
      v(10pt)
      align(center,block(width:100%,{
        set par(leading:3pt,spacing:3pt,justify:false)
        authors.map(a=>{
          let ids=aff(a).map(u=>str(units.position(x=>x==u)+1))
          [#a.name#if units.len()>1 and ids.len()>0 {super(ids.join(","))}#if a.at("corresponding",default:false){footnote(numbering:n=>"*")[Corresponding author: #a.name#if a.at("email",default:"")!=""{[, #a.email]}]}]
        }).join(", ")
        if units.len()>0{parbreak();for (i,u) in units.enumerate(){[#if units.len()>1 {super(str(i+1))} #u];parbreak()}}
        let emails=authors.filter(a=>a.at("email",default:"")!="" and not a.at("corresponding",default:false))
        if emails.len()>0{for a in emails{[#a.name: #a.email];parbreak()}}
      }))
      counter(footnote).update(0)
    }
  }
  let headings()={
    s("body")
    if has(s("conclusion")){heading[Conclusions];s("conclusion")}
  }
  let appendix()={
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
    }
  }
  let refs()={
    if has(s("bib_manual")) or has(s("bibliography")){
      heading[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:6mm)}
      else{s("bib_manual")}
    }
  }
  let art(f)=context{
    let p=oni-parts(f)
    if p!=none {
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<mms-art>])
    }
  }
  let capture(content,only:false,notices:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not only and notices {
        block(width:100%,above:6pt,below:6pt,text(style:"italic",[#f.supplement #n #if mode=="final"{[is provided in the separate #if f.kind==table{[tables]}else{[figures]} file.]}else{[is included after the references and appendix.]}]))
      }
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<mms-art>
      #if not only and notices{block(above:6pt,text(style:"italic",if mode=="final"{[Unnumbered table is provided in the separate tables file.]}else{[Unnumbered table is included after the references and appendix.]}))}
    ])
    if only {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<mms-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if mode not in ("figures","tables") or not query(<mms-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind)=context{
    for (i,p) in query(<mms-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if mode in ("figures","tables") and i>0 {pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,text(size:10pt,[*#p.supplement #p.n.* #p.title]))}
      if kind==table{cap;p.body}else{block(sticky:has(cap),align(center,p.body));cap}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  if mode=="supplement"{
    title(supp:true)
    s("supplementary")
  }else if mode in ("figures","tables"){
    set footnote.entry(separator:none)
    capture({headings();appendix();s("figures");s("tables")},only:true)
    replay(if mode=="figures"{image}else{table})
  }else{
    title()
    if has(s("abstract")){heading[Abstract];s("abstract")}
    if has(meta.keywords){[*Keywords:* #meta.keywords];parbreak()}
    if has(s("abbreviations")){heading[Abbreviations];s("abbreviations")}
    capture(headings())
    if not blind and (has(s("acknowledgements")) or has(s("funding"))){
      heading[Acknowledgements]
      if has(s("acknowledgements")){s("acknowledgements")}
      if has(s("funding")){s("funding")}
    }
    refs()
    capture(appendix())
    capture({s("figures");s("tables")},notices:false)
    if mode=="initial"{replay(image);replay(table)}
    else{
      context if query(<mms-art>).any(m=>m.value.kind==image){heading[Figure captions];for p in query(<mms-art>).map(m=>m.value).filter(x=>x.kind==image){block(width:100%,above:6pt,[#p.supplement #p.n. #p.title]);if p.translated!=none{block(p.translated)};if p.note!=none{block(p.note)};parbreak()}}
      context if query(<mms-art>).any(m=>m.value.kind==table){block(text(style:"italic",[Tables are provided separately. Select Export file — Tables to review them.]))}
    }
    if has(s("supplementary")){block(text(style:"italic",[Supplementary material is provided separately. Select Export file — Supplementary material to review it.]))}
  }
}
