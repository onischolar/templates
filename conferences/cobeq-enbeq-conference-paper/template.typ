#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}

  let pt=meta.lang_code=="pt"
  let es=meta.lang_code=="es"
  let tr(a,b)=if pt{a}else if es{
    let labels=("Acknowledgments":[Agradecimientos],"Funding":[Financiación],"Author contributions":[Contribuciones de autoría],"Competing interests":[Conflictos de intereses],"Ethics":[Ética],"Data availability":[Disponibilidad de datos],"AI use":[Uso de IA],"References":[Referencias],"Appendix":[Apéndice],"Supplementary material":[Material suplementario])
    labels.at(b.text,default:b)
  }else{b}
  set page(paper:"a4",margin:(top:40mm,bottom:25mm,left:25mm,right:25mm),header:align(center,block(width:100%,{
    set par(justify:false,first-line-indent:0pt)
    text(size:14pt,weight:"bold",g("conference_name",d:"COBEQ / ENBEQ"))
    if has(g("conference_details")){linebreak();text(size:10pt,g("conference_details"))}
  })),header-ascent:18mm,footer:context{
    line(length:100%,stroke:(paint:rgb("#289353"),thickness:3pt))
    align(right,text(size:10pt,counter(page).display()))
  },footer-descent:3mm)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1cm,all:true),leading:1.8pt,spacing:5.8pt)
  set heading(numbering:"1.1")
  show heading:set text(size:14pt,weight:"bold")
  show heading.where(level:1):it=>context{
    block(width:100%,above:6pt,below:6pt,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      if it.numbering!=none{grid(columns:(8mm,1fr),numbering(it.numbering,..counter(heading).at(it.location())),upper(it.body))}else{upper(it.body)}
    })
  }
  show heading.where(level:2):it=>context{
    block(width:100%,above:6pt,below:6pt,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      if it.numbering!=none{grid(columns:(10mm,1fr),numbering(it.numbering,..counter(heading).at(it.location())),it.body)}else{it.body}
    })
  }
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set heading(numbering:none)
  show heading.where(level:3):it=>text(size:12pt,weight:"bold",[ #underline(it.body): ])
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,style:"italic")
  set math.equation(numbering:"(1)")
  set figure.caption(position:top)
  set figure(gap:6pt)
  show:oni-figures
  show figure.caption:set text(size:12pt,style:"italic")
  show figure.caption:set block(width:100%,sticky:true,above:4pt,below:4pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  {
    set par(first-line-indent:0pt,justify:true,leading:1.8pt,spacing:1.8pt)
    if has(meta.title){v(13.8pt);block(width:100%,below:24pt,text(size:16pt,weight:"bold",hyphenate:false,upper(meta.title)))}
    if named and authors.len()>0{
      let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      let units=authors.map(unit).flatten().dedup()
      block(width:100%,align(center,{set par(justify:false);authors.map(a=>[#a.name#if unit(a).len()>0{super(unit(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}]).join(", ")}))
      v(10pt)
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      let a=authors.at(calc.max(1,g("contact_author_number",d:1))-1,default:none)
      if a!=none and has(a.at("email",default:"")){block(width:100%,align(center,[#if pt{[E-mail para contato:]}else if es{[Correo de contacto:]}else{[Contact email:]} #link("mailto:"+a.email,a.email)]))}
    }
  }
  if has(s("abstract")){
    block(width:100%,above:18pt,below:8pt,inset:(left:1cm,right:1cm),{
      set par(justify:true,first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      emph([#h(-1cm)#if pt{[RESUMO]}else if es{[RESUMEN]}else{[ABSTRACT]} – #s("abstract")])
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,above:5pt,inset:(left:1cm,right:1cm),{set par(first-line-indent:0pt);emph([#if pt{[Palavras-chave:]}else if es{[Palabras clave:]}else{[Keywords:]} #meta.keywords_list.join(", ")])})
  }
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,))}
  s("tables");s("figures")
  if has(s("nomenclature")){heading[ #if pt{[NOMENCLATURA]}else if es{[NOMENCLATURA]}else{[NOMENCLATURE]} ];s("nomenclature")}
  if named{sec("acknowledgements",tr([Agradecimentos],[Acknowledgments]));sec("funding",tr([Financiamento],[Funding]))}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},tr([Contribuições],[Author contributions]))
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflito de interesses],[Competing interests]))
  sec(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics]))
  sec(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability]))
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},tr([Uso de IA],[AI use]))

  if has(s("bibliography")) or has(s("bib_manual")){
    heading(tr([Referências],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:1cm)}else{s("bib_manual")}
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
        oni-run-in-headings(parts.slice(start,end).join(),levels:(3,))
      }
    }
  }


  sec("supplementary",tr([Material suplementar],[Supplementary material]))
}
