#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let code=meta.lang_code.split("-").first()
  let primary=if code in ("es","en","pt"){code}else{"es"}
  let tr(es,en,pt)=if primary=="es"{es}else if primary=="pt"{pt}else{en}
  let lead=if g("body_spacing",d:"one-and-half")=="single"{1.8pt}else{8.7pt}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:3cm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  set heading(numbering:none)
  show heading:set align(left)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote.entry(gap:1.5pt)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:true)
  show: oni-figures
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let title()={
    let titles=(("es",g("title_es")),("en",g("title_en")),("pt",g("title_pt")))
    if has(meta.title){block(width:100%,sticky:true,above:6pt,below:lead,align(center,strong(upper(meta.title))))}
    for (c,v) in titles{
      if has(v) and v!=meta.title {block(width:100%,sticky:true,above:lead,below:lead,align(center,strong(upper(v))))}
    }
  }
  let ident()=if named{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    for a in people{
      block(width:100%,sticky:true,align(center,strong(a.name)))
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{align(center,units.join("; "))}
      let vals=((tr("Correo electrónico","Email","E-mail"),a.at("email",default:"")),("ORCID",a.at("orcid",default:"")))
      for (lab,v) in vals{if has(v){align(center,[#lab: #v])}}
      if a.at("corresponding",default:false){align(center,tr([Autor de correspondencia],[Corresponding author],[Autor correspondente]))}
      if has(a.at("present_address",default:"")){align(center,[#tr("Dirección actual","Present address","Endereço atual"): #a.present_address])}
    }
    sect(tr("Identificadores Scopus","Scopus identifiers","Identificadores Scopus"),"scopus-identifiers")
    sect(tr("Biografía","Author information","Biografia"),"author-biography")
    sect(tr("Correspondencia","Correspondence","Correspondência"),"contact-details")
    sect(tr("Datos de dirección actual","Present address details","Dados de endereço atual"),"present-address")
  }
  let abs(c)={
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
    let legacy=if c==primary{s("abstract")}else{none}
    let native=s("abstract-"+c)
    let label=if c=="es"{"Resumen"}else if c=="pt"{"Resumo"}else{"Abstract"}
    let kl=if c=="es"{"Palabras clave"}else if c=="pt"{"Palavras-chave"}else{"Keywords"}
    if has(legacy) or has(native){
      block(width:100%,above:6pt,below:1.8pt,sticky:true,strong(label))
      if has(legacy){legacy;parbreak()}
      if has(native){native;parbreak()}
    }
    let kv=if c==primary{meta.keywords_list}else{()}
    let extra=g("keywords_"+c)
    if kv.len()>0 or has(extra){block(width:100%,above:4pt,below:4pt,[#strong(kl): #if kv.len()>0{kv.join("; ")}#if has(extra){if kv.len()>0{[; ]};extra}])}
  }
  let abstract()={abs(primary);for c in ("es","en","pt").filter(c=>c!=primary){abs(c)}}
  let declarations()={
    if named{
      sect(tr("Contribuciones de los autores","Author contributions","Contribuições dos autores"),"author-contributions")
      sect(tr("Agradecimientos","Acknowledgements","Agradecimentos"),"acknowledgements")
      sect(tr("Financiación","Funding","Financiamento"),"funding")
    }
    for (l,k) in ((tr("Conflicto de intereses","Competing interests","Conflito de interesses"),"conflicts"),(tr("Consideraciones éticas","Ethical considerations","Considerações éticas"),"ethics"),(tr("Disponibilidad de datos","Data availability","Disponibilidade de dados"),"data-availability"),(tr("Declaración de IA","AI declaration","Declaração de IA"),"ai-declaration")){
      sect(l,if named{k}else{k+"-blind"})
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,tr("Referencias","References","Referências"))
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1.27cm)}else{s("bib_manual")}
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
        let prefix=tr("Apéndice","Appendix","Apêndice")
        set heading(supplement:[#prefix],numbering:(..n)=>if n.pos().len()==1{[#prefix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading([])}
        parts.slice(start,stop).join()
      }
    }
  }
  if mode=="title"{title();ident();abstract();declarations()}
  else if mode=="cover"{if named{title();ident();sect(tr("Solicitud de publicación","Publication request","Pedido de publicação"),"cover-letter")}}
  else if mode=="references"{refs()}
  else{
    title();ident();abstract()
    s("body");s("tables");s("figures")
    sect(tr("Leyendas de figuras","Figure legends","Legendas de figuras"),"figure-legends")
    declarations()
    sect(tr("Notas","Notes","Notas"),"notes")
    refs()
    appendices()
    if available("supplement"){sect(tr("Material suplementario","Supplementary material","Material suplementar"),"supplement")}
    sect(tr("Leyendas suplementarias","Supplementary captions","Legendas suplementares"),"supplementary-caption")
    if mode=="complete" and named{sect(tr("Solicitud de publicación","Publication request","Pedido de publicação"),"cover-letter")}
    else if named and available("cover-letter"){block(width:100%,text(style:"italic",tr([La solicitud de publicación se presenta por separado.],[The publication request is supplied separately.],[O pedido de publicação é apresentado separadamente.])))}
  }
}
