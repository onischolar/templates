#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  show:oni-academic-defaults
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let ns=if b{()}else{meta.authors.map(x=>x.name)}
  let a=ns.join("、")
  let face=latin-serif+zh-serif
  let hei=latin-sans+zh-sans
  let kai=zh-kai
  let fang=zh-fangsong
  let typ=if g("design")==true{"设计"}else{"论文"}
  let geo=(paper:"a4",margin:(top:25mm,bottom:25mm,left:25mm,right:20mm))
  let new()=pagebreak(weak:true)
  let pieces(x)=if x.func()==[].func(){x.children}else{(x,)}
  let c(x,n:12pt,f:face,w:"regular")=block(width:100%,align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false);text(x,size:n,font:f,weight:w)
  }))
  let clean(x)=page(..geo,header:none,footer:none,numbering:none,x)
  let title=meta.title
  let row(t,v)=(t,block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),v))
  set document(title:title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  clean({
    v(27pt);align(center,image("wordmark.png",width:69mm));v(17pt)
    c([高等学历继续教育本科生毕业论文（设计）],n:17pt,f:hei,w:"bold")
    v(36pt);align(center,image("emblem.jpg",width:29mm));v(33pt)
    set text(size:16pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    let i=((([学习类型],[□网络教育　☑︎成人教育　□自学考试]),([助学单位],p("school")),([题　目],title),([专　业],g("major")),([学生姓名],a),([学　号],p("student_id")),([指导教师],p("supervisor"))))
    let rows=if b{i.filter(((t,_))=>t==[题　目] or t==[专　业])}else{i}
    block(inset:(x:34pt),grid(columns:(80pt,1fr),row-gutter:13pt,column-gutter:7pt,align:left+horizon,..rows.map(((t,v))=>row(t,v)).flatten()))
    v(31pt);c([教育培训部学历教育办公室制表],n:12pt);v(7pt);c(p("date"),n:12pt)
  })
  if not b{
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"))}
    else{clean({
      v(15pt);c([声　明],n:16pt,f:hei,w:"bold");v(18pt)
      [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得四川大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]
      parbreak()
      [本学位论文成果是本人在四川大学读书期间在导师指导下取得的，论文成果归四川大学所有，特此声明。]
      v(24pt);c([作者签名：　　　　　　　导师签名：　　　　　　]);v(7pt)
      c([年　月　日　　　　　　　　年　月　日])
      v(45pt);c([学位论文使用授权书],n:16pt,f:hei,w:"bold");v(18pt)
      [本学位论文作者完全了解四川大学有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或相关机构送交论文的原件、复印件和电子版，允许论文被查阅和借阅。本人授权四川大学将本学位论文的全部或部分内容编入有关数据库进行信息技术服务，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文，并用于学术活动。]
      parbreak();[（涉密学位论文在解密后适用于本授权书）]
      v(24pt);c([作者签名：　　　　　　　导师签名：　　　　　　]);v(7pt)
      c([年　月　日　　　　　　　　年　月　日])
    })}
  }
  let head={
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    grid(columns:(auto,1fr),column-gutter:7pt,align:left+bottom,[四川大学本科毕业#typ],align(right,title))
    v(2pt);line(length:100%,stroke:.45pt)
  }
  let fol(f)=context c(counter(page).display(f),n:10.5pt)
  let n(..xs)={
    let x=xs.pos();let k=x.last(default:1)
    if x.len()<=3{numbering("1.1",..x)}
    else if x.len()==4{[#k．]}else{[（#k）]}
  }
  set heading(numbering:n)
  show heading:hd=>{
    let i=calc.min(hd.level,4)
    let sz=(15pt,14pt,12pt,12pt).at(i - 1)
    let t=if hd.numbering==none{hd.body}else{context [#counter(heading).display(hd.numbering)#h(.7em)#hd.body]}
    block(width:100%,above:if i==1{34pt}else{4pt},below:3pt,sticky:true,inset:(left:if i==4{2em}else{0pt}),{
      set par(first-line-indent:0pt,leading:20pt - sz,spacing:20pt - sz)
      text(t,size:sz,font:if i==4{kai}else{hei},weight:if i==4{"regular"}else{"bold"})
    })
  }
  set page(..geo,header:head,header-ascent:10mm,footer:fol("I"),footer-descent:10mm,numbering:"I")
  counter(page).update(1)
  let abstract(doc,en:false)={
    let f=if en{latin-serif}else{kai}
    let bold=if en{latin-serif}else{hei}
    let x=if en{g("title_en")}else{title}
    if x!=""{c(x,n:18pt,f:bold,w:"bold");v(19pt)}
    let major=if en{g("major_en")}else{g("major")}
    if major!=""{c([#(if en{"Major: "}else{"专业："})#major],n:14pt,f:f,w:if en{"bold"}else{"regular"});v(18pt)}
    if not b{
      let au=if en and p("author_en")!=""{p("author_en")}else{a}
      let tea=if en and p("supervisor_en")!=""{p("supervisor_en")}else{p("supervisor")}
      c([#(if en{"Student: "}else{"学生："})#au　　#(if en{"Supervisor: "}else{"指导老师："})#tea],n:14pt,f:f,w:if en{"bold"}else{"regular"})
      v(19pt)
    }
    c(if en{[Abstract]}else{[摘　　要]},f:bold,w:"bold");v(20pt)
    set text(font:f,lang:if en{"en"}else{"zh"})
    doc
    let key=if en{meta.keywords_en_list}else{meta.keywords_list}
    if key.len()>0{block({set par(first-line-indent:0pt);[#text(if en{[Key words: ]}else{[关键词：]},font:bold,weight:"bold")#key.join(if en{"  "}else{"　"})]})}
  }
  if "abstract" in slots{abstract(slots.abstract)}
  if "abstract-en" in slots{new();abstract(slots.at("abstract-en"),en:true)}
  let body=pieces(slots.body)
  if body.any(x=>x.func()==heading){
    new();c([目　　录],n:18pt,w:"bold");v(19pt)
    show outline.entry:set text(font:face,size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    outline(title:none,depth:3,indent:2em)
  }
  new()
  set page(..geo,header:head,header-ascent:10mm,footer:fol("1"),footer-descent:10mm,numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  show quote.where(block:true):x=>block(above:20pt,below:20pt,inset:(x:2em),text(x.body,font:fang))
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:hei,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show figure.where(kind:table):f=>{
    show table:i=>{
      let hd=i.children.at(0,default:none)
      if hd==none or hd.func()!=table.header or i.children.any(x=>x.func()==table.hline){i}
      else{
        let more=table.cell(colspan:hd.children.len(),inset:0pt,context if here().page()>f.location().page(){block(width:100%,inset:(bottom:5pt),{
          if f.numbering!=none{c([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt)}
        })})
        table(columns:i.columns,inset:i.inset,align:i.align,table.header(more,table.hline(stroke:1pt),..hd.children,table.hline(stroke:.75pt)),
          ..i.children.slice(1),table.hline(stroke:1pt))
      }
    };f
  }
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  slots.body
  let sec(t,x)={new();heading(t,numbering:none);x}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots{new();set text(size:10.5pt);render-appendix(slots.appendix)}
  if slots.at("bibliography",default:none) not in (none,[]){sec([参考文献],render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt))}
  if not b and "acknowledgements" in slots{sec([致谢],text(slots.acknowledgements,font:fang))}
  if not b and p("ai_pdf")!=""{new();oni-embed-pdf-pages(p("ai_pdf"))}
}
