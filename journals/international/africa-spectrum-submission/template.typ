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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5cm,all:false),leading:15.6pt,spacing:15.6pt,justify:false)
  set enum(numbering:"(1)")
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
  set figure.caption(separator:[. ])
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
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    let affiliations=people.map(units).flatten().dedup()
    let marks(a)=units(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(",")
    let names=people.map(a=>[#a.name#if has(marks(a)){super(marks(a))}])
    if names.len()>0{block(width:100%,sticky:true,names.join([, ],last:[ and ]))}
    for (i,u) in affiliations.enumerate(){block([#super(str(i+1)) #u])}
    for a in people{
      if has(a.at("present_address",default:"")){block([#a.name — Present address: #a.present_address])}
      if has(a.at("orcid",default:"")){block([#a.name — ORCID: #a.orcid])}
      if a.at("corresponding",default:false){
        block([*Corresponding author:* #a.name, #units(a).join(", ")#if has(a.at("address",default:"")){[, #a.address]}.])
        for (lab,v) in (("Email",a.at("email",default:"")),("Telephone",a.at("phone",default:""))){if has(v){block([#lab: #v])}}
      }
    }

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
        let registration=if named{g("trial_registration")}else{g("trial_registration_blind")}
        if has(registration){parbreak();[Trial registration: #registration]}
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join(", ")])}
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
    sect("Acknowledgements","acknowledgements");sect("Author contributions","author-contributions");sect("Disclaimers","disclaimers")
    heading(numbering:none)[Statements and Declarations]
    for (lab,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interests","conflicts"),("Funding","funding"),("Data availability","data-availability")){
      heading(level:2,numbering:none,lab)
      if available(k){s(k)}else if k=="conflicts" and g("conflict_status")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}else if k=="funding" and g("funding_status")=="none"{[The author(s) received no financial support for the research, authorship, and/or publication of this article.]}else{[Not applicable]}
      parbreak()
    }
  }
  let safe-declarations()=if not named{
    for (lab,k) in (("Competing interests","conflicts-blind"),("Ethics approval","ethics-blind"),("Consent to participate","consent-blind"),("Consent for publication","consent-publication-blind"),("Funding","funding-blind"),("Data availability","data-availability-blind"),("AI declaration","ai-declaration-blind")){sect(lab,k)}
  }
  let titlepage()={
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
    show heading:set block(above:8.7pt,below:8.7pt)
    title();ident();sect("Author note","author-note");private-declarations();sect("AI declaration","ai-declaration")
  }
  let translations()={
    if available("abstract-fr"){heading(numbering:none)[Résumé];s("abstract-fr");parbreak()}
    if has(g("keywords_fr")){block([*Mots-clés:* #g("keywords_fr")])}
    if available("abstract-translation"){heading(numbering:none,if has(g("translation_label")){g("translation_label")}else{[Translated abstract]});s("abstract-translation");parbreak()}
    if has(g("keywords_translation")){block([#g("keywords_translation")])}
  }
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
      let index=i+1
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation,heading){counter(c).update(0)}
      {
        set figure(numbering:n=>[#n#letter])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #index]}else{str(index)+"."+n.pos().slice(1).map(str).join(".")})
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
  else if mode=="translations"{title();translations()}
  else if mode=="biography"{if named{title();s("author-biography")}}
  else if mode=="references"{refs()}
  else if mode=="supplement"{
    title(t:[Supporting material]);title()
    set figure(numbering:n=>[S#n])
    if available("supplement"){s("supplement")}
    sect("Supplementary captions","supplementary-caption")
    if available("bib_manual"){s("bib_manual")}
  }else{
    if named{{set page(numbering:none);titlepage();counter(page).update(0)};if available("body") or available("abstract") or meta.keywords_list.len()>0{pagebreak(weak:true)}}
    title();abstract()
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
    if mode!="complete" and (available("supplement") or available("supplementary-caption")){block(width:100%,text(style:"italic",[Supplemental material is supplied separately.]))}
    endnotes()
    refs()
    if mode=="complete"{
      translations();if named and available("author-biography"){s("author-biography");parbreak()}
      if named{sect("Cover letter","cover-letter");sect("Revision explanation","revision-letter")}
      if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);for c in (figure.where(kind:table),figure.where(kind:image)){counter(c).update(0)};{set figure(numbering:n=>[S#n]);sect("Supplemental material","supplement");sect("Supplementary captions","supplementary-caption")}}
    }else{
      if available("abstract-fr") or available("abstract-translation") or has(g("keywords_fr")) or has(g("keywords_translation")){block(width:100%,text(style:"italic",[Translated abstracts and keywords are supplied separately.]))}
      if named and available("author-biography"){block(width:100%,text(style:"italic",[Author biographical notes are supplied separately.]))}
      if named and (available("cover-letter") or available("revision-letter")){block(width:100%,above:6pt,text(style:"italic",[The accompanying letter is supplied separately.]))}
    }
  }
}
