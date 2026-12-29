#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let code=m("lang_code",d:"es")
  let tr(a,b)=if code=="es"{a}else{b}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:(top:3cm,bottom:4cm,left:4cm,right:3cm),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:code)
  set par(justify:true,first-line-indent:1em,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:27.6pt,below:15.6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table]))
  set figure.caption(position:top)
  show: oni-figures.with(layout:p=>{
    if p.kind in (image,table){
      if has(p.title){
        block(width:100%,sticky:true,above:12pt,below:6pt,{
          set align(left)
          set par(first-line-indent:0pt,justify:false)
          strong(p.number)
          linebreak()
          emph(p.title)
          if has(p.translated){linebreak();emph(p.translated)}
        })
      }
      p.body
      if has(p.note){
        block(width:100%,above:5pt,{
          set align(left)
          set par(first-line-indent:0pt,justify:false)
          p.note
        })
      }
      if has(p.footnotes){p.footnotes}
    }else{
      p.body
      if has(p.caption){p.caption}
      if has(p.note){p.note}
      if has(p.footnotes){p.footnotes}
    }
  })
  let field(t,c,numbered:false)=if has(c){
    if numbered{heading(t)}else{heading(numbering:none,outlined:false,t)}
    c
    parbreak()
  }
  let safe(k)=if blind{s(k+"-blind")}else{s(k)}
  let title-for(k)=if k==code{meta.title}else if k=="es"{m("title_es")}else if k=="en"{m("title_en")}else{""}
  let abs-for(k)=if k==code{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let keys-for(k)=if k==code{meta.keywords_list.join(", ")}else if k=="es"{m("keywords_es")}else if k=="en"{meta.keywords_en_list.join(", ")}else{""}
  let titles()={
    set par(justify:false,first-line-indent:0pt)
    for k in ("es","en",code).dedup(){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,below:15.6pt,align(center,text(size:if k=="es"{14pt}else{12pt},weight:"bold",t)))}
    }
  }
  let identities()=if not blind{
    set par(first-line-indent:0pt,justify:false)
    let locations=m("author_location").split(";")
    for (i,a) in people.enumerate(){
      block(width:100%,above:13.8pt,align(center,[#a.name#if i==0 and has(s("author-bio")){footnote(s("author-bio"))}]))
      let affiliation=a.at("affiliation_list",default:()).map(u=>u.name)
      let location=locations.at(i,default:"")
      if has(location){affiliation.push(location)}
      if affiliation.len()>0{block(width:100%,align(center,affiliation.join(", ")))}
      if has(a.at("email",default:"")){block(width:100%,align(center,a.email))}
      if has(a.at("orcid",default:"")){block(width:100%,align(center,[ORCID: #a.orcid]))}
    }
    if people.len()==0 and has(s("author-bio")){s("author-bio")}
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    for k in ("es","en",code).dedup(){
      let a=abs-for(k)
      let keys=keys-for(k)
      let al=if k=="es"{[Resumen]}else{[Abstract]}
      let kl=if k=="es"{[Palabras clave]}else{[Keywords]}
      if has(a){block(width:100%,sticky:true,above:27.6pt,below:15.6pt,align(center,strong(al)));a;parbreak()}
      if has(keys){block(width:100%,[#strong(kl): #keys]);parbreak()}
    }
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(tr([Bibliografía],[References]))
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:15.6pt,entry-spacing:15.6pt)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[#tr([Anexo],[Appendix]) #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:tr([Anexo],[Appendix]))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }
  if m("document_mode",d:"main")=="declaration"{
    block(width:100%,align(center,strong([Pensamiento Actual])))
    block(width:100%,sticky:true,below:21pt,align(center,strong(tr([Carta de originalidad y cesión de derechos],[Originality and rights transfer letter]))))
    if not blind{
      if has(m("declaration_place_date")){block(width:100%,m("declaration_place_date"))}
      block(width:100%,tr([Consejo Editorial, Revista Pensamiento Actual, Universidad de Costa Rica],[Editorial Board, Pensamiento Actual, University of Costa Rica]))
      if has(meta.title){block(width:100%,text(style:"italic",meta.title))}
      s("originality-declaration")
      let ns=m("declaration_nationalities").split(";")
      let ids=m("declaration_ids").split(";")
      for (i,a) in people.enumerate(){
        v(24pt)
        line(length:45%)
        parbreak()
        a.name
        parbreak()
        if has(ids.at(i,default:"")){block(width:100%,[#tr([Número de identificación:],[Identification number:]) #ids.at(i)])}
        if has(ns.at(i,default:"")){block(width:100%,[#tr([Nacionalidad:],[Nationality:]) #ns.at(i)])}
        for u in a.at("affiliation_list",default:()){if has(u.name){block(width:100%,u.name)}}
        if has(a.at("email",default:"")){block(width:100%,a.email)}
      }
    }
  }else{
    titles()
    identities()
    abstracts()
    field(tr([Introducción],[Introduction]),s("introduction"),numbered:true)
    s("body")
    field(tr([Conclusiones],[Conclusions]),s("conclusions"),numbered:true)
    s("figures")
    s("tables")
    if not blind{field(tr([Agradecimientos],[Acknowledgements]),s("acknowledgements"))}
    field(tr([Financiamiento],[Funding]),safe("funding"))
    field(tr([Conflicto de intereses],[Conflict of interest]),safe("conflict-of-interest"))
    refs()
    appendix()
    if not blind and has(s("originality-declaration")){
      block(width:100%,text(style:"italic",tr([La carta de originalidad se entrega por separado. Seleccione Carta de originalidad en la opción de exportación.],[Export the separate originality letter using the export option.])))
    }
  }
}
