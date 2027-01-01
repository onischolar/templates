#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let part=g("document_part",d:"main")
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let font=("Calibri",)+latin-sans
  let sec(k,t)=if has(s(k)){
    heading(numbering:none,t)
    s(k)
  }
  let free-author-text()={
    if has(s("author-byline")){s("author-byline")}
    if has(g("author_byline")){block(g("author_byline"))}
  }
  let byline(details:false)=if not meta.is_blind{
    if authors.len()>0{
      for a in authors{
        block(a.name)
        if details{
          for u in a.affiliation_list{block(u.name)}
          if has(a.at("email",default:"")){block(a.email)}
          if has(a.at("orcid",default:"")){block(a.orcid)}
        }
      }
      if details{free-author-text()}
    }else{free-author-text()}
  }
  let declaration(k,t,status:none,nn:[Not applicable.])={
    heading(numbering:none,level:2,t)
    if has(safe(k)){safe(k)}
    else if status!=none and g(status)=="none"{nn}
  }
  let title-sheet()={
    set page(paper:"us-letter",margin:1in,numbering:none)
    set text(font:font,size:11pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
    set par(leading:3.3pt,spacing:4pt,justify:false,first-line-indent:0pt)
    set heading(numbering:none)
    show heading.where(level:1):set text(size:14pt,weight:"bold")
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading:set block(above:10pt,below:4pt,sticky:true)
    heading(numbering:none)[Title:]
    meta.title
    heading(numbering:none)[Authors’ information:]
    if not meta.is_blind{
      byline(details:true)
      s("author-details")
      let corr=authors.find(a=>a.at("corresponding",default:false))
      if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
      if corr!=none or has(g("correspondence_address")){
        block(strong[Corresponding author])
        if corr!=none{block(corr.name)}
        if has(g("correspondence_address")){block(g("correspondence_address"))}
        if corr!=none and has(corr.at("email",default:"")){block(corr.email)}
      }
    }
    heading(numbering:none)[Declaration]
    declaration("ethics-statement",[Ethics approval and consent to participate:],status:"ethics_status")
    declaration("consent-publication",[Consent for publication:],status:"consent_status")
    declaration("data-availability",[Availability of data and material:],status:"data_status")
    declaration("competing-interests",[Competing interests:],status:"conflict_status",nn:[The authors declare that they have no competing interests.])
    declaration("funding",[Funding:],status:"funding_status")
    declaration("author-contributions",[Authors’ contributions:])
    declaration("acknowledgements",[Acknowledgements:])
  }
  if part=="supplement"{
    sec("supplement",[Supplementary material])
    return
  }
  if part=="title-page"{
    title-sheet()
    return
  }
  if part=="complete"{
    title-sheet()
    pagebreak(weak:true)
  }
  set page(paper:"a4",margin:(top:1in,bottom:1in,left:1.25in,right:1.25in),numbering:none)
  set text(font:font,size:10.5pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:5.1pt,spacing:5.1pt,justify:true,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set block(above:5.1pt,below:5.1pt,sticky:true)
  show quote:set text(lang:"en",region:"GB")
  set figure(numbering:"1",gap:5.1pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:4pt)
  show:oni-figures.with(layout:p=>{
    if p.kind==image{
      p.words
      p.body
      p.captions
      if p.note!=none{block(width:100%,sticky:true,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  set footnote(numbering:"1")
  let title()=block(width:100%,below:15.6pt,sticky:true,strong(meta.title))
  title()
  byline()
  if has(s("abstract")){block([#strong[Abstract:] #s("abstract")],below:15.6pt)}
  if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")],below:15.6pt)}
  let body()={
    let b=s("body")
    let ns=if has(b){b.fields().at("children",default:(b,))}else{()}
    let top=ns.filter(e=>e.func()==heading and e.fields().at("depth",default:1)==1)
    set heading(numbering:"1.1.")
    if has(b) and not top.any(e=>e.body in ([Introduction],[INTRODUCTION])){heading[Introduction]}
    b
    if has(b) and not top.any(e=>e.body in ([Conclusion],[Conclusions],[Discussion and Conclusions],[Discussion and Conclusion],[CONCLUSIONS])){heading[Conclusions]}
  }
  body()
  s("figures")
  s("tables")
  if has(s("appendix")){
    set heading(supplement:[Appendix],numbering:"A.1.")
    counter(heading).update(0)
    s("appendix")
  }
  sec("abbreviations",[List of abbreviations])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:5.1pt,entry-spacing:5.1pt,hanging-indent:1.5em)}
    else{s("bib_manual")}
  }
  sec("figure-legends",[Figure captions])
  sec("table-legends",[Table captions])
  if part=="complete"{sec("supplement",[Supplementary material])}
}
