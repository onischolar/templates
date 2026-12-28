#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"full")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,header:none,footer:context{
    block(width:100%,{
      set text(font:("Times New Roman",)+latin-serif,size:10pt)
      set par(first-line-indent:0pt,justify:false)
      grid(columns:(1fr,auto,1fr),column-gutter:5pt,align:(left,center,right),
        g("conference_code",d:"IEOM"),[Page #counter(page).display()],g("doi_url"))
    })
  },footer-descent:24pt)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.5pt,spacing:11.5pt)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:it=>context{
    block(width:100%,above:if it.level==1{11.5pt}else{8pt},below:1.5pt,sticky:true,{
      set text(size:if it.level==1{12pt}else{11pt},weight:"bold")
      set par(justify:false,first-line-indent:0pt)
      if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location()))#if it.level==1{[.]} #it.body]}else{it.body}
    })
  }
  set math.equation(numbering:"(1)")
  show:oni-figures
  set figure(gap:11.5pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt,weight:"regular")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:11.5pt,below:11.5pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  {
    set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    if has(meta.title){block(width:100%,align(center,text(size:18pt,weight:"bold",meta.title)));v(13.8pt)}
    if named and authors.len()>0{
      let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      for u in authors.map(unit).dedup(){
        let aa=authors.filter(a=>unit(a)==u)
        block(width:100%,align(center,{
          text(size:12pt,weight:"bold",aa.map(a=>a.name).join(" and "))
          for f in u{linebreak();text(size:12pt,f)}
          let emails=aa.map(a=>a.at("email",default:"")).filter(has).dedup()
          if emails.len()>0{linebreak();text(size:12pt,emails.join(", "))}
        }))
        v(13.8pt)
      }
    }
  }
  if has(s("abstract")){
    block(width:100%,sticky:true,align(center,text(size:12pt,weight:"bold",[Abstract])))
    s("abstract")
  }
  if meta.keywords_list.len()>0{
    block(width:100%,above:11.5pt,below:3pt,sticky:true,text(size:12pt,weight:"bold",[Keywords]))
    meta.keywords_list.join(", ")
  }
  if has(s("abstract")) or has(s("body")){
    block(width:100%,above:11.5pt,below:11.5pt,{
      set text(size:8pt)
      set par(justify:false,first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
      [© IEOM Society International. All rights reserved.]
      linebreak()
      [Noncommercial personal or educational copying is permitted with proper citation. Other uses require written permission from IEOM Society International.]
      if has(g("conference_name")){linebreak();g("conference_name")}
      linebreak()
      [ISSN: 2169-8767#if has(g("isbn")){[. ISBN: #g("isbn")]}]
      if has(g("doi_url")){linebreak();[DOI: #g("doi_url")]}
    })
  }
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let bio()=if named and has(s("author-bio")){
    heading(numbering:none,if authors.len()==1{[Biography]}else{[Biographies]})
    s("author-bio")
  }
  if mode=="abstract"{
    bio()
    if ("body","appendix","bibliography","bib_manual","tables","figures","supplementary","acknowledgements","funding","author-contributions","anonymous-author-contributions","competing-interests","anonymous-competing-interests","ethics","anonymous-ethics","data-availability","anonymous-data-availability","ai-use","anonymous-ai-declaration").any(k=>has(s(k))){
      block(width:100%,above:8pt,text(style:"italic",[This abstract-only document excludes full-paper sections. Choose Export file → Full paper to view the complete manuscript.]))
    }
    return
  }
  s("body");s("tables");s("figures")
  if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:11.5pt,below:1.5pt,sticky:true,text(size:12pt,weight:"bold",[Appendix #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:.25in)}else{s("bib_manual")}
  }
  bio()
  sec("supplementary",[Supplementary material])
}
