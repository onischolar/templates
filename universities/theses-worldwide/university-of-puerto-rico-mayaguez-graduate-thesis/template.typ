#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let person=if named{meta.authors.map(a=>a.name).first(default:"")}else{""}
  let next()=pagebreak(weak:true)
  let nodes(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let es=meta.lang.starts-with("es")
  let t(en,sp)=if es{sp}else{en}
  let size=if m("font_size")=="11"{11pt}else{12pt}
  let lead=if m("line_spacing")=="2"{size*1.3}else{size*.725}
  let font=if m("typeface")=="Arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  set document(title:meta.title,author:if has(person){(person,)}else{()},keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"i",number-align:center+bottom,footer-descent:24pt)
  set text(font:font,lang:if es{"es"}else{"en"},size:size,fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:size,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:size+2pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:size*1.5,below:size,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show footnote.entry:set text(size:size)
  show footnote.entry:set par(leading:size*.15,spacing:size,first-line-indent:0pt)
  show quote.where(block:true):set par(leading:size*.15,spacing:size*.15,first-line-indent:0pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let sub(t,b,listed:true)=if has(b){
    next()
    {
      show heading:h=>block(width:100%,above:0pt,below:size,sticky:true,align(center,h.body))
      heading(level:1,numbering:none,outlined:listed,t)
    }
    b
  }
  let phd=m("document_kind")=="dissertation"
  let present=("abstract","abstract-en","abstract-es","dedication","acknowledgements","nomenclature","body","bibliography","bib_manual","appendix").any(k=>has(s(k)))
  let cover(x)=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
    align(center,x)
  })
  page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
    cover({
      upper(meta.title)
      v(10pt)
      if has(person){t([by],[por]);parbreak();person}
      v(14pt)
      if es{if phd{[Disertación sometida en cumplimiento parcial de los requisitos para el grado de]}else{[Tesis sometida en cumplimiento parcial de los requisitos para el grado de]}}
      else{[A #if phd{[dissertation]}else{[thesis]} submitted in partial fulfillment of the requirements for the degree of]}
      parbreak()
      upper(m("degree"))
      if has(m("major")){parbreak();t([in],[en]);parbreak();upper(m("major"))}
      v(12pt)
      t([UNIVERSITY OF PUERTO RICO \ MAYAGÜEZ CAMPUS],[UNIVERSIDAD DE PUERTO RICO \ RECINTO UNIVERSITARIO DE MAYAGÜEZ])
      parbreak()
      m("year")
    })
    if named and (has(person) or has(m("advisor")) or has(m("committee"))){
      v(18pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      t([Approved by:],[Aprobada por:])
      let sign(who,role)=if has(who){
        v(18pt)
        grid(columns:(2fr,1fr),column-gutter:25pt,align:left+bottom,
          line(length:100%,stroke:.5pt),line(length:100%,stroke:.5pt),
          [#who #linebreak()#role],t([Date],[Fecha]))
      }
      sign(m("advisor"),t([President, Graduate Committee],[Presidente, Comité Graduado]))
      if has(m("committee")){
        for name in m("committee").split("\n"){sign(name,t([Member, Graduate Committee],[Miembro, Comité Graduado]))}
      }
      sign(m("graduate_rep"),t([Representative of Graduate Studies],[Representante de Estudios Graduados]))
      sign(m("department_head"),t([Chairperson of the Department],[Director del Departamento]))
      if phd{sign(m("graduate_director"),t([Director of Graduate Studies],[Director de Estudios Graduados]))}
    }
  })
  if present{
    set page(numbering:"i")
    counter(page).update(2)
    let abs-en=if has(s("abstract-en")){s("abstract-en")}else if not es{s("abstract")}else{none}
    let abs-es=if has(s("abstract-es")){s("abstract-es")}else if es{s("abstract")}else{none}
    if has(abs-en){sub([ABSTRACT],text(lang:"en",abs-en),listed:false)}
    if has(abs-es){sub([RESUMEN],text(lang:"es",abs-es),listed:false)}
    if named and has(m("year")){
      next()
      align(center+horizon,cover([© #person #m("year")]))
    }
    if named and has(s("dedication")){sub(t([Dedication],[Dedicatoria]),s("dedication"),listed:false)}
    if named and has(s("acknowledgements")){sub(t([Acknowledgments],[Agradecimientos]),s("acknowledgements"),listed:false)}
    if nodes(s("body")).any(x=>x.func()==heading) or has(s("appendix")){
      sub(t([Table of Contents],[Tabla de contenido]),{
        set par(leading:2pt,spacing:5pt,first-line-indent:0pt)
        show outline.entry:e=>context{
          if e.element.level==1 and e.element.numbering=="A.1"{
            link(e.element.location(),e.indented([], [#t([Appendix],[Apéndice]) #e.prefix(): #e.body() #box(width:1fr,e.fill) #e.page()]))
          }else{e}
        }
        outline(title:none,depth:4)
      },listed:false)
    }
    for (title,k) in ((t([List of Tables],[Lista de tablas]),table),(t([List of Figures],[Lista de figuras]),image)){
      context if query(figure.where(kind:k)).len()>0{
        sub(title,{
          set par(leading:2pt,spacing:5pt,first-line-indent:0pt)
          outline(title:none,target:figure.where(kind:k))
        })
      }
    }
    if has(s("nomenclature")){sub(t([List of Symbols],[Lista de símbolos]),s("nomenclature"))}
    if has(s("appendix")){
      sub(t([List of Appendices],[Lista de Apéndices]),{
        set par(first-line-indent:0pt,leading:size*.15,spacing:size*1.3)
        show outline.entry:e=>context{
          link(e.element.location(),e.indented([], [#t([Appendix],[Apéndice]) #e.prefix(): #e.body() #box(width:1fr,e.fill) #e.page()]))
        }
        outline(title:none,target:heading.where(level:1,numbering:"A.1"),depth:1)
      })
    }
    if has(s("body")) or has(s("bibliography")) or has(s("bib_manual")) or has(s("appendix")){
      next()
      set page(numbering:"1",number-align:right+top,header-ascent:24pt)
      counter(page).update(1)
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:t([Chapter],[Capítulo]))
      show heading.where(level:1):h=>context{
        next()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        block(width:100%,above:0pt,below:size,sticky:true,align(left,h))
      }
      set figure(numbering:n=>[#counter(heading).get().first()#text("-")#n])
      set math.equation(numbering:n=>[#counter(heading).get().first()#text("-")#n])
      {
        show heading.where(level:2):set heading(supplement:t([Section],[Sección]))
        s("body")
      }
      if has(s("bibliography")) or has(s("bib_manual")){
        sub(t([References],[Literatura citada]),{
          set par(first-line-indent:0pt,leading:size*.15,spacing:size*1.3)
          if has(s("bibliography")){render-bib(s("bibliography"),size:size,hanging-indent:.5in,leading:size*.15,entry-spacing:size*1.3)}
          else{s("bib_manual")}
        })
      }
      if has(s("appendix")){
        next()
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:t([Appendix],[Apéndice]))
        show heading.where(level:1):h=>context{
          next()
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          block(width:100%,above:0pt,below:size,sticky:true,align(center,strong([#t([Appendix],[Apéndice]) #numbering("A",counter(heading).at(h.location()).first()): #h.body])))
        }
        set figure(numbering:n=>[#numbering("A",counter(heading).get().first())#text("-")#n])
        set math.equation(numbering:n=>[#numbering("A",counter(heading).get().first())#text("-")#n])
        if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading(level:1,t([Supplementary material],[Material complementario]))}
        s("appendix")
      }
    }
  }
}
