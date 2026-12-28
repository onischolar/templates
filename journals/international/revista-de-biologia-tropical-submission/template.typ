#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let units=people.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name",default:""))).flatten().filter(u=>has(u)).dedup()
  let spanish=m("lang",default:"es")!="en"
  let lang=if spanish{"es"}else{"en"}
  let tr(es,en)=if spanish{es}else{en}
  let mode=m("document_mode",default:"manuscript")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:3cm,y:2.5cm),numbering:"1",number-align:bottom+right,footer:context {
    let n=counter(page).get().first()
    align(left+bottom,if n==1 and mode!="supplement" and has(m("word_total")){text(size:10pt,[#tr("Número de palabras","Word count"): #m("word_total")])})
    align(right,text(size:10pt,str(n)))
  })
  set text(font:("Calibri",)+latin-sans,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0.25in,leading:1.8pt,spacing:6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:14pt,below:6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:14pt,below:6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:14pt,below:6pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:1):it=>align(center,upper(it.body))
  show heading.where(level:2):set align(center)
  show heading.where(level:3):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong(it.body): #h(0.2em)]
  show heading.where(level:5):it=>[#strong(it.body): #h(0.2em)]
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]),numbering:"1")
  set figure(gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.2pt,spacing:3pt)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption.where(position:bottom):set align(left)
  show figure.caption.where(position:top):it=>context {
    align(center,[
      #strong[#it.supplement #it.counter.display(it.numbering)]
      #linebreak()
      #it.body
    ])
  }
  show figure.caption.where(position:bottom):it=>context {
    block(width:100%,align(left,[#strong[#it.supplement #it.counter.display(it.numbering).] #it.body]))
  }
  set table(stroke:none,align:left+top,inset:(x:3pt,y:3pt))
  show table:t=>align(center,t)
  show table:set par(leading:0.45em,first-line-indent:0pt)
  show raw:set text(font:mono-stack,size:0.9em)
  show raw.where(block:true):set par(justify:false,leading:0.45em)
  show raw.where(block:true):oni-raw-block
  show quote.where(block:true):q=>block(inset:(x:2em),{
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  show table.cell:set text(size:8pt,weight:"regular")
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.2pt,spacing:2pt)
  let title()=if has(m("title")){block(width:100%,sticky:true,align(center,strong(m("title"))))}
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let note(label,value)=if has(value){block(width:100%)[#strong[#label:] #value]}
  let abs(label,translated,content,keywords,kw-label,l)=if has(content) or keywords.len()>0{
    set text(lang:l)
    set par(first-line-indent:0pt)
    heading(numbering:none,label)
    if has(translated){block(width:100%,sticky:true,align(center,text(size:8pt,weight:"bold",translated)))}
    if has(content){content;parbreak()}
    if keywords.len()>0{block(width:100%)[#strong[#kw-label:] #keywords.join("; ")]}
  }
  let supplementary()=if has(s("appendix")) {
    heading(numbering:none,tr([Material suplementario],[Supplementary material]))
    counter(heading).update(0)
    set heading(numbering:(..n)=>[ #tr("Anexo","Appendix") #numbering("A.1",..n.pos())],supplement:tr([Anexo],[Appendix]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context align(center,[#tr("Anexo","Appendix") #counter(heading).display("A") #it.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  title()
  if mode=="supplement"{supplementary()}
  else{
    if people.len()>0{
      set par(first-line-indent:0pt)
      for a in people{
        let names=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>has(u))
        let marks=names.map(u=>str(units.position(v=>v==u)+1)).join(",")
        block(width:100%,sticky:true)[#a.name#if has(marks){super(marks)} #if has(a.at("orcid",default:"")){[; #a.orcid]}]
      }
      for (i,u) in units.enumerate(){
        block(width:100%)[#(i+1). #u]
      }
      for a in people{
        if has(a.at("email",default:"")){block(width:100%)[#a.name: #a.email]}
      }
    }
    abs([ABSTRACT],if spanish{m("title_en")}else{""},if spanish{s("abstract-en")}else{s("abstract")},if spanish{m("keywords_en_list",default:())}else{m("keywords_list",default:())},[Keywords],"en")
    abs([RESUMEN],if spanish{""}else{m("title_es")},if spanish{s("abstract")}else{s("abstract-en")},if spanish{m("keywords_list",default:())}else{m("keywords_en_list",default:())},[Palabras clave],"es")
    if has(s("body")){oni-run-in-headings(s("body"),levels:(4,5))}
    if not blind {
      note(tr([Contribución de autores],[Author contribution statement]),s("author-contributions"))
      note(tr([Declaración ética],[Ethics statement]),m("ethics_statement"))
    }
    if has(s("appendix")) and mode!="complete"{
      block(width:100%,align(center,tr([Material suplementario: seleccione la exportación «Material suplementario» para ver y descargar los anexos.],[Supplementary material: select the Supplementary material export to view and download the appendices.])))
    }
    if not blind{field(tr([Agradecimientos],[Acknowledgements]),s("acknowledgements"))}
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[References]))
      render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:6pt,hanging-indent:0.5in)
    }
    if mode=="complete"{supplementary()}
  }
}
