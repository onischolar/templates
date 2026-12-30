#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:false),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set align(left)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote.entry(gap:15.6pt)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup(); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    p.body
    p.captions
    alt-line(p.body,p.title)
    if p.note!=none {block(above:.35em,align(left,text(size:12pt,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:15.6pt,align(center,strong(meta.title)))}
  let ident()=if named{
    set par(first-line-indent:0pt,justify:false)
    let degrees=g("author_degrees").split(";")
    let positions=g("author_positions").split(";")
    for (i,a) in people.enumerate(){
      let degree=degrees.at(i,default:"")
      let position=positions.at(i,default:"")
      block(width:100%,sticky:true,strong([#a.name#if has(degree){[, #degree]}]))
      if has(position){block(position)}
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (label,v) in (("Postal address",a.at("address",default:"")),("Present address",a.at("present_address",default:"")),("Email",a.at("email",default:"")),("Telephone",a.at("phone",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#label: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Contact details","contact-details")
    sect("Present address details","present-address")
    sect("Author biographies","author-biography")
    sect("Previous presentations","previous-presentation")
  }
  let abstract()={
    set par(first-line-indent:0pt)
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#emph[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let declarations()={
    if named{sect("Funding","funding");sect("Acknowledgments","acknowledgements");sect("Author contributions","author-contributions")}
    for (lab,k) in (("Conflict of interest","conflicts"),("Ethics statement","ethics"),("Data availability","data-availability"),("AI use disclosure","ai-declaration")){
      sect(lab,if named{k}else{k+"-blind"})
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendices()=if available("appendix"){
    let material=s("appendix")
    let parts=material.at("children",default:(material,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:parts.len())
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation,heading){counter(c).update(0)}
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading([])}
        parts.slice(start,stop).join()
      }
    }
  }
  let flow()={
    let body=s("body")
    let key=if named{"ai-methods"}else{"ai-methods-blind"}
    let parts=if has(body){body.at("children",default:(body,))}else{()}
    let p=parts.position(h=>h.func()==heading and number-text(h.body).match(regex("(?i)^(methods?|methodology|research methods?)$"))!=none)
    if not available(key){body}
    else if p==none{body;sect("Research methodology",key)}
    else{
      let d=parts.at(p).at("depth",default:1)
      let end=parts.slice(p+1).position(h=>h.func()==heading and h.at("depth",default:1)<=d)
      let stop=if end==none{parts.len()}else{p+1+end}
      parts.slice(0,stop).join();block([*AI use in methods:* #s(key)]);parts.slice(stop).join()
    }
    s("tables");s("figures");sect("Figure legends","figure-legends")
  }
  if mode=="title"{title();ident()}
  else if mode=="author-details"{if named{title();ident();declarations()}}
  else if mode=="cover"{if named{title();ident();sect("Cover letter","cover-letter")}}
  else if mode=="response"{title();sect("Response to reviewers","response-to-reviewers")}
  else if mode=="references"{refs()}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  else{
    title();ident()
    if available("abstract") or meta.keywords_list.len()>0{pagebreak(weak:true);abstract()}
    if available("body") or available("figures") or available("tables"){pagebreak(weak:true);title();flow()}
    sect("Notes","notes")
    declarations()
    refs()
    if available("appendix"){pagebreak(weak:true);appendices()}
    if mode=="complete"{
      sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")
      if named{sect("Cover letter","cover-letter")}
      sect("Response to reviewers","response-to-reviewers")
    }else{
      if available("supplement") or available("supplementary-caption"){block(width:100%,text(style:"italic",[Supplementary material is supplied separately.]))}
      if named and available("cover-letter"){block(width:100%,text(style:"italic",[The cover letter is supplied separately.]))}
      if available("response-to-reviewers"){block(width:100%,text(style:"italic",[The response to reviewers is supplied separately.]))}
    }
  }
}
