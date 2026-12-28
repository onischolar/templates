#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not m("is_blind",default:false)
  let people=if named{m("authors",default:())}else{()}
  let person=people.at(0,default:(name:"")).name
  let lang=m("lang",default:"es-CL").split("-").first()
  let en=lang=="en"
  let tr(es,eng)=if en{eng}else{es}
  let master=true
  let pts=14pt
  let lead=pts*0.725
  let step=pts*1.725
  let para-space=if master{pts*1.3}else{pts*2.45}
  let thesis=if m("work_type",default:"thesis")=="final-work"{tr([Trabajo Final de Magíster],[Master’s Final Work])}else{tr([Tesis de Magíster],[Master’s Thesis])}
  let school=[Universidad Austral de Chile]
  let faculty=m("faculty")
  let degree=m("degree_name",default:if master{"Magíster"}else{"Doctor"})
  let city=if has(m("city")){m("city")}else{"Valdivia, Chile"}
  let title=m("title")
  let next()=pagebreak(weak:true)
  let centerline(x)=block(width:100%,align(center,x))
  let usefield(label,v)=if has(v){block(width:100%,sticky:true,strong(label));v;parbreak()}
  set document(title:title,author:if has(person){(person,)}else{()})
  set page(paper:"us-letter",margin:(top:35mm,bottom:35mm,left:35mm,right:25mm),numbering:none)
  set text(font:("Garamond Light Condensed",)+latin-serif,size:pts,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:1.25cm,all:true),leading:lead,spacing:para-space)
  if m("export_part",default:"thesis")=="spine"{
    set page(width:35mm,height:279.4mm,margin:3mm,numbering:none)
    set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
    v(32mm)
    if not master{centerline(school)}
    line(length:100%,stroke:0.5pt)
    v(1mm)
    line(length:100%,stroke:0.5pt)
    centerline(text(size:10pt,thesis))
    line(length:100%,stroke:0.5pt)
    v(1mm)
    line(length:100%,stroke:0.5pt)
    v(1fr)
    if named and has(person){align(center,rotate(-90deg,reflow:true,block(width:150mm,align(center,person))))}
    v(1fr)
    line(length:100%,stroke:0.5pt)
    centerline(m("year"))
    line(length:100%,stroke:0.5pt)
    return
  }
  {
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if named and has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show figure.caption:none
      show image:set image(width:18mm,height:18mm,fit:"contain")
      centerline(s("cover-logo"))
    }else{v(18mm)}
    centerline(text(size:16pt,school))
    if has(faculty){centerline(faculty)}
    v(1fr)
    if has(title){centerline(text(size:16pt,upper(title)))}
    v(1fr)
    centerline(upper(thesis))
    v(12mm)
    if named and has(person){centerline(upper(person))}
    v(14mm)
    centerline(upper(city))
    if has(m("year")){centerline(m("year"))}
    v(18mm)
  }
  next()
  {
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    v(55mm)
    if has(title){centerline(upper(title))}
    v(1fr)
    block(width:100%,tr([#thesis presentada a #if has(faculty){faculty;[ de la ]}#school en cumplimiento parcial de los requisitos para optar al Grado de #degree.],[#thesis submitted to #if has(faculty){faculty;[ of ]}#school in partial fulfilment of the requirements for the degree of #degree.]))
    v(1fr)
    if named and has(person){centerline(tr([por],[by]));v(5mm);centerline(upper(person))}
    v(15mm)
    centerline(city)
    if has(m("year")){centerline(m("year"))}
    v(14mm)
  }
  if named and master and has(s("declaration")){
    next()
    centerline(strong(tr([DECLARACIÓN DE PROPIEDAD INTELECTUAL],[INTELLECTUAL PROPERTY DECLARATION])))
    s("declaration")
  }
  if named and (has(m("advisor")) or has(m("committee")) or has(m("defense_date"))){
    next()
    set par(first-line-indent:0pt,leading:5pt,spacing:7pt)
    centerline(school)
    if has(faculty){centerline(faculty)}
    v(13mm)
    centerline(strong(upper(tr([Informe de aprobación #thesis],[Approval report #thesis]))))
    v(10mm)
    if has(person){centerline(upper(person))}
    if has(m("defense_date")){
      block(width:100%,tr([Fecha del examen de defensa: #m("defense_date")],[Defense examination date: #m("defense_date")]))
    }
    v(9mm)
    let signature(name)=block(width:100%,{
      grid(columns:(1fr,45%),align:(left+bottom,left+bottom),column-gutter:10mm,block(width:100%,name),block(width:100%,{v(12mm);line(length:100%,stroke:0.6pt)}))
      v(6mm)
    })
    if has(m("advisor")){
      strong(tr([Profesor Patrocinante],[Supervisor]))
      signature(m("advisor"))
    }
    if has(m("committee")){
      strong(tr([Comisión Evaluadora],[Examining Committee]))
      for n in m("committee").split(";").filter(has){signature(n)}
    }
  }
  if named and has(s("dedication")){
    next()
    align(right,s("dedication"))
  }
  if named and has(s("acknowledgements")){
    next()
    centerline(strong(tr([AGRADECIMIENTOS],[ACKNOWLEDGMENTS])))
    s("acknowledgements")
  }
  let fore(t)={centerline(strong(t));v(8pt)}
  let has-body=has(s("body")) or has(s("appendix")) or has(s("bibliography"))
  let es-ab=if en{s("abstract-es")}else{(s("abstract"),s("abstract-es")).filter(has).dedup().join([ ])}
  let en-ab=if en{(s("abstract"),s("abstract-en")).filter(has).dedup().join([ ])}else{s("abstract-en")}
  let es-keys=if en{m("keywords_es")}else{m("keywords_list",default:()).join(", ")}
  let en-keys=if en{m("keywords_list",default:())}else{m("keywords_en_list",default:())}
  if has-body or has(s("abbreviations")) or has(es-ab) or has(es-keys) or has(en-ab) or has(en-keys){
    next()
    counter(page).update(1)
    set page(numbering:"i",number-align:bottom+center)
    if has-body{
      fore(tr([ÍNDICE DE CONTENIDOS],[TABLE OF CONTENTS]))
      {
        set par(first-line-indent:0pt,leading:lead,spacing:3pt)
        outline(title:none,depth:5,indent:1em)
      }
      context if query(figure.where(kind:table)).any(f=>f.caption!=none){
        next()
        fore(tr([ÍNDICE DE TABLAS],[LIST OF TABLES]))
        set par(first-line-indent:0pt,leading:lead,spacing:3pt)
        outline(title:none,target:figure.where(kind:table))
      }
      context if query(figure.where(kind:image,outlined:true)).any(f=>f.caption!=none){
        next()
        fore(tr([ÍNDICE DE FIGURAS],[LIST OF FIGURES]))
        set par(first-line-indent:0pt,leading:lead,spacing:3pt)
        outline(title:none,target:figure.where(kind:image,outlined:true))
      }
    }
    if has(s("abbreviations")){next();fore(tr([ÍNDICE DE ABREVIATURAS],[LIST OF ABBREVIATIONS]));s("abbreviations")}
    if has(es-ab) or has(es-keys){
      next()
      fore([RESUMEN])
      es-ab
      if has(es-keys){block(width:100%)[#strong[Palabras clave:] #es-keys]}
    }
    if has(en-ab) or has(en-keys){
      next()
      fore([ABSTRACT])
      if has(en-ab){text(lang:"en",en-ab)}
      if has(en-keys){block(width:100%)[#strong[Keywords:] #en-keys.join(", ")]}
    }
  }
  if has-body{
    next()
    counter(page).update(1)
    set page(numbering:"1",number-align:top+right)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"1.1.-",supplement:tr([Capítulo],[Chapter]))
    show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)).or(heading.where(level:4)):set par(first-line-indent:0pt,justify:false)
    show heading:set text(size:pts,weight:"bold")
    show heading.where(level:3):set block(width:100%,sticky:true,above:step,below:step)
    show heading.where(level:4):set block(width:100%,sticky:true,above:step,below:step)
    show heading.where(level:1):set text(size:pts+2pt,weight:"bold")
    show heading.where(level:1):set align(center)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      context block(width:100%,sticky:true,above:step,below:step*1.5,align(center,[#if h.numbering!=none{counter(heading).display(h.numbering);[ ]}#upper(h.body)]))
    }
    show heading.where(level:2):h=>context block(width:100%,sticky:true,above:step*1.5,below:step,[#if h.numbering!=none{counter(heading).display(h.numbering);[ ]}#upper(h.body)])
    show heading.where(level:4):set text(weight:"regular")
    show heading.where(level:5):it=>[#h(-1.25cm)#text(weight:"regular",[#context if it.numbering!=none{counter(heading).display(it.numbering)} #it.body: ])]
    show heading.where(level:6):it=>[#h(-1.25cm)#text(weight:"regular",[#context if it.numbering!=none{counter(heading).display(it.numbering)} #it.body: ])]
    show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
    show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
    set figure(gap:6pt)
    show figure.caption:set block(width:100%)
    show figure.caption:set align(left)
    show figure.caption:set par(first-line-indent:0pt)
    show figure.caption.where(position:top):set block(sticky:true)
    set table(align:left+top,inset:(x:4pt,y:4pt))
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    if has(s("body")){oni-run-in-headings(s("body"),levels:(5,6))}
    if has(s("bibliography")){
      next()
      heading(level:1,numbering:none,tr([BIBLIOGRAFÍA],[REFERENCES]))
      render-bib(s("bibliography"),size:pts,leading:lead,entry-spacing:8pt,hanging-indent:1.25cm)
    }
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Anexo],[Appendix]))
      show heading.where(level:1):h=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        context block(width:100%,sticky:true,align(center,[#tr([Anexo],[Appendix]) #counter(heading).display("A") #h.body]))
      }
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      oni-run-in-headings(s("appendix"),levels:(5,6))
    }
  }
}
