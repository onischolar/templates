#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:("(continua)","(continuação)","(conclusão)"),repeat-caption:true)
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let en=meta.lang_code=="en"
  let tr(a,b)=if en {b}else{a}
  let doctor=g("degree",default:"master")=="doctor"
  let kind=if doctor {"Tese"}else{"Dissertação"}
  let degree=g("degree_name",default:if doctor {"Doutor"}else{"Mestre"})
  let named=not meta.is_blind
  let names=meta.authors.map(a=>a.name).filter(a=>a!="" and a!=none)
  let author=if named and names.len()>0 {names.first()}else{""}
  let supervisor=if named {g("supervisor")}else{""}
  let cosupervisor=if named {g("cosupervisor")}else{""}
  let program=g("programme")
  let city=g("city",default:"Belo Horizonte")
  let year=g("year")
  let school="Pontifícia Universidade Católica de Minas Gerais"
  let font=if g("family",default:"serif")=="sans" {("Arial",)+latin-sans}else{latin-serif}
  let lead=6pt
  let next()=pagebreak(weak:true)
  let c(t)=block(width:100%,align(center,t))
  let title()=text(weight:"bold",[
    #upper(meta.title)#if g("subtitle")!="" {[: #g("subtitle")]}
  ])
  let statement()=if en {[
    #if doctor {[Thesis]}else{[Dissertation]} presented to the postgraduate programme#if program!="" { [ in #program] } of #school in partial fulfillment of the requirements for the degree of #degree.
  ]}else{[
    #kind apresentada ao Programa de Pós-Graduação#if program!="" { [ em #program] } da #school como requisito parcial para obtenção do título de #degree.
  ]}
  set document(title:meta.title,author:if author!="" {(author,)}else{()})
  set text(font:font,size:12pt,lang:tr("pt","en"),region:tr("BR","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:1.25cm,all:true))
  set page(paper:"a4",margin:(top:3cm,bottom:2cm,left:3cm,right:2cm),header:none,footer:none,numbering:none)
  {
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    c(upper(school))
    if program!="" {c([Programa de Pós-Graduação em #program])}
    v(1fr)
    if author!="" {c(author)}
    v(1.5fr)
    c(title())
    if g("volume")!="" {c(g("volume"))}
    v(2.4fr)
    c(city)
    if year!="" {c(year)}
    next()
  }
  counter(page).update(1)
  {
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    if author!="" {c(author)}
    v(1.8fr)
    c(title())
    if g("volume")!="" {c(g("volume"))}
    v(34pt)
    block(inset:(left:7cm),{
      set par(leading:2pt,spacing:2pt)
      statement()
      if g("area")!="" {parbreak();[#tr("Área de concentração","Concentration"): #g("area")]}
      if supervisor!="" {v(12pt);[#tr("Orientador(a)","Advisor"): #supervisor]}
      if cosupervisor!="" {linebreak();[#tr("Coorientador(a)","Co-advisor"): #cosupervisor]}
    })
    v(1.8fr)
    c(city)
    if year!="" {c(year)}
    next()
    if named and has("catalogue-card") {
      v(1fr)
      c(text(size:10pt,tr([FICHA CATALOGRÁFICA],[CATALOGUE DATA])))
      c(text(size:10pt,[#tr("Elaborada pela Biblioteca da","Prepared by the library of") #school]))
      block(width:100%,inset:(left:12mm,right:12mm),{
        block(width:100%,stroke:0.5pt,inset:5pt,text(size:10pt,s("catalogue-card")))
      })
      next()
    }
  }
  let head(t,listed:false)=heading(level:1,numbering:none,outlined:listed,t)
  set heading(numbering:"1.1")
  show heading:set text(font:font,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading.where(level:1):set align(center)
  if has("errata") {head(tr([ERRATA],[ERRATA]));s("errata");next()}
  {
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    if author!="" {c(author)}
    v(1fr)
    c(title())
    v(25pt)
    block(inset:(left:7cm),{
      set par(leading:2pt,spacing:2pt)
      statement()
      if g("area")!="" {parbreak();[#tr("Área de concentração","Concentration"): #g("area")]}
    })
    v(1fr)
    let person(name,aff,role)=if name!="" {
      c(line(length:80mm,stroke:0.5pt))
      c(text(size:11pt,[#name #if aff!="" { [ – #aff] } #if role!="" {[(#role)]}]))
      v(20pt)
    }
    person(supervisor,"PUC Minas",tr("Orientador(a)","Advisor"))
    if cosupervisor!="" {person(cosupervisor,"PUC Minas",tr("Coorientador(a)","Co-advisor"))}
    if named {
      for ent in g("committee").split(regex("\\s*;\\s*")) {
        let part=ent.split(regex("\\s*\\|\\s*"))
        person(part.first(),part.at(1,default:""),tr("Banca Examinadora","Examination Committee"))
      }
    }
    v(1fr)
    if g("defence_date")!="" {c([#city, #g("defence_date")])}
    else {c(city)}
    next()
  }
  if named and has("dedication") {v(1fr);align(right,s("dedication"));next()}
  if named and has("acknowledgements") {head(tr([AGRADECIMENTOS],[ACKNOWLEDGMENTS]));s("acknowledgements");next()}
  if has("epigraph") {v(1fr);block(inset:(left:7cm),align(right,s("epigraph")));next()}
  let abstract(k,english,kws,other:none)=if has(k) or (other!=none and has(other)) {
    let c = if has(k) and other!=none and has(other) and s(k)!=s(other) { [#s(k)#parbreak()#s(other)] } else if has(k) { s(k) } else { s(other) }
    head(if english {[ABSTRACT]}else{[RESUMO]})
    {set par(first-line-indent:0pt);text(font:font,lang:if english {"en"}else{"pt"},region:if english {"GB"}else{"BR"},c)}
    if kws!="" {v(lead);[#strong(if english {[Keywords:]}else{[Palavras-chave:]}) #kws]}
    next()
  }
  if en {
    abstract("abstract-pt",false,g("keywords_pt"))
    abstract("abstract",true,meta.at("keywords",default:""),other:"abstract-en")
  } else {
    abstract("abstract",false,meta.at("keywords",default:""),other:"abstract-pt")
    abstract("abstract-en",true,g("keywords_en"))
  }
  context if query(figure.where(kind:image)).len()>0 {
    head(tr([LISTA DE FIGURAS],[LIST OF FIGURES]))
    outline(title:none,target:figure.where(kind:image))
    next()
  }
  context if query(figure.where(kind:table)).len()>0 {
    head(tr([LISTA DE TABELAS],[LIST OF TABLES]))
    outline(title:none,target:figure.where(kind:table))
    next()
  }
  context if query(figure.where(kind:"quadro")).len()>0 {
    head(tr([LISTA DE QUADROS],[LIST OF CHARTS]))
    outline(title:none,target:figure.where(kind:"quadro"))
    next()
  }
  if has("abbreviations") {head(tr([LISTA DE ABREVIATURAS E SIGLAS],[LIST OF ABBREVIATIONS]));s("abbreviations");next()}
  if has("symbols") {head(tr([LISTA DE SÍMBOLOS],[LIST OF SYMBOLS]));s("symbols");next()}
  context if query(heading.where(outlined:true)).len()>0 {
    head(tr([SUMÁRIO],[CONTENTS]))
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      let fmt(h,c) = if h.depth == 1 { strong(upper(c)) } else if h.depth == 2 { strong(c) } else if h.depth == 3 { strong(emph(c)) } else if h.depth == 4 { emph(c) } else { c }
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
    }
    next()
  }
  set page(header-ascent:8mm,header:context align(right,text(size:10pt,counter(page).display("1"))))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]),numbering:"1")
  show figure.where(kind:"quadro"):set figure(supplement:tr([Quadro],[Chart]),numbering:"1")
  show figure.where(kind:"quadro"):set table(stroke:0.5pt)
  show figure.where(kind:image):set figure.caption(position:top,separator:[ – ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ – ])
  show figure.where(kind:"quadro"):set figure.caption(position:top,separator:[ – ])
  show figure.caption:set text(font:font,size:12pt)
  show figure.caption:cap=>block(width:100%,sticky:true,align(center,cap))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:2pt)
  set math.equation(numbering:"(1)",supplement:tr([Equação],[Equation]))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:2pt)
  counter(heading).update(0)
  {
    show heading.where(level:1):set align(left)
    show heading.where(level:1):it=>{
      next()
      upper(it)
    }
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:3):set text(weight:"bold",style:"italic")
    show heading.where(level:4):set text(weight:"regular",style:"italic")
    show heading.where(level:5):set text(weight:"regular")
    if has("introduction") {let slot-nodes=if s("introduction").has("children"){s("introduction").children}else{(s("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level:1,tr([Introdução],[Introduction]))};s("introduction")}
    s("body")
    if has("conclusions") {{
    let section-content = s("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level:1,tr([Conclusão],[Conclusion])) }; section-content
  }}
  }
  if has("bibliography") or has("bib_manual") {
    next()
    head(tr([REFERÊNCIAS],[REFERENCES]),listed:true)
    set par(justify: false)
    render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:14pt,hanging-indent:0pt)
  }
  if has("glossary") {next();head(tr([GLOSSÁRIO],[GLOSSARY]),listed:true);s("glossary")}
  let endmatter(k,label)=if has(k) {
    next()
    counter(heading).update(0)
    {
      set heading(numbering:(..nums)=>{
        let ns=nums.pos()
        if ns.len()==1 {[#label #numbering("A",ns.first()) –]}
        else {numbering("A.1",..ns)}
      },supplement:label)
      show heading.where(level:1):it=>{next();upper(it)}
      s(k)
    }
  }
  endmatter("appendix",tr([APÊNDICE],[APPENDIX]))
  endmatter("annex",tr([ANEXO],[ANNEX]))
  if has("index") {next();head(tr([ÍNDICE],[INDEX]),listed:true);s("index")}
}
