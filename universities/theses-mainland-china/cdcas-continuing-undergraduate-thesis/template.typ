#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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
  let sheet=(paper:"a4",margin:(left:30mm,right:25mm,top:25.4mm,bottom:25.4mm),header:none,footer:none,numbering:none)
  let paint(c,n:12pt,f:face,w:"regular",l:20pt,i:0pt)={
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
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:20pt - 12pt,spacing:20pt - 12pt,justify:true)
  page(..sheet,header:block(width:100%,{ce([高等学历继续教育专升本毕业论文],n:10.5pt,l:15pt);v(3pt);line(length:100%,stroke:1.3pt)}),header-ascent:8mm,{
    v(19pt);align(center,image("school-emblem.png",width:95mm))
    v(43pt);ce([本科毕业论文（高等学历继续教育）],n:22pt,f:kai,w:"bold",l:28pt)
    v(34pt);ce(meta.title,n:22pt,f:hei,w:"bold",l:26pt)
    if g("subtitle")!=""{ce([——#g("subtitle")],n:18pt,f:hei,w:"bold",l:22pt)}
    v(34pt)
    form-fields((([学　　院：],[继续教育学院]),([专　　业：],g("major")),([学　　号：],p("student_id")),
      ([姓　　名：],names.join("、")),([指导教师：],p("advisor"))),w:100mm,gap:37pt)
    v(33pt);ce(p("date"),n:15pt,f:kai,l:20pt)
  })
  if not blind{
    page(..sheet,header:block(width:100%,{ce([高等学历继续教育专升本毕业论文],n:10.5pt,l:15pt);v(3pt);line(length:100%,stroke:1.3pt)}),header-ascent:8mm,{
      v(38pt);ce([成都文理学院本科毕业论文（设计）独创性声明],n:16pt,f:hei,w:"bold",l:24pt);v(30pt)
      [本人郑重声明：所呈交的毕业设计（论文），是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      parbreak()
      [本人承诺：已提交的毕业论文（设计）电子版与纸质版内容一致。如因不一致而引起学术声誉损失由本人自负。]
      v(55pt);[作者签名：];v(24pt);[日　期：　　　年　　月　　日]
    })
    page(..sheet,header:block(width:100%,{ce([高等学历继续教育专升本毕业论文],n:10.5pt,l:15pt);v(3pt);line(length:100%,stroke:1.3pt)}),header-ascent:8mm,{
      v(40pt);ce([成都文理学院],n:16pt,f:hei,w:"bold",l:24pt)
      v(12pt);ce([本科毕业设计（论文）版权使用授权书],n:16pt,f:hei,w:"bold",l:24pt);v(30pt)
      [本人同意所撰写的毕业论文（设计）的使用授权遵照学校的管理规定：学校作为申请学位的条件之一，已获学位的毕业论文（设计）著作权拥有者须授权成都文理学院拥有毕业论文（设计）的使用权，可以将毕业论文（设计）的全部或部分内容编入有关数据库供检索，可以存放图书馆、资料室等场所或在有关网络上供阅读、浏览，可以采用影印、缩印、扫描或其他复制手段保存。]
      parbreak();[（保密毕业论文（设计）在解密后适用本授权书）]
      v(65pt);[作者签名：　　　　　　　　　指导教师签名：];v(18pt)
      [签字日期：　　年　　月　　日　　签字日期：　　年　　月　　日]
    })
  }
  let body=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let has-head=body.any(x=>x.func()==heading and x.depth==1)
  let header=block(width:100%,{ce([高等学历继续教育专升本毕业论文],n:10.5pt,l:15pt);v(3pt);line(length:100%,stroke:1.3pt)})
  let folio(n)=ce(n,n:10.5pt,l:14pt)
  let front-foot=none
  let front-sheet=(..sheet,header:header,footer:front-foot,header-ascent:8mm,footer-descent:10mm)
  let body-sheet=(..sheet,header:header,footer:context folio(counter(page).display("1")),header-ascent:8mm,footer-descent:10mm)
  let mark(..x)={
    let a=x.pos()
    a.map(str).join(".")
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=calc.min(it.level,4)
    let sz=(15pt,14pt,12pt,12pt).at(v - 1)
    let font=(hei,hei,hei,hei).at(v - 1)
    let weight=if v<=4{"bold"}else{"regular"}
    let num=context if it.numbering!=none{[#counter(heading).display(it.numbering) #h(.38em)]}
    let label=paint([#num#it.body],n:sz,f:font,w:weight,l:calc.max(20pt,sz + 2pt))
    block(width:100%,above:(24pt,12pt,12pt,8pt).at(v - 1),below:(18pt,6pt,6pt,6pt).at(v - 1),sticky:true,
      if v==1 and false{align(center,label)}else{label})
  }
  let abstract(en)={
    let sl=if en{"abstract-en"}else{"abstract"}
    if q(sl)!=[]{
      np()
      ce(if en{if g("title_en")!=""{g("title_en")}else{g("language_title_en")}}else{meta.title},n:18pt,f:if en{latin-serif}else{hei},w:"bold",l:22pt)
      if not blind{v(17pt);ce([学生：#names.join("、")],n:12pt,l:20pt);if p("advisor")!=""{ce([指导教师：#p("advisor")],n:12pt,l:20pt)}}
      v(20pt)
      block({
        set text(font:if en{latin-serif}else{face})
        set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
        [#text(if en{[Abstract: ]}else{[摘  要：]},weight:"bold")#q(sl)]
      })
      let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
      if kw.len()>0{v(12pt);{set par(first-line-indent:0pt);[#text(if en{[Keywords: ]}else{[关键词：]},weight:"bold")#kw.join(if en{"; "}else{"；"})]}}

    }
  }
  let make-toc()=if has-head{
    np()
    ce([目  录],n:14pt,w:"bold",f:hei,l:24pt)
    v(18pt)
    block({
      set text(font:face,size:12pt)
      set par(first-line-indent:0pt,leading:20pt - 12pt,spacing:20pt - 12pt)
      outline(title:none,depth:3,indent:2em)
    })
  }
  np()
  set page(..front-sheet)
  counter(page).update(1)
  abstract(false);abstract(true);make-toc()
  np()
  set page(..body-sheet)
  counter(page).update(1)

  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:10.5pt,font:hei)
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
  let ch=0
  for c in body{
    if c.func()==heading and c.depth==1{
      np();ch+=1
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      c
    }else{
      let no=calc.max(ch,1)
      show figure.where(kind:image):set figure(numbering:n=>[#no.#n])
      show figure.where(kind:table):set figure(numbering:n=>[#no.#n])
      show math.equation.where(block:true):set math.equation(numbering:n=>[（#no.#n）])
      c
    }
  }
  let chapter(c)={np();heading(c,numbering:none)}
  let refs()=if q("bibliography") not in ([],none){
    chapter([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:20pt - 12pt,entry-spacing:20pt - 12pt)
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
  refs();acknowledgements();appendix()
}
