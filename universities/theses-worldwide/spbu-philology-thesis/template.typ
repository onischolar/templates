#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",d:"master")
  let phd=degree in ("candidate","doctor")
  let ba=degree=="bachelor"
  let en=p("document_language",d:"ru")=="en"
  let tr(r,e)=if en{e}else{r}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let author=authors.join(", ")
  set document(title:meta.title,author:authors,keywords:meta.keywords_list)
  set text(font:latin-serif,size:14pt,lang:tr("ru","en"),top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:10.15pt,spacing:10.15pt,justify:false)
  set page(paper:"a4",margin:(top:20mm,bottom:20mm,left:if phd{25mm}else{30mm},right:if phd{10mm}else{14mm}),numbering:none,header:none,footer:none)
  let c(b,bold:false,size:14pt)=block(width:100%,align(center,text(size:size,weight:if bold{"bold"}else{"regular"},b)))
  let summary=p("output",d:"thesis")=="summary"
  if summary{
    c(meta.title,bold:true)
    if named{c(author)}
    if has(s("abstract")){
      heading(numbering:none,outlined:false,[Аннотация])
      s("abstract")
    }
    if meta.keywords.len()>0{
      parbreak()
      [Ключевые слова: #meta.keywords]
    }
    if has(s("abstract-en")){
      heading(numbering:none,outlined:false,[Abstract])
      if has(p("title_en")){strong(p("title_en"));parbreak()}
      s("abstract-en")
      if has(p("keywords_en")){parbreak();[Keywords: #p("keywords_en")]}
    }
  }else{
    if phd{
      c(tr([САНКТ-ПЕТЕРБУРГСКИЙ ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ],[SAINT-PETERSBURG UNIVERSITY]))
      v(.65fr)
      align(right,emph(tr([На правах рукописи],[As a manuscript copyright])))
      v(.5fr)
      if named and has(author){c(author,bold:true);v(.4fr)}
      c(upper(meta.title),bold:true)
      v(10mm)
      if has(p("specialty")){c([#tr([Научная специальность],[Scientific specialty]) #p("specialty")])}
      v(.5fr)
      c(tr([ДИССЕРТАЦИЯ],[DISSERTATION]))
      c(tr([на соискание учёной степени],[For a scientific degree of]))
      c(if en{
        [#if degree=="doctor"{[Doctor]}else{[Candidate]} of #p("science_branch",d:"Philological") Sciences]
      }else{
        [#if degree=="doctor"{[доктора]}else{[кандидата]} #p("science_branch",d:"филологических") наук]
      })
      let trans=p("translation",d:"auto")
      if trans=="translation" or (trans=="auto" and en){
        v(7mm)
        c(tr([Перевод с русского языка],[Translation from Russian]))
      }
      v(.55fr)
      if named and has(p("supervisor")){
        align(right,block(width:62%,align(right,{
          if degree=="doctor"{tr([Научный консультант:],[Scientific consultant:])}else{tr([Научный руководитель:],[Scientific advisor:])}
          linebreak()
          p("supervisor")
        })))
      }
      v(.55fr)
      c(tr([Санкт-Петербург],[Saint-Petersburg]))
      if has(p("year")){c(p("year"))}
    }else{
      c([Санкт-Петербургский государственный университет])
      v(.65fr)
      if named and has(author){c(author,bold:true);v(7mm)}
      c([Выпускная квалификационная работа],bold:true)
      v(6mm)
      c(meta.title,bold:true)
      v(.7fr)
      c([Уровень образования: #if ba{[бакалавриат]}else{[магистратура]}])
      if has(p("field")){c([Направление #p("field")])}
      if has(p("programme")){c([Основная образовательная программа #p("programme")])}
      if has(p("profile")){c([Профиль #p("profile")])}
      v(.75fr)
      if named{
        align(right,block(width:57%,align(right,{
          set par(leading:1.8pt,spacing:1.8pt)
          if has(p("supervisor")){
            [Научный руководитель:]
            linebreak()
            text(size:12pt,p("supervisor"))
          }
          if has(p("reviewer")){
            v(4pt)
            [Рецензент:]
            linebreak()
            text(size:12pt,p("reviewer"))
          }
        })))
      }
      v(.8fr)
      c([Санкт-Петербург])
      if has(p("year")){c(p("year"))}
      v(6mm)
    }
    pagebreak(weak:true)
    set page(margin:(top:20mm,bottom:20mm,left:if phd{25mm}else{35mm},right:10mm),numbering:"1",header:if phd{context align(center,counter(page).display("1"))}else{none},footer:if phd{none}else{context align(center,counter(page).display("1"))})
    set par(first-line-indent:12.5mm,leading:10.15pt,spacing:10.15pt,justify:true)
    show link:l=>if phd{l.body}else{l}
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#tr("Глава","Chapter") #n.first().]}else{numbering("1.1.",..n)}
    })
    show heading:set text(size:14pt,weight:"bold")
    show heading:set par(leading:10.15pt,spacing:10.15pt,justify:false,first-line-indent:0pt)
    show heading:set block(above:if phd{34.3pt}else{10.15pt},below:if phd{34.3pt}else{10.15pt},sticky:true)
    show heading:set align(if phd{center}else{left})
    show heading.where(level:1):set align(center)
    show heading.where(level:1):h=>{
      if h.numbering!=none{pagebreak(weak:true)}
      upper(h)
    }
    show figure:set block(above:10.15pt,below:10.15pt)
    show figure.where(kind:image):set figure(supplement:tr([Рисунок],[Figure]),numbering:"1")
    show figure.where(kind:table):set figure(supplement:tr([Таблица],[Table]),numbering:"1")
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
    set figure.caption(separator:[ — ])
    show figure.caption:c=>context block(width:100%,sticky:true,align(if c.kind==table{left}else{center},{
      if c.numbering!=none{
        c.supplement + [ ] + c.counter.display(c.numbering)
        c.separator
      }
      c.body
    }))
    set table(align:left+top,stroke:.5pt)
    show table.cell:set text(size:12pt)
    show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
    set math.equation(numbering:n=>[(#n)],supplement:tr([Формула],[Equation]),number-align:right)
    let part(t,body,listed:true,owned-heading:false)={
      pagebreak(weak:true)
    let slot-nodes=if body.has("children"){body.children}else{(body,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,t)
      body
    }
  }
    let omitted-section-notice={
      if has(s("abstract")) or has(s("abstract-en")) or meta.keywords_list.len()>0 or has(p("keywords_en")) {
        block(width:100%,above:8pt,below:8pt,tr([Аннотация и ключевые слова не включены в этот PDF. Выберите «Резюме» в настройках экспорта для отдельного файла.],[The summary and keywords are not included in this PDF. Select Summary in the export options to create the separate file.]))
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part(tr([Оглавление],[Contents]),{
        show outline.entry.where(level:1):e=>upper(e)
        {outline(title:none,depth:3,indent:auto);omitted-section-notice}
      },listed:false)
      pagebreak(weak:true)
    }else{omitted-section-notice}
    if named and has(s("acknowledgements")){part(tr([Благодарности],[Acknowledgments]),s("acknowledgements"),listed:false)}
    if has(s("introduction")){part(tr([Введение],[Introduction]),s("introduction"),owned-heading:true)}
    s("body")
    if has(s("conclusion")){part(tr([Заключение],[Conclusion]),s("conclusion"))}
    if not phd and (has(s("abbreviations")) or has(s("glossary"))) {block(width:100%,above:6pt,below:6pt,tr([Список сокращений и словарь терминов включаются в полную научную диссертацию. Выберите соответствующую научную степень.],[The list of abbreviations and glossary are included in the full research dissertation. Select the applicable research degree.]))}
    if phd and has(s("abbreviations")){part(tr([Список сокращений и условных обозначений],[List of abbreviations]),s("abbreviations"))}
    if phd and has(s("glossary")){part(tr([Словарь терминов],[Glossary]),s("glossary"))}
    let bt=tr([Список использованной литературы],[List of References])
    if has(s("bibliography")){part(bt,render-bib(s("bibliography"),size:14pt,leading:10.15pt,hanging-indent:12.5mm))}
    else if has(s("bib_manual")){part(bt,s("bib_manual"))}
    if not phd{
      if has(s("research-sources")){part([Список источников материала исследования],s("research-sources"))}
      if has(s("reference-sources")){part([Список источников справочного и энциклопедического характера],s("reference-sources"))}
    }
    if phd{
      context{
        let im=if has(s("appendix")){figure.where(kind:image).before(<spbu-appendix-start>)}else{figure.where(kind:image)}
        let tb=if has(s("appendix")){figure.where(kind:table).before(<spbu-appendix-start>)}else{figure.where(kind:table)}
        if query(im).len()>0 or query(tb).len()>0{
          part(tr([Список иллюстративного материала],[List of illustrations]),{
            if query(im).len()>0{outline(title:none,target:im)}
            if query(tb).len()>0{outline(title:none,target:tb)}
          })
        }
      }
    }
    if has(s("appendix")){
      [#metadata(none) <spbu-appendix-start>]
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1{[#tr("Приложение","Appendix") #n.first().]}else{numbering("1.1.",..n)}
      })
      let a=s("appendix")
      let ns=if a.has("children"){a.children}else{(a,)}
      if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Дополнительные материалы],[Supplementary materials]))}
      a
    }
  }
}
