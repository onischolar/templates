#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let p(k)=if blind{""}else{g(k)}
  let q(k)=slots.at(k,default:[])
  let face=latin-serif+zh-serif
  let hei=zh-strong
  let kai=zh-kai
  let fa=zh-fangsong
  let sheet=(paper:"a4",margin:(left:35mm,right:20mm,top:35mm,bottom:25mm),header:none,footer:none,numbering:none)
  let paint(c,n:12pt,f:face,w:"regular",l:22pt,i:0pt)={
    set text(font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(leading:l - n,spacing:l - n,first-line-indent:i,justify:false)
    c
  }
  let ce(c,..a)=align(center,paint(c,..a))
  let np()=pagebreak(weak:true)
  let leaf(c)=page(..sheet,c)
  let blank(v)=if v==""{[]}else{v}
  let line-field(c,n:55mm)=block(width:n,stroke:(bottom:.5pt),below:0pt,inset:(bottom:2pt),paint(c,n:14pt,l:19pt))
  let form-fields(rows,w:112mm,gap:13pt)=align(center,grid(columns:(auto,w),align:(left+bottom,left+bottom),
    column-gutter:5mm,row-gutter:gap,..rows.map(((label,value))=>(paint(label,n:14pt,l:19pt),line-field(value,n:w))).flatten()))
  set document(title:meta.title,author:names)
  set text(font:face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:22pt - 10.5pt,spacing:22pt - 10.5pt,justify:true)
  leaf({
    v(65pt);align(center,image("school-emblem.jpg",width:78pt));v(6pt)
    align(center,image("school-wordmark.jpg",width:184pt));v(23pt)
    ce([高等学历继续教育],n:26pt,f:hei,l:33pt);v(10pt)
    ce([本科毕业论文],n:26pt,f:hei,l:33pt)
    v(53pt)
    let r=(([论文题目:],meta.title),([专业班级:],p("class_name")),([学生学号:],p("student_id")),
       ([学生姓名:],names.join("、")),([指导教师:],p("advisor")))
    for (k,c) in r{
      block(above:4pt,below:7pt,sticky:true,{
        paint(k,n:14pt,l:19pt)
        block(width:100%,above:3pt,stroke:(bottom:.55pt),inset:(bottom:4pt),paint(c,n:14pt,l:19pt))
      })
    }
    if p("date")!=""{v(18pt);ce(p("date"),n:14pt,l:19pt)}
  })
  if not blind{
    leaf({
      ce([上海商学院继续教育学院毕业论文（设计）原创性声明],n:16pt,f:hei,w:"bold",l:22pt);v(16pt)
      [本人郑重声明：本人所呈交的毕业论文（设计），系我个人在导师的指导下进行研究工作所取得的成果。除文中已特别加以标注和致谢的地方外，不包含其它个人或机构已经发表或撰写过的研究成果。对本研究做出贡献的其它个人和集体，均已在文中明确说明和致谢。本人充分意识到本声明的法律结果完全由本人承担。]
      v(18pt);align(right,[毕业论文（设计）作者签名：　　　　　　　　　]);v(6pt)
      align(right,[日期：　　　年　　月　　日]);v(35pt)
      ce([毕业论文（设计）使用授权的声明],n:16pt,f:hei,w:"bold",l:22pt);v(16pt)
      [本人完全了解上海商学院继续教育学院有关保留和使用毕业论文（设计）的规定，学校有权保留和向有关部门或机构送交本论文（设计）的复印件和电子版，允许论文（设计）被查阅和借阅。学校可以将本毕业论文（设计）的全部或部分内容编入有关数据库，可以采用影印、缩印或其它复印手段保存和汇编本毕业论文（设计）。]
      [保密论文（设计）在解密后适用本声明。]
      v(19pt);grid(columns:(1fr,1fr),align:left,[论文（设计）作者签名：],[论文（设计）导师签名：])
      v(10pt);grid(columns:(1fr,1fr),align:left,[日期：　　　年　月　日],[日期：　　　年　月　日])
    })
  }
  let body=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let has-head=body.any(x=>x.func()==heading and x.depth==1)
  let header={grid(columns:(1fr,1fr),align:(left,right),
    paint([上海商学院#if g("cohort")!=""{[#g("cohort")届]}本科毕业论文],n:9pt,f:hei,l:13pt),
    paint(meta.title,n:9pt,f:hei,l:13pt));v(2pt);line(length:100%,stroke:.55pt)}
  let folio(n)=ce(n,n:9pt,l:14pt)
  let front-foot=none
  let front-sheet=(..sheet,header:none,footer:front-foot,header-ascent:8mm,footer-descent:10mm)
  let body-sheet=(..sheet,header:header,footer:context folio([- #counter(page).display("1") -]),header-ascent:8mm,footer-descent:10mm)
  let mark(..x)={
    let a=x.pos()
    a.map(str).join(".")
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=calc.min(it.level,4)
    let sz=(15pt,14pt,12pt,12pt).at(v - 1)
    let font=(hei,hei,hei,hei).at(v - 1)
    let weight=if v<=0{"bold"}else{"regular"}
    let num=context if it.numbering!=none{[#counter(heading).display(it.numbering) #h(.38em)]}
    let label=paint([#num#it.body],n:sz,f:font,w:weight,l:calc.max(20pt,sz + 2pt))
    block(width:100%,above:(12pt,8pt,6pt,6pt).at(v - 1),below:(8pt,6pt,6pt,6pt).at(v - 1),sticky:true,
      if v==1 and false{align(center,label)}else{label})
  }
  let abstract(en)={
    let sl=if en{"abstract-en"}else{"abstract"}
    if q(sl)!=[]{
      np()
      ce(if en{[ABSTRACT]}else{[摘要]},n:16pt,f:if en{latin-serif}else{hei},w:"bold",l:24pt)
      v(16pt)
      {set text(font:if en{latin-serif}else{face});q(sl)}
      let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
      if kw.len()>0{v(12pt);{set par(first-line-indent:0pt);[#text(if en{[Keywords: ]}else{[关键词：]},weight:"bold")#kw.join(if en{"; "}else{"；"})]}}

    }
  }
  let make-toc()=if has-head{
    np()
    ce([目　　录],n:15pt,w:"bold",f:hei,l:24pt)
    v(18pt)
    block({
      set text(font:face,size:12pt)
      set par(first-line-indent:0pt,leading:22pt - 10.5pt,spacing:22pt - 10.5pt)
      outline(title:none,depth:3,indent:2em)
    })
  }
  np()
  set page(..front-sheet)
  counter(page).update(1)
  make-toc()
  np();set page(..front-sheet,header:header,footer:context folio([- #counter(page).display("1") -]))
  abstract(false)

  np()
  set page(..body-sheet)

  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:10.5pt,font:face)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)
  show footnote.entry:set text(size:9pt,font:face)
  show table:t=>{
    set text(size:10.5pt)
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,inset:(x:3pt,y:4pt),stroke:none,
        table.header(table.hline(stroke:1pt),..hd.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  for c in body{
    if c.func()==heading and c.depth==1 and c.body in ([引言],[绪论],[结论]){
      labeled(heading(c.body,numbering:none),target:c.at("label",default:none))
    }else{c}
  }
  let chapter(c)={np();ce(c,n:15pt,f:hei,l:21pt);v(12pt)}
  let refs()=if q("bibliography") not in ([],none){
    chapter([参考文献])
    render-bib(slots.bibliography,size:10.5pt,leading:22pt - 10.5pt,entry-spacing:22pt - 10.5pt)
  }
  let acknowledgements()=if not blind and q("acknowledgements")!=[]{
    chapter([致  谢]);slots.acknowledgements
  }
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
      show math.equation.where(block:true):set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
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
  let appendix()=if q("appendix")not in (none,[],[ ]){pagebreak(weak:true);render-appendix(q("appendix"), bare:{chapter([附录])})}
  refs();appendix();acknowledgements()
  if not blind{leaf({
    v(169mm);align(center,image("school-back-emblem.jpg",width:63pt));v(7pt)
    align(center,image("school-wordmark.jpg",width:171pt));v(7pt)
    ce([SHANGHAI BUSINESS SCHOOL],n:15pt,f:latin-serif,l:21pt)
  })}

}
