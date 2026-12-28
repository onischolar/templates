#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let pt=meta.lang_code=="pt"
  let tr(a,b)=if pt{a}else{b}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(top:35mm,bottom:25mm,left:30mm,right:30mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:2.2pt,spacing:8.2pt,justify:true,first-line-indent:1.27cm)
  set heading(numbering:if g("number_sections",d:"on")=="on"{"1.1."}else{none})
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,above:12pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set text(size:13pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>context{
    let cap=text(font:("Helvetica",)+latin-sans,size:10pt,weight:"bold")[#c.supplement #c.counter.display(c.numbering). #c.body]
    let long=measure(cap).width>15cm
    block(width:100%,sticky:true,above:6pt,below:6pt,inset:(left:if long{.8cm}else{0pt},right:if long{.8cm}else{0pt}),{
      set par(justify:long,first-line-indent:0pt,leading:2pt)
      align(if long{left}else{center},cap)
    })
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:2.2pt,spacing:4pt)
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let notice(x)=block(width:100%,text(style:"italic",x))
  block(width:100%,sticky:true,above:12pt,below:12pt,align(center,{set par(justify:false,first-line-indent:0pt);text(size:16pt,weight:"bold",meta.title)}))
  if named and authors.len()>0{
    let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
    let all=authors.map(units).flatten().dedup()
    block(width:100%,sticky:true,below:12pt,align(center,strong(authors.map(a=>[#a.name#let ns=units(a).map(u=>str(all.position(x=>x==u)+1));#if ns.len()>0{super(ns.join(","))}]).join(", "))))
    for (i,u) in all.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
    let emails=authors.map(a=>a.at("email",default:"")).filter(has)
    if emails.len()>0{block(width:100%,above:6pt,below:6pt,align(center,text(font:("Courier New",)+mono-stack,size:10pt,emails.join(", "))))}
  }
  let abs(a,l)=if has(a){
    block(width:100%,inset:(left:.8cm,right:.8cm),above:6pt,below:6pt,{
      set par(first-line-indent:0pt)
      emph([#strong(l) #a])
    })
  }
  if pt{abs(s("abstract-en"),[Abstract.]);if not has(s("abstract-en")) and has(s("body")){notice([Resumo em inglês não preenchido.])};abs(s("abstract"),[Resumo.])
    if has(s("abstract-pt")) and s("abstract-pt")!=s("abstract"){abs(s("abstract-pt"),[Resumo (adicional).])}
  }else{abs(s("abstract"),[Abstract.]);if has(s("abstract-en")) and s("abstract-en")!=s("abstract"){abs(s("abstract-en"),[Additional abstract.])};if has(s("abstract-pt")){if mode=="complete"{abs(s("abstract-pt"),[Resumo.])}else{notice([The Portuguese abstract is available in the Complete proof export; English papers contain only the English abstract.])}}}
  if meta.keywords_list.len()>0{block(width:100%,inset:(left:.8cm,right:.8cm),[#strong(tr([Palavras-chave.],[Keywords.])) #meta.keywords_list.join(", ")])}
  if mode=="abstract"{
    if ("body","appendix","bibliography","bib_manual","tables","figures","supplementary").any(k=>has(s(k))){notice(tr([O restante do manuscrito está na exportação Artigo completo.],[The rest of the manuscript is available in the Full paper export.]))}
    return
  }
  s("body");s("tables");s("figures")
  if named{sec("acknowledgements",tr([Agradecimentos],[Acknowledgments]));sec("funding",tr([Financiamento],[Funding]))}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},tr([Contribuições],[Author contributions]))
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflito de interesses],[Competing interests]))
  sec(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics]))
  sec(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability]))
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},tr([Uso de IA generativa],[Generative AI use]))
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr([Referências],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:2.2pt,entry-spacing:8.2pt,hanging-indent:.5cm)}else{s("bib_manual")}
  }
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
  sec("supplementary",tr([Material suplementar],[Supplementary material]))
}
