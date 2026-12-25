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
  let names=meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none)
  let candidate=if names.len()>0 {(names.first(),)} else {()}
  let author=if named and candidate.len()>0 {candidate.first()} else {""}
  let roman=if named and g("author_roman")!="" {g("author_roman")} else {author}
  let j(t)=oni-passage("ja",t)
  let e(t)=text(font:latin-serif,lang:"en",region:"GB",t)
  let c(t)=block(width:100%,align(center,t))
  let h0(t)=heading(level:1,numbering:none,t)
  let lead=3.5pt
  let title-ja=if ja {meta.title} else {g("translated_title")}
  let title-en=if ja {g("translated_title")} else {meta.title}
  let abstract-ja=if ja {s("abstract")} else {s("abstract-ja")}
  let abstract-en=if ja {s("abstract-en")} else {s("abstract")}
  set document(title:meta.title,author:if named {candidate} else {()})
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:20mm,right:20mm),numbering:none)
  show regex("[\\p{Latin}\\p{Nd}][\\p{Latin}\\p{Nd}\\p{M}]*"): set text(font:latin-serif)
  set text(font:if ja {("MS Mincho",)+zh-serif} else {latin-serif},size:10.5pt,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:10.5pt,all:true))
  {
    set page(margin:(top:35mm,bottom:30mm,left:30mm,right:30mm))
    set par(justify:false,leading:8pt,spacing:0pt,first-line-indent:0pt)
    v(70pt)
    c(text(size:36pt,j([修士論文])))
    v(32pt)
    {
      set text(size:22pt)
      block(width:100%,[ #j([論文題名：]) #if title-ja!="" {j(title-ja)} else {e(title-en)}])
    }
    if title-en!="" and title-ja!="" {
      v(12pt)
      block(width:100%,e(text(size:16pt,[(#title-en)])))
    }
    v(1fr)
    {
      set text(size:15pt)
      set par(leading:6pt,first-line-indent:0pt)
      c(j([九州大学大学院医学系学府保健学専攻]))
      if g("field_ja")!="" {v(10pt);c(j(g("field_ja")))}
      v(12pt)
      align(center,block(width:70%,grid(columns:(auto,1fr),gutter:6pt,align:(right+top,left+top),
        ..if named and g("student_id")!="" {(j([学生番号：]),g("student_id"))} else {()},
        ..if named and author!="" {(j([氏名：]),author)} else {()},
      )))
      if g("submission_date")!="" {v(12pt);c(j([（#g("submission_date")　提出）]))}
    }
    v(55pt)
  }
  pagebreak(weak:true)
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  set heading(numbering:"1.1.",supplement:tr([節],[Section]))
  show heading: set par(first-line-indent:0pt)
  show heading: set text(size:10.5pt,weight:"bold")
  show heading: set block(sticky:true,above:lead,below:lead)
  show heading.where(level:4): set text(style:"italic")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  {
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    if title-ja!="" {
      c(j(text(size:22pt,title-ja)))
      if g("subtitle_ja")!="" {c(j([－ #g("subtitle_ja") －]))}
      v(8pt)
      c(j(text(size:12pt,[#g("field_ja") #h(1em) #if named and g("student_id")!="" {g("student_id")} #h(1em) #author])))
    }
    if abstract-ja not in (none,[]) {
      j({
        set par(justify:true,first-line-indent:0pt)
        show heading: set heading(numbering:none,outlined:false)
        [#strong([要旨：]) #abstract-ja]
      })
    }
    let kw-ja=if ja {meta.keywords} else {g("keywords_ja")}
    if kw-ja!="" {j([#strong([キーワード])　#kw-ja])}
    v(10pt)
    if title-en!="" {
      c(e(text(size:22pt,title-en)))
      if g("subtitle_en")!="" {c(e([– #g("subtitle_en") –]))}
      v(8pt)
      c(e(text(size:12pt,[#g("field_en") #h(1em) #if named and g("student_id")!="" {g("student_id")} #h(1em) #roman])))
    }
    if abstract-en not in (none,[]) {
      {
        set text(font:latin-serif,lang:"en",region:"GB")
        set par(justify:true,first-line-indent:0pt)
        show heading: set heading(numbering:none,outlined:false)
        [#strong([Abstract]) #abstract-en]
      }
    }
    let kw=if ja {meta.keywords_en} else {meta.keywords}
    if kw!="" {e([#strong([Key words])　#kw])}
  }
  if not ja and has("abstract-en") {
    e(s("abstract-en"))
  }
  if has("symbols") {h0(tr([記号一覧],[List of symbols]));s("symbols")}
  counter(heading).update(0)
  let appendix-prefix=state("kyushu-health-appendix","")
  let num(n)={
    let p=appendix-prefix.get()
    if p=="" {str(n)} else {p+"."+str(n)}
  }
  show figure.where(kind:image): set figure(supplement:tr([図],[Figure]),numbering:num)
  show figure.where(kind:table): set figure(supplement:tr([表],[Table]),numbering:num)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:10.5pt)
  show figure.caption: cap=>block(width:100%,sticky:cap.position==top,align(left,cap))
  show figure: set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell: set align(left+top)
  show table.cell: set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#num(n))],supplement:tr([式],[Equation]))
  show footnote.entry: set text(size:9pt)
  show footnote.entry: set par(leading:2.5pt,first-line-indent:0pt)
  s("body")
  if named and (has("acknowledgements") or g("supervisor")!=""){
    h0(tr([謝辞],[Acknowledgements]))
    if has("acknowledgements"){s("acknowledgements")}
    if g("supervisor")!="" {parbreak();tr([研究指導教員：#g("supervisor")],[Research supervisor: #g("supervisor")])}
  }
  if has("bibliography") or has("bib_manual"){
    h0(tr([引用文献],[References]))
    render-bib(s("bibliography"),size:10.5pt,leading:lead,hanging-indent:18pt)
  }
  if has("appendix"){
    h0(tr([付録],[Appendix]))
    counter(heading).update(0)
    {
      set heading(numbering:"A.1.",supplement:tr([付録],[Appendix]))
      show heading.where(level:1): h=>context {
        appendix-prefix.update(numbering("A",counter(heading).get().first()))
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      s("appendix")
    }
  }
}
