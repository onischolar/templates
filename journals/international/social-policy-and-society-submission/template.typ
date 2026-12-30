#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show quote.where(block:true):set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show quote.where(block:true):set block(above:15.6pt,below:15.6pt)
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
  set page(paper:"a4",margin:(x:4.5cm,y:3cm),numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5cm,all:false),leading:15.6pt,spacing:15.6pt,justify:false)
  set enum(numbering:"1.")
  set list(indent:.5cm)
  set enum(indent:.5cm)
  set heading(numbering:none)
  show heading:set align(left)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:1):set text(weight:"regular")
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(supplement:t([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:t([Figura],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show table.cell:set text(size:12pt)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show raw.where(block:true):oni-raw-block
  let meaningful-alt(values,title)=values.filter(a=>a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!=number-text(title).replace(regex("[[:space:]]+")," ")).dedup()
  let graphic-alt(c) = {
    if c==none {return ()}
    if c.func()==image {return if has(c.at("alt",default:none)){(c.alt,)}else{()}}
    let out=()
    for child in c.at("children",default:()){out+=graphic-alt(child)}
    if c.has("body"){out+=graphic-alt(c.body)}
    out
  }
  show: oni-figures.with(layout:p=>{
    if p.above{p.captions;v(4pt);p.body}else{p.body;v(4pt);p.captions}
    let alt=meaningful-alt(graphic-alt(p.body),p.title)
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  })

  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,above:12pt,below:6pt,sticky:true,align(center,text(size:12pt,weight:"bold",t)))}
  let ident()=if named{
    set par(first-line-indent:0pt,justify:false)
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,v) in ((t("Dirección","Address"),a.at("address",default:"")),(t("Correo electrónico","Email"),a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#lab: #v])}}
      if a.at("corresponding",default:false){block(t([Autor de correspondencia],[Corresponding author]))}
    }
    sect("Author positions","author-positions")
    sect("Correspondence details","contact-details")
    sect("Present address details","present-address")
    if has(g("word_count")){block([Word count: #g("word_count")])}

  }
  let abstract()={
    if available("abstract"){
      block(width:100%,{
        set text(size:12pt,style:"normal")
        strong([Abstract]);parbreak()
        set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
        s("abstract")
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.sorted(key:k=>lower(k)).join("; ")])}
  }
  let body-flow()={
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
      parts.slice(0,stop).join()
      block([*AI use in research:* #s(key)])
      parts.slice(stop).join()
    }
  }
  let private-declarations()=if named{
    sect("Funding","funding")
    sect("Acknowledgements","acknowledgements")
    sect("Disclaimers","disclaimers")
    if available("conflicts"){sect("Competing interests","conflicts")}
    else if g("conflict_status")=="none"{heading(numbering:none)[Competing interests];[The author(s) declare none.];parbreak()}
    for (lab,k) in (("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Author biography","author-biography")){sect(lab,k)}
  }
  let safe-declarations()=if not named{
    for (lab,k) in (("Competing interests","conflicts-blind"),("Ethics approval","ethics-blind"),("Consent","consent-blind"),("Funding","funding-blind"),("Data availability","data-availability-blind"),("AI declaration","ai-declaration-blind")){sect(lab,k)}
  }
  let titlepage()={title();ident();sect("Author note","author-note");private-declarations();sect("AI declaration","ai-declaration")}
  let nc=counter("submission-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<submission-endnote>).any(n=>n.value.origin==e.note.location()){e}}
  let endnotes()=context{
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or available("notes"){
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])}
      if available("notes"){s("notes")}
    }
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
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):set align(center)
        if cuts.len()==0{heading(t("Apéndice","Appendix"))}
        pieces.slice(start,stop).join()
      }
    }
  }
  if mode=="title"{set page(numbering:none);titlepage()}
  else if mode=="cover"{
    if named{title();ident();sect("Cover letter","cover-letter");sect("AI declaration","ai-declaration");sect("Revision explanation","revision-letter")}
  }
  else if mode=="references"{refs()}
  else if mode=="supplement"{
    title(t:[Supporting material]);title()
    if available("supplement"){s("supplement")}
    sect("Supplementary captions","supplementary-caption")
    if available("bib_manual"){s("bib_manual")}
  }else{
    if named{{set page(numbering:none);titlepage();counter(page).update(0)};if available("body") or available("abstract") or meta.keywords_list.len()>0{pagebreak(weak:true)}}
    set par.line(numbering:if g("line_numbers")==true and mode=="manuscript"{"1"}else{none},numbering-scope:"document",number-margin:left,number-clearance:12pt)
    title();if has(g("word_count")){block([Word count: #g("word_count")])};abstract()
    {
      show footnote:it=>context{
        nc.step()
        context{let i=nc.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}
      }
      body-flow();s("tables");s("figures");sect("Figure legends","figure-legends")
      appendices()
    }
    safe-declarations()
    
    sect("Data and software references","data-references")
    endnotes()
    refs()
    if mode=="complete"{
      if named{sect("Cover letter","cover-letter");sect("Revision explanation","revision-letter")}
      if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);sect("Supporting material","supplement");sect("Supplementary captions","supplementary-caption")}
    }else{
      if named and (available("cover-letter") or available("revision-letter")){block(width:100%,above:6pt,text(style:"italic",[The accompanying letter is supplied separately.]))}
      if available("supplement") or available("supplementary-caption"){block(width:100%,above:6pt,text(style:"italic",[Supporting material is supplied separately.]))}
    }
  }
}
