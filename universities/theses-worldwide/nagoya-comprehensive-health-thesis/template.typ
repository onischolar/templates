#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let doctoral=g("degree",default:"master")=="doctor"
  let ja=meta.lang_code!="en"
  let tr(a,b)=if ja {a} else {b}
  let names=meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none)
  let candidates=if doctoral and names.len()>0 {(names.first(),)} else {names}
  let author=if named {candidates.join(tr("、",", "))} else {""}
  let course-ja=("nursing":[看護学コース],"medical-technology":[医療技術学コース],"rehabilitation":[リハビリテーション療法学コース]).at(g("course",default:"nursing"),default:[看護学コース])
  let course-en=("nursing":[Nursing],"medical-technology":[Medical Technology],"rehabilitation":[Rehabilitation Therapy]).at(g("course",default:"nursing"),default:[Nursing])
  let j(t)=oni-passage("ja",t)
  let e(t)=text(font:latin-serif,lang:"en",region:"GB",t)
  let next()=pagebreak(weak:true)
  let c(t)=block(width:100%,align(center,t))
  let h0(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let size=if doctoral {12pt} else {10.5pt}
  let lead=if doctoral {15.6pt} else {6.65pt}
  let translation=g("translated_title")
  let japanese-title=if ja {meta.title} else {translation}
  let english-title=if ja {translation} else {meta.title}
  set document(title:meta.title,author:if named {candidates} else {()})
  set page(paper:"a4",margin:if doctoral {30mm} else {(top:25mm,bottom:30mm,left:25mm,right:25mm)},numbering:none)
  set text(font:if ja {zh-serif} else {latin-serif},size:size,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt,tracking:if ja and not doctoral {0.8pt} else {0pt})
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:size,all:true))
  {
    set text(size:18pt,tracking:0pt)
    set par(justify:false,leading:10pt,spacing:0pt,first-line-indent:0pt)
    v(if doctoral {108pt} else {84pt})
    c(j([#if g("academic_year")!="" {[#g("academic_year")年度　]} #if doctoral {[学位申請論文]} else {[修士論文]}]))
    v(24pt)
    c(text(size:20pt,if doctoral {meta.title} else {[#j([論文題目：]) #meta.title]}))
    if not ja and japanese-title!="" {
      v(12pt)
      c(text(size:18pt,j([（#japanese-title）])))
    }
    v(1fr)
    c(j([名古屋大学大学院医学系研究科]))
    v(12pt)
    c(j([総合保健学専攻]))
    v(12pt)
    if not doctoral {c(j(course-ja))}
    if doctoral and named and g("supervisor")!="" {c(j([（指導：#g("supervisor")）]))}
    v(32pt)
    {
      set text(size:14pt)
      if doctoral {
        if author not in (none, "") {c(author)}
      } else {
        align(center,block(width:65%,grid(columns:(auto,1fr),gutter:10pt,align:(right+top,left+top),
          ..if named and g("student_id")!="" {(j([学生番号：]),g("student_id"))} else {()},
          ..if named and author not in (none, "") {(j([氏　名：]),author)} else {()},
        )))
      }
    }
    v(86pt)
  }
  next()
  set heading(numbering:"1.1.",supplement:tr([節],[Section]))
  show heading: set par(first-line-indent:0pt)
  show heading: set text(size:size,weight:"bold")
  show heading: set block(sticky:true,above:lead,below:lead)
  show heading.where(level:4): set text(style:"italic")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  let details(is-ja)={
    set par(first-line-indent:0pt,justify:false)
    align(right,{
      if is-ja {j([医学系研究科　総合保健学専攻　#course-ja])}
      else {[Graduate School of Medicine, Comprehensive Health Sciences — #course-en]}
      if named and not doctoral and g("student_id")!="" {parbreak();if is-ja {j([学生番号：#g("student_id")])} else {[Student ID: #g("student_id")]}}
      if named and author not in (none, "") {parbreak();author}
      if named and g("supervisor")!="" {parbreak();if is-ja {j([指導教員：#g("supervisor")])} else {[Supervisor: #g("supervisor")]}}
    })
  }
  let abstract-ja(body)={
    oni-passage("ja",{
    set text(tracking:if doctoral {0pt} else {0.8pt})
    c(h0([主論文の要旨],listed:false))
    if japanese-title!="" {c(j(japanese-title))}
    details(true)
    {
      show heading: set heading(numbering:none,outlined:false)
      body
    }
    if ja and meta.keywords!="" {parbreak();[#strong([キーワード：]) #meta.keywords]}
    })
    next()
  }
  let abstract-en(body)={
    set text(font:latin-serif,lang:"en",region:"GB",tracking:0pt)
    h0([Abstract],listed:false)
    if english-title!="" {block(width:100%,[#strong([Title:]) #english-title])}
    if japanese-title!="" {block(width:100%,j([（#japanese-title）]))}
    details(false)
    {
      show heading: set heading(numbering:none,outlined:false)
      body
    }
    let keywords=if ja {meta.keywords_en} else {meta.keywords}
    if keywords!="" {parbreak();[#strong([Keywords:]) #keywords]}
    next()
  }
  let contents()=context if query(heading.where(outlined:true)).len()>0{
    c(h0(tr([目次],[Contents]),listed:false))
    {
      set par(justify:false,first-line-indent:0pt)
      outline(title:none,depth:3,indent:1.5em)
    }
    next()
  }
  if doctoral {contents()}
  if ja {
    if has("abstract"){abstract-ja(s("abstract"))}
    if has("abstract-en"){abstract-en(s("abstract-en"))}
  } else {
    if has("abstract"){abstract-en(s("abstract"))}
    if has("abstract-en"){abstract-en(s("abstract-en"))}
    if has("abstract-ja"){abstract-ja(s("abstract-ja"))}
  }
  if not doctoral {
    if has("reference-paper"){
      h0(tr([参考論文],[Related papers]),listed:false)
      s("reference-paper")
      next()
    }
    contents()
  }
  if has("symbols"){
    h0(tr([記号一覧],[List of Symbols]),listed:false)
    s("symbols")
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer-descent:if doctoral {3mm} else {6mm},footer:context align(center,if doctoral {counter(page).display("1")} else {[-#counter(page).display("1")-]}))
  counter(heading).update(0)
  let chapter=state("nagoya-health-appendix-prefix","")
  let num(n)={
    let prefix=chapter.get()
    if prefix=="" {str(n)} else {prefix+"."+str(n)}
  }
  show figure.where(kind:image): set figure(supplement:tr([図],[Figure]),numbering:num)
  show figure.where(kind:table): set figure(supplement:tr([表],[Table]),numbering:num)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:size,tracking:0pt)
  show figure.caption: cap=>block(width:100%,sticky:cap.position==top,align(left,cap))
  show figure: set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell: set align(left+top)
  show table.cell: set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#num(n))],supplement:tr([式],[Equation]))
  show footnote.entry: set text(size:9pt,tracking:0pt)
  show footnote.entry: set par(leading:3pt,first-line-indent:0pt)
  {
    show heading.where(level:1): set align(if doctoral {center} else {left})
    s("body")
  }
  if named and has("acknowledgements"){
    h0(tr([謝辞],[Acknowledgements]))
    s("acknowledgements")
  }
  if has("conflict_of_interest"){
    h0(tr([利益相反],[Conflict of Interest]))
    s("conflict_of_interest")
  }
  if has("bibliography") or has("bib_manual"){
    next()
    h0(tr(if doctoral {[参考文献]} else {[引用文献]},[References]))
    render-bib(s("bibliography"),size:size,leading:lead,hanging-indent:20pt)
  }
  if has("appendix"){
    next()
    h0(tr([付録],[Appendix]))
    counter(heading).update(0)
    {
      set heading(numbering:"A.1.",supplement:tr([付録],[Appendix]))
      show heading.where(level:1): h=>context {
        chapter.update(numbering("A",counter(heading).get().first()))
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      s("appendix")
    }
  }
}
