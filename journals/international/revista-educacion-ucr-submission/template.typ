#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let lang=m("lang",default:"es-CR").split("-").first()
  let tr(es,en)=if lang=="en"{en}else{es}
  let mode=m("document_mode",default:"manuscript")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:3cm,y:2.5cm),footer:align(left,text(font:latin-serif,size:11pt,[Revista Educación, Universidad de Costa Rica, Costa Rica #text("revista.educacion@ucr.ac.cr")])))
  set text(font:("Arial",)+latin-sans,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:14pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:22pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show quote.where(block:true):set text(style:"normal")
  show quote.where(block:true):it=>block(width:100%,inset:(left:0.5in))[#it.body]
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  set figure(gap:5pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set text(size:12pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption.where(position:top):it=>context block(width:100%,sticky:true,align(center,[#it.supplement #it.counter.display(it.numbering). #linebreak() #it.body]))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:3pt,justify:false)
  let title(t)=if has(t){block(width:100%,sticky:true,align(center,strong(t)))}
  let titles()={title(m("title"));title(m("title_en"))}
  let persons()=if people.len()>0{
    set par(leading:8.7pt,spacing:8.7pt)
    strong(tr("Autorías","Authors"))
    parbreak()
    for a in people{
      block(width:100%,breakable:false,{
        a.name
        parbreak()
        for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){u.name;parbreak()}}
        if has(a.at("email",default:"")){link("mailto:"+a.email,a.email);parbreak()}
        if has(a.at("orcid",default:"")){link("https://orcid.org/"+a.orcid,a.orcid);parbreak()}
      })
    }
  }
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let abstracts()={
    field(tr([Resumen],[Abstract]),s("abstract"))
    let keys=m("keywords_list",default:())
    if keys.len()>0{block(width:100%)[#strong[#tr("Palabras clave","Keywords"):] #keys.join(", ")]}
    if has(s("abstract-en")){heading(numbering:none,tr([Abstract],[Resumen]));text(lang:if lang=="en"{"es"}else{"en"},s("abstract-en"));parbreak()}
    let ke=m("keywords_en_list",default:())
    if ke.len()>0{block(width:100%)[#strong[#tr("Keywords","Palabras clave"):] #ke.join(", ")]}
  }
  let cv()=if not blind{
    titles()
    field(tr([Currículum vitae resumido],[Short curriculum vitae]),s("author-bio"))
    persons()
  }
  let originality()=if not blind{
    titles()
    field(tr([Declaración jurada de originalidad],[Sworn statement of originality]),s("originality"))
    for a in people{
      block(width:100%,breakable:false,{
        a.name;parbreak()
        if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
        v(12pt)
        [#tr("Firma:","Signature:") #h(4pt) #line(length:6cm,stroke:0.5pt)]
      })
    }
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    heading(numbering:none)[#tr("Anexos","Appendices")]
    counter(heading).update(0)
    set heading(numbering:(..n)=>[#tr([Anexo],[Appendix]) #numbering("1.1",..n.pos())],supplement:tr([Anexo],[Appendix]))
    show heading.where(level:1):set align(center)
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      it
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if mode=="cv"{if blind{titles()}else{cv()}}
  else if mode=="originality"{if blind{titles()}else{originality()}}
  else{
    titles()
    persons()
    abstracts()
    s("body")
    if not blind{field(tr([Agradecimientos],[Acknowledgements]),s("acknowledgements"))}
    if not blind and mode!="complete" and (has(s("author-bio")) or has(s("originality"))){
      block(width:100%,tr([El currículum vitae y la declaración jurada se descargan con las opciones de exportación «Currículum vitae» y «Declaración jurada».],[Download the curriculum vitae and sworn statement using their separate export options.]))
    }
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[References]))
      render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:1cm)
    }
    appendix()
    if mode=="complete" and not blind {
      if has(s("author-bio")){pagebreak(weak:true);cv()}
      if has(s("originality")){pagebreak(weak:true);originality()}
    }
  }
}
