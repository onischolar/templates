#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(left:.5cm))
  show quote.where(block:true):set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show quote.where(block:true):set block(above:27.6pt,below:27.6pt)
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let es=meta.lang_code.split("-").first()=="es"
  let t(a,b)=if es{a}else{b}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5cm,all:false),leading:15.6pt,spacing:15.6pt,justify:false)
  set enum(numbering:"1.")
  set list(indent:.5cm)
  set enum(indent:.5cm)
  set heading(numbering:none)
  show heading:set align(left)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:55.2pt,below:27.6pt,sticky:true)
  show heading:set text(size:12pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(supplement:t([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:t([Figura],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  let image-alts(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let kids=c.at("children",default:())
    if c.has("body"){kids.push(c.body)}
    kids.map(image-alts).flatten()
  }
  show:oni-figures.with(layout:p=>{
    if p.kind!=image{oni-figure-layout(p)}else{
      p.body
      p.words
      p.captions
      let alts=image-alts(p.body).filter(a=>a!=none and a!="" and a!=number-text(p.title))
      block(width:100%,above:3pt,[Alt text: #if alts.len()>0{alts.join("; ")}else{[Not provided.]}])
      if p.note!=none{block(above:0.35em,align(left,text(size:0.85em,p.note)))}
      p.footnotes
    }
  })
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>if y==0{(top:1pt,bottom:.5pt)})
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show table.cell:set text(size:12pt)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show raw.where(block:true):oni-raw-block
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,above:12pt,below:6pt,sticky:true,align(center,text(size:12pt,weight:"bold",upper(t))))}
  let ident(compact:false)=if named{
    set par(first-line-indent:0pt,justify:false)
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,v) in ((t("Dirección","Address"),a.at("address",default:"")),(t("Correo electrónico","Email"),a.at("email",default:"")),("Phone",a.at("phone",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#lab: #v])}}
      if a.at("corresponding",default:false){block(t([Autor de correspondencia],[Corresponding author]))}
    }
    if compact{
      if available("present-address"){block([Present address details: #s("present-address")])}
    }else{sect("Present address details","present-address")}
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let abstract()={
    if available("abstract"){
      block(width:100%,inset:(x:.5cm),{
        set text(size:10pt,style:"normal")
        strong([Abstract]);parbreak()
        set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
        s("abstract")
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let body-flow()={
    let body=s("body")
    if not has(body){return}
    let cs=body.at("children",default:(body,))
    let p=cs.position(x=>x.func()==text and x.text.contains(regex("\\S")))
    if p==none{body;return}
    let x=cs.at(p)
    let start=x.text.match(regex("^\\s*\\S+(?:\\s+\\S+){4,5}"))
    if start==none{body;return}
    cs.slice(0,p).join()
    smallcaps(start.text)
    text(x.text.slice(start.end))
    cs.slice(p+1).join()
  }
  let declarations()={
    if named{
      sect(t("Contribución de los autores","Author contributions"),"author-contributions")
      sect("AI declaration","ai-declaration")
    }
    let suffix=if named{""}else{"-blind"}
    if named{sect("Author biography","author-biography")}
    for (a,b,k) in (("Aprobación ética","Ethics approval","ethics"),("Consentimiento","Consent","consent"),("Declaración de datos","Data availability","data-availability")){sect(t(a,b),k+suffix)}
    if not named{
      if available("ai-declaration-blind"){sect("Acknowledgements","ai-declaration-blind")}
      sect("Funding statement","funding-blind")
    }
    if available("conflicts"+suffix){sect("Competing interests","conflicts"+suffix)}
    else if g("conflict_status")=="none"{heading(numbering:none)[Competing interests];[The author(s) declare none.];parbreak()}

  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,t("Referencias","References"))
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1.27cm)}else{s("bib_manual")}
  }
  let appendices()=if available("appendix"){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation,heading){counter(c).update(0)}
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:t([Apéndice],[Appendix]),numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,align(center,strong([#t("Apéndice","Appendix") #letter#if has(h.body) and h.body not in ([Appendix],[Apéndice]){[. #h.body]}])))
        if cuts.len()==0{heading(t("Apéndice","Appendix"))}
        pieces.slice(start,stop).join()
      }
    }
  }
  if mode=="title"{title();ident();abstract()}
  else if mode=="cover"{
    if named{title();ident();sect("Cover letter","cover-letter");sect("AI declaration","ai-declaration");sect("Revision explanation","revision-letter")}
  }
  else if mode=="references"{refs()}
  else if mode=="supplement"{
    title(t:[Supporting material]);title()
    if available("supplement"){s("supplement")}else{s("body")}
    if available("bib_manual"){s("bib_manual")}
  }else{
    title()
    if named and (people.len()>0 or available("acknowledgements") or available("funding")){
      if people.len()>0{block(width:100%,align(center,smallcaps(people.map(a=>a.name).join(", "))))}
      footnote(numbering:n=>[],{
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
        ident(compact:true)
        if available("acknowledgements"){parbreak();s("acknowledgements")}
        if available("funding"){parbreak();s("funding")}
      })
      counter(footnote).update(0)
    }
    abstract()
    if available("abstract") or meta.keywords_list.len()>0{pagebreak(weak:true)}
    body-flow();s("tables");s("figures")
    declarations()
    appendices()
    if mode=="complete"{refs()}
    else if available("bib_manual"){s("bib_manual");parbreak()}
    if mode=="complete"{
      if named{sect("Cover letter","cover-letter");sect("Revision explanation","revision-letter")}
      if available("supplement"){pagebreak(weak:true);sect("Supporting material","supplement")}
    }else{
      if named and (available("cover-letter") or available("revision-letter")){block(width:100%,above:6pt,text(style:"italic",[The accompanying letter is supplied separately.]))}
      if available("supplement"){block(width:100%,above:6pt,text(style:"italic",[Supporting material is supplied separately.]))}
    }
  }
}
