#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:3cm,y:3.7cm),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"es",region:"MX",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:0.5in,all:true),leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:16pt,below:8pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let nc=counter("pe-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:n=>context{
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((index:i,body:n.body))<pe-endnote-record>#link(label("pe-endnote-"+str(i)),super(str(i)))]
    }
  }
  let endnotes()=context{
    let notes=query(<pe-endnote-record>).map(v=>v.value)
    if notes.len()>0 or has(s("notes")){
      heading(numbering:none)[Notas]
      for n in notes{
        block(width:100%,[#metadata(none)#label("pe-endnote-"+str(n.index)) #super(str(n.index)) #n.body])
      }
      if has(s("notes")){s("notes")}
    }
  }
  let titles()={
    if has(m("title")){block(width:100%,sticky:true,align(center,strong(m("title"))))}
    if has(m("title_en")){block(width:100%,sticky:true,align(center,strong(m("title_en"))))}
  }
  let field(label,body)=if has(body){heading(numbering:none,label);body;parbreak()}
  let people-info()=if not blind{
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
    field([Datos de autoría],s("author-bio"))
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:[Anexo])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context [Anexo #counter(heading).display("A") #it.body]
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if mode=="authors"{titles();people-info()}
  else{
    titles()
    people-info()
    {
      set par(first-line-indent:0pt)
      field([Resumen],s("abstract"))
      if has(m("keywords_list",default:())){block(width:100%)[#strong[Palabras clave:] #m("keywords_list",default:()).join(", ")]}
      field([Abstract],if has(s("abstract-en")){text(lang:"en",s("abstract-en"))})
      if has(m("keywords_en_list",default:())){block(width:100%)[#strong[Keywords:] #m("keywords_en_list",default:()).join(", ")]}
    }
    field([Uso de inteligencia artificial],s("ai-disclosure"))
    s("body")
    s("tables")
    s("figures")
    appendix()
    if not blind{field([Agradecimientos],s("acknowledgements"))}
    endnotes()
    if has(s("bibliography")){
      heading(numbering:none)[Referencias]
      render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0.5in)
    }
  }
}
