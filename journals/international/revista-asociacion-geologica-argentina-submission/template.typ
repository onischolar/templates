#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let lang=m("lang",default:"es-AR").split("-").first()
  let tr(es,en)=if lang=="en"{en}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let title=m("title")
  let mode=m("document_mode",default:"main")
  let es-title=if lang=="es"{title}else{m("title_es")}
  let en-title=if lang=="en"{title}else{m("title_en")}
  let es-abstract=if lang=="es"{(s("abstract"),s("abstract-es")).filter(has).dedup().join([ ])}else{s("abstract-es")}
  let en-abstract=if lang=="en"{(s("abstract"),s("abstract-en")).filter(has).dedup().join([ ])}else{s("abstract-en")}
  let es-keys=if lang=="es"{m("keywords_list",default:()).join(", ")}else{m("keywords_es")}
  let en-keys=if lang=="en"{m("keywords_list",default:()).join(", ")}else{m("keywords_en_list",default:()).join(", ")}
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:22pt,below:14.3pt)
  show heading.where(level:2):set block(above:14.3pt,below:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table]))
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let field(label,value)=if has(value){heading(numbering:none,label);value}
  let author-info()={
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){block(width:100%,u.name)}}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
      if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
    }
    if not blind{
      if has(m("correspondence")){block(width:100%)[#tr([Correspondencia:],[Correspondence:]) #m("correspondence")]}
    }
  }
  let front(t,a,k,l)={
    if has(t){block(width:100%,sticky:true,strong(text(lang:l,t)))}
    if has(a){
      block(width:100%,sticky:true,strong(if l=="es"{[Resumen]}else{[Abstract]}))
      text(lang:l,a)
      parbreak()
    }
    if has(k){block(width:100%)[#strong(if l=="es"{[Palabras clave:]}else{[Keywords:]}) #k]}
  }
  let abstracts()={
    if lang=="es"{
      front("",es-abstract,es-keys,"es")
      if has(en-title) or has(en-abstract) or has(en-keys){front(en-title,en-abstract,en-keys,"en")}
    }else{
      front("",en-abstract,en-keys,"en")
      if has(es-title) or has(es-abstract) or has(es-keys){front(es-title,es-abstract,es-keys,"es")}
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Apéndice],[Appendix]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Apéndice],[Appendix]) #counter(heading).display("A") #it.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let capture(content)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<articles-art>])
      block(width:100%,tr([Insertar #f.supplement #n aquí.],[Insert #f.supplement #n here.]))
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<articles-art>#block(width:100%,tr([Insertar el cuadro aquí.],[Insert table here.]))])
    }
    content
  }
  let caption(item)=if has(item.num) or has(item.title){
    block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong(item.num) #item.title])
  }
  let replay()=context{
    for item in query(<articles-art>).map(x=>x.value){
      pagebreak(weak:true)
      if item.kind==table{
        caption(item)
        item.body
        if has(item.translated){block(width:100%,item.translated)}
        if has(item.note){block(width:100%,item.note)}
        if has(item.footnotes){item.footnotes}
      }else{
        block(width:100%,sticky:true,strong(item.num))
        align(center,item.body)
      }
    }
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,tr([Referencias],[References]))
    render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt,hanging-indent:0.5in)
  }
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:22pt,below:14.3pt,upper(h.body))
  show heading.where(level:3):h=>text(weight:"bold",style:"italic",h.body)
  show footnote:f=>context [ (#tr([Nota incorporada:],[Inline note:]) #f.body)]
  show footnote.entry:none
  set footnote.entry(separator:none)
  let line-num=m("line_numbers",default:true)
  {
    set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if line-num
    if has(title){block(width:100%,sticky:true,align(left,strong(title)))}
    author-info()
    abstracts()
    if has(s("body")) or has(s("bibliography")) or has(s("appendix")){pagebreak(weak:true)}
    capture({if has(s("body")){oni-run-in-headings(s("body"),levels:(3,))};s("figures");s("tables")})
    field(tr([Conclusiones],[Conclusions]),s("conclusions"))
    if not blind{field(tr([Agradecimientos],[Acknowledgements]),s("acknowledgements"))}
    refs()
    capture(appendix())
    context{
      let items=query(<articles-art>).map(x=>x.value).filter(x=>has(x.num) or has(x.title))
      if items.len()>0{
        pagebreak(weak:true)
        heading(numbering:none,tr([Listado de epígrafes],[List of captions]))
        for item in items{
          caption(item)
          if item.kind==image{
            if has(item.note){item.note}
            if has(item.translated){item.translated}
            if has(item.footnotes){item.footnotes}
          }
        }
      }
    }
  }
  {
    set par.line(numbering:none)
    set page(numbering:none)
    replay()
  }
}
