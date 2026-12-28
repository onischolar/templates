#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let en=meta.lang_code=="en"
  if not en and slots.at("abstract-pt",default:none) not in (none,[],[ ]){
    let main=slots.at("abstract",default:none)
    let portuguese=slots.at("abstract-pt")
    slots.insert("abstract",if main in (none,[],[ ]){portuguese}else{[#main#parbreak()#portuguese]})
  }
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
  let degree=p("degree",default:"master")
  let pg=degree!="tcc"
  let doctor=degree=="doctoral"
  let duplex=not pg and p("print_mode",default:"recto")=="duplex"
  let next()=if duplex{pagebreak(to:"odd",weak:true)}else{pagebreak(weak:true)}
  let next-body()={
    if duplex{[#metadata(none)<ufv-break-boundary>]}
    next()
  }
  let kind=if doctor{[Tese]}else if pg{[Dissertação]}else{[Monografia]}
  let degree-title=if has(p("degree_title")){p("degree_title")}else if doctor{"Doctor Scientiae"}else if pg{"Magister Scientiae"}else{"Bacharel"}
  let family=if p("font_style",default:"serif")=="sans"{("Arial",)+latin-sans}else{latin-serif}
  let lead=6pt
  let c(body)=block(width:100%,align(center,body))
  let place-year()={
    c(strong(if pg{"VIÇOSA - MINAS GERAIS"}else{"VIÇOSA - MG"}))
    if has(p("year")){c(strong(p("year")))}
  }
  let title()=c(strong(upper(meta.title)))
  let nature()={
    if has(p("nature_note")){p("nature_note")}
    else if pg{
      [#kind apresentada à Universidade Federal de Viçosa, como parte das exigências do Programa de Pós-Graduação #if has(p("program")){[em #p("program")]}, para obtenção do título de #degree-title.]
    }else{
      [Monografia apresentada ao Curso #if has(p("program")){[de #p("program")]} da Universidade Federal de Viçosa, como requisito para obtenção do título de #degree-title.]
    }
  }
  let supervisors()=if named and has(p("supervisor")){
    [Orientador(a): #p("supervisor")]
    if has(p("co_supervisors")){parbreak();[Coorientador(es): #p("co_supervisors")]}
  }
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:family,lang:tr("pt","en"),region:tr("BR","GB"),size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:1.25cm,all:true))
  set page(paper:"a4",binding:left,margin:if duplex{(inside:30mm,outside:20mm,top:30mm,bottom:20mm)}else{(left:30mm,right:20mm,top:30mm,bottom:20mm)},numbering:none)
  {
    set text(lang:"pt")
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    c(strong[UNIVERSIDADE FEDERAL DE VIÇOSA])
    v(if pg{1fr}else{1.5fr})
    c(strong(upper(author)))
    v(if pg{1fr}else{2fr})
    title()
    v(if pg{3fr}else{2.5fr})
    place-year()
  }
  next()
  counter(page).update(1)
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    c(strong(upper(author)))
    v(if pg{1.4fr}else{2fr})
    title()
    v(22pt)
    block(inset:(left:50%),width:100%,{
      set par(leading:0pt,spacing:0pt,justify:true)
      nature()
      if named and has(p("supervisor")){v(12pt);supervisors()}
    })
    v(2.5fr)
    place-year()
  }
  next()
  if named and has(s("catalog")){
    {
      show figure:it=>{
        let parts=oni-parts(it)
        if parts==none{it}else{parts.body}
      }
      align(center+horizon,s("catalog"))
    }
    next()
    counter(page).update(n=>n - 1)
  }
  if has(s("errata")){
    c(strong[ERRATA])
    v(12pt)
    s("errata")
    next()
  }
  if named and (has(p("defence_date")) or has(p("supervisor")) or has(s("approval")) or has(p("committee"))){
    {
      set par(first-line-indent:0pt,leading:0pt,spacing:6pt,justify:false)
      c(strong(upper(author)))
      v(1fr)
      title()
      v(20pt)
      block(width:100%,inset:(left:50%),{set par(leading:0pt,spacing:0pt,justify:true);nature()})
      v(1fr)
      if has(p("defence_date")){[APROVADA: #p("defence_date").];v(12pt)}
      if has(s("approval")){s("approval")}else{
        let signature(n,role:none)=block(width:100%,align(center,{
          line(length:65mm,stroke:.4pt)
          parbreak()
          n
          if role!=none{linebreak();role}
        }))
        if pg{
          [Assentimento:]
          if has(author){signature(author,role:"Autor(a)")}
          if has(p("supervisor")){v(9pt);signature(p("supervisor"),role:"Orientador(a)")}
        }else{
          if has(p("committee")){
            for name in p("committee").split(regex("\\s*;\\s*")).filter(x=>x!=""){
              signature(name)
              v(10pt)
            }
          }
          if has(p("supervisor")){signature(p("supervisor"),role:"Orientador(a)")}
        }
      }
      v(1fr)
    }
    next()
  }
  let section(t,body,listed:false)={
    next()
    heading(numbering:none,outlined:listed,t)
    body
  }
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set align(center)
  show heading:set block(sticky:true,above:18pt,below:18pt)
  if named and has(s("dedication")){
    v(4fr)
    block(width:100%,inset:(left:45%),align(right,s("dedication")))
    v(1fr)
    next()
  }
  if named and (has(s("acknowledgements")) or p("capes_support",default:"unset")=="yes"){
    section(tr([AGRADECIMENTOS],[ACKNOWLEDGMENTS]),{
      s("acknowledgements")
      if p("capes_support",default:"unset")=="yes"{
        parbreak()
        tr([O presente trabalho foi realizado com apoio da Coordenação de Aperfeiçoamento de Pessoal de Nível Superior – Brasil (CAPES) – Código de Financiamento 001.],[This study was financed in part by the Coordenação de Aperfeiçoamento de Pessoal de Nível Superior – Brasil (CAPES) – Finance Code 001.])
      }
    })
    next()
  }
  if has(s("epigraph")){
    v(4fr)
    block(width:100%,inset:(left:45%),align(right,s("epigraph")))
    v(1fr)
    next()
  }
  let abs(k,english,kws)=if has(s(k)){
    {
      set text(lang:if english{"en"}else{"pt"},region:if english{"GB"}else{"BR"})
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
      heading(numbering:none,outlined:false,if english{[ABSTRACT]}else{[RESUMO]})
      if pg{
        {
          set par(leading:0pt,spacing:0pt,justify:false)
          if named{if has(p("bibliographic_author")){p("bibliographic_author")}else{author};[, ]}
          [#if doctor{[D.Sc.]}else{[M.Sc.]}, Universidade Federal de Viçosa#if has(if english{p("date_en")}else{p("date_pt")}){[, #if english{p("date_en")}else{p("date_pt")}]}else if has(p("year")){[, #p("year")]}. ]
          strong(if english{if en{meta.title}else{p("title_en")}}else{if en{p("title_pt")}else{meta.title}})
          [.]
          if named and has(p("supervisor")){[ #if english{[Adviser:]}else{[Orientador(a):]} #p("supervisor").]}
          if named and has(p("co_supervisors")){[ #if english{[Co-advisers:]}else{[Coorientador(es):]} #p("co_supervisors").]}
        }
        v(18pt)
      }
      s(k)
      if has(kws){v(18pt);[#if english{[Keywords:]}else{[Palavras-chave:]} #kws]}
    }
    next()
  }
  let keywords=meta.keywords_list.join("; ")+if meta.keywords_list.len()>0{"."}else{""}
  if en{
    abs("abstract-pt",false,p("other_keywords_pt"))
    abs("abstract",true,keywords)
  }else{
    abs("abstract",false,keywords)
    abs("abstract-en",true,p("other_keywords_en"))
  }
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]),numbering:"1")
  show figure.where(kind:"quadro"):set figure(supplement:tr([Quadro],[Chart]),numbering:"1")
  show figure.where(kind:"quadro"):set table(stroke:.5pt)
  set figure.caption(position:top,separator:" – ")
  show figure.caption:set text(size:10pt,weight:"regular")
  show figure.caption:it=>block(width:100%,sticky:true,below:4pt,align(center,it))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table:set text(size:10pt)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(leading:0pt,first-line-indent:0pt)
  show quote.where(block:true):set block(inset:(left:40mm))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:0pt,first-line-indent:0pt)
  show footnote.entry:set align(left)
  set math.equation(numbering:"(1)",supplement:tr([Equação],[Equation]))
  set heading(numbering:"1.1")
  let list-of(t,selector)=context if query(selector).len()>0{
    section(t,{
      set par(first-line-indent:0pt,justify:false)
      outline(title:none,target:selector)
    })
    next()
  }
  list-of(tr([LISTA DE ILUSTRAÇÕES],[LIST OF ILLUSTRATIONS]),figure.where(kind:image).or(figure.where(kind:"quadro")))
  list-of(tr([LISTA DE TABELAS],[LIST OF TABLES]),figure.where(kind:table))
  if has(s("abbreviations")){section(tr([LISTA DE ABREVIATURAS E SIGLAS],[LIST OF ABBREVIATIONS]),s("abbreviations"));next()}
  if has(s("symbols")){section(tr([LISTA DE SÍMBOLOS],[LIST OF SYMBOLS]),s("symbols"));next()}
  context if query(heading.where(outlined:true)).len()>0{
    section(tr([SUMÁRIO],[CONTENTS]),{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      let fmt(h,c) = if h.depth == 1 { strong(upper(c)) } else if h.depth == 2 { strong(c) } else if h.depth == 5 { emph(c) } else { c }
      let special(h) = h.depth == 1 and h.supplement in (tr([APÊNDICE],[APPENDIX]),tr([ANEXO],[ANNEX]))
      let numbered = query(heading.where(outlined:true)).filter(h => h.numbering != none and not special(h))
      let widths = numbered.map(h => measure(fmt(h,numbering(h.numbering,..counter(heading).at(h.location())))).width)
      let prefix-width = if widths.len() > 0 { calc.max(..widths) } else { 0pt }
      show outline.entry: e => {
        let h = e.element
        let prefix = if h.numbering != none and not special(h) { fmt(h,e.prefix()) } else { [] }
        let title = if special(h) { fmt(h,[#e.prefix() #e.body()]) } else { fmt(h,e.body()) }
        link(h.location(),grid(columns:(prefix-width,1fr),column-gutter:3pt,align:left+top,prefix,[#title #box(width:1fr,e.fill) #e.page()]))
      }
      outline(title:none,depth:5,indent:0pt)
    })
    next()
  }
  set page(numbering:"1",footer:none,header-ascent:11mm,header:context {
    let physical=here().page()
    let blank=duplex and calc.even(physical) and query(<ufv-break-boundary>).any(m=>m.location().page()==physical - 1)
    if not blank{
      align(if duplex and calc.even(physical){left}else{right},text(size:10pt,counter(page).display("1")))
    }
  })
  let end-section(t,body)={
    next-body()
    heading(numbering:none,outlined:true,t)
    body
  }
  counter(heading).update(0)
  {
    show heading.where(level:1):set align(left)
    show heading.where(level:1):h=>context{if counter(heading).get().first()==1{next()}else{next-body()};upper(h)}
    show heading.where(level:2):set align(left)
    show heading.where(level:3):set align(left)
    show heading.where(level:3):set text(weight:"regular")
    show heading.where(level:4):set align(left)
    show heading.where(level:4):set text(weight:"regular")
    show heading.where(level:4):underline
    show heading.where(level:5):set align(left)
    show heading.where(level:5):set text(weight:"regular",style:"italic")
    s("body")
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    end-section(tr([REFERÊNCIAS],[REFERENCES]),{
      set align(left)
      set par(first-line-indent:0pt,leading:0pt,spacing:12pt,justify:false)
      render-bib(s("bibliography"),leading:0pt,entry-spacing:12pt,hanging-indent:0pt)
    })
  }
  if has(s("glossary")){end-section(tr([GLOSSÁRIO],[GLOSSARY]),s("glossary"))}
  let append(k,name)=if has(s(k)){
    next-body()
    counter(heading).update(0)
    {
      let num(..ns)=if ns.pos().len()==1{[#name #numbering("A",ns.pos().first()) –]}else{numbering("A.1",..ns.pos())}
      set heading(numbering:num,supplement:name)
      show heading.where(level:1):h=>context{if counter(heading).get().first()==1{next()}else{next-body()};h}
      s(k)
    }
  }
  append("appendix",tr([APÊNDICE],[APPENDIX]))
  append("annex",tr([ANEXO],[ANNEX]))
  if has(s("index")){end-section(tr([ÍNDICE],[INDEX]),s("index"))}
}
