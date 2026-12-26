#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let doc=m("degree")=="doctor"
  let paper=m("edition")=="print"
  let degree=if doc{[博士論文]}else{[碩士論文]}
  let candidate=if meta.is_blind {""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind {""}else{m(k)}
  let title=m("title")
  let en-title=m("title_en")
  let face=zh-kai
  let cover-sheet=(paper:"a4",margin:25.4mm)
  let sheet=(paper:"a4",margin:(top:3cm,bottom:2cm,x:3cm))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=slots.body
  let chunks=seq(body)
  let chapters=chunks.any(x=>x.func()==heading)
  let work=body not in (none,[],[ ])
  let centered(c,size:14pt,face:face,weight:"regular",leading:5pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:leading,spacing:0pt,justify:false)
    align(center,text(font:face,size:size,weight:weight,c))
  })
  let mark=if paper{none}else{align(center+horizon,pdf.artifact(image("assets/watermark.jpg",width:38.1mm,alt:"國立高雄大學浮水印")))}
  let cover()={
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
    v(9pt)
    align(center,image("assets/logo.jpg",width:3.18cm,alt:"國立高雄大學校徽"))
    v(35pt)
    centered([國立高雄大學#m("department")],size:20pt)
    v(16pt)
    centered(degree,size:20pt)
    v(123pt)
    centered(title,size:18pt,leading:8pt)
    if en-title!=""{v(12pt);centered(en-title,size:18pt,face:latin-serif,leading:8pt)}
    v(1fr)
    centered([研究生：#candidate 撰],size:18pt)
    v(18pt)
    centered([指導教授：#private("supervisor")],size:18pt)
    v(54pt)
    centered([中華民國#m("date")],size:18pt)
    v(58pt)
  }
  set document(title:title,author:if candidate==""{()}else{(candidate,)})
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt)
  page(..cover-sheet,numbering:none,header:none,footer:none,background:none,cover())
  if candidate!="" or chapters or has("abstract") or has("abstract-en"){
    page(..cover-sheet,numbering:none,header:none,footer:none,background:none,cover())
  }
  if not meta.is_blind{
    if has("embargo"){page(..cover-sheet,numbering:none,header:none,footer:none,background:mark,s("embargo"))}
    if has("authorization"){page(..cover-sheet,numbering:none,header:none,footer:none,background:mark,s("authorization"))}
    if candidate!="" or has("approval"){
      page(..cover-sheet,numbering:none,header:none,footer:none,background:mark,{
        if has("approval"){s("approval")}else{
          set text(font:face,size:16pt)
          set par(first-line-indent:0pt,leading:8pt,spacing:0pt)
          v(14pt)
          centered([國立高雄大學研究生學位論文審定書],size:18pt)
          v(22pt)
          [本校#m("department")#if doc{[博士班]}else{[碩士班]}]
          parbreak()
          [研究生#candidate （學號：#private("student_id")）所提論文]
          v(14pt)
          centered(title,size:16pt)
          if en-title!=""{centered(en-title,size:16pt,face:latin-serif)}
          v(14pt)
          [經本委員會審查並舉行口試，符合#if doc{[博士]}else{[碩士]}學位論文標準。]
          v(18pt)
          [學位考試委員簽章：]
          v(12pt)
          let members=private("committee").replace("；",";").split(";").filter(x=>x!="")
          let sig(n)=block(width:100%,{
            text(size:14pt,n)
            v(14pt)
            line(length:100%,stroke:.5pt)
          })
          grid(columns:(1fr,1fr),column-gutter:20pt,row-gutter:13pt,align:left+bottom,
            sig([（召集人）#members.first(default:"")]),sig(members.at(1,default:"")),
            ..range(2,calc.max(8,members.len()+calc.rem(members.len(),2))).map(i=>sig(members.at(i,default:""))),
          )
          v(18pt)
          grid(columns:(auto,1fr),column-gutter:12pt,row-gutter:14pt,align:left+bottom,
            [指導教授],sig(private("supervisor")),
            [系主任／所長],sig(private("director")),
          )
        }
      })
    }
  }
  let fronthead(t,listed:true)={
    show heading:it=>centered(it.body,size:18pt,weight:"bold")
    heading(t,numbering:none,outlined:listed)
    v(12pt)
  }
  if has("acknowledgements") or has("abstract") or has("abstract-en") or chapters or has("symbols"){
    set page(..sheet,numbering:"I",number-align:center+bottom,footer-descent:8mm,header:none,background:mark)
    counter(page).update(1)
    if not meta.is_blind and has("acknowledgements"){fronthead([誌謝]);s("acknowledgements");pagebreak(weak:true)}
    if has("abstract"){
      set page(..cover-sheet,numbering:"I",number-align:center+bottom,footer-descent:8mm,header:none,background:mark)
      centered(title,size:18pt,weight:"bold")
      v(12pt)
      centered([指導教授：#private("supervisor")],size:12pt)
      if m("supervisor_department")!=""{centered(private("supervisor_department"),size:12pt)}
      v(12pt)
      centered([學生：#candidate],size:12pt)
      centered([國立高雄大學#m("department")],size:12pt)
      v(14pt)
      {show heading:it=>centered(it.body,size:12pt);heading([摘要],numbering:none,outlined:true)}
      v(8pt)
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();v(8pt);text(weight:"bold",[關鍵字：#meta.keywords_list.join("、")])}
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      set page(..cover-sheet,numbering:"I",number-align:center+bottom,footer-descent:8mm,header:none,background:mark)
      set text(font:latin-serif,size:12pt)
      centered(if en-title==""{title}else{en-title},size:18pt,face:latin-serif,weight:"bold")
      v(12pt)
      centered([Advisor(s): #private("supervisor_en")],size:12pt,face:latin-serif)
      if m("supervisor_department_en")!=""{centered(private("supervisor_department_en"),size:12pt,face:latin-serif)}
      centered([National University of Kaohsiung],size:12pt,face:latin-serif)
      v(12pt)
      centered([Student: #if private("author_en")!=""{private("author_en")}else{candidate}],size:12pt,face:latin-serif)
      centered(m("department_en"),size:12pt,face:latin-serif)
      centered([National University of Kaohsiung],size:12pt,face:latin-serif)
      v(14pt)
      {show heading:it=>centered(it.body,size:12pt,face:latin-serif);heading([ABSTRACT],numbering:none,outlined:true)}
      v(8pt)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();v(8pt);text(weight:"bold",[Keywords: #meta.keywords_en_list.join(", ")])}
      pagebreak(weak:true)
    }
    set page(..sheet,numbering:"I",number-align:center+bottom,footer-descent:8mm,header:none,background:mark)
    if chapters{
      fronthead([目錄],listed:false)
      show outline.entry:e=>{
        set text(font:face,size:12pt,weight:"regular")
        set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
        block(width:100%,above:if e.level==1{6pt}else{0pt},below:2pt,e)
      }
      outline(title:none,depth:3,indent:1em)
      pagebreak(weak:true)
    }
    context {
      if query(figure.where(kind:table)).len()>0{fronthead([表目錄]);outline(title:none,target:figure.where(kind:table));pagebreak(weak:true)}
      if query(figure.where(kind:image)).len()>0{fronthead([圖目錄]);outline(title:none,target:figure.where(kind:image));pagebreak(weak:true)}
    }
    if has("symbols"){fronthead([符號說明]);s("symbols");pagebreak(weak:true)}
  }
  if work or has("bibliography") or has("appendix"){
    set page(..sheet,numbering:"1",number-align:center+bottom,footer-descent:8mm,header:none,background:mark)
    counter(page).update(1)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[第#numbering("一",n.first())章]}else{numbering("1.1",..n)}})
    show heading:set text(font:face,size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
    show heading:set block(width:100%,above:12pt,below:8pt,sticky:true)
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:1):set align(center)
    show heading.where(level:2):set text(size:14pt)
    show figure.where(kind:image):set figure(supplement:[圖],numbering:"1",gap:6pt)
    show figure.where(kind:table):set figure(supplement:[表],numbering:"1",gap:6pt)
    show figure:set block(above:8pt,below:8pt)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:face,size:12pt)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,it))
    show figure.where(kind:table):set figure.caption(position:top)
    set table(inset:4pt,align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    set math.equation(numbering:"(1)",number-align:right)
    let first=true
    for x in chunks{
      if x.func()==heading and x.at("depth",default:1)==1{if not first{pagebreak(weak:true)};first=false}
      x
    }
    if has("bibliography"){
      pagebreak(weak:true)
      fronthead([參考文獻])
      render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)
    }
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[附錄 #numbering("A",n.first())]}else{numbering("A.1",..n)}})
      let ap=seq(s("appendix"))
      if not ap.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading([附錄],numbering:none,outlined:true)}
      s("appendix")
    }
  }
}
