#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let au=meta.authors
  let local=meta.lang_code=="en"
  let T(en,l)=if local{l}else{en}
  let F=T("Figure","Figure")
  let TB=T("Table","Table")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:0pt,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:20.7pt,below:15.6pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(left)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)")
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let appword=T("Appendix","Appendix")
  let app-heading(..nums)=if nums.pos().len()==1{[#appword #numbering("A",nums.pos().first()):]}else{numbering("A.1",..nums.pos())}
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[#appword #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:app-heading,supplement:[#appword])
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1,numbering:app-heading):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let bib-section(n)=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading(level:1,numbering:none,n)
    render-bib(slots.bibliography,leading:15.6pt,entry-spacing:15.6pt)
  }
  let authors()=if not meta.is_blind{
    set par(first-line-indent:0pt)
    for a in au{
      text(weight:"bold",a.name);parbreak()
      if has(a.at("affiliation",default:"")){a.at("affiliation",default:"");parbreak()}
      if has(a.at("orcid",default:"")){a.at("orcid",default:"");parbreak()}
      if has(a.at("email",default:"")){a.at("email",default:"");parbreak()}
    }
    s("author-note")
  }
  let abstract(n,b,kw)={
    if has(b){heading(level:1,numbering:none,n);block(sticky:has(kw),b)}
    if has(kw){parbreak();[#text(weight:"bold",T("Keywords","Keywords")): #kw]}
  }
  let part=g("export_part")
  set footnote.entry(separator:[]) if part=="figures"
  show footnote.entry:e=>context{if part not in ("tables","figures") or not query(<cejph-source-note>).any(m=>m.value==e.note.location()){e}}
  let titlepage()={
    align(center,text(size:14pt,weight:"bold",meta.title))
    authors()
    if not meta.is_blind and has(g("postal_address")){parbreak();g("postal_address")}
    if not meta.is_blind and has(s("declaration")){field([Declaration],s("declaration"))}
  }
  let summary()={
    heading(level:1,numbering:none,[Summary])
    for (k,n) in (("summary_objectives","Objectives"),("summary_methods","Methods"),("summary_results","Results"),("summary_conclusions","Conclusions")){
      if has(g(k)){[#strong(n): #g(k)];parbreak()}
    }
    if has(s("abstract")){s("abstract")}
    if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
  }
  let capture(content,print-positions:true)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let nr=if f.numbering==none{none}else{numbering(f.numbering,counter(figure.where(kind:f.kind)).at(f.location()).first())}
        let title=if p==none{if f.caption==none{[]}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,body:if p==none{f.body}else{p.body},title:title,number:nr,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated}))<cejph-object>])
        if print-positions{block(above:8pt,below:8pt,[Insert #if f.kind==image{F}else{TB} #nr here.])}
      }else if print-positions{f}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,body:t,title:none,number:none,note:none,translated:none))<cejph-object>#if print-positions{[Insert unnumbered table here.]}])
    }
    content
  }
  let manuscript()={
    field([Introduction],s("introduction"))
    s("body")
    field([Conclusions],s("conclusion"))
    if not meta.is_blind{
      field([Acknowledgements],s("acknowledgements"))
      field([Funding and sponsorship],s("funding"))
      field([Data availability],s("data-availability"))
    }
    field([Conflict of Interests],s("competing-interests"))
    field([Ethical recommendations],s("ethics-statement"))
    appendix()
    s("figures")
    s("tables")
  }
  let collect-only()={
    show text:_=>none
    show heading:_=>none
    show math.equation:_=>none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<cejph-source-note>])}
    set footnote.entry(separator:[])
    pdf.artifact(capture({s("introduction");s("body");s("conclusion");appendix();s("tables");s("figures")},print-positions:false))
  }
  let objects(kind)=context{
    let entries=query(<cejph-object>).map(x=>x.value).filter(x=>x.kind==kind)
    for (i,p) in entries.enumerate(){
      if i>0{pagebreak(weak:true)}
      let title=if p.number==none{p.title}else{[#if kind==image{F}else{TB} #p.number. #p.title]}
      set figure.caption(position:if kind==table{top}else{bottom})
      show figure.where(kind:table):set block(breakable:true)
      figure(p.body,kind:kind,caption:title,numbering:none,supplement:[],outlined:false)
      if p.translated!=none{p.translated}
      if p.note!=none{p.note}
    }
  }
  let legends()=context{
    let rows=query(<cejph-object>).map(x=>x.value).filter(x=>x.kind==image)
    if rows.len()>0 or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(level:1,numbering:none,[Legends to figures and graphs])
      for p in rows{
        [*Figure #p.number.* #p.title]
        if p.translated!=none{parbreak();p.translated}
        if p.note!=none{parbreak();p.note}
        parbreak()
      }
      s("figure-legends")
    }
  }
  if part=="title"{titlepage()}
  else if part in ("tables","figures"){
    collect-only()
    objects(if part=="tables"{table}else{image})
    if part=="figures"{legends()}
  }else{
    titlepage()
    if has(s("abstract")) or ("summary_objectives","summary_methods","summary_results","summary_conclusions").any(k=>has(g(k))){pagebreak(weak:true);summary()}
    if ("body","introduction","conclusion","bibliography","appendix","tables","figures").any(k=>has(s(k))){pagebreak(weak:true)}
    if part=="complete"{manuscript()}else{capture(manuscript())}
    if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
      pagebreak(weak:true)
      bib-section([References])
    }
    if part=="complete"{if has(s("figure-legends")){pagebreak(weak:true);field([Legends to figures and graphs],s("figure-legends"))}}else{legends()}
  }
}
