#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang",default:"en").split("-").first()
  let tr(es,en,pt)=if lang=="en"{en}else if lang=="pt"{pt}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:lang,hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:(11pt * 0.725),spacing:(11pt * 0.725))
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set align(left)
  show math.equation.where(block:true):set block(above:(11pt * 1.725),below:(11pt * 1.725))
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:(11pt * 1.725),below:(11pt * 0.725),sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:(11pt * 0.725),spacing:(11pt * 0.725),justify:false)
  let title(t)=if has(t){block(width:100%,sticky:true,align(center,text(size:11pt,weight:"bold",t)))}
  let titles()={
    title(if lang=="en"{m("title")}else{m("title_en")})
  }
  let field(label,value)=if has(value){block(width:100%,sticky:true,above:8pt,below:4pt,strong(label));value;parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let people-info()=if people.len()>0{
    set par(first-line-indent:0pt)
    people.map(a=>[#a.name#if orgs.len()>1 and units(a).len()>0{[(#units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))]}]).join([; ])
    parbreak()
    for (i,u) in orgs.enumerate(){[#if orgs.len()>1{[(#(i+1)) ]}#u];parbreak()}
    for a in people{if has(a.at("email",default:"")){[(#a.email)];parbreak()}}
  }
  let merge(a,b)={if has(a){a};if has(b) and b!=a{if has(a){parbreak()};b}}
  let front()={
    set par(first-line-indent:0pt)
    let es-ab=if lang=="es"{merge(s("abstract"),s("abstract-es"))}else{s("abstract-es")}
    let en-ab=if lang=="en"{merge(s("abstract"),s("abstract-en"))}else{s("abstract-en")}
    let pt-ab=if lang=="pt"{merge(s("abstract"),s("abstract-pt"))}else{s("abstract-pt")}
    let es-keys=if lang=="es"{(m("keywords_list",default:()).join("; "),m("keywords_es")).filter(has).dedup().join("; ")}else{m("keywords_es")}
    let en-keys=if lang=="en"{(m("keywords_list",default:())+m("keywords_en_list",default:())).dedup()}else{m("keywords_en_list",default:())}
    let pt-keys=if lang=="pt"{(m("keywords_list",default:()).join("; "),m("keywords_pt")).filter(has).dedup().join("; ")}else{m("keywords_pt")}
    field([Abstract],if has(en-ab){text(lang:"en",en-ab)})
    if has(en-keys){block(width:100%)[#strong[Keywords:] #en-keys.filter(has).map(x=>upper(x.slice(0,1))+x.slice(1)).join("; ")]}
    title(if lang=="es"{m("title")}else{m("title_es")})
    field([Resumen],if has(es-ab){text(lang:"es",es-ab)})
    if has(es-keys){block(width:100%)[#strong[Palabras clave:] #es-keys.split("; ").map(x=>if has(x){upper(x.slice(0,1))+x.slice(1)}else{x}).join("; ")]}
    title(if lang=="pt"{m("title")}else{m("title_pt")})
    field([Resumo],if has(pt-ab){text(lang:"pt",pt-ab)})
    if has(pt-keys){block(width:100%)[#strong[Palavras-chave:] #pt-keys]}
  }
  let authorfile()=if not blind{
    titles()
    people-info()
    if has(m("short_title")){[#strong[Short title:] #m("short_title")]}
    field([Author biographies],s("author-bio"))
    field([Suggested reviewers],s("reviewer-suggestions"))
    field([Confirmation of authorship and publication rights],s("authorship-confirmation"))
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
  if mode=="author-details"{if blind{titles()}else{authorfile()}}
  else{
    titles()
    people-info()
    front()
    s("body")
    s("tables")
    s("figures")
    field([List of abbreviations],s("abbreviations"))
    if not blind{field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),s("acknowledgements"))}
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[References],[Referências]))
      render-bib(s("bibliography"),size:11pt,leading:(11pt * 0.725),entry-spacing:(11pt * 0.725),hanging-indent:0.5in)
    }
    appendix()
    if not blind{
      if mode=="complete"{if people.len()>0 or has(s("author-bio")) or has(s("reviewer-suggestions")) or has(s("authorship-confirmation")){pagebreak(weak:true);authorfile()}}
      else if has(s("author-bio")) or has(s("reviewer-suggestions")) or has(s("authorship-confirmation")){block(width:100%)[#tr("La información complementaria se incluye en la exportación «Información de autoría y envío».","The supplementary author and submission information is in the Author and submission information export.","Os dados complementares estão na exportação de informações de autoria e envio.")]}
    }
  }
}
