#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let font=("Cambria",)+latin-serif
  let fams=g("author_surnames").split(";").map(str.trim)
  let family(i,a)=if i < fams.len() and has(fams.at(i)){fams.at(i)}else{upper(a.name.split(" ").last())}
  let fullname(i,a)={
    let f=family(i,a)
    let norm(v)=lower(v.replace("İ","i")).replace("ı","i")
    let chars=a.name.clusters()
    let count=f.clusters().len()
    if has(f) and count <= chars.len() and norm(chars.slice(chars.len() - count).join(""))==norm(f){chars.slice(0,chars.len() - count).join("")+f}else{a.name}
  }
  let public(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:10mm,header:context if counter(page).get().first()>1{align(right,text(font:font,size:8pt,[#counter(page).display("1")]))},
    footer:align(left,text(font:font,size:8pt,[e-ISSN: 2536-4758 #h(1fr) #text("https://dergipark.org.tr/en/pub/hunefd")])),
    footer-descent:2pt)
  set text(font:font,size:10pt,top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.5pt,spacing:13pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt,top-edge:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:13pt,below:13pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,context [#if h.numbering!=none{[#counter(heading).display(h.numbering) ]}#upper(h.body)])
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure:set block(above:8pt,below:12pt)
  show figure.caption:set text(size:10pt,top-edge:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,below:if c.kind==table{6pt}else{0pt},align(left,{
    if c.kind==table{[#c.supplement #c.counter.display(c.numbering).];parbreak();emph(c.body)}
    else{[#c.supplement #c.counter.display(c.numbering). #c.body]}
  }))
  set table(align:left+top,inset:4pt)
  show figure.where(kind:table):set align(left)
  show table.cell:set text(size:10pt,top-edge:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show footnote.entry:set text(font:font,size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  grid(columns:(25mm,1fr,25mm),align:center+horizon,column-gutter:4mm,
    image("assets/mark-1.png",width:21.7mm,alt:"Hacettepe University emblem"),
    {set par(leading:1.5pt,spacing:3pt);strong[Hacettepe Üniversitesi Eğitim Fakültesi Dergisi];parbreak();strong[Hacettepe University Journal of Education];parbreak();[e-ISSN: 2536-4758]},
    image("assets/mark-2.png",width:16mm,alt:"Hacettepe University Journal of Education emblem"))
  line(length:100%,stroke:.5pt)
  block(width:100%,sticky:true,above:10pt,below:10pt,{
    set par(leading:1.8pt)
    text(size:12pt,top-edge:12pt,weight:"bold",meta.title)
    if named and has(g("article_note")){footnote(numbering:"*",g("article_note"))}
  })
  if authors.len()>0{
    align(center,{
      set text(size:11pt,top-edge:11pt,weight:"bold")
      set par(leading:1.65pt,spacing:1.65pt)
      authors.enumerate().map(((i,a))=>{
        fullname(i,a)
        let details=(a.at("affiliation_list",default:()).map(u=>u.name).join("; "),a.at("email",default:""),a.at("orcid",default:"")).filter(has)
        if details.len()>0{footnote(numbering:n=>"*"*(n + if has(g("article_note")){0}else{1}),details.join("; "))}
      }).join(", ")
    })
    parbreak()
  }
  counter(footnote).update(0)
  let keys=meta.at("keywords_list",default:())
  if has(s("abstract")) or keys.len()>0{
    block(width:100%,above:6pt,below:12pt,stroke:(top:.5pt,bottom:.5pt),inset:(y:5pt),{
      set text(size:9pt,top-edge:9pt)
      set par(leading:1.35pt,spacing:4pt)
      grid(columns:(40mm,1fr),column-gutter:4mm,align:left+top,
        {set text(hyphenate:false);strong[Article Information];parbreak();[Article Type: Research Article]},
        {if has(s("abstract")){strong[ABSTRACT];parbreak();s("abstract")}
         if keys.len()>0{parbreak();[#strong[Keywords:] #keys.join(", ")]}})
    })
  }
  let statement(c,v,required:false)=if required or has(v){block(width:100%,sticky:true,above:12pt,below:5pt,strong(c));if has(v){v;parbreak()}}
  s("body")
  s("figures")
  s("tables")
  if has(s("body")){
    statement([Research and Publication Ethics Statement],public("ethics"),required:true)
    statement([Contribution Rates of Authors to the Article],public("author-contributions"),required:true)
    if named{
      statement([Support Statement],s("funding"))
      statement([Acknowledgement],s("acknowledgements"))
    }
    statement([Statement of Interest],public("competing-interests"),required:true)
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading[REFERENCES]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:11.5pt,hanging-indent:0pt)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,context [Appendix #counter(heading).display(h.numbering) #h.body])
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
      el
    }
  }
  if has(s("extended-abstract")){statement([Extended Abstract],s("extended-abstract"))}
}
