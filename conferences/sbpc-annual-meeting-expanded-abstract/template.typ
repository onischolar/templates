#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let pt=meta.lang_code=="pt"
  let es=meta.lang_code=="es"
  let tr(a,b)=if pt{a}else if es{
    let labels=("Acknowledgments":[Agradecimientos],"Funding":[Financiación],"Author contributions":[Contribuciones de autoría],"Competing interests":[Conflictos de intereses],"Ethics":[Ética],"Data availability":[Disponibilidad de datos],"AI use":[Uso de IA],"References":[Referencias],"Appendix":[Apéndice],"Supplementary material":[Material suplementario],"Source not provided.":[Fuente no indicada.])
    labels.at(b.text,default:b)
  }else{b}
  let mode=g("document_part",d:"complete")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(top:15mm,left:20mm,right:15mm,bottom:16mm),header:align(center,text(font:latin-serif,size:10pt,fill:rgb("#5B9BD5"),g("conference_name",d:"Reunião Anual da SBPC"))),header-ascent:1mm,footer:align(right,text(size:10pt,context counter(page).display())),footer-descent:3mm)
  set text(font:("Arial",)+latin-sans,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1.27cm,all:false),leading:1.5pt,spacing:1.5pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold",fill:rgb("#C00000"))
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:11.5pt,below:1.5pt,sticky:true)
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure:set block(above:8pt,below:8pt)
  set figure(gap:6pt)
  show:oni-figures
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  let legal=mode=="submission"
  let title=if has(g("scientific_name")) and meta.title.contains(g("scientific_name")){
    meta.title.split(g("scientific_name")).map(upper).join(emph(g("scientific_name")))
  }else{upper(meta.title)}
  {
    set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
    if has(g("knowledge_area")){block(width:100%,below:8pt,align(center,g("knowledge_area")))}
    if has(meta.title){block(width:100%,below:8pt,sticky:true,align(center,strong(title)))}
    if named{
      let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      let units=authors.map(unit).flatten().dedup()
      if authors.len()>0{
        block(width:100%,align(center,authors.map(a=>[#a.name#if unit(a).len()>0{super(unit(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}]).join(", ")))
      }
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#(i+1). #u]))}
      if has(g("supervisor")){block(width:100%,align(center,[#g("supervisor") — Orientador(a)]))}
    }
  }
  if has(s("abstract")){heading[Resumo];s("abstract")}
  if meta.keywords_list.len()>0{
    if legal{notice([As palavras-chave não fazem parte do modelo SBPC. Veja a prova completa.])}
    else{block(width:100%,above:5pt)[#strong[Palavras-chave:] #meta.keywords_list.join(", ")]}
  }
  let frontfield(label,value)=if has(value){block(width:100%,above:11.5pt,{set par(first-line-indent:0pt);text(weight:"bold",fill:rgb("#C00000"),label);[ #value]})}
  frontfield([Autorização legal:],g("legal_authorization"))
  if named{frontfield([Apoio financeiro:],s("funding"));frontfield([Trabalho selecionado para a JNIC:],g("jnic_institution"))}
  for (k,label) in (("abstract-background",[Introdução]),("abstract-methods",[Metodologia]),("abstract-results",[Resultados e Discussão]),("abstract-conclusions",[Conclusões])){
    if has(s(k)){heading(label);s(k)}
  }
  s("body");s("tables");s("figures")
  if not legal{
  if named{sec("acknowledgements",tr([Agradecimentos],[Acknowledgments]))}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},tr([Contribuições],[Author contributions]))
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflito de interesses],[Competing interests]))
  sec(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics]))
  sec(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability]))
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},tr([Uso de IA],[AI use]))
  }else{
    if (not meta.is_blind and has(s("acknowledgements"))) or ("author-contributions","anonymous-author-contributions","competing-interests","anonymous-competing-interests","data-availability","anonymous-data-availability","ai-use","anonymous-ai-declaration","ethics","anonymous-ethics").any(k=>has(s(k))){
      notice([As declarações adicionais estão disponíveis na prova completa; não integram o resumo expandido da SBPC.])
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading[Referências]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:1.35pt,entry-spacing:1.35pt,hanging-indent:0pt)}else{s("bib_manual")}
  }
  if legal{
    if has(s("appendix")) or has(s("supplementary")){notice([Apêndices e material suplementar não integram o modelo SBPC. Consulte a prova completa.])}
  }else{
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr([Apêndice],[Appendix]))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([#tr([Apêndice],[Appendix]) #letter. #it.body]))
        if cuts.len()==0{heading(level:1,tr([Apêndice],[Appendix]))}
        parts.slice(start,end).join()
      }
    }
  }
    sec("supplementary",[Material suplementar])
  }
}
