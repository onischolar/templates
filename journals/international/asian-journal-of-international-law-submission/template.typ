#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(x:.5cm))
  show quote.where(block:true):set text(size:10pt)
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
  set par(first-line-indent:(amount:.5cm,all:false),leading:8.7pt,spacing:8.7pt,justify:false)
  set enum(numbering:"1.")
  set list(indent:.5cm)
  set enum(indent:.5cm)
  set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==4{numbering("(a)",n.last())}else if n.len()<=3{numbering(("I.","A.","1.").at(n.len() - 1),n.last())}else{none}})
  show heading.where(level:4):h=>context{text(weight:"regular",style:"italic",[#counter(heading).display(h.numbering) #h.body: ])}
  show heading.where(level:5):set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:5)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:5)):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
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
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show raw.where(block:true):oni-raw-block
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,above:12pt,below:6pt,sticky:true,align(center,text(size:12pt,weight:"bold",style:"italic",t)))}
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
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let abstract()={
    if available("abstract"){
      block(width:100%,inset:(x:.5cm),{
        set text(size:10pt,style:"normal")
        set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
        s("abstract")
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let body-flow()={
    let b=s("body")
    if not has(b){return}
    let parts=b.at("children",default:(b,))
    let p=parts.position(x=>x.func()==heading)
    if p!=none and parts.at(p).at("depth",default:1)==1 and lower(number-text(parts.at(p).body))=="introduction"{
      {
        set heading(numbering:none)
        show heading:none
        parts.slice(0,p+1).join()
      }
      counter(heading).update(0)
      oni-run-in-headings(parts.slice(p+1).join(),levels:(4,))
    }else{oni-run-in-headings(b,levels:(4,))}
  }
  let declarations()={
    if named{
      sect(t("Contribución de los autores","Author contributions"),"author-contributions")
      sect("Acknowledgements","acknowledgements")
      sect("Funding statement","funding")
    }
    let suffix=if named{""}else{"-blind"}
    if named{sect("Author biography","author-biography")}
    for (a,b,k) in (("Aprobación ética","Ethics approval","ethics"),("Consentimiento","Consent","consent"),("Declaración de IA","AI declaration","ai-declaration")){sect(t(a,b),k+suffix)}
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
    if named{title();ident();sect("Cover letter","cover-letter");sect("Revision explanation","revision-letter")}
  }
  else if mode=="references"{refs()}
  else if mode=="supplement"{
    title(t:[Supporting material]);title()
    if available("supplement"){s("supplement")}else{s("body")}
    if available("bib_manual"){s("bib_manual")}
  }else{
    title();if named and people.len()>0{block(width:100%,align(center,people.map(a=>a.name).join(", ")))};abstract()
    body-flow();s("tables");s("figures")
    if named{ident()}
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
