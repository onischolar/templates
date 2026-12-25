#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  show:oni-academic-defaults
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let ns=if b{()}else{meta.authors.map(x=>x.name)}
  let author=ns.join("、")
  let phd=g("doctoral")==true
  let pro=g("professional")==true
  let cn=g("chapter_cn")==true
  let level=if phd{"博士"}else{"硕士"}
  let kind=if pro{"专业学位"}else{"学术学位"}
  let access=if g("access")==""{"公开"}else{g("access")}
  let face=latin-serif+zh-serif
  let hei=latin-sans+zh-sans
  let fang=zh-fangsong
  let geo=(paper:"a4",margin:(x:32mm,y:38mm))
  let new()=pagebreak(weak:true)
  let odd()={
    [#metadata(none)<nku-before>];pagebreak(weak:true,to:"odd");[#metadata(none)<nku-after>]
  }
  let blank-page(p)=query(<nku-before>).zip(query(<nku-after>)).any(((a,b))=>a.location().page() < p and p < b.location().page())
  let parts(x)=if x.func()==[].func(){x.children}else{(x,)}
  let chapter(x)=x.func()==heading and x.depth==1
  let c(x,n:12pt,font:face,weight:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    text(x,size:n,font:font,weight:weight)
  })
  let clean(x)=page(..geo,header:none,footer:none,numbering:none,x)
  let fields(rs,n:12pt,w:"regular")={
    set text(size:n,weight:w);set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    grid(columns:(8em,1fr),row-gutter:7pt,align:left+horizon,..rs.flatten())
  }
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if not b and p("cover_pdf")!=""{oni-embed-pdf-pages(p("cover_pdf"),pages:(1,))}
  else if b{clean({
    v(74pt);c([南开大学#level],n:24pt,weight:"bold")
    v(9pt);c([毕业（学位）],n:24pt,weight:"bold")
    v(9pt);c([论文],n:24pt,weight:"bold")
    v(17pt);c([（匿名评阅封面）],n:16pt)
    v(51pt);block(inset:(x:22pt),fields((([论文题目：],meta.title),
      (if pro{[学位类别：]}else{[一级学科：]},if pro{g("degree")}else{g("discipline")}),
      (if pro{[类别领域：]}else{[二级学科：]},g("field"))),n:16pt))
  })}
  else{clean({
    set par(first-line-indent:0pt,justify:false)
    text(size:10.5pt,weight:"bold",grid(columns:(1fr,1fr),[密级：#access],align(right,[学号：#p("student_id")])))
    v(62pt);c([南　开　大　学],n:28pt,weight:"bold")
    v(20pt);c([#level 学位论文],n:24pt,weight:"bold")
    v(42pt);c(meta.title,n:22pt,weight:"bold")
    v(42pt);block(inset:(x:32pt),{
      fields((([培养单位],p("institution")),([一级学科],g("discipline")),
        (if pro{[专业学位名称]}else{[二级学科]},g("field")),([论文作者],author),([指导教师],p("supervisor"))),n:16pt,w:"bold")
    })
    if not b{v(23pt);c([南开大学研究生院],n:16pt,weight:"bold");v(8pt);c(p("date"),n:16pt,weight:"bold")}
  })}
  if not b{
    clean({
      set par(first-line-indent:0pt,justify:false)
      text(size:10.5pt,grid(columns:(1fr,1fr),row-gutter:5pt,
        [中图分类号：#g("classification")],[学校代码：10055],[UDC：#g("udc")],[密级：#access]))
      v(54pt);c([#level 学 位 论 文],n:22pt);v(14pt);c([（#kind）],n:14pt)
      v(27pt);c(meta.title,n:22pt)
      if g("subtitle")!=""{v(5pt);c([——#g("subtitle")],n:18pt)}
      if g("title_en")!=""{v(13pt);c(g("title_en"),n:22pt,font:latin-serif)}
      v(37pt)
      let no=[#g("degree")]
      let yes=[#p("supervisor")#(if p("co_supervisor")!=""{[　#p("co_supervisor")]})]
      text(size:12pt,grid(columns:(7em,1fr,7.4em,1fr),row-gutter:10pt,column-gutter:5pt,
        [学生姓名],author,if pro{[培养单位]}else{[导师姓名、职称]},if pro{p("institution")}else{yes},
        if pro{[校内指导教师]}else{[申请学位]},if pro{p("supervisor")}else{no},
        if pro{[校外指导教师]}else{[培养单位]},if pro{p("co_supervisor")}else{p("institution")},
        if pro{[申请学位]}else{[学科专业]},if pro{no}else{g("field")},
        if pro{[类别领域]}else{[研究方向]},if pro{g("field")}else{g("research")},
        ..(if pro{([研究方向],g("research"),[],[])}else{()})))
      v(28pt);c([南开大学研究生院],n:14pt);v(8pt);c(p("date"),n:14pt)
    })
    if "errata" in slots{clean({c(meta.title,n:16pt);c(g("subtitle"));c(author);v(18pt);c([勘误页],n:16pt,font:hei,weight:"bold");text(slots.errata,font:fang)})}
    if p("forms_pdf")!=""{oni-embed-pdf-pages(p("forms_pdf"),pages:(1,2))}
    else{
      clean({
        v(25pt);c([南开大学学位论文原创性声明],n:16pt,font:hei,weight:"bold");v(21pt)
        [本人郑重声明：所呈交的学位论文，是本人在导师指导下进行研究工作所取得的研究成果。除文中已经注明引用的内容外，本学位论文的研究成果不包含任何他人创作的、已公开发表或者没有公开发表的作品的内容。对本论文所涉及的研究工作做出贡献的其他个人和集体，均已在文中以明确方式标明。本学位论文原创性声明的法律责任由本人承担。]
        v(29pt);align(right,[学位论文作者签名：　　　　　　年　月　日])
        v(43pt);c([非公开学位论文标注说明],n:16pt,font:hei,weight:"bold");v(12pt)
        c([（本页表中填写内容须打印）])
        [根据南开大学有关规定，非公开学位论文须经指导教师同意、作者本人申请和相关部门批准方能标注。未经批准的均为公开学位论文，公开学位论文本说明为空白。]
        v(12pt);table(columns:(82pt,1fr),inset:6pt,stroke:.5pt,
          [论文题目],if access=="公开"{[]}else{meta.title},[申请密级],if access=="公开"{[]}else{access},
          [保密期限],[],[审批表编号],p("approval_no"),[批准日期],p("approval_date"))
        v(11pt);align(right,[南开大学学位评定委员会办公室盖章（有效）])
        v(12pt);text(size:10.5pt,[注：限制★2年（可少于2年）；秘密★10年（可少于10年）；机密★20年（可少于20年）。])
      })
      clean({
        v(12pt);c([南开大学学位论文使用授权书],n:16pt,font:hei,weight:"bold");v(13pt)
        set text(size:10.5pt);set par(leading:5.5pt,spacing:5.5pt)
        [本人完全了解《南开大学关于研究生学位论文收藏和利用管理办法》关于南开大学（简称“学校”）研究生学位论文收藏和利用的管理规定，即：]
        parbreak()
        [南开大学拥有在著作权法规定范围内学位论文的使用权，其中包括：]
        parbreak()
        [已获学位的研究生必须按学校规定提交学位论文，学校可以采用影印、缩印或其他复制手段保存学位论文；学校根据规定向教育部指定的收藏和存档单位提交学位论文；并向教育主管部门提供包括但不限于内容复制等权限。]
        parbreak()
        [为教学和科研目的，学校可以将公开的学位论文作为资料在图书馆、资料室等场所供校内师生阅读，或在校园网范围内供师生检索、浏览；非公开学位论文在解密后的使用权同公开论文。]
        parbreak()
        [本人承诺：本人的学位论文是在南开大学学习期间创作完成的作品，并已通过论文答辩；提交的学位论文电子版与纸质本论文的内容一致，如因不同造成不良后果由本人自负。]
        parbreak()
        [本人签署本授权书一份（此授权书为论文中一页），交图书馆留存。]
        v(10pt);align(right,[学位论文作者暨授权人（亲笔）签字：　　　　　]);v(8pt)
        align(right,[导师（亲笔）签字：　　　　　]);v(8pt);align(right,[20　　年　月　日])
        v(12pt);c([南开大学研究生学位论文作者信息],n:12pt,weight:"bold");v(7pt)
        table(columns:(75pt,1fr,74pt,1fr),stroke:.5pt,inset:4pt,
          [论文题目],table.cell(colspan:3,meta.title),
          [姓名],author,[学号],p("student_id"),[论文类别],[#kind#level],[答辩日期],p("defense_date"),
          [学院（单位）],p("institution"),[学科／专业],g("field"),
          [联系电话],p("contact_phone"),[电子邮箱],p("contact_email"),
          [通信地址（邮编）],table.cell(colspan:3,p("postal_address")),
          [非公开论文编号],p("approval_no"),[备注],[])
      })
    }
  }
  let fol(pat)=context if not blank-page(here().page()){c(counter(page).display(pat),n:10.5pt)}
  let running=context if not blank-page(here().page()){
    let pg=here().page()
    let hd=query(heading.where(level:1)).filter(x=>x.location().page()<=pg).last(default:none)
    if hd!=none{
      let t=if hd.numbering==none{hd.body}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)#hd.body]}
      c(t,n:10.5pt,font:if hd.body==[Abstract]{latin-serif}else{face})
    }
  }
  let num(..n)={
    let x=n.pos();let j=x.len();let k=x.at(-1,default:1);let z=numbering("一",k)
    if not cn{numbering("1.1",..x)}
    else if j==1{[第#(z)章]}else if j==2{[第#(z)节]}else if j==3{[#z、]}else if j==4{[（#z）]}else if j==5{[#k．]}else{[（#k）]}
  }
  set heading(numbering:num)
  show heading:x=>{
    let l=calc.min(x.level,4)
    let fs=(16pt,14pt,13pt,12pt).at(l - 1)
    let a=(24pt,24pt,12pt,12pt).at(l - 1)
    let d=if l==1{18pt}else{6pt}
    let v=if x.numbering==none{x.body}else{context [#counter(heading).display(x.numbering)#h(1em)#x.body]}
    block(width:100%,above:a,below:d,sticky:true,inset:(left:if cn and l>=3{2em}else{0pt}),{
      set text(font:hei,size:fs,weight:if l<=2{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(if cn and l<=2{center}else{left},v)
    })
  }
  let body=parts(slots.body)
  let has-front=body.any(chapter) or ("abstract","abstract-en","preface","symbols").any(k=>slots.at(k,default:none) not in (none,[]))
  set page(..geo,header:if has-front{running}else{none},header-ascent:8mm,footer:if has-front{fol("I")}else{none},footer-descent:8mm,numbering:if has-front{"I"}else{none})
  counter(page).update(1)
  let abstract(doc,en:false)={
    let hd=if en{[Abstract]}else{[摘要]}
    {show heading:x=>block(width:100%,above:24pt,below:18pt,sticky:true,c(x.body,n:18pt,font:hei,weight:"bold"))
      heading(hd,numbering:none,outlined:false)}
    set text(font:if en{latin-serif}else{face},lang:if en{"en"}else{"zh"})
    doc
    let kws=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kws.len()>0{
      block(above:12pt,{set par(first-line-indent:0pt);[#strong(if en{[Key Words: ]}else{[关键词：]})#kws.join(if en{"; "}else{"；"})]})
    }
  }
  if "abstract" in slots{abstract(slots.abstract)}
  if "abstract-en" in slots{new();abstract(slots.at("abstract-en"),en:true)}
  let front(t,x)={new();heading(t,numbering:none,outlined:false);x}
  if "preface" in slots{front([前言],slots.preface)}
  if body.any(chapter){
    new()
    {show heading:x=>block(width:100%,above:24pt,below:18pt,sticky:true,c(x.body,n:16pt,font:hei,weight:"bold"))
      heading([目录],numbering:none,outlined:false)}
    show outline.entry:r=>link(r.element.location(),{
      let fs=(14pt,12pt,10.5pt).at(calc.min(3,r.level) - 1)
      set text(font:face,size:fs)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      block(above:6pt,r.indented(if r.prefix()==none{none}else{[#r.prefix()#h(1em)]},[#r.body()#h(.2em)#box(width:1fr,repeat[·])#h(.2em)#r.page()]))
    })
    outline(title:none,depth:3,indent:1em)
    if g("lists")==true{
      front([插图清单],outline(title:none,target:figure.where(kind:image)))
      front([附表清单],outline(title:none,target:figure.where(kind:table)))
    }
  }
  if "symbols" in slots{front([符号、标志与缩略语表],{
    set text(size:10.5pt);set par(leading:5.5pt,spacing:5.5pt)
    slots.symbols
  })}
  odd()
  set page(..geo,header:running,header-ascent:8mm,footer:fol("1"),footer-descent:8mm,numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show figure.where(kind:image):set figure(supplement:[图],gap:6pt)
  show figure.where(kind:image):set block(above:6pt,below:12pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:6pt,below:6pt)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show figure.where(kind:table):fg=>{
    show table:it=>{
      let headr=it.children.at(0,default:none)
      if headr==none or headr.func()!=table.header or it.children.any(x=>x.func()==table.hline){it}
      else{
        let nextrow=table.cell(colspan:headr.children.len(),inset:0pt,context if here().page()>fg.location().page() and fg.numbering!=none{
          block(above:0pt,below:0pt,inset:(bottom:6pt),c([表#numbering(fg.numbering,..counter(figure.where(kind:table)).at(fg.location()))（续）],n:10.5pt))
        })
        table(columns:it.columns,align:it.align,inset:it.inset,
          table.header(nextrow,table.hline(stroke:1pt),..headr.children,table.hline(stroke:.6pt)),
          ..it.children.slice(1),table.hline(stroke:1pt))
      }
    }
    fg
  }
  let bychapter=g("chapter_figures")==true
  let render(xs,k,app:false)={
    if app or bychapter{
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
      counter(math.equation.where(block:true)).update(0)
    }
    let n(i)=if app{[ #numbering("A",k)#i]}else if bychapter{numbering("1.1",k,i)}else{str(i)}
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>[(#n(i))],number-align:right,supplement:[式])
    xs.join()
  }
  let starts(xs)=xs.enumerate().filter(((_,x))=>chapter(x)).map(((i,_))=>i)
  let st=starts(body)
  if st.len()==0{render(body,1)}
  else{
    if st.first()>0{render(body.slice(0,st.first()),1)}
    for (i,k) in st.enumerate(){
      if i>0{new()}
      render(body.slice(k,st.at(i+1,default:body.len())),i+1)
    }
  }
  let sec(t,x)={new();heading(t,numbering:none);x}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    sec([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt))
  }
  if "appendix" in slots{
    let xs=parts(slots.appendix)
    let st=starts(xs)
    if st.len()==0{sec([附录 A],render(xs,1,app:true))}
    else{
      for (i,j) in st.enumerate(){
        let subsection(x)=if chapter(x){labeled(heading([附录#numbering("A",i+1)#h(1em)#x.body],numbering:none),target:x.at("label",default:none))}
          else if x.func()==heading{labeled(heading(x.body,level:x.depth,outlined:false,numbering:none),target:x.at("label",default:none))}else{x}
        let prefix=if i==0{xs.slice(0,j)}else{()}
        new();if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
        let body=(xs.at(j),)+prefix+xs.slice(j+1,st.at(i+1,default:xs.len()))
        render(body.map(subsection),i+1,app:true)
      }
    }
  }
  if "index" in slots{sec([索引],slots.index)}
  if not b and "acknowledgements" in slots{sec([致谢],{
    set text(font:fang,size:12pt);set par(leading:4pt,spacing:4pt)
    slots.acknowledgements
  })}
  let works=slots.at(if b{"publications-blind"}else{"publications"},default:none)
  if works!=none{sec(if b{[在学期间发表的学术论文与研究成果]}else{[个人简历及在学期间发表的学术论文与研究成果]},{
    set text(size:10.5pt);set par(leading:5.5pt,spacing:5.5pt)
    works
  })}
  if not b and g("spine")==true{
    new()
    page(paper:"a4",margin:(x:32mm,y:50mm),header:none,footer:none,numbering:none,{
      set text(font:fang,size:14pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      let vertical(s)=align(center,stack(dir:ttb,spacing:2pt,..s.clusters().map(x=>text(x))))
      vertical(meta.title)
      v(1fr);vertical(author)
      v(1fr);vertical("南开大学")
    })
  }
}
