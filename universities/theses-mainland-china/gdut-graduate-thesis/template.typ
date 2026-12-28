#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued:(none,[续表 / (continued)],[续表 / (continued)]),repeat-caption:true,mark-first:true)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    if p.kind==image {
      p.body
      p.note
      p.captions
      p.footnotes
    }else{
      p.captions
      p.body
      p.note
      p.footnotes
    }
  })
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let doctor=m("degree")=="doctor"
  let degree=if doctor{"博士"}else{"硕士"}
  let degree-en=if m("degree_en")!=""{m("degree_en")}else{if doctor{"Doctor of Philosophy"}else{"Master of Engineering"}}
  let title=m("title")
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind{""}else{m(k)}
  let sheet=(paper:"a4",margin:2.6cm)
  set document(title:title,author:if candidate==""{()}else{(candidate,)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:11pt,spacing:11pt)
  let centerline(c,size:18pt,font:zh-sans,weight:"bold",leading:6pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:leading,spacing:0pt,justify:false)
    align(center,text(font:font,size:size,weight:weight,c))
  })
  page(..sheet,numbering:none,header:none,footer:none,{
    set text(font:zh-serif,size:14pt)
    set par(justify:false,first-line-indent:0pt,leading:7pt,spacing:0pt)
    grid(columns:(1fr,1fr,1fr),row-gutter:8pt,align:left+top,
      [中图分类号：#m("classification")],[],[学校代号：11845],
      [UDC：#m("udc")],[密级：#m("confidentiality")],[学号：#private("student_id")],
    )
    v(16mm)
    centerline("广东工业大学"+degree+"学位论文",size:18pt,font:zh-serif)
    v(8pt)
    centerline(if m("degree_name")!=""{m("degree_name")}else{degree},size:14pt,font:zh-serif,weight:"regular")
    v(1fr)
    centerline(title,size:22pt,leading:10pt)
    v(1fr)
    centerline(candidate,size:16pt,font:zh-serif,weight:"regular")
    v(1fr)
    align(center,block(width:94%,{
      let field(v)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),align(left,v))
      grid(columns:(auto,1fr),align:left+top,row-gutter:13pt,column-gutter:8pt,
        [指导教师姓名、职称：],field(private("supervisor")),
        [校外指导教师姓名、职称：],field(private("co_supervisor")),
        [学科（专业）或领域名称：],field(m("major")),
        [学生所属学院：],field(m("department")),
        [答辩委员会主席：],field(private("chair")),
        [论文答辩日期：],field(m("defense_date")),
      )
    }))
    v(1fr)
  })
  if m("title_en")!=""{
    page(..sheet,numbering:none,header:none,footer:none,{
      set par(justify:false,first-line-indent:0pt,leading:6pt,spacing:0pt)
      v(12mm)
      centerline([A Dissertation Submitted to Guangdong University of Technology],size:16pt,font:latin-serif,weight:"regular",leading:8pt)
      centerline([in Partial Fulfillment of the Requirement],size:16pt,font:latin-serif,weight:"regular",leading:8pt)
      centerline([for the Degree of #degree-en],size:16pt,font:latin-serif,weight:"regular",leading:8pt)
      v(26pt)
      centerline(m("title_en"),size:18pt,font:("Arial",)+latin-sans,leading:9pt)
      v(1fr)
      align(center,block(width:84%,{
        set text(font:("Arial",)+latin-sans,size:15pt)
        grid(columns:(auto,1fr),column-gutter:10pt,row-gutter:12pt,align:left+top,
          [Candidate:],private("author_en"),
          [Supervisor:],private("supervisor_en"),
        )
      }))
      v(1fr)
      centerline(m("date_en"),size:12pt,font:("Arial",)+latin-sans,weight:"regular")
      centerline(m("department_en"),size:12pt,font:("Arial",)+latin-sans,weight:"regular")
      centerline([Guangdong University of Technology],size:12pt,font:("Arial",)+latin-sans,weight:"regular")
      centerline([Guangzhou, Guangdong, P. R. China, 510006],size:12pt,font:("Arial",)+latin-sans,weight:"regular")
    })
  }
  let front(t,listed:true,en:false)={
    show heading:it=>block(width:100%,above:12pt,below:12pt,sticky:true,centerline(it.body,size:18pt,font:if en{("Arial",)+latin-sans}else{zh-sans}))
    heading(t,numbering:none,outlined:listed)
  }
  if not meta.is_blind and (has("declaration") or has("authorization")){
    page(..sheet,numbering:none,header:none,footer:none,{
      if has("declaration"){
        front([学位论文独创性声明],listed:false)
        s("declaration")
      }
      if has("authorization"){
        if has("declaration"){v(28pt)}
        front([学位论文版权使用授权声明],listed:false)
        s("authorization")
      }
    })
  }
  let hdr(c)=context block(width:100%,{
    set text(font:zh-kai,size:9pt)
    set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:0pt)
    align(center,if calc.rem(counter(page).get().first(),2)==0{[广东工业大学#degree 学位论文]}else{c})
    v(3pt)
    line(length:100%,stroke:1.5pt)
    v(1.5pt)
    line(length:100%,stroke:.5pt)
  })
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let work=slots.body not in (none,[],[ ])
  let chapters=seq(slots.body).any(x=>x.func()==heading)
  if has("abstract") or has("abstract-en") or chapters or has("symbols") or has("contents-en"){
    set page(..sheet,numbering:"I",number-align:center+bottom,footer-descent:7mm,header-ascent:3mm)
    counter(page).update(1)
    if has("abstract"){
      set page(header:hdr([摘要]))
      front([摘　要])
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();v(11pt);[#text(font:zh-sans,weight:"bold",[关键词：])#meta.keywords_list.join("；")]}
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      set page(header:hdr([ABSTRACT]))
      front([ABSTRACT],en:true)
      {
        set text(font:latin-serif)
        s("abstract-en")
        if meta.keywords_en_list.len()>0{parbreak();v(11pt);[#strong[Key words:] #meta.keywords_en_list.join("; ")]}
      }
      pagebreak(weak:true)
    }
    if has("symbols"){
      set page(header:hdr([物理量名称及符号表]))
      front([物理量名称及符号表])
      s("symbols")
      pagebreak(weak:true)
    }
    if chapters{
      set page(header:hdr([目录]))
      front([目　录])
      show outline.entry:it=>{
        set text(font:if it.level==1{zh-sans}else{zh-serif},size:12pt,weight:if it.level==1{"bold"}else{"regular"})
        set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
        block(width:100%,above:0pt,below:6pt,it)
      }
      outline(title:none,depth:3,indent:1em)
      pagebreak(weak:true)
    }
    if has("contents-en"){
      set page(header:hdr([CONTENTS]))
      front([CONTENTS],en:true)
      {
        set text(font:latin-serif)
        s("contents-en")
      }
      pagebreak(weak:true)
    }
  }
  let body-hdr=context{
    let p=here().page()
    let h=query(heading.where(level:1)).filter(x=>x.location().page()<=p).last(default:none)
    if h!=none{
      let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
      hdr([#n #h.body])
    }
  }
  let fnum(n)=numbering("1-1",counter(heading).get().first(),n)
  let enum(n)=numbering("1.1",counter(heading).get().first(),n)
  let appfnum(n)=numbering("A-1",counter(heading).get().first(),n)
  let appenum(n)=numbering("A.1",counter(heading).get().first(),n)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let content(c)={
    for x in seq(c){
      if x.func()==heading and x.at("depth",default:1)==1{reset()}
      x
    }
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{[第#numbering("一",n.first())章#h(1em)]}
    else if n.len()==5{[#n.last().]}
    else if n.len()>=6{[(#n.last())]}
    else{numbering("1.1",..n)}
  })
  show heading:set text(font:zh-sans,size:12pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
  show heading.where(level:1):set block(width:100%,above:12pt,below:9pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:12pt,below:9pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:12pt,below:9pt,sticky:true)
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):it=>{pagebreak(weak:true);it}
  show heading.where(level:2):set text(size:15pt)
  show heading.where(level:3):set text(size:14pt)
  let run-head(it)=[#context numbering(it.numbering,..counter(heading).get()) #it.body#h(1em)]
  show heading.where(level:4):run-head
  show heading.where(level:5):run-head
  show heading.where(level:6):run-head
  show figure.where(kind:image):set figure(supplement:[图],numbering:fnum,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:fnum,gap:6pt)
  show figure:set block(above:9pt,below:9pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,it))
  show figure.where(kind:table):set figure.caption(position:top)
  set table(inset:4pt,align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:n=>[(#enum(n))],number-align:right)
  if work or has("bibliography") or has("bib_manual") or has("appendix") or has("publications") or has("acknowledgements"){
    set page(..sheet,numbering:"1",number-align:center+bottom,footer-descent:7mm,header:body-hdr,header-ascent:3mm)
    counter(page).update(1)
    oni-run-in-headings(content(slots.body),levels:(4,5,6))
    if has("bibliography") or has("bib_manual"){
      pagebreak(weak:true)
      set page(header:hdr([参考文献]))
      front([参考文献])
      if has("bibliography"){s("bibliography")}else{s("bib_manual")}
    }
    if not meta.is_blind and has("publications"){
      pagebreak(weak:true)
      set page(header:hdr([攻读学位期间取得与学位论文相关的成果]))
      front([攻读学位期间取得与学位论文相关的成果])
      s("publications")
    }
    if not meta.is_blind and has("acknowledgements"){
      pagebreak(weak:true)
      set page(header:hdr([致谢]))
      front([致　谢])
      s("acknowledgements")
    }
    if has("appendix"){
      pagebreak(weak:true)
      set page(header:body-hdr)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}
      })
          show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
      show figure.where(kind:image):set figure(numbering:appfnum)
      show figure.where(kind:table):set figure(numbering:appfnum)
      set math.equation(numbering:n=>[(#appenum(n))])
      if not seq(s("appendix")).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading([附录 A],numbering:none);counter(heading).update(1)}
      oni-run-in-headings(content(s("appendix")),levels:(4,5,6))
    }
  }
}
