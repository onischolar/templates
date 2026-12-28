#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"manuscript")
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"es",region:"MX",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(justify:false,first-line-indent:(amount:2cm,all:true),leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:if m("line_numbers",default:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:6pt)
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):it=>[#text(weight:"regular",style:"italic",it.body) #h(0.2em)]
  show heading.where(level:3):it=>[#text(weight:"regular",style:"italic",it.body) #h(0.2em)]
  show heading.where(level:4):it=>[#text(weight:"regular",style:"italic",it.body) #h(0.2em)]
  show heading.where(level:5):it=>[#text(weight:"regular",style:"italic",it.body) #h(0.2em)]
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Tabla])
  set figure(gap:6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  // Text footnotes are disallowed. Table notes are rendered immediately beneath their own tables.
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  let record(f,mark:false)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let lab=numbering(f.numbering,n)
    pdf.artifact([#metadata((kind:f.kind,lab:lab,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rmb-art>])
    if mark and f.kind==image{block(width:100%)[#f.supplement #lab: se encuentra en la exportación «Figuras».]}
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,lab:none,supplement:[Tabla],body:t,title:none,translated:none,note:none,footnotes:none))<rmb-art>])
  let replay-tables()=context{
    let items=query(<rmb-art>).map(x=>x.value).filter(v=>v.kind==table)
    for (i,item) in items.enumerate(){
      pagebreak(weak:true)
      let tag="rmb-note-"+str(i)
      let ctr=counter(tag)
      ctr.update(0)
      {
        show footnote:n=>context{
          ctr.step()
          context {
            let k=ctr.get().first()
            [#metadata((group:i,index:k,body:n.body))<rmb-note>#super(numbering("a",k))]
          }
        }
        if item.lab!=none{block(width:100%,sticky:true,[#strong[#item.supplement #item.lab.] #if has(item.title){item.title}])}
        item.body
        if has(item.translated){item.translated}
        if has(item.note){item.note}
        if has(item.footnotes){item.footnotes}
      }
      context {
        for n in query(<rmb-note>).map(v=>v.value).filter(v=>v.group==i){
          block(width:100%)[#super(numbering("a",n.index)) #n.body]
        }
      }
    }
  }
  let replay-images(captions:false)=context{
    let items=query(<rmb-art>).map(x=>x.value).filter(v=>v.kind==image)
    if items.len()>0 {
      if mode!="figures"{pagebreak(weak:true)}
      if captions{heading(numbering:none)[Pies de figura]}
      for item in items{
        if not captions{block(width:100%,sticky:true,align(center,item.body))}
        if item.lab!=none{block(width:100%)[#strong[#item.supplement #item.lab.] #if has(item.title){item.title}]}
        if has(item.translated){item.translated}
        if has(item.note){item.note}
        if has(item.footnotes){item.footnotes}
      }
    }
  }
  let appendix()=if has(s("appendix")){
    if mode!="figures"{pagebreak(weak:true)}
    counter(heading).update(0)
    set heading(numbering:(..n)=>[Anexo #numbering("A.1",..n.pos())],supplement:[Anexo])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      it
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let keywords(label,value)=if value.len()>0{block(width:100%)[#strong[#label:] #value.join("; ")]}
  let titles()={
    set par(first-line-indent:0pt)
    if has(m("title")){block(width:100%,sticky:true,strong(m("title")))}
    if has(m("title_en")){block(width:100%,sticky:true,text(lang:"en",weight:"bold",m("title_en")))}
  }
  let persons()=if people.len()>0{
    set par(first-line-indent:0pt)
    people.map(a=>[
      #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}
    ]).join(", ")
    parbreak()
    for (i,u) in orgs.enumerate(){
      [#super(numbering("a",i+1)) #u]
      parbreak()
    }
    for a in people{
      if has(a.at("email",default:"")){[#if a.at("corresponding",default:false){text("*")} #a.email];parbreak()}
    }
  }
  let body-source()={s("body");s("tables");s("figures");appendix()}
  if mode=="figures"{
    set par.line(numbering:none)
    titles()
    replay-images()
    {
      show figure:f=>if f.kind==image{record(f)}else{none}
      show table:none
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:none
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(body-source())
    }
  } else if mode=="cover-letter"{
    set par.line(numbering:none)
    titles()
    if not blind{
      persons()
      field([Carta de presentación],s("cover-letter"))
      field([Disponibilidad de datos],m("data_availability"))
      field([Declaración de uso de IA],s("ai-disclosure"))
    }
  } else {
    if has(m("running_title")) or (not blind and has(m("running_authors"))){
      block(width:100%)[#if not blind and has(m("running_authors")){m("running_authors");if has(m("running_title")){[. – ]}}#m("running_title")]
    }
    titles()
    persons()
    {
      set par(first-line-indent:0pt)
      field([Resumen],s("abstract"))
      keywords([Palabras clave],m("keywords_list",default:()))
      field([Abstract],if has(s("abstract-en")){text(lang:"en",s("abstract-en"))})
      keywords([Keywords],m("keywords_en_list",default:()))
    }
    {
      show figure:f=>if f.kind in (image,table){record(f,mark:mode=="manuscript")}else{f}
      show table:record-table
      show footnote:n=>[ (Nota no admitida como pie de página: integre este contenido en el texto antes del envío. #n.body)]
      if has(s("body")){oni-run-in-headings(s("body"),levels:(2,3,4,5))}
      s("tables")
      s("figures")
      appendix()
    }
    if not blind{field([Agradecimientos],s("acknowledgements"))}
    if not blind and mode=="manuscript" and (has(s("cover-letter")) or has(s("ai-disclosure")) or has(m("data_availability"))){
      block(width:100%)[La declaración de datos y el uso de IA se incluyen en la exportación «Carta de presentación».]
    }
    if has(s("bibliography")){
      heading(numbering:none)[Referencias]
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
    }
    {
      set par.line(numbering:none)
      set par(first-line-indent:0pt)
      replay-tables()
    }
    if mode=="manuscript"{
      set par(first-line-indent:0pt)
      replay-images(captions:true)
    }else{
      set par.line(numbering:none)
      set par(first-line-indent:0pt)
      replay-images()
    }
    if mode=="complete" and not blind and (has(s("cover-letter")) or has(s("ai-disclosure")) or has(m("data_availability"))){
      pagebreak(weak:true)
      field([Carta de presentación],s("cover-letter"))
      field([Disponibilidad de datos],m("data_availability"))
      field([Declaración de uso de IA],s("ai-disclosure"))
    }
  }
}
