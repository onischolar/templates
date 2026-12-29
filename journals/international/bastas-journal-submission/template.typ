#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:true,leading:1.8pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):upper
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(size:12pt,style:"italic")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
  set table(align:left+horizon,inset:(x:5pt,y:4pt),stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)})
  show table:set par(justify:false,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let paragraph(label,value)=if has(value){block(width:100%,[#strong[#label:] #value]);parbreak()}
  let titlepage()={
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:true)
    title()
    if has(g("short_title")){block(width:100%,align(center,text(size:14pt,weight:"bold",g("short_title"))))}
    if named{
      v(20.7pt)
      for a in authors{
        block(width:100%,sticky:true,align(center,a.name))
        let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
        let fields=units+(a.at("address",default:""),a.at("orcid",default:""),a.at("email",default:"")).filter(has)
        if fields.len()>0{block(width:100%,align(center,fields.join("; ")))}
        v(20.7pt)
      }
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      let contacts=corr.map(a=>(a.name,a.at("address",default:""),a.at("phone",default:""),a.at("email",default:"")).filter(has).join("; ")).filter(has)
      let contact-value=contacts.map(x=>[#x])+if available("contact-details"){(s("contact-details"),)}else{()}
      if contact-value.len()>0{paragraph("Corresponding author",contact-value.join(parbreak()))}
      paragraph("Author contributions",s("author-contributions"))
      paragraph("Funding",s("funding"))
      paragraph("Acknowledgements",s("acknowledgements"))
      if available("conflicts") or available("ethics"){paragraph("Declarations",(s("conflicts"),s("ethics")).filter(has).join(parbreak()))}
      paragraph("Data availability and sharing policy",s("data-availability"))
      paragraph("Author notes",s("author-note"))
      if available("ai-declaration"){paragraph("AI use disclosure",s("ai-declaration"))}
    }
  }
  let abstract()=if available("abstract") or meta.keywords_list.len()>0{
    block(width:100%,inset:(left:28.35pt,right:26.1pt),{
      set par(leading:1.8pt,spacing:1.8pt,justify:true)
      if available("abstract"){block(strong[Abstract:]);s("abstract");parbreak()}
      if meta.keywords_list.len()>0{if available("abstract"){v(13.8pt)};block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
    })
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:14.2pt)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix") or available("supplement"){
    let body=if available("appendix"){s("appendix")}else{[]}
    if available("supplement"){body+=heading(level:1,[Supplementary materials])+s("supplement")}
    let parts=if body.has("children"){body.children}else{(body,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:parts.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,strong([APPENDIX#if cuts.len()>1{[ #letter]}#if has(h.body) and h.body!=[Appendix]{[: #h.body]}])))
        if cuts.len()==0{heading(level:1,[Appendix])}
        parts.slice(start,stop).join()
      }
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{title();if named{s("cover-letter")}}
  else{
    if named{titlepage();if available("body") or available("abstract") or meta.keywords_list.len()>0{pagebreak(weak:true)}}
    if not named or available("body") or available("abstract") or meta.keywords_list.len()>0{title()}
    abstract()
    s("body")
    s("tables")
    s("figures")
    refs()
    appendix()
    if mode=="complete" and named and available("cover-letter"){heading(numbering:none)[Cover letter];s("cover-letter")}
  }
}
