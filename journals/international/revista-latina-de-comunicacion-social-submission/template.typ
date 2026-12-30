#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(left:1.27cm))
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
  set page(paper:"a4",margin:(top:2.87cm,bottom:1.87cm,left:1.31cm,right:.81cm),numbering:"1",number-align:bottom+right)
  set text(font:("Calibri",)+latin-sans,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:13.8pt,justify:true)
  set heading(numbering:"1.1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(supplement:t([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:t([Figura],[Figure]))
  set figure.caption(position:top)
  show figure.caption:set text(size:12pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show table.cell:set text(size:10pt)
  show footnote.entry:set text(size:10pt)
  show raw.where(block:true):oni-raw-block
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let title(c,spanish:false)=if has(c){block(width:100%,above:12pt,below:6pt,sticky:true,align(center,text(size:if spanish{24pt}else{18pt},weight:if spanish{"bold"}else{"regular"},c)))}
  let titles()={
    let st=if es{meta.title}else{g("title_es")}
    let en=if es{g("title_en")}else{meta.title}
    title(st,spanish:true)
    title(en)
    let extra=if es{g("title_es")}else{g("title_en")}
    if has(extra) and extra not in (st,en){title(extra)}
  }
  let ident()=if named{
    set par(first-line-indent:0pt,justify:false)
    for a in people{
      block(width:100%,sticky:true,[#strong(a.name)#if a.at("corresponding",default:false){footnote(t([Autor de correspondencia],[Corresponding author]))}#if has(a.at("present_address",default:"")){footnote([#t("Dirección actual","Present address"): #a.present_address])}])
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(text(font:("Calibri Light",)+latin-sans,units.join("; ")))}
      for (lab,v) in ((t("Dirección","Address"),a.at("address",default:"")),(t("Correo electrónico","Email"),a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#lab: #v])}}
    }
    sect(t("Dirección actual (detalles)","Present address details"),"present-address")
    if available("funding-summary"){block(width:100%,text(size:11pt,style:"italic",s("funding-summary")))}
  }
  let abstract(code,primary)={
    let legacy=if primary{s("abstract")}else{none}
    let native=s("abstract-"+code)
    let fields=(("introduction","Introducción","Introduction"),("methods","Metodología","Methodology"),("results","Resultados","Results"),("discussion","Discusión","Discussion"),("conclusions","Conclusiones","Conclusions"))
    let pieces=()
    for (key,sp,en) in fields{
      let vals=if primary{(s("abstract-"+key),s("abstract-"+code+"-"+key))}else{(s("abstract-"+code+"-"+key),)}
      let vals=vals.filter(has)
      if vals.len()>0{pieces.push([#strong(if code=="es"{sp}else{en}): #vals.join([ ])])}
    }
    if has(legacy) or has(native) or pieces.len()>0{
      set text(size:12pt)
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      block(width:100%,above:12pt,below:12pt,sticky:true,strong(if code=="es"{"RESUMEN"}else{"ABSTRACT"}))
      if has(legacy){legacy;parbreak()}
      if has(native){native;parbreak()}
      if pieces.len()>0{pieces.join([ ]);parbreak()}
    }
    let key=g("keywords_"+code)
    let keys=if primary{meta.keywords_list}else{()}
    if has(key) or keys.len()>0{
      block(width:100%,above:4pt,below:12pt,[#strong(if code=="es"{"Palabras clave:"}else{"Keywords:"}) #if keys.len()>0{keys.join("; ")}#if has(key){if keys.len()>0{[; ]};key}])
    }
  }
  let declarations()={
    if named{
      sect(t("Contribución de los autores","Author contributions"),"author-contributions")
      sect(t("Financiación","Funding"),"funding")
      sect(t("Agradecimientos","Acknowledgements"),"acknowledgements")
    }
    let suffix=if named{""}else{"-blind"}
    for (a,b,k) in (("Aprobación ética","Ethics approval","ethics"),("Consentimiento","Consent","consent"),("Declaración de IA","AI declaration","ai-declaration")){sect(t(a,b),k+suffix)}
    if available("conflicts"+suffix){sect(t("Conflicto de intereses","Conflict of interest"),"conflicts"+suffix)}
    else if g("conflict_status")=="none"{heading(numbering:none,t("Conflicto de intereses","Conflict of interest"));t([Los autores declaran que no existe conflicto de intereses.],[The authors declare no conflicts of interest.]);parbreak()}
    if named{sect(t("Autores/as","Authors"),"author-biography")}
    sect(t("Material suplementario","Supplementary material"),"supplement-description")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,t("Referencias","References"))
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:1.27cm)}else{s("bib_manual")}
  }
  let appendices()=if available("appendix"){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=str(i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation,heading){counter(c).update(0)}
      {
        set figure(numbering:n=>[#letter.#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:t([Apéndice],[Appendix]),numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,align(center,strong([#t("Apéndice","Appendix") #letter#if has(h.body) and h.body not in ([Appendix],[Apéndice]){[. #h.body]}])))
        if cuts.len()==0{heading(t("Apéndice","Appendix"))}
        pieces.slice(start,stop).join()
      }
    }
  }
  if mode=="appendix"{
    title(t("Anexos","Appendices"));title(meta.title);appendices();if not available("appendix"){s("body")};refs()
  }else if mode=="supplement"{
    title(t("Material suplementario","Supplementary material"));title(meta.title)
    if available("supplement"){s("supplement")}else{s("body")}
    refs()
  }else{
    titles();ident()
    abstract("es",es)
    abstract("en",not es)
    s("body")
    s("figures");s("tables")
    refs()
    declarations()
    if available("appendix"){
      if mode=="complete"{pagebreak(weak:true);appendices()}
      else{block(width:100%,above:6pt,text(style:"italic",t([Los anexos se presentan en una separata.],[Appendices are submitted separately.]))) }
    }
    if available("supplement"){
      if mode=="complete"{pagebreak(weak:true);sect(t("Material suplementario","Supplementary material"),"supplement")}
      else{block(width:100%,above:6pt,text(style:"italic",t([El material suplementario se presenta en un archivo independiente.],[Supplementary material is submitted as a separate file.])))}
    }
  }
}
