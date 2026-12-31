#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show quote.where(block:true):set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:true)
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
  set page(paper:"a4",margin:1in,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:false),leading:8.7pt,spacing:8.7pt,justify:true)
  set enum(numbering:"1.")
  set list(indent:.5cm)
  set enum(indent:.5cm)
  set heading(numbering:none)
  show heading:set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):h=>block(width:100%,align(center,strong([#if h.numbering!=none{counter(heading).display(h.numbering);[ ]}#upper(h.body)])))
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(weight:"regular")
  let image-alt(c)={if c==none{return ()};if c.func()==image{return (c.at("alt",default:none),)};let kids=c.at("children",default:());if c.has("body"){kids.push(c.body)};kids.map(image-alt).flatten()}
  show: oni-figures.with(layout:p=>{oni-figure-layout(p);if p.kind==image{let alts=image-alt(p.body).filter(has).filter(v=>v!=number-text(p.title));if alts.len()>0{block(width:100%,above:3pt,[Alt text: #alts.join("; ")])}}})
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(supplement:t([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:t([Figura],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show table.cell:set text(size:10pt)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:true)
  show raw.where(block:true):oni-raw-block
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,above:12pt,below:6pt,sticky:true,align(center,text(size:12pt,weight:"bold",upper(t))))}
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
    sect("Present address details","present-address")
    sect("Contact details","contact-details");sect("Author positions","author-positions")
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let abstract()={
    if available("abstract"){
      block(width:100%,{
        set text(size:12pt,style:"normal")
        strong([Abstract]);parbreak()
        set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
        s("abstract")
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let body-flow()={set heading(numbering:"1.1.");s("body")}
  let declarations()={
    if named{
      sect(t("Contribución de los autores","Author contributions"),"author-contributions")
      if available("acknowledgements") or available("ai-declaration"){
        heading(numbering:none)[Acknowledgements]
        if available("acknowledgements"){s("acknowledgements");parbreak()}
        if available("ai-declaration"){s("ai-declaration");parbreak()}
      }
      sect("Funding statement","funding")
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
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:1.27cm)}else{s("bib_manual")}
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
  if mode=="title"{title();if named{ident();declarations();sect("Originality statement","originality")}}
  else if mode=="response"{title(t:[Response to reviewers]);s("revision-letter")}
  else if mode=="policy"{title(t:[Key findings and policy relevance]);s("key-findings")}
  else if mode=="cover"{
    if named{title();ident();sect("Cover letter","cover-letter");sect("AI declaration","ai-declaration");sect("Revision explanation","revision-letter")}
  }
  else if mode=="references"{refs()}
  else if mode=="supplement"{
    title(t:[Supporting material]);title()
    if available("supplement"){s("supplement")}
    if available("bib_manual"){s("bib_manual")}
  }else{
    title();if named and people.len()>0{block(width:100%,align(center,people.map(a=>a.name).join(", ")))};abstract()
    body-flow();s("tables");s("figures")
    if mode=="complete" and named{ident();declarations();sect("Originality statement","originality")}else{
      let suffix=if named{""}else{"-blind"}
      for (lab,k) in (("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability")){sect(lab,k+suffix)}
      sect("AI use in methods or acknowledgments",if named{"ai-declaration"}else{"ai-declaration-blind"})
      if named and ("acknowledgements","funding","conflicts","originality","author-positions").any(available){block([Author declarations are supplied on the separate title page.])}
    }
    appendices();sect("Notes","notes")
    if mode=="complete"{refs()}
    else if available("bib_manual"){s("bib_manual");parbreak()}
    if mode=="complete"{
      if named{sect("Cover letter","cover-letter");sect("Revision explanation","revision-letter")};sect("Key findings and policy relevance","key-findings")
      if available("supplement"){pagebreak(weak:true);sect("Supporting material","supplement")}
    }else{
      if named and (available("cover-letter") or available("revision-letter")){block(width:100%,above:6pt,text(style:"italic",[The accompanying letter is supplied separately.]))}
      if available("supplement"){block(width:100%,above:6pt,text(style:"italic",[Supporting material is supplied separately.]))}
      if available("key-findings"){block([Key findings and policy relevance are supplied separately.])}
    }
  }
}
