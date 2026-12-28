#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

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
  let sheet=(paper:"a4",margin:(left:30mm,right:25mm,top:28mm,bottom:25mm),header:none,footer:none,numbering:none)
  let paint(c,n:12pt,f:face,w:"regular",l:18pt,i:0pt)={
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
  set par(first-line-indent:(amount:2em,all:true),leading:18pt - 12pt,spacing:18pt - 12pt,justify:true)
  leaf({
    v(78pt);align(center,image("school-emblem.png",width:90mm));v(49pt)
    ce(if g("document_type")=="毕业设计"{[继续教育毕业设计]}else{[继续教育毕业论文]},n:29pt,f:hei,w:"bold",l:35pt)
    v(41pt)
    form-fields((([题　　目],meta.title),([英文题目],g("title_en"))),w:115mm,gap:23pt)
    v(33pt)
    form-fields((([学生姓名：],[#names.join("、") #h(8pt) #if g("degree_name")!=""{[申请学位门类：#g("degree_name")]}]),
      ([学　　号：],p("student_id")),([专　　业：],g("major")),([学　　院：],g("department")),
      ([指导教师：],[#p("advisor") #h(8pt) #if p("advisor_rank")!=""{[职称：#p("advisor_rank")]}])),w:88mm,gap:8pt)
    v(42pt);ce(p("date"),n:15pt,f:kai,l:20pt)
  })
  if not blind{leaf({
    v(38pt);ce([作 者 声 明],n:18pt,f:hei,w:"bold",l:25pt);v(32pt)
    [本人以信誉郑重声明：所呈交的毕业论文（设计），是本人在指导教师指导下由本人独立撰写完成的，没有剽窃、抄袭、造假等违反道德、学术规范和其他侵权行为。文中引用他人的文献、数据、图件、资料均已明确标注出，不包含他人成果及为获得东华理工大学或其他教育机构的证书而使用过的材料。对本毕业论文（设计）的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本毕业论文（设计）引起的法律结果完全由本人承担。]
    parbreak();[本毕业论文（设计）成果归东华理工大学所有。]
    parbreak();[特此声明。];v(26pt)
    align(center,[毕业论文（设计）作者（签字）：　　　　　　 \ 签字日期：　　　年　　月　　日])
    v(30pt)
    [本人声明：该毕业论文（设计）是本人指导学生完成的研究成果，已经审阅过论文的全部内容，并能够保证题目、关键词、摘要部分中英文内容的一致性和准确性。]
    v(29pt);align(center,[毕业论文（设计）指导教师签名：　　　　　　 \ 年　　月　　日])
  })}
  let body=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let has-head=body.any(x=>x.func()==heading and x.depth==1)
  let header=context {
    let here-page=here().page()
    let zh-default=if g("degree_track")=="理工科"{[绪论]}else{[引言]}
    let tags=query(<thesis-head-tag>).filter(x=>x.location().page()<=here-page)
    let name=if tags.len()>0{tags.last().value}else{zh-default}
    block(width:100%,{
      grid(columns:(auto,1fr),column-gutter:12pt,align:(left,right),
        paint(if g("document_type")=="毕业设计"{[东华理工大学毕业设计]}else{[东华理工大学毕业论文]},n:10.5pt,l:15pt),
        paint(name,n:10.5pt,l:15pt))
      v(2pt)
      line(length:100%,stroke:.55pt)
    })
  }
  let folio(n)=ce(n,n:9pt,l:14pt)
  let front-foot=none
  let front-sheet=(..sheet,header:header,footer:front-foot,header-ascent:8mm,footer-descent:10mm)
  let body-sheet=(..sheet,header:header,footer:context {line(length:100%,stroke:.45pt);v(2pt);folio(counter(page).display("1"))},header-ascent:8mm,footer-descent:10mm)
  let mark(..x)={
    let a=x.pos()
    if g("degree_track")=="理工科"{if a.len()==1{[ #a.first().]}else{a.map(str).join(".")}}else{numbering(("一、","（一）","1.","（1）").at(calc.min(a.len(),4)-1),a.last())}
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=calc.min(it.level,4)
    let sz=(15pt,14pt,12pt,12pt).at(v - 1)
    let font=(hei,hei,hei,hei).at(v - 1)
    let weight=if v<=4{"bold"}else{"regular"}
    let num=context if it.numbering!=none{[#counter(heading).display(it.numbering) #h(.38em)]}
    let label=paint([#num#it.body],n:sz,f:font,w:weight,l:calc.max(20pt,sz + 2pt))
    block(width:100%,above:(12pt,8pt,8pt,7pt).at(v - 1),below:(10pt,5pt,5pt,5pt).at(v - 1),sticky:true,
      if v==1 and false{align(center,label)}else{label})
  }
  let abstract(en)={
    let sl=if en{"abstract-en"}else{"abstract"}
    if q(sl)!=[]{
      np()
      [#metadata(if en{[ABSTRACT]}else{[摘要]}) <thesis-head-tag>]
      ce(if en{[ABSTRACT]}else{[摘  要]},n:18pt,f:if en{latin-serif}else{hei},w:"bold",l:24pt)
      v(18pt)
      {set text(font:if en{latin-serif}else{face});q(sl)}
      let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
      if kw.len()>0{v(14pt);{set par(first-line-indent:0pt);[#text(if en{[Key words: ]}else{[关键词：]},weight:"bold")#kw.join(if en{"; "}else{"；"})]}}

    }
  }
  let make-toc()=if has-head{
    np()
    ce([#metadata([目录]) <thesis-head-tag>目  录],n:18pt,w:"bold",f:hei,l:24pt)
    v(18pt)
    block({
      set text(font:face,size:12pt)
      set par(first-line-indent:0pt,leading:18pt - 12pt,spacing:18pt - 12pt)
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
      np()
      let intro=c.body in ([绪论],[引言])
      let unnumbered=intro or c.body in ([结论],[结语])
      let name=if intro{if g("degree_track")=="理工科"{[绪论]}else{[引言]}}else{c.body}
      [#metadata(name) <thesis-head-tag>]
      if unnumbered{labelled-heading(c,heading(name,numbering:none));if intro{counter(heading).update(0)}}
      else{ch+=1;c}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }else{
      let no=ch
      let fnum(n)=if no==0{str(n)}else{[#(no)-#n]}
      show figure.where(kind:image):set figure(numbering:fnum)
      show figure.where(kind:table):set figure(numbering:fnum)
      show math.equation.where(block:true):set math.equation(numbering:n=>[（#fnum(n)）])
      c
    }
  }
  let chapter(c)={np();[#metadata(c) <thesis-head-tag>];heading(c,numbering:none)}
  let refs()=if q("bibliography") not in ([],none){
    chapter([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:18pt - 12pt,entry-spacing:18pt - 12pt)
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
  acknowledgements();refs();appendix()
}
