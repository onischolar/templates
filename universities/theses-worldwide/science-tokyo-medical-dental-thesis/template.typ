#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let ja=meta.lang_code!="en"
  let tr(a,b)=if ja {a} else {b}
  let degree=g("degree",default:"master-medical")
  let doctoral=degree in ("doctor-science","doctor-engineering")
  let mph=degree=="master-global"
  let health=degree=="master-health"
  let degree-ja=(
    "master-medical":"医科学",
    "master-dental":"歯科学",
    "master-science":"理学",
    "master-engineering":"工学",
    "master-oral":"口腔保健学",
    "master-health":"保健学",
    "master-global":"グローバル健康医学",
    "doctor-science":"理学",
    "doctor-engineering":"工学",
  ).at(degree,default:"医科学")
  let names=meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none)
  let author=if named and names.len()>0 {names.first()} else {""}
  let c(t)=block(width:100%,align(center,t))
  let next()=pagebreak(weak:true)
  let sz=if doctoral or mph {12pt} else {11pt}
  let baseline=if mph {24pt} else if doctoral {18pt} else {
    let line=g("line_spacing",default:"18")
    if line=="single" {13.2pt} else {float(line)*1pt}
  }
  let lead=baseline - sz
  set document(title:meta.title,author:if named and author!="" {(author,)} else {()})
  set page(paper:"a4",margin:if doctoral {30mm} else {(top:25.4mm,bottom:25.4mm,left:19.05mm,right:19.05mm)},numbering:none)
  set text(font:if ja {zh-serif} else {latin-serif},size:sz,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:sz,all:true))
  if doctoral {
    {
      set par(justify:false,leading:12pt,spacing:0pt,first-line-indent:0pt)
      v(55pt)
      c(text(size:24pt,weight:"bold",meta.title))
      v(1fr)
      if author!="" {c(text(size:20pt,weight:"bold",author))}
      v(1fr)
      c(text(size:14pt,weight:"bold",[
        Submitted in accordance with the requirements#linebreak()
        for the degree of Doctor of Philosophy in #if degree=="doctor-science" {[Science]} else {[Engineering]}
      ]))
      v(1fr)
      c(text(size:20pt,weight:"bold",[
        Institute of Science Tokyo Graduate#linebreak()
        School of Medical and Dental Sciences
      ]))
      v(14pt)
      c(text(size:20pt,weight:"bold",[Biomedical Sciences and Engineering]))
      if g("issue_date")!="" {v(40pt);c(text(size:20pt,weight:"bold",g("issue_date")))}
      v(34pt)
    }
    next()
  } else {
    {
      set text(size:20pt)
      set par(justify:false,leading:10pt,spacing:0pt,first-line-indent:0pt)
      v(40pt)
      c(if ja {
        [#g("fiscal_year")年度 修士（#degree-ja）学位申請論文]
      } else {[#g("fiscal_year") Thesis]})
      v(1fr)
      c(underline(tr([題名：#meta.title],[Title: #meta.title])))
      if health and not ja and g("translated_title")!="" {v(12pt);c(oni-passage("ja",g("translated_title")))}
      v(2fr)
      if named {
        align(right,block(width:100%,align(right,{
          if g("student_id")!="" {underline(tr([学生番号：#g("student_id")],[Student ID number: #g("student_id")]))}
          if author!="" {v(14pt);underline(tr([氏名：#author],[Name: #author]))}
          if health and g("department")!="" {v(10pt);g("department")}
        })))
      }
      v(14pt)
    }
    next()
  }
  set heading(numbering:if doctoral {(..n)=>if n.pos().len()==1 {tr([第 #n.pos().first() 章],[Chapter #n.pos().first()])} else {numbering("1.1",..n.pos())}} else {"1.1."},supplement:tr([節],[Section]))
  show heading:set text(size:sz,weight:if doctoral {"bold"} else {"regular"})
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:lead,below:lead)
  if doctoral {
    show heading.where(level:1):set text(size:18pt,weight:"bold")
    show heading.where(level:1):set align(center)
    counter(page).update(1)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:7mm)
    let front(t,b)={
      heading(level:1,numbering:none,t)
      b
      next()
    }
    if has("abstract"){front(tr([要旨],[Abstract]),s("abstract"))}
    if has("abstract-en"){front([Abstract],text(font:latin-serif,lang:"en",s("abstract-en")))}
    if has("abstract-ja"){front([要旨],oni-passage("ja",s("abstract-ja")))}
    if named and has("acknowledgements"){front(tr([謝辞],[Acknowledgements]),s("acknowledgements"))}
    if has("symbols"){front(tr([記号一覧],[List of symbols]),s("symbols"))}
    outline(title:tr([目次],[Contents]),depth:3)
    next()
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")))
    counter(heading).update(0)
    let ap=state("science-tokyo-med-appendix","")
    let num(n)={
      let p=ap.get()
      if p!="" {p+"."+str(n)} else {str(counter(heading).get().first())+"."+str(n)}
    }
    show heading.where(level:1):h=>if h.numbering!=none {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    } else {h}
    show figure.where(kind:image):set figure(supplement:tr([図],[Fig]),numbering:num)
    show figure.where(kind:table):set figure(supplement:tr([表],[Table]),numbering:num)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(center,cap))
    show figure:set block(above:lead,below:lead)
    set table(align:left+top)
    show table.cell:set align(left+top)
    show table.cell:set par(justify:false,first-line-indent:0pt)
    set math.equation(numbering:n=>[(#num(n))],supplement:tr([式],[Equation]))
    {
      show heading.where(level:1):h=>if h.numbering!=none {pagebreak(weak:true);h} else {h}
      s("body")
    }
    if has("bibliography") or has("bib_manual"){
      next()
      heading(level:1,numbering:none,tr([参考文献],[References]))
      render-bib(s("bibliography"),size:12pt,leading:lead,hanging-indent:20pt)
    }
    if has("appendix"){
      next()
      heading(level:1,numbering:none,tr([付録],[Appendix]))
      counter(heading).update(0)
      {
        set heading(numbering:"A.1",supplement:tr([付録],[Appendix]))
        show heading.where(level:1):h=>context{
          ap.update(numbering("A",counter(heading).get().first()))
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        s("appendix")
      }
    }
  } else {
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:7mm)
    {
      set par(justify:false,first-line-indent:0pt)
      c(underline(text(size:18pt,tr([題名：#meta.title],[Title: #meta.title]))))
      if author!="" {block(width:100%,align(right,underline(text(size:14pt,tr([氏名：#author],[Name: #author])))))}
    }
    if has("abstract"){
      heading(level:1,tr([要旨],[abstract]))
      s("abstract")
      if has("abstract-en"){parbreak();text(font:latin-serif,lang:"en",s("abstract-en"))}
      if has("abstract-ja"){parbreak();oni-passage("ja",s("abstract-ja"))}
      if meta.keywords!="" {parbreak();[#strong(tr([キーワード],[Keywords])): #meta.keywords]}
    }
    if has("symbols"){heading(level:1,numbering:none,tr([記号一覧],[List of symbols]));s("symbols")}
    let ap=state("science-tokyo-med-master-appendix","")
    let num(n)={let p=ap.get();if p=="" {str(n)} else {p+"."+str(n)}}
    show figure.where(kind:image):set figure(supplement:tr([図],[Figure]),numbering:num)
    show figure.where(kind:table):set figure(supplement:tr([表],[Table]),numbering:num)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:9pt)
    show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(left,cap))
    show figure:set block(above:lead,below:lead)
    set table(align:left+top)
    show table.cell:set align(left+top)
    show table.cell:set par(justify:false,first-line-indent:0pt)
    set math.equation(numbering:n=>[(#num(n))],supplement:tr([式],[Equation]))
    s("body")
    if named and has("acknowledgements"){heading(level:1,tr([謝辞],[acknowledgement]));s("acknowledgements")}
    if has("bibliography") or has("bib_manual"){
      heading(level:1,tr([参考文献],[references]))
      render-bib(s("bibliography"),size:9pt,leading:lead,hanging-indent:15pt)
    }
    if has("appendix"){
      heading(level:1,numbering:none,tr([付録],[Appendix]))
      counter(heading).update(0)
      {
        set heading(numbering:"A.1",supplement:tr([付録],[Appendix]))
        show heading.where(level:1):h=>context{
          ap.update(numbering("A",counter(heading).get().first()))
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        s("appendix")
      }
    }
  }
}
