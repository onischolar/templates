#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let title=m("title")
  let name=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind{""}else{m(k)}
  let archive=m("output_mode")=="archive"
  let sheet=(paper:"a4",margin:(top:25mm,bottom:22mm,left:27mm,right:22mm))
  set document(title:title,author:if name==""{()}else{(name,)})
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let c(x,z:16pt,f:zh-serif,w:"bold",leading:6pt)=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,spacing:0pt,leading:leading)
    align(center,text(x,font:f,size:z,weight:w))
  })
  let linefield(x)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),align(left,[#x]))
  if archive{
    page(..sheet,header:none,footer:none,numbering:none,{
      v(12mm)
      c([南京审计大学],z:34pt,f:zh-kai)
      v(22mm)
      c([本科生毕业论文],z:30pt,f:zh-sans)
      v(24mm)
      set text(size:16pt)
      set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:0pt)
      grid(columns:(auto,1fr),align:left+top,column-gutter:8pt,row-gutter:10pt,
        [题目：],linefield(title),
        [],linefield(if m("subtitle")!=""{[——#m("subtitle")]}else{[]}))
      v(1fr)
      grid(columns:(auto,1fr,auto,1fr),align:left+top,column-gutter:5pt,row-gutter:22pt,
        [姓名：],linefield(name),[学号：],linefield(private("student_id")),
        [学院：],linefield(m("department")),[班级：],linefield(private("class_name")),
        [专业：],grid.cell(colspan:3,linefield(m("major"))),
        [校内导师：],linefield(private("supervisor")),[职称：],linefield(private("supervisor_title")),
        [校外导师：],linefield(private("external_supervisor")),[单位：],linefield(private("external_affiliation")))
      v(1fr)
      c(m("date"),z:16pt,w:"regular")
      v(6mm)
    })
    if not meta.is_blind{
      page(..sheet,header:none,footer:none,numbering:none,{
        c([南京审计大学毕业论文材料目录],z:16pt,w:"regular")
        v(12pt)
        set text(size:12pt)
        set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
        table(columns:(16mm,1fr,20mm),inset:(x:5pt,y:6pt),stroke:.5pt,align:left+top,
          table.header([序号],[名称],[备注]),
          ..(("1","诚信承诺书"),("2","毕业论文全文（含中英文摘要）"),("3","毕业论文任务书"),("4","毕业论文开题报告或实施方案"),("5","毕业论文指导记录"),("6","毕业论文评阅意见表"),("7","毕业论文答辩记录"),("8","毕业论文成绩评定表")).map(((a,b))=>(table.cell(align:center+horizon,a),b,[])).flatten())
      })
      if name!="" or has("declaration"){
        page(..sheet,header:none,footer:none,numbering:none,{
          c([南京审计大学毕业论文诚信承诺书],z:16pt)
          v(24pt)
          if has("declaration"){s("declaration")}else{
            [1.本人在毕业论文撰写过程中遵守学校有关规定，恪守学术规范，毕业论文是在指导教师的指导下独立完成；]
            parbreak()
            [2.论文所使用的相关资料、数据、观点等均真实可靠，文中所有引用他人观点、材料、数据、图表均已注释说明来源；]
            parbreak()
            [3.论文无抄袭、剽窃或不正当引用他人学术观点、思想和学术成果，伪造、篡改数据的情况；]
            parbreak()
            [4.本人知悉学校对毕业论文中的抄袭、剽窃、弄虚作假等违反学术规范的行为将严肃处理，并可能导致开除学籍、取消学士学位资格或注销并被追回已发放毕业证书、学士学位证书的严重后果；]
            parbreak()
            [5.若在学校组织的毕业论文检查、评比中，被发现有抄袭、剽窃、弄虚作假等违反学术规范的行为，本人愿意接受学校按有关规定给予的处理，并承担相应责任。]
          }
          v(20mm)
          align(right,[承诺人签名：#h(30mm)])
          v(10mm)
          align(right,[年　　月　　日])
        })
      }
    }
  }
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  let chapters=nodes(slots.body).any(x=>x.func()==heading)
  if has("abstract") or has("abstract-en") or chapters{
    set page(..sheet,header:none,numbering:"I",number-align:center+bottom)
    counter(page).update(1)
    if has("abstract"){
      c(title,z:16pt,leading:8pt)
      if m("subtitle")!=""{c([——#m("subtitle")],z:14pt)}
      v(24pt)
      block(width:100%,{
        set par(first-line-indent:0pt,justify:true,leading:6pt,spacing:6pt)
        [#strong[【摘要】] #s("abstract")]
        if meta.keywords_list.len()>0{parbreak();[#strong[【关键词】] #meta.keywords_list.join("；")]}
      })
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      c(m("title_en"),z:16pt,f:latin-serif,leading:8pt)
      v(24pt)
      {
        set text(font:latin-serif)
        set par(first-line-indent:0pt,justify:true)
        [#strong[Abstract:] #s("abstract-en")]
        if meta.keywords_en_list.len()>0{parbreak();[#strong[Key words:] #meta.keywords_en_list.join("  ")]}
      }
      pagebreak(weak:true)
    }
    if chapters{
      c([目　录],z:16pt)
      v(12pt)
      set par(first-line-indent:0pt,spacing:6pt,leading:6pt)
      show outline.entry:set text(size:12pt)
      outline(title:none,depth:3,indent:1em)
      pagebreak(weak:true)
    }
    if m("lists")==true and chapters{
      context if query(figure.where(kind:image)).any(f=>f.outlined){c([插图清单]);outline(title:none,target:figure.where(kind:image));pagebreak(weak:true)}
      context if query(figure.where(kind:table)).any(f=>f.outlined){c([附表清单]);outline(title:none,target:figure.where(kind:table));pagebreak(weak:true)}
    }
  }
  set page(..sheet,header:none,numbering:"1",number-align:center+bottom)
  counter(page).update(1)
  let cn-number(..a)={
    let n=a.pos().last()
    let l=a.pos().len()
    if l==1{[ #numbering("一",n)、]}else if l==2{[(#numbering("一",n))]}else if l==3{numbering("1.",n)}else if l==4{numbering("(1)",n)}else{numbering("1.1",..a.pos())}
  }
  set heading(numbering:if m("heading_style")=="decimal"{"1.1"}else{cn-number})
  show heading.where(level:1):set heading(supplement:[章])
  show heading:it=>{
    let z=if it.level==1{14pt}else{12pt}
    set text(font:zh-serif,size:z,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    block(width:100%,above:12pt,below:6pt,sticky:true,it)
  }
  set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n),gap:6pt)
  show heading.where(level:1):it=>{
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    it
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set align(left)
  show figure.where(kind:table):it=>{
    show figure.caption:set align(left)
    it
  }
  show figure.caption:set text(font:zh-sans,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
  show table:set text(font:zh-sans,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set table(inset:5pt)
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))],supplement:[式])
  set footnote(numbering:page-footnotes("①"))
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  if not archive and not has("abstract") and not has("abstract-en"){c(title,z:16pt);v(12pt)}
  slots.body
  if has("bibliography"){
    v(36pt)
    heading([参考文献],numbering:none)
    set text(size:10.5pt)
    if slots.bib_entries.len()>0{
      if s("bib_manual")!=none{s("bib_manual")}
      let entries=if slots.bib_entries.any(e=>e.label!=none){slots.bib_entries}else{slots.bib_entries.enumerate().map(((i,e))=>e+(label:[\[#(i+1)\]],))}
      oni-bib-default(mode:"grid",entries:entries,leading:5.25pt,entry-spacing:5.25pt)
    }else{
      render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)
    }
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..a)=>{
      let n=a.pos()
      if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
  if has("acknowledgements") and not meta.is_blind{
    heading([致谢],numbering:none)
    s("acknowledgements")
  }
}
