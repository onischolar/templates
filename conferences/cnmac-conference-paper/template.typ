#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let pt=meta.lang_code=="pt"
  let tr(a,b)=if pt{a}else{b}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let short=g("article_type",d:"full")=="abstract"
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(top:50mm,bottom:37mm,left:30mm,right:30mm),numbering:none,header-ascent:10mm,header:context{
    let n=counter(page).get().first()
    set text(font:("Latin Modern Roman",)+latin-serif,size:10pt)
    if n==1{block(width:100%)[#strong[Proceeding Series of the Brazilian Society of Computational and Applied Mathematics]#linebreak()#line(length:100%,stroke:.6pt)]}
    else{align(if calc.odd(n){right}else{left},str(n))}
  })
  set text(font:("Latin Modern Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:15pt)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set text(size:12pt)
  show heading:h=>upper(h)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt)
  show:oni-figures.with(layout:p=>{
    if p.number==none{oni-figure-layout(p)}
    else{
      let cap=block(width:100%,sticky:p.above,above:6pt,below:6pt,align(center,text(size:9pt)[#strong[#p.number:] #if p.title!=none{p.title}]))
      let titles={p.words;cap;if p.translated!=none{block(width:100%,p.translated)}}
      if p.kind==table{titles;p.body}
      else{p.body;titles}
      if p.note!=none{block(width:100%,above:2pt,align(center,text(size:9pt,p.note)))}
      else if p.kind==image{block(width:100%,above:2pt,align(center,text(size:9pt,tr([Fonte não indicada.],[Source not provided.]))))}
      p.footnotes
    }
  })
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  block(width:100%,sticky:true,below:12pt,align(center,{set par(justify:false,first-line-indent:0pt);text(size:12pt,weight:"bold",upper(meta.title))}))
  if named{
    let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
    let all=authors.map(a=>if unit(a).len()>0{unit(a).join("; ")}else{""}).dedup()
    for u in all{
      let persons=authors.filter(a=>(if unit(a).len()>0{unit(a).join("; ")}else{""})==u)
      block(width:100%,below:3pt,align(center,text(size:9pt,persons.map(a=>[#upper(a.name)#if has(a.at("email",default:"")){footnote(text(font:("Latin Modern Mono",)+mono-stack,a.email))}]).join(", "))))
      if has(u){block(width:100%,below:6pt,align(center,text(size:8pt,u)))}
    }
  }
  if has(s("abstract")){
    if short{s("abstract")}
    else{block(width:100%,inset:(left:.5cm,right:.5cm),above:10pt,below:5pt,text(size:9pt)[#strong(tr([Resumo.],[Abstract.])) #s("abstract")])}
  }
  if meta.keywords_list.len()>0{block(width:100%,inset:(left:.5cm,right:.5cm),[#strong(tr([Palavras-chave.],[Keywords.])) #meta.keywords_list.join(", ")])}
  {
    if short{
      show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set heading(numbering:none)
      show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):h=>block(width:100%,sticky:true,above:6pt,below:2pt,h.body)
      s("body")
    }else{s("body")}
    s("tables");s("figures")
  }
  if named{sec("acknowledgements",tr([Agradecimentos],[Acknowledgments]));sec("funding",tr([Financiamento],[Funding]))}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},tr([Contribuições],[Author contributions]))
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflito de interesses],[Competing interests]))
  sec(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics]))
  sec(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability]))
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},tr([Uso de IA],[AI use]))
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr([Referências],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:7mm)}else{s("bib_manual")}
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
        if short{
          show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set heading(numbering:none)
          show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):h=>block(width:100%,above:6pt,below:2pt,sticky:true,h.body)
          parts.slice(start,end).join()
        }else{parts.slice(start,end).join()}
      }
    }
  }
  sec("supplementary",tr([Material suplementar],[Supplementary material]))
}
