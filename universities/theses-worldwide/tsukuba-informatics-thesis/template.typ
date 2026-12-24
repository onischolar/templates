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
  let author=if named and names.len()>0 {names.first()} else {""}
  let roman=if named and g("roman_name")!="" {g("roman_name")} else {author}
  let size=if ja {10.5pt} else {12pt}
  let baseline=if ja {17.6pt} else if doctoral {17.3pt} else {16.45pt}
  let lead=baseline - size
  let c(t)=block(width:100%,align(center,t))
  let next()=pagebreak(weak:true)
  let h0(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let title-en=if ja {g("translated_title")} else {meta.title}
  let pub=s("publications")
  let pubs=if pub not in (none,[]) {pub} else if has("research_outputs"){s("research_outputs")} else if g("research_outputs")!="" {g("research_outputs").split("|").filter(v=>v!="").map(v=>block(width:100%,v)).join()} else {none}
  set document(title:meta.title,author:if named and author!="" {(author,)} else {()})
  set page(paper:"a4",margin:(top:30mm,bottom:25mm,left:30mm,right:30mm),numbering:none)
  set text(font:if ja {zh-serif} else {latin-serif},size:size,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:size,all:true))
  let cover-title()=c(text(size:20pt,weight:if ja {"regular"} else {"bold"},meta.title))
  if doctoral {
    {
      set page(margin:30mm)
      set par(justify:false,leading:18pt,spacing:0pt,first-line-indent:0pt)
      v(70pt)
      cover-title()
      v(1fr)
      c(text(size:16pt,g("degree_date")))
      if author!="" {v(28pt);c(text(size:16pt,author))}
      v(80pt)
    }
    next()
  }
  {
    set page(margin:30mm)
    set par(justify:false,leading:14pt,spacing:0pt,first-line-indent:0pt)
    v(if ja {if doctoral {115pt} else {135pt}} else {100pt})
    cover-title()
    v(1fr)
    {
      set text(size:16pt,weight:if ja {"regular"} else {"bold"})
      if ja {
        c([筑波大学大学院])
        v(8pt)
        c([人間総合科学学術院人間総合科学研究群])
        v(8pt)
        c([情報学学位プログラム])
        if g("degree_date")!="" {v(8pt);c(g("degree_date"))}
        if author!="" {v(if doctoral {16pt} else {8pt});c(author)}
      } else {
        if author!="" {c(author);v(40pt)}
        c(if doctoral {[Doctoral Program in Informatics]} else {[Master’s Program in Informatics]})
        v(8pt)
        c([Degree Programs in Comprehensive Human Sciences])
        v(8pt)
        c([Graduate School of Comprehensive Human Sciences])
        v(8pt)
        c([University of Tsukuba])
        if g("degree_date")!="" {v(28pt);c(g("degree_date"))}
      }
      v(72pt)
    }
  }
  next()
  if doctoral {counter(page).update(1)}
  set page(numbering:if doctoral {"i"} else {none},footer:if doctoral {context align(center,counter(page).display("i"))} else {none},footer-descent:7mm)
  set heading(numbering:(..n)=>if doctoral and n.pos().len()==1 {tr([第 #n.pos().first() 章],[Chapter #n.pos().first()])} else {numbering("1.1.",..n.pos())},supplement:tr([節],[Section]))
  show heading:set text(size:size,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:lead,below:lead)
  let abs(t,body,lang,large:false)={
    set par(first-line-indent:(amount:10.5pt,all:true),justify:true,leading:6pt,spacing:6pt)
    if large {h0(if lang=="ja" {[概要]} else {[Abstract]},listed:true)}
    c(text(size:14pt,t))
    if roman!="" {block(width:100%,align(right,roman))}
    if lang=="ja" {oni-passage("ja",body)} else {text(font:latin-serif,lang:"en",region:"GB",body)}
  }
  if has("abstract") {
    if doctoral {
      if ja {
        abs(meta.title,s("abstract"),"ja",large:true)
        next()
        if has("abstract-en") {abs(if title-en!="" {title-en} else {meta.title},s("abstract-en"),"en",large:true);next()}
      } else {
        abs(meta.title,s("abstract"),"en",large:false)
        next()
        if has("abstract-ja") {abs(g("translated_title"),s("abstract-ja"),"ja",large:true);next()}
      }
    } else {
      {
        set page(margin:(top:35mm,bottom:35mm,left:30mm,right:30mm),numbering:none,footer:none)
        set text(size:10.5pt)
        set par(leading:6pt,spacing:6pt,first-line-indent:(amount:10.5pt,all:true))
        c(text(size:14pt,meta.title))
        if ja and title-en!="" {c(text(font:latin-serif,lang:"en",size:14pt,title-en))}
        if named and author!="" {
          block(width:100%,align(right,if ja {[氏名：#author]} else {[Name: #author]}))
          if ja and roman!=author {block(width:100%,align(right,roman))}
        }
        s("abstract")
        if ja and has("abstract-en"){parbreak();text(font:latin-serif,lang:"en",s("abstract-en"))}
        if not ja and has("abstract-ja"){parbreak();oni-passage("ja",s("abstract-ja"))}
        if meta.keywords!="" {parbreak();[#strong(tr([キーワード],[Keywords])): #meta.keywords]}
        if named and (g("supervisor")!="" or g("co_supervisor")!=""){
          set par(first-line-indent:0pt)
          if g("supervisor")!="" {block(width:100%,align(right,tr([主研究指導教員：#g("supervisor")],[Main Academic Advisor: #g("supervisor")])) )}
          if g("co_supervisor")!="" {block(width:100%,align(right,tr([副研究指導教員：#g("co_supervisor")],[Secondary Academic Advisor: #g("co_supervisor")])) )}
        }
      }
      next()
    }
  }
  if has("symbols"){h0(tr([記号一覧],[List of symbols]),listed:doctoral);s("symbols");next()}
  outline(title:tr([目次],[Contents]),depth:3)
  next()
  if g("list_figures",default:"yes")=="yes" {
    context {
      let figures=query(figure.where(kind:image)).len()>0
      let tables=query(figure.where(kind:table)).len()>0
      if not doctoral and ja and (figures or tables) {
        if figures {outline(title:[図表目次],target:figure.where(kind:image))}
        if tables {if figures {v(12pt)};outline(title:if figures {none} else {[図表目次]},target:figure.where(kind:table))}
        next()
      } else {
        if figures {outline(title:tr([図目次],[List of Figures]),target:figure.where(kind:image));next()}
        if tables {outline(title:tr([表目次],[List of Tables]),target:figure.where(kind:table));next()}
      }
    }
  }
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:7mm)
  counter(heading).update(0)
  show heading.where(level:1):set text(size:if doctoral {21pt} else if ja {12pt} else {14pt})
  show heading.where(level:1):set block(above:if doctoral {lead} else {calc.max(0pt,baseline - size)},below:lead)
  show heading.where(level:2):set text(size:if doctoral {15pt} else {12pt})
  show heading.where(level:2):set block(above:calc.max(0pt,baseline - (if doctoral {15pt} else {12pt})))
  show heading.where(level:3):set text(size:if doctoral {13pt} else {12pt})
  show heading.where(level:3):set block(above:calc.max(0pt,baseline - (if doctoral {13pt} else {12pt})))
  let ap=state("tsukuba-informatics-appendix","")
  let num(n)={
    let p=ap.get()
    if p!="" {p+"."+str(n)} else if doctoral {
      let ch=counter(heading).get().first()
      str(ch)+"."+str(n)
    } else {str(n)}
  }
  show heading.where(level:1):h=>if doctoral and h.numbering!=none {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    h
  } else {h}
  show figure.where(kind:image):set figure(supplement:tr([図],[Figure]),numbering:num)
  show figure.where(kind:table):set figure(supplement:tr([表],[Table]),numbering:num)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(center,cap))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#num(n))],supplement:tr([式],[Equation]))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  {
    show heading.where(level:1):h=>if doctoral and h.numbering!=none {pagebreak(weak:true);h} else {h}
    s("body")
  }
  if named and has("acknowledgements"){h0(tr([謝辞],[Acknowledgements]));s("acknowledgements")}
  if has("bibliography") or has("bib_manual"){
    h0(tr([文献リスト],[References]))
    render-bib(s("bibliography"),size:size,leading:lead,hanging-indent:18pt)
  }
  if named and pubs not in (none,[]) {h0(tr([全研究業績のリスト],[List of Research Publications]));pubs}
  if has("appendix"){
    if doctoral {next()}
    h0(tr([付録],[Appendix]))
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
