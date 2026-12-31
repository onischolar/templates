#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let table-body(body,after:none)=context{
    let start=here()
    counter("table-note").update(0)
    {
      show footnote:f=>{
        counter("table-note").step()
        context{
          let mark=numbering("a",counter("table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context{
      for m in query(selector(<table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show footnote.entry:e=>context{if not query(<table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(5pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[#v(5pt,weak:true)#p.captions]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  let l=m("lang",default:"es").split("-").first()
  let tr(en,es)=if l=="es"{es}else{en}
  let title=m("title")
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:l,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:8.7pt,spacing:12pt)
  set heading(numbering:"I.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:19pt,below:8.7pt,sticky:true)
  show heading.where(level:1):h=>context block(width:100%,[#if h.numbering!=none{counter(heading).display("I.");[ ]}#upper(h.body)])
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:11pt,weight:"bold")
  show heading.where(level:5):set text(size:11pt,style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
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
      let contacts=(("Address","Dirección","address"),("Telephone","Teléfono","phone"),("Email","Correo electrónico","email"),("ORCID","ORCID","orcid"),("Present address","Dirección actual","present_address"))
      if contacts.any(x=>has(a.at(x.at(2),default:""))) or a.at("corresponding",default:false){
        block(width:100%,[#strong(a.name) #if a.at("corresponding",default:false){tr([Corresponding author],[Autoría de correspondencia])}])
        for (en,es,key) in contacts{let v=a.at(key,default:"");if has(v){block(width:100%)[#tr(en,es): #v]}}
      }
    }
    if has(m("correspondence")){block(width:100%)[#tr([Correspondence:],[Correspondencia:]) #m("correspondence")]}
    if has(m("academic_details")){block(width:100%,m("academic_details"))}
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    field(tr([Abstract],[Resumen]),(s("abstract"),s(if l=="es"{"abstract-es"}else{"abstract-en"})).filter(has).join([ ]))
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
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr([References],[Referencias]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0.5in)}
    else{s("bib_manual")}
  }
  let author-sheet()={
    title-lines()
    if not blind{
      heading(numbering:none,tr([Author information],[Información de autoría]))
      people-info()
      field(tr([Biographies],[Biografías]),s("author-biographies"))
    }
  }
  if mode=="title-page"{author-sheet()}
  else if mode=="appendix"{
    title-lines()
    appendix()
    bib()
  }else{
    title-lines()
    people-info()
    abstracts()
    s("body")
    s("tables")
    s("figures")
    if has(s("conclusions")){heading(numbering:none,tr([Conclusions],[Conclusiones]));s("conclusions")}
    if not blind{
      field(tr([Acknowledgements],[Agradecimientos]),s("acknowledgements"))
      field(tr([Funding],[Financiamiento]),s("funding"))
      if has(s("author-biographies")){
        if mode=="complete"{field(tr([Biographies],[Biografías]),s("author-biographies"))}
        else{block(width:100%,tr([Author biographies are supplied separately.],[Las biografías se entregan por separado.]))}
      }
    }
    if blind{
      field(tr([Funding],[Financiamiento]),m("blind_funding"))
      field(tr([Conflict of interest],[Conflicto de intereses]),m("blind_conflict"))
    }else{field(tr([Conflict of interest],[Conflicto de intereses]),s("conflict-of-interest"))}
    field(tr([AI use disclosure],[Declaración de uso de IA]),s("ai-disclosure"))
    bib()
    if mode=="complete"{appendix()}
    else if has(s("appendix")){block(width:100%,tr([The appendix is included in the separate Online appendix export.],[El apéndice está en la exportación independiente de anexos en línea.]))}
  }
}
