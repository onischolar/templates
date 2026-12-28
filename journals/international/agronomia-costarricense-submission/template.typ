#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  let es=m("lang",default:"es").split("-").first()=="es"
  let tr(en,sp)=if es{sp}else{en}
  set document(title:m("title"),author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:tr("en","es"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:10mm,leading:8pt,spacing:8pt)
  set heading(numbering:none)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(size:11pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"bold")
  show heading.where(level:5):set text(size:10pt,style:"italic")
  show figure.where(kind:table):set figure(supplement:tr([Table],[Cuadro]))
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show: oni-figures.with(layout:p=>{
    let cap=if has(p.title){block(width:100%,above:5pt,below:5pt,sticky:p.kind==table,[#strong(p.number). #p.title])}else{none}
    if p.kind==table{cap}
    p.body
    if p.kind!=table{cap}
    if has(p.translated){block(width:100%,p.translated)}
    if has(p.note){block(width:100%,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set figure(gap:6pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  let article-label()=if m("article_type",default:"research")=="technical"{tr([Technical note],[Nota técnica])}else if m("article_type",default:"research")=="review"{tr([Literature review],[Revisión de literatura])}else{tr([Research article],[Artículo científico])}
  let title()={
    set par(first-line-indent:0pt)
    if mode=="main"{block(width:100%,sticky:true,article-label())}
    if has(m("title")){block(width:100%,sticky:true,text(size:13pt,weight:"bold",[#m("title")#if mode=="main" and not blind and has(s("funding")){footnote(numbering:n=>[\*],s("funding"))}]))}
  }
  let people-info()=if people.len()>0{
    set par(first-line-indent:0pt)
    block(width:100%,{
      for (i,a) in people.enumerate(){
        if i>0{[, ]}
        a.name
        let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        let o=a.at("orcid",default:"")
        if units.len()>0 or has(o){
          footnote(numbering:n=>str(i+1),{
            if units.len()>0{units.join("; ")}
            if has(o){if units.len()>0{[ ]};[ORCID: #o]}
          })
        }
        let contact=if has(m("correspondence")) and m("correspondence").contains(a.name){m("correspondence")}else if a.at("corresponding",default:false) and not has(m("correspondence")){[ #a.name #if has(a.at("email",default:"")){[, #a.email]} ]}else{none}
        if has(contact){footnote(numbering:n=>if has(s("funding")){[\*\*]}else{[\*]},[#tr([Corresponding author:],[Autor de correspondencia:]) #contact])}
      }
    })
    if has(m("correspondence")) and not people.any(a=>m("correspondence").contains(a.name)){
      block(width:100%)[#tr([Corresponding author:],[Autor de correspondencia:]) #m("correspondence")]
    }
  }
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let abstracts()={
    set par(first-line-indent:0pt)
    field(tr([Abstract],[Resumen]),(s("abstract"),tr(s("abstract-en"),s("abstract-es"))).filter(has).dedup().join([ ]))
    if m("keywords_list",default:()).len()>0{block(width:100%)[#strong(tr([Keywords:],[Palabras clave:])) #m("keywords_list").join("; ")]}
    let other=tr(m("title_es"),m("title_en"))
    let av=tr(s("abstract-es"),s("abstract-en"))
    let ks=tr(m("keywords_es"),m("keywords_en_list",default:()).join("; "))
    if has(av) or has(other){heading(numbering:none,tr([Resumen],[Abstract]))}
    if has(other) and other!=m("title"){block(width:100%,sticky:true,strong(other))}
    if has(av){av;parbreak()}
    if has(ks){block(width:100%)[#strong(tr([Palabras clave:],[Keywords:])) #ks]}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Appendix],[Anexo]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Appendix],[Anexo]) #counter(heading).display("A"). #h.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  title()
  if mode=="declaration"{
    heading(numbering:none,tr([Authorship commitment],[Carta de compromiso de las personas autoras]))
    if not blind{
      set par(first-line-indent:0pt)
      if has(s("originality-declaration")){s("originality-declaration")}
      for a in people{block(width:100%,breakable:false,[#v(15mm)#line(length:70%,stroke:.5pt)#linebreak()#a.name])}
    }
  }else{
    people-info()
    abstracts()
    s("body")
    s("figures")
    s("tables")
    if not blind{field(tr([Acknowledgments],[Agradecimientos]),s("acknowledgements"))}
    if has(s("bibliography")){
      heading(numbering:none,tr([Literature cited],[Literatura citada]))
      render-bib(s("bibliography"),size:11pt,leading:8pt,entry-spacing:8pt,hanging-indent:0.5in)
    }
    appendix()
    if not blind and has(s("originality-declaration")){block(width:100%,tr([The authorship statement is included in the separate commitment export.],[La carta de compromiso se incluye en su exportación independiente.]))}
  }
}
