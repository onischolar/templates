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
  let degree=if doc{"博士"}else{"碩士"}
  let report=(written:"書面報告",technical:"技術報告",professional:"專業實務報告").at(m("report_type"),default:"論文")
  let en-report=(written:"Written Report",technical:"Technical Report",professional:"Professional Practice Report").at(m("report_type"),default:if doc{"Doctoral Dissertation"}else{"Master Thesis"})
  let candidate=if meta.is_blind {""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind {""}else{m(k)}
  let title=m("title")
  let face=zh-serif
  let sheet=(paper:"a4",margin:(top:2.5cm,bottom:2.5cm,left:3cm,right:2cm))
  let cover-sheet=(paper:"a4",margin:3cm)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=slots.body
  let chunks=seq(body)
  let chapters=chunks.any(x=>x.func()==heading)
  let work=body not in (none,[],[ ])
  let centered(c,size:14pt,face:face,weight:"regular",leading:5pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:leading,spacing:0pt,justify:false)
    align(center,text(font:face,size:size,weight:weight,c))
  })
  let mark=align(center+horizon,pdf.artifact(image("assets/watermark.jpg",width:88pt,alt:"國立屏東大學浮水印")))
  let cover()={
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
    centered([國立屏東大學#m("department")],size:18pt,face:zh-kai,leading:9pt)
    v(18pt)
    centered(degree+report,size:18pt,face:zh-kai,leading:9pt)
    v(23pt)
    if m("department_en")!=""{centered(m("department_en"),size:13pt,face:latin-serif,leading:6.5pt);v(11pt)}
    centered([National Pingtung University],size:16pt,face:latin-serif,leading:8pt)
    v(16pt)
    centered(en-report,size:16pt,face:latin-serif,leading:8pt)
    v(1fr)
    centered(title,size:20pt,face:zh-kai,weight:"bold",leading:10pt)
    if m("title_en")!=""{v(10pt);centered(m("title_en"),size:20pt,face:latin-serif,weight:"bold",leading:10pt)}
    v(1.4fr)
    centered([#candidate 撰],size:16pt,face:zh-kai,leading:8pt)
    v(18pt)
    centered([by #private("author_en")],size:16pt,face:latin-serif,leading:8pt)
    v(23pt)
    centered([指導教授：#private("supervisor")],size:16pt,face:zh-kai,leading:8pt)
    v(18pt)
    centered([Advisor: #private("supervisor_en")],size:16pt,face:latin-serif,leading:8pt)
    if private("co_supervisor")!=""{
      v(7pt)
      centered([共同指導教授：#private("co_supervisor")],size:16pt,face:zh-kai,leading:8pt)
      if private("co_supervisor_en")!=""{centered([Co-advisor: #private("co_supervisor_en")],size:16pt,face:latin-serif,leading:8pt)}
    }
    v(1fr)
    centered([中華民國#m("date")],size:16pt,face:zh-kai,leading:8pt)
    v(12pt)
    centered(m("date_en"),size:16pt,face:latin-serif,leading:8pt)
    v(10pt)
  }
  set document(title:title,author:if candidate==""{()}else{(candidate,)})
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt)
  if paper{
    page(..cover-sheet,numbering:none,header:none,footer:none,background:none,cover())
    page(..cover-sheet,numbering:none,header:none,footer:none,background:none,[])
  }
  page(..cover-sheet,numbering:none,header:none,footer:none,background:mark,cover())
  if not meta.is_blind and (candidate!="" or has("approval")){
    page(..sheet,numbering:none,header:none,footer:none,background:none,{
      if has("approval"){s("approval")}else{
        set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
        v(14pt)
        centered([國立屏東大學#m("department")#degree 班],size:18pt,face:zh-kai)
        v(8pt)
        centered(degree+report,size:18pt,face:zh-kai)
        v(8pt)
        centered([研究生：#candidate],size:16pt,face:zh-kai)
        v(24pt)
        centered(title,size:16pt,face:zh-kai)
        v(22pt)
        centered([本#report 經審查及口試合格特此證明],size:16pt,face:zh-kai)
        v(20pt)
        let members=private("committee").replace("；",";").split(";").filter(x=>x!="")
        let signature(n)=block(width:100%,{
          text(font:zh-kai,size:14pt,n)
          v(18pt)
          line(length:100%,stroke:.5pt)
        })
        set text(font:zh-kai,size:14pt)
        grid(columns:(auto,1fr),column-gutter:12pt,row-gutter:11pt,align:left+bottom,
          [論文口試委員會主席],signature(members.first(default:"")),
          ..range(1,calc.max(if private("co_supervisor")==""{3}else{4},members.len())).map(i=>([委員],signature(members.at(i,default:"")))).flatten(),
          [指導教授：],signature(private("supervisor")),
          ..if private("co_supervisor")!=""{([共同指導教授：],signature(private("co_supervisor")))}else{()},
          [系主任／所長：],signature(private("director")),
        )
        v(1fr)
        centered([中華民國 #private("defense_date")],size:16pt,face:zh-kai)
      }
    })
  }
  let fronthead(t,listed:true)={
    show heading:it=>centered(it.body,size:18pt,weight:"bold")
    heading(t,numbering:none,outlined:listed)
    v(12pt)
  }
  if has("acknowledgements") or has("abstract") or has("abstract-en") or chapters or has("symbols"){
    set page(..sheet,numbering:"i",number-align:center+bottom,footer-descent:10mm,header:none,background:none)
    counter(page).update(1)
    if not meta.is_blind and has("acknowledgements"){fronthead([謝誌]);s("acknowledgements");pagebreak(weak:true)}
    if has("abstract"){
      centered(title,size:16pt,weight:"bold")
      v(10pt)
      fronthead([中文摘要])
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();v(8pt);[關鍵詞：#meta.keywords_list.join("、")]}
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      set text(font:latin-serif)
      centered(m("title_en"),size:16pt,face:latin-serif,weight:"bold")
      v(10pt)
      fronthead([Abstract])
      s("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();v(8pt);[Keywords: #meta.keywords_en_list.join(", ")]}
      pagebreak(weak:true)
    }
    if chapters{
      fronthead([目錄])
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
    set page(..sheet,numbering:"1",number-align:center+bottom,footer-descent:10mm,header:none,background:none)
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
