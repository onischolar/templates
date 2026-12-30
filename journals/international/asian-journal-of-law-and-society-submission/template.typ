#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(x:.25in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.25in,all:false),leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:(..n)=>{
    let a=n.pos()
    if a.len()==1{str(a.first())+"."}else if a.len()==4{numbering("a)",a.last())}else if a.len()>4{none}else{a.map(str).join(".")}
  })
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set align(left)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:8.7pt,below:8.7pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)):set block(below:29.4pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):h=>context{
    set text(weight:"regular",style:"italic")
    if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}
    h.body;[. ]
  }
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote.entry(gap:7.25pt)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt)
  show: oni-figures
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:8.7pt,align(center,strong(meta.title)))}
  let ident()=if named{
    set par(first-line-indent:0pt,justify:false)
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (label,v) in (("Postal address",a.at("address",default:"")),("Present address",a.at("present_address",default:"")),("Email",a.at("email",default:"")),("Telephone",a.at("phone",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#label: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Contact details","contact-details")
    sect("Present address details","present-address")
    sect("Biographical note","author-biography")
    sect("Acknowledgements","acknowledgements");sect("AI text use disclosure","ai-declaration")
    sect("Funding","funding");sect("Author contributions","author-contributions")
    sect("Competing interests","conflicts")
  }
  let abstract()={
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:1.27cm)}else{s("bib_manual")}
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
  let unnumbered(h)=h.func()==heading and h.at("depth",default:1)==1 and number-text(h.body).match(regex("(?i)^(introduction|conclusions?|concluding remarks)$"))!=none
  let flow(x)={
    let f=oni-run-in-headings(x,levels:(4,))
    let parts=f.at("children",default:(f,))
    let i=0
    while i < parts.len(){
      let h=parts.at(i)
      if h.func()==heading and h.at("depth",default:1)==4{
        let end=range(i+1,parts.len()).find(j=>parts.at(j).func() in (heading,parbreak))
        let stop=if end==none{parts.len()}else{end}
        block(width:100%,above:8.7pt,below:8.7pt,{set par(first-line-indent:0pt);parts.slice(i,stop).join()})
        i=stop
      }else{
        if unnumbered(h){{set heading(numbering:none);h}}else{h}
        i += 1
      }
    }
  }
  let body-flow()={
    let body=s("body")
    let key=if named{"ai-methods"}else{"ai-methods-blind"}
    let parts=if has(body){body.at("children",default:(body,))}else{()}
    let p=parts.position(h=>h.func()==heading and number-text(h.body).match(regex("(?i)^(methods?|methodology|research methods?)$"))!=none)
    if not available(key){flow(body)}
    else if p==none{flow(body);sect("Research methodology",key)}
    else{
      let d=parts.at(p).at("depth",default:1)
      let end=parts.slice(p+1).position(h=>h.func()==heading and h.at("depth",default:1)<=d)
      let stop=if end==none{parts.len()}else{p+1+end}
      flow(parts.slice(0,stop).join());block([*AI use in methods:* #s(key)]);flow(parts.slice(stop).join())
    }
    s("tables");s("figures")
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body)={
    show figure:f=>context{
      if f.kind in (table,image){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let legend=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=graphic-alt(original).filter(a=>has(a) and (legend==none or a.replace(regex("[[:space:]]+")," ")!=number-text(legend).replace(regex("[[:space:]]+")," "))).dedup()
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:original,caption:legend,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if descriptions.len()>0{descriptions.join("; ")}else{none}))<ajls-art>])
        block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement #n appears after the references.]))
      }else{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<ajls-art>#block(width:100%,align(center,[Table appears after the references.]))])
    body
  }
  let art(kind)=context{
    let items=query(<ajls-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if items.len()>0{heading(numbering:none,if kind==table{[Tables]}else{[Figures]})}
    for (i,x) in items.enumerate(){
      if i>0{pagebreak(weak:true)}
      if kind==table{
        if x.caption!=none or x.n!=none{block(width:100%,sticky:true,[*Table#if x.n!=none{[ #x.n]}.* #x.caption])}
        block(width:100%,breakable:true,x.body)
      }else{figure(x.body,kind:image,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(text(size:10pt,x.note))}
      if x.footnotes!=none{x.footnotes}
    }
    if kind==image{sect("Additional figure legends","figure-legends")}
  }
  if mode=="title"{title();ident();abstract()}
  else if mode=="cover"{if named{title();ident();sect("Cover letter","cover-letter")}}
  else if mode=="references"{refs()}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  else{
    if named{{set page(numbering:none);title();ident();abstract();counter(page).update(0)};pagebreak(weak:true)}
    title()
    if not named{abstract()}
    capture(body-flow())
    for (lab,k) in (("Ethical considerations","ethics"),("Data availability","data-availability")){sect(lab,if named{k}else{k+"-blind"})}
    if not named{sect("AI text use disclosure","ai-declaration-blind");sect("Competing interests","conflicts-blind")}
    sect("Notes","notes")
    context if query(<ajls-art>).len()>0{block(width:100%,text(style:"italic",[Tables and figures are placed after the references.]))}
    refs()
    if available("appendix"){capture(appendices())}
    art(table);art(image)
    if mode=="complete"{sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption");if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block(width:100%,text(style:"italic",[Supplementary material is supplied separately.]))}
      if named and available("cover-letter"){block(width:100%,text(style:"italic",[The cover letter is supplied separately.]))}
    }
  }
}
