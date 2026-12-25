#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  show:oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let ns=if b{()}else{meta.authors.map(a=>a.name)}
  let a=ns.join("、")
  let acct=g("mpacc")==true
  let degree=if acct{"会计硕士(MPAcc)"}else{"工程管理硕士(MEM)"}
  let major=if acct{"会计"}else{"工程管理"}
  let major-en=if acct{"Accounting"}else{"Engineering Management"}
  let face=latin-serif+zh-serif
  let kai=zh-kai
  let hei=latin-sans+zh-sans
  let geo=(paper:"a4",margin:(top:25mm,bottom:25mm,left:28mm,right:26mm))
  let new()=pagebreak(weak:true)
  let parts(x)=if x.func()==[].func(){x.children}else{(x,)}
  let ch(x)=x.func()==heading and x.depth==1
  let centerline(x,size:12pt,font:face,weight:"regular")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    text(x,size:size,font:font,weight:weight)
  })
  let dark(x,size:12pt)=text(x,font:hei,size:size,weight:"bold")
  let row(k,x)=grid(columns:(7em,1fr),align:left+horizon,k,block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),x))
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  page(..geo,numbering:none,header:none,footer:none,{
    set par(first-line-indent:0pt,justify:false)
    v(72pt);centerline([四 川 大 学],size:24pt,font:hei,weight:"bold")
    v(54pt);centerline([#(degree)学位论文],size:24pt,font:hei,weight:"bold")
    v(176pt)
    block(width:100%,inset:(x:16pt),{
      set text(size:15pt)
      row([题　目],meta.title)
      if not b{v(21pt);grid(columns:(3fr,2fr),column-gutter:14pt,
        row([作　者],a),[#text([完成日期 ],size:15pt)#p("completed_date")])}
    })
    v(59pt)
    if not b{
      block(width:100%,inset:(x:58pt),{
        set text(size:16pt)
        row([培养单位],[四川大学商学院]);v(20pt);row([指导教师],p("supervisor"))
      })
    }
  })
  if not b{
    page(..geo,numbering:none,header:none,footer:none,{
      block(inset:(left:57pt),text([授予学位日期　#p("award_date")],size:16pt))
    })
  }
  let header=centerline([四川大学#(degree)学位论文],size:10.5pt)
  let foot(pat)=context centerline(counter(page).display(pat),size:12pt,font:latin-serif)
  set page(..geo,header:header,header-ascent:10mm,footer:foot("I"),footer-descent:7.5mm,numbering:"I")
  counter(page).update(1)
  let identity(en)=if not b{
    let author=if en and p("author_en")!=""{p("author_en")}else{a}
    let sup=if en and p("supervisor_en")!=""{p("supervisor_en")}else{p("supervisor")}
    align(center,[#dark(if en{[Graduate student: ]}else{[研究生：]})#text(author,font:kai)#h(2em)#dark(if en{[Tutor: ]}else{[导师：]})#text(sup,font:kai)])
  }
  let abstract(doc,en:false)={
    set text(font:if en{latin-serif}else{face},lang:if en{"en"}else{"zh"})
    v(45pt)
    if not en or g("title_en")!=""{centerline(if en{g("title_en")}else{meta.title},size:18pt);v(26pt)}
    centerline(if en{[Major: #major-en]}else{[#major 专业]},font:if en{latin-serif}else{hei},weight:"bold")
    if not b{v(24pt);identity(en)}
    v(22pt);centerline(if en{[Abstract]}else{[摘　要]},size:14pt,font:if en{latin-serif}else{hei},weight:"bold")
    v(23pt);doc
    let kws=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kws.len()>0{
      v(32pt)
      block({set par(first-line-indent:0pt);[#dark(if en{[Keywords: ]}else{[关键词：]})#kws.join(if en{"  "}else{"　　"})]})
    }
  }
  if "abstract" in slots{abstract(slots.abstract)}
  if "abstract-en" in slots{new();abstract(slots.at("abstract-en"),en:true)}
  let body=parts(slots.body)
  let numbers(..ns)={
    let q=ns.pos()
    if q.len()==1{[第 #q.first() 章#h(1em)]}
    else if q.len()<=3{numbering("1.1",..q)}
    else if q.len()==4{numbering("1.",q.last())}
    else if q.len()==5{numbering("（1）",q.last())}
    else{numbering("1）",q.last())}
  }
  set heading(numbering:numbers)
  show heading:x=>{
    let size=(15pt,14pt,12pt).at(calc.min(x.level,3)-1)
    set text(font:if x.level>3{face}else{hei},weight:if x.level>3{"regular"}else{"bold"},size:size)
    set par(first-line-indent:0pt,leading:20pt-size,spacing:20pt-size,justify:false)
    block(above:2pt,below:2pt,sticky:true,inset:(left:if x.level>3{2em}else{0pt}),x)
  }
  if body.any(ch){
    new();v(20pt);centerline([目　录],size:16pt,font:hei,weight:"bold");v(20pt)
    show outline.entry:set text(font:face,size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    outline(title:none,depth:3,indent:1em)
  }
  new()
  set page(..geo,header:header,header-ascent:10mm,footer:foot("1"),footer-descent:7.5mm,numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:hei,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show figure.where(kind:image):set figure(supplement:[图],gap:8pt)
  show figure.where(kind:image):set block(above:8pt,below:8pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:8pt,below:8pt)
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  set table(align:center+horizon)
  let render(xs,k)={
    let num(n)=numbering("1.1",k,n)
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:num)
    show figure.where(kind:table):set figure(numbering:num)
    xs.join()
  }
  let start=body.enumerate().filter(((_,x))=>ch(x)).map(((i,_))=>i)
  if start.len()==0{render(body,1)}
  else{
    render(body.slice(0,start.first()),1)
    for (i,k) in start.enumerate(){if i>0{new()};render(body.slice(k,start.at(i+1,default:body.len())),i+1)}
  }
  let section(t,x)={new();show heading:set align(center);heading(t,numbering:none);v(12pt);x}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    section([参考文献],render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt))
  }
  if "appendix" in slots{
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",1,n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",1,n))
    let items=parts(slots.appendix)
    let subsection(x)=if x.func()==heading{
      preserve-heading(x,heading(x.body,level:calc.max(2,x.depth+1),outlined:false,numbering:none))
    }else{x}
    section([附录],items.map(subsection).join())
  }
  if not b and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
  if not b{
    new()
    set text(size:10.5pt)
    set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt)
    let sig()={v(32pt);align(center,[作者签名：　　　　　　导师签名：　　　　　]);v(16pt);align(center,[年　　月　　日])}
    v(16pt);centerline([声　明],size:15pt,font:hei,weight:"bold");v(21pt)
    [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得四川大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]
    parbreak()
    [本学位论文成果是本人在四川大学读书期间在导师指导下取得的，论文成果归四川大学所有，特此声明。]
    sig()
    v(103pt,weak:true);centerline([学位论文使用授权书],size:15pt,font:hei,weight:"bold");v(21pt)
    [本学位论文作者完全了解四川大学有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或相关机构送交论文的原件、复印件和电子版，允许论文被查阅和借阅。本人授权四川大学将本学位论文的全部或部分内容编入有关数据库进行信息技术服务，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文，并用于学术活动。]
    parbreak()
    [（涉密学位论文在解密后适用于本授权书）]
    sig()
  }
}
