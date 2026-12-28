#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let pt=m("lang",default:"es-AR").starts-with("pt")
  let tr(es,port)=if pt{port}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:(top:2.5cm,left:2.5cm,right:2.5cm,bottom:2cm),numbering:"1",number-align:bottom+right)
  set text(font:latin-sans,size:12pt,lang:tr("es","pt"),region:tr("AR","BR"),top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:0.5in,all:true),leading:1.8pt,spacing:1.8pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:12pt,below:5pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong(it.body). ]
  show heading.where(level:5):it=>[#strong(emph(it.body)). ]
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Tabela]))
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:3pt,justify:false)
  let titles()={
    if has(m("title")){block(width:100%,sticky:true,align(center,strong(m("title"))))}
    if pt and has(m("title_es")){block(width:100%,sticky:true,align(center,strong(m("title_es"))))}
    if has(m("title_en")){block(width:100%,sticky:true,align(center,strong(m("title_en"))))}
  }
  let persons()=if people.len()>0{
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
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let front()={
    set par(first-line-indent:0pt)
    field(tr([Resumen],[Resumo]),if pt{s("abstract")}else{(s("abstract"),s("abstract-es")).filter(has).dedup().join([ ])})
    if has(m("keywords_list",default:())){block(width:100%)[#emph[#tr("Palabras clave","Palavras-chave"):] #m("keywords_list",default:()).join(", ")]}
    if pt{
      field([Resumen],if has(s("abstract-es")){text(lang:"es",s("abstract-es"))})
      if has(m("keywords_es")){block(width:100%)[#emph[Palabras clave:] #m("keywords_es")]}
    }
    field([Abstract],if has(s("abstract-en")){text(lang:"en",s("abstract-en"))})
    if has(m("keywords_en_list",default:())){block(width:100%)[#emph[Keywords:] #m("keywords_en_list",default:()).join(", ")]}
  }
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let lab=numbering(f.numbering,n)
    pdf.artifact([#metadata((kind:f.kind,lab:lab,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<cdyt-art>])
  }
  let record-table(t)={
    pdf.artifact([#metadata((kind:table,lab:none,supplement:tr([Tabla],[Tabela]),body:t,title:none,translated:none,note:none,footnotes:none))<cdyt-art>])
  }
  let replay()=context{
    let items=query(<cdyt-art>).map(x=>x.value).filter(v=>v.kind==if mode=="tables"{table}else{image})
    for (i,item) in items.enumerate(){
      if item.kind==table{
        let ctr=counter("cdyt-note-"+str(i))
        ctr.update(0)
        {
          show footnote:n=>context{
            ctr.step()
            context{
              let k=ctr.get().first()
              [#metadata((group:i,index:k,body:n.body))<cdyt-note>#super(str(k))]
            }
          }
          if item.lab!=none{block(width:100%,sticky:true,above:9pt,below:6pt,[#strong[#item.supplement #item.lab.] #item.title])}
          item.body
          if has(item.translated){item.translated}
          if has(item.note){item.note}
          if has(item.footnotes){item.footnotes}
        }
        context{
          for n in query(<cdyt-note>).map(v=>v.value).filter(v=>v.group==i){
            block(width:100%,above:4pt,below:4pt)[#super(str(n.index)) #n.body]
          }
        }
      }else{
        block(width:100%,sticky:true,align(center,item.body))
        if item.lab!=none{block(width:100%,above:5pt,below:4pt)[#strong[#item.supplement #item.lab.] #item.title]}
        if has(item.translated){item.translated}
        if has(item.note){item.note}
        if has(item.footnotes){item.footnotes}
      }
    }
  }
  let appendix()=if has(s("appendix")){
    if mode=="main"{pagebreak(weak:true)}
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Anexo],[Apêndice]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context [#tr([Anexo],[Apêndice]) #counter(heading).display("A") #it.body]
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let source()={s("body");s("tables");s("figures");appendix()}
  if mode!="main"{
    set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
    show footnote.entry:_=>[]
    titles()
    v(7pt)
    replay()
    {
      show figure:f=>if f.kind==if mode=="tables"{table}else{image}{record(f)}else{none}
      show table:t=>if mode=="tables"{record-table(t)}else{none}
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:none
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(source())
    }
  }else{
    titles()
    persons()
    front()
    if has(s("body")){oni-run-in-headings(s("body"))}
    s("tables")
    s("figures")
    appendix()
    if not blind{field(tr([Agradecimientos],[Agradecimentos]),s("acknowledgements"))}
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[Referências]))
      render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:0.5in)
    }
  }
}
