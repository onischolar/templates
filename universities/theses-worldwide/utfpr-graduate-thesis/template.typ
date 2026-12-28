#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:if meta.lang_code=="en" {("(continues)","(continued)","(conclusion)")}else{("(continua)","(continuação)","(conclusão)")},repeat-caption:true)
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let en=meta.lang_code=="en"
  let tr(a,b)=if en {b}else{a}
  let doctor=g("degree",default:"master")=="doctor"
  let kind=if doctor {"Tese"}else{"Dissertação"}
  let degree=if doctor {"Doutor"}else{"Mestre"}
  let named=not meta.is_blind
  let names=meta.authors.map(a=>a.name).filter(a=>a not in (none,""))
  let author=if named and names.len()>0 {names.first()}else{""}
  let programme=g("programme")
  let city=g("city")
  let year=g("year")
  let school="Universidade Tecnológica Federal do Paraná"
  let translated=if g("translated_title")!="" {g("translated_title")}else{g("title_en")}
  let family=if g("family",default:"sans")=="serif" {latin-serif}else{latin-sans}
  let lead=8.7pt
  let next()=pagebreak(weak:true)
  let c(t)=block(width:100%,align(center,t))
  let title()=strong(upper(meta.title+if g("subtitle")!="" {": "+g("subtitle")}else{""}))
  let place-date()={
    if city!="" {c(strong(upper(city)))}
    if year!="" {c(strong(year))}
  }
  let statement()=if programme!="" {
    [#kind apresentada como requisito para obtenção do título de #degree em #programme, da Universidade Tecnológica Federal do Paraná (UTFPR).]
  }
  set document(title:meta.title,author:if author!="" {(author,)}else{()})
  set text(font:family,size:12pt,lang:tr("pt","en"),region:tr("BR","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:1.5cm,all:true))
  set page(paper:"a4",margin:(top:3cm,bottom:2cm,left:3cm,right:2cm),header:none,footer:none,numbering:none)
  {
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    c(strong(upper(school)))
    v(1.0fr)
    if author!="" {c(strong(upper(author)))}
    v(1.4fr)
    c(title())
    v(3.1fr)
    place-date()
  }
  next()
  counter(page).update(1)
  {
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    if author!="" {c(strong(upper(author)))}
    v(1.35fr)
    c(title())
    if translated!="" {v(28pt);c(strong(translated))}
    v(20pt)
    block(inset:(left:8cm),{
      set text(size:10pt,lang:"pt",region:"BR")
      set par(leading:2pt,spacing:2pt,justify:true)
      statement()
      if named and g("supervisor")!="" {parbreak();[Orientador(a): #g("supervisor")]}
      if named and g("cosupervisor")!="" {parbreak();[Coorientador(a): #g("cosupervisor")]}
    })
    v(1.5fr)
    place-date()
    let lic=g("license",default:"unset")
    if lic!="unset" {
      v(10pt)
      grid(columns:(28mm,1fr),column-gutter:7mm,align:(left+top,left+top),{
        set text(size:8pt)
        if has("cc-icon") {
          show image:set image(width:26mm,alt:if lic=="by" {"Creative Commons Attribution 4.0"}else{"Creative Commons Attribution NonCommercial 4.0"})
          s("cc-icon")
        }else{strong(if lic=="by" {[CC BY]}else{[CC BY-NC]});linebreak()}
        link(if lic=="by" {"https://creativecommons.org/licenses/by/4.0/"}else{"https://creativecommons.org/licenses/by-nc/4.0/"},[4.0 Internacional])
      },{
        set text(size:10pt,lang:"pt",region:"BR")
        set par(leading:0pt,spacing:0pt,justify:true)
        if lic=="by" {
          [Esta licença permite compartilhamento, remixe, adaptação e criação a partir do trabalho, mesmo para fins comerciais, desde que sejam atribuídos créditos ao(s) autor(es). Conteúdos elaborados por terceiros, citados e referenciados nesta obra não são cobertos pela licença.]
        }else{
          [Esta licença permite remixe, adaptação e criação a partir do trabalho, para fins não comerciais, desde que sejam atribuídos créditos ao(s) autor(es). Conteúdos elaborados por terceiros, citados e referenciados nesta obra não são cobertos pela licença.]
        }
      })
    }
  }
  next()
  if named {
    if has("approval") {
      set text(lang:"pt",region:"BR")
      s("approval")
      next()
    }else if g("committee")!="" or g("defence_date")!="" {
      set text(font:latin-sans,size:11pt,lang:"pt",region:"BR")
      set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
      grid(columns:(25mm,1fr,25mm),align:(center+horizon,center+horizon,center+horizon),{
        if has("approval-emblem") {
          show image:set image(width:22mm,alt:"Brasão da República Federativa do Brasil")
          s("approval-emblem")
        }
      },c([Ministério da Educação#linebreak()Universidade Tecnológica Federal do Paraná#linebreak()#if city!="" {[Campus #city]}]),{
        if has("approval-logo") {
          show image:set image(width:22mm,alt:"Universidade Tecnológica Federal do Paraná")
          s("approval-logo")
        }
      })
      line(length:100%,stroke:0.5pt)
      v(16pt)
      c(strong[FOLHA DE APROVAÇÃO])
      v(24pt)
      c(strong(upper(author)))
      v(16pt)
      c(title())
      v(20pt)
      if programme!="" {
        [Trabalho de pesquisa de #if doctor {[doutorado]}else{[mestrado]} apresentado como requisito para obtenção do título de #degree em #programme da Universidade Tecnológica Federal do Paraná (UTFPR).]
        if g("area")!="" { [ Área de concentração: #g("area").] }
      }
      if g("defence_date")!="" {v(16pt);[#strong[Data de aprovação:] #g("defence_date")]}
      if g("committee")!="" {
        v(16pt)
        strong[Banca examinadora]
        for item in g("committee").split(regex("\\s*;\\s*")).filter(x=>x!="") {
          let parts=item.split(regex("\\s*\\|\\s*")).filter(x=>x!="")
          parbreak()
          parts.join(" – ")
        }
      }
      v(20pt)
      if g("approval_generated")!="" {
        text(size:10pt,[Documento gerado pelo Sistema Acadêmico da UTFPR a partir dos dados da Ata de Defesa em #g("approval_generated").])
      }else{
        text(size:10pt,style:"italic",[Inserir a folha de aprovação emitida pelo Sistema Acadêmico da UTFPR como texto, antes da entrega final.])
      }
      next()
    }
  }
  let head(t,listed:false)=heading(level:1,numbering:none,outlined:listed,t)
  set heading(numbering:"1.1")
  show heading:set text(font:family,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:17pt,below:17pt)
  show heading.where(level:1):set align(center)
  if named and has("dedication") {
    v(3fr)
    block(inset:(left:8cm),align(right,s("dedication")))
    v(1fr)
    next()
  }
  if named and (has("acknowledgements") or g("funding")!="") {
    head(tr([AGRADECIMENTOS],[ACKNOWLEDGMENTS]))
    if has("acknowledgements") {s("acknowledgements")}
    if g("funding")!="" {parbreak();g("funding")}
    next()
  }
  if has("epigraph") {v(3fr);block(inset:(left:8cm),align(right,s("epigraph")));v(1fr);next()}
  let abstract(k,english,kws,other:none)=if has(k) or (other!=none and has(other)) {
    let c = if has(k) and other!=none and has(other) and s(k)!=s(other) { [#s(k)#parbreak()#s(other)] } else if has(k) { s(k) } else { s(other) }
    head(if english {[ABSTRACT]}else{[RESUMO]})
    {
      set par(first-line-indent:0pt)
      text(lang:if english {"en"}else{"pt"},region:if english {"GB"}else{"BR"},c)
    }
    if kws not in ("",none,[]) {v(lead);[#if english {[Keywords:]}else{[Palavras-chave:]} #kws]}
    next()
  }
  if en {
    abstract("abstract-pt",false,g("keywords_pt"))
    abstract("abstract",true,meta.keywords,other:"abstract-en")
  }else{
    abstract("abstract",false,meta.keywords,other:"abstract-pt")
    abstract("abstract-en",true,g("keywords_en"))
  }
  context if query(figure.where(kind:image)).len()+query(figure.where(kind:"quadro")).len()>1 {
    head(tr([LISTA DE ILUSTRAÇÕES],[LIST OF ILLUSTRATIONS]))
    outline(title:none,target:figure.where(kind:image).or(figure.where(kind:"quadro")))
    next()
  }
  context if query(figure.where(kind:table)).len()>1 {
    head(tr([LISTA DE TABELAS],[LIST OF TABLES]))
    outline(title:none,target:figure.where(kind:table))
    next()
  }
  if has("abbreviations") {head(tr([LISTA DE ABREVIATURAS E SIGLAS],[LIST OF ABBREVIATIONS]));s("abbreviations");next()}
  if has("symbols") {head(tr([LISTA DE SÍMBOLOS],[LIST OF SYMBOLS]));s("symbols");next()}
  context if query(heading.where(outlined:true)).len()>0 {
    head(tr([SUMÁRIO],[CONTENTS]))
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      let fmt(h,c) = if h.depth == 1 { strong(upper(c)) } else if h.depth == 2 { strong(c) } else if h.depth == 4 { underline(c) } else if h.depth == 5 { emph(c) } else { c }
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
  set page(header-ascent:14mm,header:context align(right,text(size:10pt,counter(page).display("1"))))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]),numbering:"1")
  show figure.where(kind:"quadro"):set figure(supplement:tr([Quadro],[Chart]),numbering:"1")
  show figure.where(kind:"quadro"):set table(stroke:0.5pt)
  show figure.where(kind:image):set figure.caption(position:top,separator:" - ")
  show figure.where(kind:table):set figure.caption(position:top,separator:" - ")
  show figure.where(kind:"quadro"):set figure.caption(position:top,separator:" - ")
  show figure.caption:set text(font:family,size:10pt,weight:"bold")
  show figure.caption:cap=>block(width:100%,sticky:true,align(center,cap))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table:set text(size:10pt)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:2pt)
  set math.equation(numbering:"(1)",supplement:tr([Equação],[Equation]))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:2pt)
  show quote.where(block:true):set block(inset:(left:4cm))
  counter(heading).update(0)
  {
    show heading.where(level:1):set align(left)
    show heading.where(level:1):it=>{next();upper(it)}
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:3):set text(weight:"regular")
    show heading.where(level:4):set text(weight:"regular")
    show heading.where(level:4):underline
    show heading.where(level:5):set text(weight:"regular",style:"italic")
    s("body")
  }
  if has("bibliography") or has("bib_manual") {
    next()
    head(tr([REFERÊNCIAS],[REFERENCES]),listed:true)
    set par(first-line-indent:0pt,leading:0pt,spacing:12pt)
    set par(justify: false)
    render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:12pt,hanging-indent:0pt)
  }
  let endmatter(k,label)=if has(k) {
    next()
    counter(heading).update(0)
    {
      set heading(numbering:(..nums)=>{
        let ns=nums.pos()
        if ns.len()==1 {[#label #numbering("A",ns.first()) -]}
        else {numbering("A.1",..ns)}
      },supplement:label)
      show heading.where(level:1):it=>{
        next()
        v(1fr)
        align(center,it)
        v(1fr)
        next()
      }
      s(k)
    }
  }
  endmatter("appendix",tr([APÊNDICE],[APPENDIX]))
  endmatter("annex",tr([ANEXO],[ANNEX]))

  if (g("license",default:"unset")=="unset") and ("cc-icon",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(if meta.lang_code == "pt" { "O ícone Creative Commons não está incluído sem uma licença selecionada. Escolha a licença aplicável em Licença." } else { "The Creative Commons icon is not included without a selected license. Choose the applicable license in the License option." }))
  }
}
