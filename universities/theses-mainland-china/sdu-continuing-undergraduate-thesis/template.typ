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
  let sheet=(paper:"a4",margin:(left:30mm,right:30mm,top:25.4mm,bottom:25.4mm),header:none,footer:none,numbering:none)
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
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:22pt - 12pt,spacing:22pt - 12pt,justify:true)
  leaf({
    v(28pt);align(center,image("school-emblem.png",width:57.7mm));v(24pt)
    ce([高等学历继续教育本科毕业论文],n:26pt,f:fa,w:"bold",l:32pt)
    v(151pt)
    form-fields((([题　　目],meta.title),([姓　　名],[#names.join("、")    #if p("student_id")!=""{[学号：#p("student_id")]}]),
      ([年　　级],p("year")),([专　　业],g("major")),([学习中心],p("campus")),([指导教师],p("advisor")),([提交日期],p("date"))),
      w:98mm,gap:9pt)
    v(81pt);ce([山东大学继续教育学院],n:14pt,f:hei,w:"bold",l:20pt)
  })
  if not blind{leaf({
    v(30pt);ce([原创性声明及使用授权声明],n:16pt,f:hei,w:"bold",l:23pt);v(18pt)
    [本人郑重声明：]
    parbreak()
    [所呈交的毕业论文，是本人在指导教师的指导下，独立进行研究所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品或成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本声明的法律结果由本人承担。]
    parbreak()
    [本人完全了解国家、学校、学院关于学术不端行为处理的有关规定，如在论文写作、答辩过程中或以后发现本论文涉及学术不端，一切后果（包括终止当前批次论文写作、毕业论文成绩不及格、不能按时获得毕业证书、取消学位申请资格、开除学籍等）均由本人承担。]
    parbreak()
    [本人同意学校保留或向国家有关部门或机构送交论文的印刷件和电子版，允许论文被查阅和借阅；本人授权山东大学可以将本论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或其他复制手段保存和汇编本论文。]
    parbreak()
    [（保密论文在解密后应遵守此使用授权规定）];v(36pt)
    [论文作者签名：　　　　　　　　　　日　期：]
  })}
  let body=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let has-head=body.any(x=>x.func()==heading and x.depth==1)
  let header=block(width:100%,{ce([山东大学高等学历继续教育本科毕业论文],n:10.5pt,l:15pt);v(3pt);line(length:100%,stroke:1.25pt)})
  let folio(n)=ce(n,n:10.5pt,l:14pt)
  let front-foot=context folio(counter(page).display("I"))
  let front-sheet=(..sheet,header:header,footer:front-foot,header-ascent:8mm,footer-descent:10mm)
  let body-sheet=(..sheet,header:header,footer:context folio(counter(page).display("1")),header-ascent:8mm,footer-descent:10mm)
  let mark(..x)={
    let a=x.pos()
    if g("degree_track")=="理医经教" {if a.len()==1{[第#a.first()章]}else{a.map(str).join(".")}}else{numbering(("一、","（一）","1.","（1）").at(calc.min(a.len(),4)-1),a.last())}
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=calc.min(it.level,4)
    let sz=(16pt,14pt,12pt,12pt).at(v - 1)
    let font=(hei,hei,hei,hei).at(v - 1)
    let weight=if v<=4{"bold"}else{"regular"}
    let num=context if it.numbering!=none{[#counter(heading).display(it.numbering) #h(.38em)]}
    let label=paint([#num#it.body],n:sz,f:font,w:weight,l:calc.max(20pt,sz + 2pt))
    block(width:100%,above:(18pt,8pt,4pt,4pt).at(v - 1),below:(18pt,8pt,4pt,4pt).at(v - 1),sticky:true,
      if v==1 and true{align(center,label)}else{label})
  }
  let abstract(en)={
    let sl=if en{"abstract-en"}else{"abstract"}
    if q(sl)!=[]{
      np()
      heading([摘  要],numbering:none)
      v(16pt)
      {set text(font:if en{latin-serif}else{face});q(sl)}
      let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
      if kw.len()>0{v(12pt);{set par(first-line-indent:0pt);[#text(if en{[Keywords: ]}else{[关键词：]},weight:"bold")#kw.join(if en{"; "}else{"；"})]}}

    }
  }
  let make-toc()=if has-head{
    np()
    ce([目  录],n:16pt,w:"bold",f:hei,l:24pt)
    v(18pt)
    block({
      set text(font:face,size:12pt)
      set par(first-line-indent:0pt,leading:22pt - 12pt,spacing:22pt - 12pt)
      outline(title:none,depth:3,indent:2em)
    })
  }
  np()
  set page(..front-sheet)
  counter(page).update(1)
  abstract(false);make-toc()
  np()
  set page(..body-sheet)
  counter(page).update(1)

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
  for c in body{if g("degree_track")=="理医经教" and c.func()==heading and c.depth==1{np()};c}
  let chapter(c)={np();heading(c,numbering:none)}
  let refs()=if q("bibliography") not in ([],none){
    chapter([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:22pt - 12pt,entry-spacing:22pt - 12pt)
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
}
