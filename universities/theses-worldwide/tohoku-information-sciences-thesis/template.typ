#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let review=named and g("copy_version",default:"public")=="review"
  let doctoral=g("degree",default:"master")=="doctor"
  let ja=meta.lang_code!="en"
  let tr(a,b)=if ja {a} else {b}
  let author=if named {meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none).join(tr("、",", "))} else {""}
  let j(t)=oni-passage("ja",t)
  let next()=pagebreak(weak:true)
  let c(t)=block(width:100%,align(center,t))
  let h0(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let degree-ja=if doctoral {[博士学位論文]} else {[修士学位論文]}
  let lead=if doctoral {12pt} else {7.7pt}
  let body-margin=(left:31.5mm,right:31.5mm,top:30mm,bottom:34mm)
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:"a4",margin:body-margin,numbering:none)
  set text(font:if ja {zh-serif} else {latin-serif},size:12pt,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:12pt,all:true))
  {
    set page(margin:(top:36mm,bottom:35mm,left:37mm,right:37mm))
    set par(justify:false,first-line-indent:0pt,spacing:0pt,leading:11pt)
    v(88pt)
    c(text(size:26pt,weight:"bold",tracking:8pt,j(degree-ja)))
    v(61pt)
    {
      set text(size:16.5pt,weight:"bold")
      pad(left:17mm,grid(columns:(auto,1fr),column-gutter:6pt,align:left+top,
        j([論文題目]),
        layout(size=>{
          let title=underline(meta.title,stroke:0.5pt,offset:2pt)
          let height=measure(block(width:size.width,title)).height
          block(width:100%,title)
          for _ in range(calc.max(0,3-calc.ceil((height+11pt)/27.5pt))){
            v(16pt)
            line(length:100%,stroke:0.5pt)
          }
        }),
      ))
    }
    v(68pt)
    {
      set text(size:12pt)
      pad(left:17mm,grid(columns:(auto,1fr),column-gutter:8pt,row-gutter:16pt,align:(right+top,left+top),
        j([提　出　者]),j([東北大学大学院情報科学研究科]),
        [],block(width:100%,stroke:(bottom:0.5pt),inset:(bottom:3pt),j([#g("department")　専攻])),
        ..if review and g("student_id")!="" {(j([学籍番号]),block(width:100%,stroke:(bottom:0.5pt),g("student_id")))} else {()},
        ..if named and author not in (none, "") {(j([氏　名]),block(width:100%,stroke:(bottom:0.5pt),author))} else {()},
      ))
    }
  }
  next()
  let history=g("academic_history").split(";").filter(x=>x!="")
  if review and g("degree_date")!="" and history.len()==0 {history.push(g("degree_date")+"|修了")}
  let examiners=g("committee").split(";").filter(x=>x!="")
  let profile=review and (g("supervisor")!="" or g("thesis_advisor")!="" or g("chief_examiner")!="" or examiners.len()>0 or history.len()>0 or g("name_kana")!="" or g("birth_date")!="" or g("domicile")!="" or g("nationality")!="")
  if profile{
    {
      set page(margin:24mm)
      set text(size:10pt)
      set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:4pt)
      let label(ja-label,en-label)=if ja {j(ja-label)} else {stack(dir:ttb,spacing:2pt,j(ja-label),text(size:8pt,en-label))}
      let field(ja-label,en-label,value)=(
        table.cell(align:center+horizon,label(ja-label,en-label)),
        table.cell(align:left+top,value)
      )
      table(columns:(32%,68%),inset:7pt,stroke:0.6pt,align:left+top,
        ..field([指導教員],[Supervisor],g("supervisor")),
        ..field([学位論文指導教員],[Thesis advisor],g("thesis_advisor")),
        ..field([審査委員（○印は主査）],[Examination committee (○ chief examiner)],{
          if g("chief_examiner")!="" {block(width:100%,[○ #g("chief_examiner")])}
          grid(columns:(1fr,1fr),gutter:6pt,align:left+top,..examiners.enumerate().map(((i,m))=>[#(i+1)　#m]))
        }),
      )
      v(12pt)
      table(columns:(28%,37%,35%),inset:6pt,stroke:0.6pt,align:left+top,
        table.header(table.cell(colspan:3,align:center,label([提出者略歴],[Author's profile]))),
        label([ふりがな],[Name reading]),table.cell(colspan:2,g("name_kana")),
        label([氏名],[Name]),author,
        [#label([生年月日],[Date of birth]) #linebreak() #g("birth_date")],
        label([本籍],[Permanent domicile]),g("domicile"),[#label([国籍],[Nationality]) #linebreak() #g("nationality")],
      )
      table(columns:(32%,68%),inset:6pt,stroke:0.6pt,align:left+top,
        table.header(table.cell(colspan:2,align:center,label([履歴事項],[Academic background]))),
        ..history.map(entry=>{
          let parts=entry.split("|")
          if parts.len()>1 {(parts.first(),parts.slice(1).join("|"))} else {("",entry)}
        }).flatten(),
      )
    }
    next()
  }
  counter(page).update(1)
  set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:7mm)
  set heading(numbering:"1.1",supplement:tr([節],[Section]))
  show heading: set par(first-line-indent:0pt)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(sticky:true,above:lead,below:lead)
  show heading.where(level:1): set text(size:if doctoral {20pt} else {16pt})
  show heading.where(level:1): set block(above:if doctoral {24pt} else {4pt})
  show heading.where(level:2): set text(size:14pt)
  show heading.where(level:2): set block(above:if doctoral {10pt} else {5.7pt})
  show heading.where(level:4): set text(style:"italic")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  let front(head,body,center:false)={
    if center {c(h0(head,listed:false))} else {h0(head,listed:false)}
    body
    next()
  }
  let abstract-ja(content)={
    let keywords=if ja {g("keywords",default:[])} else {[]}
    front(j([内容梗概]),j({
      content
      if keywords not in (none,"",[],()){parbreak();[#strong([キーワード]) #linebreak() #keywords]}
    }),center:not doctoral)
  }
  let abstract-en(content)={
    set text(font:latin-serif,lang:"en",region:"GB")
    let keywords=if ja {g("keywords_en",default:[])} else {g("keywords",default:[])}
    front([Abstract],{
      content
      if keywords not in (none,"",[],()){parbreak();[#strong([Keywords:]) #linebreak() #keywords]}
    },center:not doctoral)
  }
  if ja {
    if has("abstract-en"){abstract-en(s("abstract-en"))}
    if has("abstract"){abstract-ja(s("abstract"))}
  } else {
    if has("abstract"){abstract-en(s("abstract"))}
    if has("abstract-en"){abstract-en(s("abstract-en"))}
    if has("abstract-ja"){abstract-ja(s("abstract-ja"))}
  }
  context if query(heading.where(outlined:true)).len()>0 {
    front(tr([目次],[Contents]),outline(title:none,depth:3,indent:1.5em))
  }
  context if query(figure.where(kind:image,outlined:true)).len()>0 {
    front(tr([図目次],[List of Figures]),outline(title:none,target:figure.where(kind:image,outlined:true)))
  }
  context if query(figure.where(kind:table,outlined:true)).len()>0 {
    front(tr([表目次],[List of Tables]),outline(title:none,target:figure.where(kind:table,outlined:true)))
  }
  if has("symbols"){front(tr([記号一覧],[List of Symbols]),s("symbols"))}
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,counter(page).display("1")),header:context {
    if doctoral {
      let heads=query(heading.where(level:1,outlined:true))
      let prior=heads.filter(h=>h.location().page() < here().page())
      let current=heads.filter(h=>h.location().page()==here().page())
      if current.len()==0 and prior.len()>0 {
        let h=prior.last()
        set par(first-line-indent:0pt,justify:false)
        align(right,text(size:10pt,weight:"bold",{
          if h.numbering!=none {[#numbering(h.numbering,..counter(heading).at(h.location())) ]}
          h.body
        }))
        line(length:100%,stroke:0.4pt)
      }
    }
  })
  counter(heading).update(0)
  let chapter=state("tohoku-is-chapter","")
  let appendix-state=state("tohoku-is-appendix",false)
  let num(n)={
    let prefix=chapter.get()
    if prefix=="" or (not doctoral and not appendix-state.get()) {str(n)} else {prefix+"."+str(n)}
  }
  let start-number(x)={
    chapter.update(x)
    if doctoral or appendix-state.get(){
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
  }
  show figure.where(kind:image): set figure(supplement:tr([図],[Figure]),numbering:num)
  show figure.where(kind:table): set figure(supplement:tr([表],[Table]),numbering:num)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:11pt)
  show figure.caption: cap=>block(width:100%,sticky:cap.position==top,align(center,cap))
  show figure: set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell: set align(left+top)
  show table.cell: set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#num(n))],supplement:tr([式],[Equation]))
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(leading:3pt,first-line-indent:0pt)
  {
    set heading(numbering:if doctoral {(..ns)=>{
      let n=ns.pos()
      if n.len()==1 {tr([第 #n.first() 章],[Chapter #n.first()])} else {numbering("1.1",..n)}
    }} else {"1.1"})
    show heading.where(level:1): h=>context {
      if doctoral and counter(heading).get().first()>1 {next()}
      start-number(str(counter(heading).get().first()))
      h
    }
    s("body")
  }
  if has("appendix"){
    next()
    h0(tr([付録],[Appendix]))
    appendix-state.update(true)
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:tr([付録],[Appendix]))
      show heading.where(level:1): h=>context {
        start-number(numbering("A",counter(heading).get().first()))
        h
      }
      s("appendix")
    }
  }
  if named and has("acknowledgements") and not doctoral {
    next()
    h0(tr([謝辞],[Acknowledgements]))
    s("acknowledgements")
  }
  if has("bibliography") or has("bib_manual"){
    next()
    h0(tr([参考文献],[References]))
    render-bib(s("bibliography"),size:12pt,leading:lead,hanging-indent:20pt)
  }
  if named and has("acknowledgements") and doctoral {
    next()
    h0(tr([謝辞],[Acknowledgements]))
    s("acknowledgements")
  }
  if named and has("publications"){
    next()
    h0(tr([発表文献一覧],[List of Publications]))
    s("publications")
  }
}
