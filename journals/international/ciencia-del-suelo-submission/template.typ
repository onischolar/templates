#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang",default:"es-AR").split("-").first()
  let tr(es,en,pt)=if lang=="en"{en}else if lang=="pt"{pt}else{es}
  show: oni-figures.with(translated:(image:if lang=="en"{[Figura]}else{[Figure]},table:if lang=="en"{[Tabla]}else{[Table]}))
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-sans,size:11pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set text(hyphenate:false)
  set par(justify:false,first-line-indent:(amount:12.5mm,all:true),leading:14.3pt,spacing:14.3pt)
  set par.line(numbering:if m("line_numbers",default:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt)
  show table:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"regular")
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2)):set block(width:100%,above:25.3pt,below:14.3pt,sticky:true)
  show heading.where(level:1):it=>upper(it.body)
  show heading.where(level:3):it=>[#h(-12.5mm)#underline(it.body): ]
  show heading.where(level:4):it=>[#h(-12.5mm)#emph(it.body): ]
  show heading.where(level:5):it=>[#h(-12.5mm)#emph(it.body): ]
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt,justify:false)
  let title(t)=if has(t){block(width:100%,sticky:true,upper(t))}
  let titles()={
    title(m("title"))
    let alt=if lang=="en"{m("title_es")}else{m("title_en")}
    if alt!=m("title"){title(alt)}
    if has(m("short_title")){block(width:100%,m("short_title"))}
  }
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let people-info()=if people.len()>0{
    set par(first-line-indent:0pt)
    for a in people{
      a.name
      parbreak()
      for u in a.at("affiliation_list",default:()){
        if has(u.at("name",default:"")){u.name;parbreak()}
      }
      if has(a.at("email",default:"")){a.email;parbreak()}
      if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
    }
  }
  let merge(a,b)={if has(a){a};if has(b) and b!=a{if has(a){parbreak()};b}}
  let front()={
    set par(first-line-indent:0pt)
    let es-ab=if lang=="es"{merge(s("abstract"),s("abstract-es"))}else{s("abstract-es")}
    let en-ab=if lang=="en"{merge(s("abstract"),s("abstract-en"))}else{s("abstract-en")}
    let pt-ab=if lang=="pt"{merge(s("abstract"),s("abstract-pt"))}else{s("abstract-pt")}
    let es-keys=if lang=="es"{(m("keywords_list",default:()).join(", "),m("keywords_es")).filter(has).dedup().join(", ")}else{m("keywords_es")}
    let en-keys=if lang=="en"{(m("keywords_list",default:())+m("keywords_en_list",default:())).dedup()}else{m("keywords_en_list",default:())}
    let pt-keys=if lang=="pt"{m("keywords_list",default:())}else{()}
    let esp()={field([RESUMEN],if has(es-ab){text(lang:"es",es-ab)});if has(es-keys){block(width:100%)[#strong[Palabras clave:] #es-keys]}}
    let eng()={field([ABSTRACT],if has(en-ab){text(lang:"en",en-ab)});if has(en-keys){block(width:100%)[#strong[Keywords:] #en-keys.join(", ")]}}
    let por()={field([RESUMO],if has(pt-ab){text(lang:"pt",pt-ab)});if has(pt-keys){block(width:100%)[#strong[Palavras-chave:] #pt-keys.join(", ")]}}
    if lang=="en"{eng();esp();por()}else if lang=="pt"{por();eng();esp()}else{esp();eng();por()}
  }
  let authorfile()={
    titles()
    people-info()
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Apéndice],[Appendix],[Apêndice]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context align(center,[#tr([Apéndice],[Appendix],[Apêndice]) #counter(heading).display("A") #it.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if mode=="title-page"{authorfile()}else{
    titles()
    people-info()
    front()
    field(tr([Abreviaturas],[Abbreviations],[Abreviaturas]),s("abbreviations"))
    if has(s("body")){
      show footnote:n=>[ (#tr("Nota al pie no admitida; integre esta información al texto","Footnote not accepted; integrate this information into the text","Nota de rodapé não aceita; integre este conteúdo ao texto"): #n.body)]
      show table:it=>{show footnote:n=>[ (#n.body)];it}
      oni-run-in-headings(s("body"),levels:(3,4,5))
    }
    s("tables")
    s("figures")
    if not blind{field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),s("acknowledgements"))}
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[References],[Referências]))
      render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt,hanging-indent:12.5mm)
    }
    appendix()
    if not blind{
      if mode=="complete" and (people.len()>0){pagebreak(weak:true);authorfile()}
    }
  }
}
