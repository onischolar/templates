#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let selected-file=g("document_part",d:"manuscript")
  let mode=selected-file
  set footnote.entry(separator:none) if mode=="figures"
  let named=not meta.is_blind and mode in ("title","complete","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    align(right,str(counter(page).get().first()))
  },footer:none)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:cap=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    if cap.numbering!=none{strong([#cap.supplement #context cap.counter.display(cap.numbering)]);linebreak()}
    emph(cap.body)
  }))
  set table(stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}),inset:4pt,align:left+top)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true):oni-raw-block
  let notice(body)=block(width:100%,above:8pt,below:8pt,text(size:10pt,style:"italic",body))
  let title()=if has(meta.title){block(width:100%,above:0pt,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let field(label,v)=if has(v){block([#label: #v])}
  let titlepage()={
    title()
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:""))){field(label,v)}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Author note","author-note")
    sect("Correspondence","contact-details")
    sect("Acknowledgements","acknowledgements")
    sect("Author contributions","author-contributions")
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")) {
      heading(level:2,numbering:none,label);if available(k){s(k)}else{[Not applicable]};parbreak()
    }
    sect("AI use disclosure","ai-declaration")
  }
  let abs()={
    let parts=(("Purpose",g("abstract_purpose")),("Findings",g("abstract_findings")),("Conclusions",g("abstract_conclusions")))
    if available("abstract") or parts.any(x=>has(x.at(1))){
      heading(numbering:none)[Abstract]
      if available("abstract"){block(width:100%,s("abstract"))}
      for (label,v) in parts{if has(v){block(width:100%,[ #strong(label+":") #v])}}
      parbreak()
    }
    if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let body-flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let art-record(f)=context {
    let p=oni-parts(f)
    let n=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
    let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
    let body=if p==none{f.body}else{p.body}
    let label=if n==none{none}else{[#f.supplement #n]}
    let translated=if p==none{none}else{p.translated}
    let note=if p==none{none}else{p.note}
    let footnotes=if p==none{none}else{p.footnotes}
    pdf.artifact([#metadata((kind:f.kind,body:body,label:label,title:cap,translated:translated,note:note,footnotes:footnotes))<art-file>])
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,body:t,label:none,title:none,translated:none,note:none,footnotes:none))<art-file>])
  let art-source(content,both:false)={
    show figure:f=>if f.kind==image or (both and f.kind==table){art-record(f)}
    show table:t=>if both{raw-record(t)}
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
    show selector(list).or(enum).or(parbreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context{if not query(<source-note>).any(m=>m.value==f.note.location()){f}}
  let art-replay()=context {
    for (i,p) in query(<art-file>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      let caption=block(width:100%,sticky:p.kind==table,{
        set par(first-line-indent:0pt)
        if p.label!=none{strong(p.label);linebreak()}
        if p.title!=none{emph(p.title)}
        if p.translated!=none{parbreak();p.translated}
      })
      if p.kind==table{
        caption
        p.body
      }else{
        caption
        align(center,p.body)
      }
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }
  }
  if mode=="title"{
    titlepage()
    if not named {notice([Identifying details are omitted from this anonymous title page.])}
  }
  else if mode=="supplement"{
    title()
    if available("supplement"){heading(numbering:none)[Supplementary material];s("supplement")}
    if available("supplement"){refs()}
  }
  else if mode=="figures"{
    title()
    set footnote.entry(separator:none)
    art-source({body-flow(s("body"));s("tables");s("figures");body-flow(s("appendix"))})
    art-replay()
  }
  else{
    if named and mode=="complete"{titlepage();pagebreak(weak:true)}
    title()
    if named and mode!="complete"{for a in authors{block(a.name);block(a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).join("; "))}}
    abs()
    body-flow(s("body"))
    if available("tables"){s("tables")}
    if available("figures"){s("figures")}
    refs()
    if available("appendix"){
      pagebreak(weak:true)
      heading(numbering:none)[Appendix]
      body-flow(s("appendix"))
    }
    if mode!="complete" and available("supplement"){notice([Supplementary material is not included in this main manuscript.])}
    if mode=="complete" and available("supplement"){
      pagebreak(weak:true)
      heading(numbering:none)[Supplementary material]
      s("supplement")
    }
  }
}
