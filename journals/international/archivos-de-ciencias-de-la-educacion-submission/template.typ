#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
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
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"es",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1.27cm,all:true),leading:8pt,spacing:8pt)
  set heading(numbering:(..n)=>numbering("1.a.i.1",..n.pos()))
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:20pt,below:8pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show quote.where(block:true):set par(first-line-indent:0pt)
  show quote.where(block:true):set block(above:8pt,below:8pt)
  show quote.where(block:true):set pad(left:1.27cm)
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:image):set figure(supplement:[Figura])
  show: oni-figures.with(layout:p=>{
    if p.kind in (image,table){
      if has(p.title){
        block(width:100%,sticky:true,above:12pt,below:6pt,{
          set align(left)
          set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
          strong([#p.number.])
          linebreak()
          emph(p.title)
          if has(p.translated){linebreak();emph(p.translated)}
        })
      }
      if p.kind==table{
        context if measure(block(breakable:false,p.body),width:160mm).height>247mm{
          block(width:100%,sticky:true,text(size:10pt,[La revista no admite tablas de más de una página; prepare los datos extensos para el repositorio de investigación.]))
        }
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
  let field(t,v)=if has(v){heading(numbering:none,t);v;parbreak()}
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
        set par(leading:8pt,spacing:8pt)
        if has(av){block(width:100%,sticky:true,strong(lab.first()));text(lang:l,av);parbreak()}
        if has(kv){block(width:100%)[#strong(lab.last()) #kv]}
      }
    }
  }
  first-page()
  if has(s("introduction")){heading([Introducción]);s("introduction")}
  s("body")
  s("figures")
  s("tables")
  if has(s("conclusions")){heading([Conclusiones]);s("conclusions");parbreak()}
  if not blind{
    field([Declaración de autoría o roles de colaboración],s("author-contributions"))
    field([Agradecimientos],s("acknowledgements"))
    field([Financiamiento],s("funding"))
    field([Nota biográfica],s("author-bio"))
  }
  field([Uso de inteligencia artificial generativa],s("ai-use"))
  field([Fuentes documentales utilizadas],s("documentary-sources"))
  context{
    let entries=query(<document-endnote>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none,[Notas])
      set text(size:11pt)
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      for i in entries.map(e=>e.index).dedup(){
        let e=entries.find(e=>e.index==i)
        block(width:100%,[#metadata(none)#label("document-endnote-"+str(i))#super(str(i)) #e.body])
      }
      if has(s("notes")){s("notes")}
    }
  }
  if has(s("bibliography")){
    heading(numbering:none,[Referencias bibliográficas])
    render-bib(s("bibliography"),size:11pt,leading:8pt,entry-spacing:8pt,hanging-indent:1.27cm)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:[Apéndice])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,above:20pt,below:8pt,align(left,[#[Apéndice] #counter(heading).display("A") #h.body]))
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
 }
