#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let unit(a)=a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup()
  let title=m("title")
  let titles=(es:title,en:m("title_en"),pt:m("title_pt"))
  let ab=(es:s("abstract"),en:s("abstract-en"),pt:s("abstract-pt"))
  let keys=(es:m("keywords_list",default:()).join(", "),en:m("keywords_en_list",default:()).join(", "),pt:m("keywords_pt"))
  let order=("es","en","pt")
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"es",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1.27cm,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2)):set block(width:100%,sticky:true,above:20pt,below:15.6pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):h=>strong([#h.body. ])
  show heading.where(level:4).or(heading.where(level:5)):h=>strong(emph([#h.body. ]))
  show quote.where(block:true):set par(first-line-indent:0pt)
  show quote.where(block:true):set block(above:15.6pt,below:15.6pt)
  show quote.where(block:true):set pad(left:1.27cm)
  show quote.where(block:true):set par(leading:15.6pt)
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:image):set figure(supplement:[Figura])
  show: oni-figures.with(layout:p=>{
    if p.kind in (image,table){
      if has(p.title){
        block(width:100%,sticky:true,above:12pt,below:6pt,{
          set align(left)
          set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
          strong([#p.number.])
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
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  let nc=counter("document-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  show footnote:n=>context{
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((index:i,body:n.body))<document-endnote>#link(label("document-endnote-"+str(i)),super(str(i)))]
    }
  }
  let field(t,v)=if has(v){heading(t);v;parbreak()}
  let first-page()={
    set par(first-line-indent:0pt,justify:false)
    for l in order{
      let t=titles.at(l,default:"")
      if has(t){block(width:100%,sticky:true,align(center,strong(text(lang:l,t))))}
    }
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      for u in unit(a){block(width:100%,u)}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
      if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
    }
    for l in order{
      let av=ab.at(l,default:none)
      let kv=keys.at(l,default:"")
      let lab=(es:([Resumen],[Palabras clave:]),en:([Abstract],[Keywords:]),pt:([Resumo],[Palavras-chave:])).at(l)
      {
        set text(size:10pt)
        set par(leading:1.5pt,spacing:1.5pt)
        if has(av){block(width:100%,sticky:true,strong(lab.first()));text(lang:l,av);parbreak()}
        if has(kv){block(width:100%)[#strong(lab.last()) #kv]}
      }
    }
  }
  first-page()
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,4,5))}
  s("figures")
  s("tables")
  field([Conclusiones],s("conclusions"))
  if not blind{
    
    field([Agradecimientos],s("acknowledgements"))
    field([Financiamiento],s("funding"))
    field([Nota biográfica],s("author-bio"))
  }
  field([Abreviaturas],s("abbreviations"))
  context{
    let entries=query(<document-endnote>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      heading([Notas])
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      for i in entries.map(e=>e.index).dedup(){
        let e=entries.find(e=>e.index==i)
        block(width:100%,[#metadata(none)#label("document-endnote-"+str(i))#super(str(i)) #e.body])
      }
      if has(s("notes")){s("notes")}
    }
  }
  if has(s("bibliography")){
    heading([Referencias bibliográficas])
    render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:1.27cm)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:[Apéndice])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,above:20pt,below:15.6pt,align(left,[#[Apéndice] #counter(heading).display("A") #h.body]))
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
 }
