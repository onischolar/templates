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
  let mode=m("document_mode",default:"main")
  let l=m("lang",default:"en").split("-").first()
  let tr(en,es)=if l=="es"{es}else{en}
  let title=m("title")
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:l,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:12pt,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:11pt,weight:"bold")
  show heading.where(level:5):set text(size:11pt,style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote(numbering:"*")
  let title-lines()={
    set par(first-line-indent:0pt)
    if has(title){block(width:100%,sticky:true,align(center,strong(title)))}
    if has(m("subtitle")){block(width:100%,sticky:true,align(center,strong(m("subtitle"))))}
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
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    field(tr([Abstract],[Resumen]),s("abstract"))
    if m("keywords_list",default:()).len()>0{block(width:100%)[#strong(tr([Keywords:],[Palabras clave:])) #m("keywords_list").join(", ")]}
    field(tr([Resumen],[Abstract]),tr(s("abstract-es"),s("abstract-en")))
    let ks=tr(m("keywords_es"),m("keywords_en_list",default:()).join(", "))
    if has(ks){block(width:100%)[#strong(tr([Palabras clave:],[Keywords:])) #ks]}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Appendix],[Apéndice]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Appendix],[Apéndice]) #counter(heading).display("A") #h.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<ag-art>])
      if not source-only{
        block(width:100%,[
          #strong([#f.supplement #n.]) #p.title
          #linebreak()
          #tr([Included in the separate #if f.kind==table{[Tables]}else{[Figures]} export.],[Se incluye en la exportación independiente de #if f.kind==table{[tablas]}else{[figuras]}.])
        ])
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<ag-art>#if not source-only{block(width:100%,tr([This table is included in the separate Tables export.],[Esta tabla está en la exportación independiente de tablas.]))}])
    }
    if source-only{
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ag-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if mode not in ("tables","figures") or not query(<ag-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind)=context{
    for (i,item) in query(<ag-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      let cap=if has(item.num) or has(item.title){block(width:100%,above:6pt,below:6pt,sticky:kind==table,[#strong(item.num). #item.title])}else{none}
      if kind==table{cap;item.body}else{align(center,item.body);cap}
      if has(item.translated){block(width:100%,item.translated)}
      if has(item.note){block(width:100%,item.note)}
      if has(item.footnotes){item.footnotes}
    }
  }
  if mode=="cover-letter"{title-lines();if not blind{s("cover-letter")}}
  else if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    title-lines()
    replay(if mode=="tables"{table}else{image})
    capture({abstracts();s("body");s("tables");s("figures");appendix()},source-only:true)
  }else{
    title-lines()
    people-info()
    if mode=="complete"{abstracts()}else{capture(abstracts())}
    if mode=="complete"{s("body");s("tables");s("figures")}
    else{capture({s("body");s("tables");s("figures")})}
    if has(s("conclusions")){heading(tr([Conclusions],[Conclusiones]));s("conclusions")}
    if not blind{
      field(tr([Acknowledgements],[Agradecimientos]),s("acknowledgements"))
      field(tr([Funding],[Financiamiento]),s("funding"))
    }
    if has(s("bibliography")){
      heading(numbering:none,tr([References],[Referencias]))
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
    }
    if mode=="complete"{appendix()}else{capture(appendix())}
    if not blind and has(s("cover-letter")){block(width:100%,tr([The cover letter is in its separate export.],[La carta al editor se encuentra en su exportación independiente.]))}
  }
}
