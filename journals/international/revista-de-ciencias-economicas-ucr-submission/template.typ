#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  show: oni-figures.with(layout:p=>{
    if p.kind in (table,image){
      let cap=if has(p.title){block(width:100%,sticky:true,above:5pt,below:5pt,align(center,text(size:12pt,[#upper(p.number)#linebreak() #upper(p.title)])))}else{none}
      cap
      p.body
      if has(p.translated){block(width:100%,align(left,p.translated))}
      if has(p.note){block(width:100%,above:4pt,align(left,text(size:10pt,p.note)))}
      p.footnotes
    }else{p.body;if has(p.caption){p.caption};if has(p.note){p.note};p.footnotes}
  })
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  let l=m("lang",default:"es").split("-").first()
  let tr(en,es)=if l=="es"{es}else{en}
  let title=m("title")
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:l,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:12pt,all:true),leading:1.8pt,spacing:6pt)
  set heading(numbering:"I.")
  show heading.where(level:2):set heading(numbering:none)
  show heading.where(level:3):set heading(numbering:none)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:10pt,below:5pt,sticky:true)
  show heading.where(level:1):h=>context block(width:100%,[#if h.numbering!=none{counter(heading).display("I.");[ ]}#upper(h.body)])
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:11pt,style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Cuadro]))
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:4pt),stroke:none,fill:(x,y)=>if y==0{rgb("#707070")}else{none})
  show table.cell.where(y:0):set text(fill:white,weight:"bold")
  show table:t=>align(center,t)
  show raw:set text(font:mono-stack,size:0.9em)
  show raw.where(block:true):set par(justify:false,leading:0.45em)
  show raw.where(block:true):oni-raw-block
  show quote.where(block:true):set block(inset:(x:2em))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let title-lines()={
    set par(first-line-indent:0pt)
    if has(title){block(width:100%,sticky:true,align(center,strong(title)))}
    let other=tr(m("title_es"),m("title_en"))
    if has(other) and other!=title{block(width:100%,sticky:true,align(center,other))}
  }
  let field(label,v)=if has(v){heading(numbering:none,label);v;parbreak()}
  let people-info()=if people.len()>0{
    let af(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    let units=people.map(af).flatten().dedup()
    block(width:100%,align(center,{
      for (i,a) in people.enumerate(){
        if i>0{[, ]}
        a.name
        super(af(a).map(u=>str(units.position(x=>x==u)+1)).join(","))
      }
    }))
    for (i,u) in units.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
    for a in people{
      if has(a.at("email",default:"")){block(width:100%)[#a.name: #a.email]}
      if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
    }
    if has(m("correspondence")){block(width:100%)[#tr([Correspondence:],[Correspondencia:]) #m("correspondence")]}
    if has(m("academic_details")){block(width:100%,m("academic_details"))}
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    field(tr([Abstract],[Resumen]),(s("abstract"),tr(s("abstract-en"),s("abstract-es"))).filter(has).dedup().join([ ]))
    if m("keywords_list",default:()).len()>0{block(width:100%)[#strong(tr([Keywords:],[Palabras clave:])) #m("keywords_list").join("; ")]}
    if has(m("jel")){block(width:100%)[#tr([JEL classification:],[Clasificación JEL:]) #m("jel")]}
    field(tr([Resumen],[Abstract]),tr(s("abstract-es"),s("abstract-en")))
    let ks=tr(m("keywords_es"),m("keywords_en_list",default:()).join("; "))
    if has(ks){block(width:100%)[#strong(tr([Palabras clave:],[Keywords:])) #ks]}
    if has(m("jel")) and (has(tr(s("abstract-es"),s("abstract-en"))) or has(ks)){block(width:100%)[#tr([Clasificación JEL:],[JEL classification:]) #m("jel")]}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("1.1",..n.pos()),supplement:tr([Appendix],[Anexo]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Appendix],[Anexo]) #counter(heading).display("1") #h.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rce-art>])
      if not source-only{
        block(width:100%,[
          #strong([#f.supplement #n.]) #p.title
          #linebreak()
          #tr([Insert #f.supplement #n here. Included in the separate #if f.kind==table{[Tables]}else{[Figures]} export.],[Insertar #f.supplement #n aquí. Se incluye en la exportación independiente de #if f.kind==table{[tablas]}else{[figuras]}.])
        ])
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<rce-art>#if not source-only{block(width:100%,tr([This table is included in the separate Tables export.],[Esta tabla está en la exportación independiente de tablas.]))}])
    }
    if source-only{
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<rce-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if mode not in ("tables","figures") or not query(<rce-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind)=context{
    for (i,item) in query(<rce-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      let cap=if has(item.num) or has(item.title){block(width:100%,above:6pt,below:6pt,sticky:true,align(center,text(size:12pt,[#upper(item.num)#linebreak() #upper(item.title)])))}else{none}
      cap
      if kind==table{item.body}else{align(center,item.body)}
      if has(item.translated){block(width:100%,item.translated)}
      if has(item.note){block(width:100%,align(left,text(size:10pt,item.note)))}
      if has(item.footnotes){item.footnotes}
    }
  }
  let declaration-sheet()={
    title-lines()
    heading(numbering:none,tr([Authorship statement],[Declaración de autoría]))
    if not blind{
      people-info()
      if has(s("originality-declaration")){s("originality-declaration");parbreak()}
      for a in people{
        block(width:100%,breakable:false,[#v(15mm)#line(length:70%,stroke:.5pt)#linebreak()#a.name])
      }
      if has(m("date")){m("date")}
    }
  }
  if mode=="title-page"{title-lines();people-info()}
  else if mode=="declaration"{declaration-sheet()}
  else if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    title-lines()
    replay(if mode=="tables"{table}else{image})
    capture({s("body");s("tables");s("figures");appendix()},source-only:true)
  }else{
    title-lines()
    people-info()
    abstracts()
    s("body")
    s("tables")
    s("figures")
    if has(s("conclusions")){heading(tr([Conclusions],[Conclusiones]));s("conclusions")}
    if not blind{
      if has(s("acknowledgements")){heading(tr([Acknowledgements],[Agradecimientos]));s("acknowledgements")}
      field(tr([Funding],[Financiamiento]),s("funding"))
    }
    if has(s("bibliography")){
      heading(tr([References],[Referencias]))
      render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:3pt,hanging-indent:0.5in)
    }
    appendix()
    if not blind{
      if has(s("originality-declaration")){block(width:100%,tr([The authorship statement is available in its separate export.],[La declaración de autoría está en su exportación independiente.]))}
    }
  }
}
