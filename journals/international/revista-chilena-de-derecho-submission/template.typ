#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let l=m("lang",default:"es-CL").split("-").first()
  let tr(es,en)=if l=="en"{en}else{es}
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let title=m("title")
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(y:25mm,x:30mm),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:l,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1.25cm,all:true),leading:1.8pt,spacing:1.8pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:15.6pt,below:8pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,upper([#if h.numbering!=none{context counter(heading).display(h.numbering);[ ]}#h.body])))
  show heading.where(level:2):h=>block(width:100%,sticky:true,smallcaps([#if h.numbering!=none{context counter(heading).display(h.numbering);[ ]}#h.body]))
  show heading.where(level:3):h=>block(width:100%,sticky:true,emph(h.body))
  show heading.where(level:4):h=>block(width:100%,sticky:true,emph(h.body))
  show heading.where(level:5):h=>block(width:100%,sticky:true,emph(h.body))
  show quote.where(block:true):q=>block(width:100%,inset:(x:1cm),text(size:11pt,q.body))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,weight:"regular")
  show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:4pt)
  set table(align:left+top,inset:(x:5pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let field(label,value)=if has(value){heading(numbering:none,label);value}
  let title-es=if l=="es"{title}else{m("title_es")}
  let title-en=if l=="en"{title}else{m("title_en")}
  for k in (l,if l=="en"{"es"}else{"en"}){
    let t=if k=="en"{title-en}else{title-es}
    if has(t){block(width:100%,sticky:true,above:6pt,below:6pt,align(center,text(lang:k,style:if k==l{"normal"}else{"italic"},upper(t))))}
  }
  if not blind and authors.len()>0{
    block(width:100%,sticky:true,align(center,[
      #smallcaps(authors.map(a=>a.name).join(", "))
      #footnote(numbering:"*",{
        for a in authors{
          a.name
          let info=(a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).join(", "),a.at("email",default:""),a.at("orcid",default:"")).filter(has)
          if info.len()>0{[: #info.join(", ")]}
          parbreak()
        }
        if has(m("academic_details")){m("academic_details");parbreak()}
        if has(s("acknowledgements")){s("acknowledgements");parbreak()}
        if has(s("funding")){s("funding");parbreak()}
        if has(m("ai_disclosure")){m("ai_disclosure");parbreak()}
        if has(s("author-contributions")){s("author-contributions")}
      })
    ]))
    counter(footnote).update(0)
  }
  let abs(lab,v,keys,k)=if has(v) or has(keys){
    set text(size:10pt,lang:k,style:if k==l{"normal"}else{"italic"})
    set par(first-line-indent:0pt,justify:true,leading:1.5pt,spacing:1.5pt)
    if has(v){[#lab: #v];parbreak()}
    if has(keys){block(width:100%)[#if k=="es"{[Palabras clave:]}else{[Keywords:]} #keys]}
  }
  for k in (l,if l=="en"{"es"}else{"en"}){
    let value=if k==l{(s("abstract"),s("abstract-"+k)).filter(has).dedup().join([ ])}else{s("abstract-"+k)}
    let keys=if k==l{m("keywords_list",default:()).join(", ")}else if k=="en"{m("keywords_en_list",default:()).join(", ")}else{m("keywords_es")}
    abs(if k=="en"{[ABSTRACT]}else{[RESUMEN]},value,keys,k)
  }
  field(tr([Introducción],[Introduction]),s("introduction"))
  s("body")
  s("figures")
  s("tables")
  field(tr([Conclusiones],[Conclusions]),s("conclusions"))
  if not blind and authors.len()==0{
    field(tr([Agradecimientos],[Acknowledgements]),s("acknowledgements"))
    field(tr([Financiamiento],[Funding]),s("funding"))
    field(tr([Declaración de uso de IA],[AI use declaration]),m("ai_disclosure"))
    field(tr([Contribución y autoría],[Author contributions]),s("author-contributions"))
    field(tr([Datos académicos],[Academic details]),m("academic_details"))
  }
  let entries=slots.at("bib_entries",default:())
  let manual=s("bib_manual")
  let ordinary=entries.filter(e=>e.type not in ("legislation","bill","treaty","legal_case"))
  let legal=entries.filter(e=>e.type in ("legislation","bill","treaty"))
  let cases=entries.filter(e=>e.type=="legal_case")
  let bibliography-part(label,items)=if items.len()>0{
    heading(numbering:none,label)
    oni-bib-default(mode:"hanging",entries:items,hanging-indent:1.25cm,leading:1.8pt,entry-spacing:1.8pt)
  }
  if has(manual) or ordinary.len()>0{
    heading(numbering:none,tr([Bibliografía citada],[Cited bibliography]))
    if has(manual){manual}
    if ordinary.len()>0{oni-bib-default(mode:"hanging",entries:ordinary,hanging-indent:1.25cm,leading:1.8pt,entry-spacing:1.8pt)}
  }
  bibliography-part(tr([Normas e instrumentos citados],[Cited norms and instruments]),legal)
  bibliography-part(tr([Jurisprudencia citada],[Cited case law]),cases)
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Apéndice],[Appendix]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,align(center,upper([#tr([Apéndice],[Appendix]) #counter(heading).display("A") #h.body])))
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
}
