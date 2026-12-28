#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let en=meta.lang_code=="en"
  let tr(pt,en-text)=if en{en-text}else{pt}
  show: oni-academic-defaults.with(continued:tr(("(continua)","(continuação)","(conclusão)"),("(continues)","(continued)","(conclusion)")),repeat-caption:true)
  show: oni-figures.with(layout:q=>{
    q.captions
    q.words
    q.body
    if q.note!=none{
      block(width:100%,above:4pt,{
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
        align(left,q.note)
      })
    }
    q.footnotes
  })
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let degree=p("degree",default:"tcc")
  let doctoral=degree=="doctoral"
  let pg=degree!="tcc"
  let work=if doctoral{[Tese]}else if pg{[Dissertação]}else{[Trabalho de Conclusão de Curso]}
  let qualification=if has(p("qualification")){p("qualification")}else if doctoral{"Doutor"}else if pg{"Mestre"}else{"Bacharel"}
  let school=[Universidade da Integração Internacional da Lusofonia Afro-Brasileira]
  let family=if p("font_style",default:"serif")=="sans"{("Arial",)+latin-sans}else{latin-serif}
  let lead=8.7pt
  let next()=pagebreak(weak:true)
  let c(body)=block(width:100%,align(center,body))
  let title()=c(upper(meta.title+if has(p("subtitle")){": "+p("subtitle")}else{""}))
  let city-year()={
    if has(p("city")){c(upper(p("city")))}
    if has(p("year")){c(p("year"))}
  }
  let nature()=if has(p("nature_note")){p("nature_note")}else{
    if pg{
      [#work apresentada ao Programa de Pós-Graduação#if has(p("program")){[ em #p("program")]}, #school, como requisito para a obtenção do título de #qualification.]
    }else{
      [#work apresentado à Coordenação do Curso#if has(p("program")){[ de #p("program")]}#if has(p("institute")){[, do #p("institute")]}, da #school, como requisito parcial para a obtenção do título de #qualification.]
    }
  }
  let supervisors()=if named{
    if has(p("supervisor")){[Orientador(a): #p("supervisor")]}
    if has(p("co_supervisor")){parbreak();[Coorientador(a): #p("co_supervisor")]}
  }
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:family,lang:tr("pt","en"),region:tr("BR","GB"),size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:20mm,all:true))
  set page(paper:"a4",margin:(left:30mm,right:20mm,top:30mm,bottom:20mm),numbering:none)
  {
    set text(lang:"pt",weight:"bold")
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    if has(s("logo")){
      show image:set image(width:31mm,alt:"Universidade da Integração Internacional da Lusofonia Afro-Brasileira")
      show figure.where(kind:image):set figure(outlined:false,numbering:none)
      show figure.where(kind:image):it=>{
        let parts=oni-parts(it)
        if parts==none{it.body}else{parts.body}
      }
      c(s("logo"))
    }
    c(upper(school))
    if has(p("institute")){c(upper(p("institute")))}
    if has(p("program")){c(upper([#if pg{[Programa de Pós-Graduação em]}else{[Curso de]} #p("program")]))}
    v(1.5fr)
    if named{c(upper(author))}
    v(1.9fr)
    title()
    v(3fr)
    city-year()
  }
  next()
  counter(page).update(1)
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    if named{c(upper(author))}
    v(1.15fr)
    title()
    v(1.4fr)
    block(inset:(left:50%),width:100%,{
      set text(lang:"pt")
      set par(leading:0pt,spacing:0pt,justify:true)
      nature()
      if named and (has(p("supervisor")) or has(p("co_supervisor"))){v(18pt);supervisors()}
    })
    v(2fr)
    city-year()
  }
  next()
  if named and has(s("catalog")){
    {
      show figure.where(kind:image):set figure(outlined:false,numbering:none)
      show figure.where(kind:image):it=>{
        let parts=oni-parts(it)
        if parts==none{it.body}else{parts.body}
      }
      align(center+horizon,s("catalog"))
    }
    next()
  }
  if named and (has(s("approval")) or has(p("approval_date")) or has(p("supervisor")) or has(p("committee"))){
    {
      set text(lang:"pt")
      set par(first-line-indent:0pt,leading:0pt,spacing:8pt,justify:false)
      c(upper(author))
      v(1.2fr)
      title()
      v(1.1fr)
      block(width:100%,inset:(left:50%),{set par(leading:0pt,spacing:0pt,justify:true);nature()})
      if has(p("approval_date")){v(14pt);[Aprovada em: #p("approval_date").]}
      v(25pt)
      c[BANCA EXAMINADORA]
      v(15pt)
      if has(s("approval")){s("approval")}else{
        let signature(name,institution)=block(width:100%,{
          align(center,{
            line(length:84mm,stroke:.5pt)
            parbreak()
            name
            if has(institution){linebreak();institution}
          })
        })
        if has(p("supervisor")){signature([#p("supervisor") (Orientador(a))],p("supervisor_institution",default:school));v(16pt)}
        for examiner in p("committee").split(regex("\\s*;\\s*")).filter(x=>x!=""){
          let parts=examiner.split(regex("\\s*\\|\\s*"))
          signature(parts.first(),if parts.len()>1{parts.at(1)}else{""})
          v(16pt)
        }
      }
      v(1fr)
    }
    next()
  }
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:20.7pt,below:20.7pt)
  show heading:set align(center)
  let section(title,body,listed:false)={
    next()
    heading(numbering:none,outlined:listed,title)
    body
  }
  if named and has(s("dedication")){
    v(4fr)
    block(width:100%,inset:(left:50%),{set par(first-line-indent:0pt,justify:false);align(left,s("dedication"))})
    v(1fr)
    next()
  }
  if named and has(s("acknowledgements")){
    section(tr([AGRADECIMENTOS],[ACKNOWLEDGMENTS]),s("acknowledgements"))
    next()
  }
  if has(s("epigraph")){
    v(4fr)
    block(width:100%,inset:(left:50%),{set par(first-line-indent:0pt,justify:false);align(left,s("epigraph"))})
    v(1fr)
    next()
  }
  let foreign=p("abstract_language",default:"en")
  let foreign-title=if foreign=="es"{[RESUMEN]}else if foreign=="fr"{[RÉSUMÉ]}else if foreign=="other"{if has(p("foreign_abstract_label")){upper(p("foreign_abstract_label"))}else{[ABSTRACT]}}else{[ABSTRACT]}
  let foreign-kw=if foreign=="es"{[Palabras clave:]}else if foreign=="fr"{[Mots-clés :]}else if foreign=="other"{if has(p("foreign_keyword_label")){p("foreign_keyword_label")}else{[Keywords:]}}else{[Keywords:]}
  let abs(k,pt,kws)=if has(s(k)){
    {
      set text(lang:if pt{"pt"}else if foreign=="other"{"en"}else{foreign})
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
      show heading:set block(above:0pt,below:29.4pt)
      heading(numbering:none,outlined:false,if pt{[RESUMO]}else{foreign-title})
      s(k)
      if pt and not en and has(s("abstract")) and has(s("abstract-pt")){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",tr([O resumo em português já usa o campo Resumo. Reúna o texto adicional em um único resumo.],[The Portuguese abstract already uses the primary Abstract field. Combine the additional text into one abstract.])))}
      if has(kws){v(20.7pt);[#strong(if pt{[Palavras-chave:]}else{foreign-kw}) #kws]}
    }
    next()
  }
  let keywords=meta.keywords_list.join("; ")+if meta.keywords_list.len()>0{"."}else{""}
  if en{
    abs("abstract-pt",true,p("other_keywords_pt"))
    abs("abstract",false,keywords)
  }else{
    abs(if has(s("abstract")){"abstract"}else{"abstract-pt"},true,keywords)
    abs("abstract-en",false,p("other_keywords"))
  }
  if has(s("abstract-extra")){
    section(if has(p("extra_abstract_title")){upper(p("extra_abstract_title"))}else{[ABSTRACT]},s("abstract-extra"))
    next()
  }
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]),numbering:"1")
  show figure.where(kind:"quadro"):set figure(supplement:tr([Quadro],[Chart]),numbering:"1")
  show figure.where(kind:"quadro"):set table(stroke:.5pt)
  show figure.where(kind:"graph"):set figure(supplement:tr([Gráfico],[Graph]),numbering:"1")
  set figure.caption(position:top,separator:" – ")
  show figure.caption:cap=>block(width:100%,sticky:true,below:4pt,{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
    align(center,[#if cap.numbering!=none{strong([#cap.supplement #cap.counter.display(cap.numbering)]);[ – ]}#cap.body])
  })
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show table.cell:set align(left+top)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:0pt)
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set block(inset:(left:40mm))
  show quote.where(block:true):set par(first-line-indent:0pt,leading:0pt)
  set math.equation(numbering:"(1)",supplement:tr([Equação],[Equation]))
  set heading(numbering:"1.1")
  let listing(name,target)=context if query(target).len()>0{
    section(name,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      outline(title:none,target:target)
    })
    next()
  }
  listing(tr([LISTA DE FIGURAS],[LIST OF FIGURES]),figure.where(kind:image))
  listing(tr([LISTA DE GRÁFICOS],[LIST OF GRAPHS]),figure.where(kind:"graph"))
  listing(tr([LISTA DE QUADROS],[LIST OF CHARTS]),figure.where(kind:"quadro"))
  listing(tr([LISTA DE TABELAS],[LIST OF TABLES]),figure.where(kind:table))
  if has(s("abbreviations")){section(tr([LISTA DE ABREVIATURAS E SIGLAS],[LIST OF ABBREVIATIONS]),s("abbreviations"));next()}
  if has(s("symbols")){section(tr([LISTA DE SÍMBOLOS],[LIST OF SYMBOLS]),s("symbols"));next()}
  context if query(heading.where(outlined:true)).len()>0{
    section(tr([SUMÁRIO],[CONTENTS]),{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show outline.entry:e=>{
        let h=e.element
        let ordinary=h.numbering=="1.1"
        let title=if ordinary{e.body()}else{[#if h.numbering!=none{e.prefix();[ ]}#e.body()]}
        let value=if h.level<=2{upper(title)}else{title}
        let w=if h.level in (1,3){"bold"}else{"regular"}
        let style=if h.level==4{"italic"}else{"normal"}
        let display=text(weight:w,style:style,value)
        let prefix=if ordinary{text(weight:w,style:style,e.prefix())}else{[]}
        link(h.location(),e.indented(box(width:18mm,prefix),[#display #box(width:1fr,e.fill) #e.page()]))
      }
      outline(title:none,depth:5,indent:0pt)
    })
    next()
  }
  set page(numbering:"1",footer:none,header-ascent:11mm,header:context align(right,text(size:10pt,counter(page).display("1"))))
  counter(heading).update(0)
  {
    show heading:set align(left)
    show heading.where(level:1):h=>{next();upper(h)}
    show heading.where(level:2):set text(weight:"regular")
    show heading.where(level:2):h=>upper(h)
    show heading.where(level:3):set text(weight:"bold")
    show heading.where(level:4):set text(weight:"regular",style:"italic")
    show heading.where(level:5):set text(weight:"regular")
    s("body")
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    section(tr([REFERÊNCIAS],[REFERENCES]),{
      set align(left)
      set par(first-line-indent:0pt,leading:0pt,spacing:12pt,justify:false)
      render-bib(s("bibliography"),leading:0pt,entry-spacing:12pt,hanging-indent:0pt)
    },listed:true)
  }
  if has(s("glossary")){section(tr([GLOSSÁRIO],[GLOSSARY]),s("glossary"),listed:true)}
  let append(k,name)=if has(s(k)){
    next()
    counter(heading).update(0)
    {
      let num(..ns)=if ns.pos().len()==1{[#name #numbering("A",ns.pos().first()) –]}else{numbering("A.1",..ns.pos())}
      set heading(numbering:num,supplement:name)
      show heading.where(level:1):h=>{next();upper(h)}
      s(k)
    }
  }
  append("appendix",tr([APÊNDICE],[APPENDIX]))
  append("annex",tr([ANEXO],[ANNEX]))
  if has(s("index")){section(tr([ÍNDICE],[INDEX]),s("index"),listed:true)}
}
