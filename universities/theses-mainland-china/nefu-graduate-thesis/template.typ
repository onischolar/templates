#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let doctor=m("degree")=="doctor"
  let degree=if doctor{"博士"}else{"硕士"}
  let en-degree=if doctor{"Doctoral"}else{"Master’s"}
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind{""}else{m(k)}
  let title=m("title")
  let sheet=(paper:"a4",margin:(x:20.34mm,top:30mm,bottom:30mm))
  set document(title:title,author:if candidate==""{()}else{(candidate,)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt)
  let centered(c,size:16pt,font:zh-serif,weight:"regular")=block(width:100%,{
    set par(first-line-indent:0pt,leading:size*.5,spacing:0pt,justify:false)
    align(center,text(font:font,size:size,weight:weight,c))
  })
  let cover(en:false)={
    let lang-font=if en{latin-serif}else{zh-serif}
    set text(font:lang-font,size:14pt)
    set par(justify:false,first-line-indent:0pt,leading:7pt,spacing:0pt)
    align(right,grid(columns:(auto,auto),row-gutter:5pt,column-gutter:6pt,align:left+top,
      if en{[University Code:]}else{[单位代码：]},[10225],
      if en{[Student ID:]}else{[学号：]},str(private("student_id"))))
    v(1fr)
    centered(if en{[Academic Dissertation]}else{[学　位　论　文]},size:26pt,font:lang-font,weight:"bold")
    v(18pt)
    centered(if en{m("title_en")}else{title},size:22pt,font:lang-font,weight:"bold")
    v(16pt)
    centered(if en{private("author_en")}else{candidate},size:16pt,font:lang-font)
    v(1fr)
    let rows=if en{
      (
       ([Supervisor:],private("supervisor_en")),
       ([Degree sought:],if m("degree_en")!=""{m("degree_en")}else{en-degree}),
       ([Discipline:],m("major_en")),
       ([Submission date:],m("submit_date_en")),
       ([Defense date:],m("defense_date_en")),
       ([University:],[Northeast Forestry University]),
       ([Award date:],m("award_date_en")),
       ([Committee chair:],private("chair_en")),
       ([Reviewers:],private("reviewers_en")),
      )
    }else{
      (
       ([指导教师姓名：],private("supervisor")),
       ([申请学位级别：],if m("degree_name")!=""{m("degree_name")}else{degree}),
       ([学科专业：],m("major")),
       ([论文提交日期：],m("submit_date")),
       ([论文答辩日期：],m("defense_date")),
       ([授予学位单位：],[东北林业大学]),
       ([授予学位日期：],m("award_date")),
       ([答辩委员会主席：],private("chair")),
       ([论文评阅人：],private("reviewers")),
      )
    }
    align(center,block(width:92%,grid(columns:(auto,1fr),column-gutter:10pt,row-gutter:12pt,align:left+top,..rows.flatten())))
    v(1fr)
  }
  page(..sheet,numbering:none,header:none,footer:none,cover())
  if m("title_en")!="" {page(..sheet,numbering:none,header:none,footer:none,cover(en:true))}
  let front(t,listed:true)={
    show heading:it=>centered(it.body,size:16pt,weight:"bold")
    heading(t,numbering:none,outlined:listed)
    v(12pt)
  }
  if not meta.is_blind {
    for (k,t) in (("declaration",[独创性声明]),("authorization",[学位论文版权使用授权书])) {
      if has(k) {
        page(..sheet,numbering:none,header:none,footer:none,{
          front(t,listed:false)
          s(k)
        })
      }
    }
  }
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let work=slots.body not in (none,[],[ ])
  let chapters=seq(slots.body).any(x=>x.func()==heading)
  if has("abstract") {
    page(..sheet,numbering:none,header:none,footer:none,{
      front([摘　要],listed:false)
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();[关键词：#meta.keywords_list.join("　")]}
    })
  }
  if has("abstract-en") {
    page(..sheet,numbering:none,header:none,footer:none,{
      set text(font:latin-serif)
      show heading:it=>centered(it.body,size:16pt,font:latin-serif,weight:"bold")
      heading([Abstract],numbering:none,outlined:false)
      v(12pt)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();[Keywords: #meta.keywords_en_list.join("; ")]}
    })
  }
  if chapters {
    page(..sheet,numbering:none,header:none,footer:none,{
      front([目　录],listed:false)
      show outline.entry:it=>{
        set par(first-line-indent:0pt,leading:6pt,spacing:4pt)
        block(width:100%,above:if it.level==1{6pt}else{0pt},below:2pt,it)
      }
      outline(title:none,depth:4,indent:1em)
    })
  }
  let hdr=context {
    let page-no=counter(page).get().first()
    block(width:100%,{
      set text(font:zh-serif,size:10.5pt)
      set par(justify:false,first-line-indent:0pt,leading:3.5pt,spacing:0pt)
      align(center,if calc.rem(page-no,2)==1{title}else{[东北林业大学#degree 学位论文]})
      v(3pt)
      line(length:100%,stroke:.5pt)
    })
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1",gap:6pt)
  show figure:set block(above:9pt,below:9pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-sans,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,it))
  show figure.where(kind:table):set figure.caption(position:top)
  set table(inset:4pt,align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right)
  if work or has("bibliography") or has("bib_manual") {
    set page(..sheet,numbering:"1",number-align:center+bottom,footer-descent:8mm,header:hdr,header-ascent:5mm)
    counter(page).update(1)
    set heading(numbering:"1.1")
    show heading:set text(font:zh-sans,size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:9pt,spacing:0pt)
    show heading:set block(width:100%,above:12pt,below:9pt,sticky:true)
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:2):set text(size:16pt)
    show heading.where(level:3):set text(size:14pt)
    show heading.where(level:1):it=>{pagebreak(weak:true);it}
    slots.body
    if has("bibliography") or has("bib_manual") {
      pagebreak(weak:true)
      front([参考文献])
      {
        set text(font:zh-serif,size:10.5pt)
        set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
        if has("bibliography"){s("bibliography")}else{s("bib_manual")}
      }
    }
  }
  if has("appendix") {
    set page(..sheet,numbering:"1",number-align:center+bottom,footer-descent:8mm,header:none)
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
    show heading:set text(font:zh-sans,size:12pt,weight:"bold")
    show heading:set block(width:100%,above:12pt,below:9pt,sticky:true)
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:1):it=>{pagebreak(weak:true);it}
    if not seq(s("appendix")).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading([附录],numbering:none)}
    s("appendix")
  }
  if not meta.is_blind and has("acknowledgements") {
    page(..sheet,numbering:none,header:none,footer:none,{
      front([致　谢],listed:false)
      s("acknowledgements")
    })
  }
}
