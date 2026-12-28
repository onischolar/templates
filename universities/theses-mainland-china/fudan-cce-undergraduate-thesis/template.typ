#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(x=>x.name)}else {()}
  let all=names.join("、")
  let data(k)=slots.at(k,default:none)
  let m(k)=meta.at(k,default:none)
  let p(k)=if named and m(k)!=none {m(k)}else {""}
  let has(x)=x not in (none,"",[],[ ])
  let br()=pagebreak(weak:true)
  let sg=latin-serif+zh-serif
  let he=zh-strong
  let kai=zh-kai
  let f(s,x,font:sg,bold:false)=text(font:font,size:s,top-edge:s,bottom-edge:0pt,weight:if bold {"bold"}else {"regular"},x)
  let mid(s,x,font:sg,bold:false)=align(center,f(s,x,font:font,bold:bold))
  let paper=(left:25mm,right:25mm,top:25mm,bottom:25mm)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:paper,header:none,footer:none)
  set text(font:sg,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:4pt,spacing:4pt,justify:true)
  let ab=data("abstract")
  let en=data("abstract-en")
  let full=has(ab) or has(en)
  let a-mark=<fudan-body>
  if named {
    set page(margin:(top:51.95pt,bottom:45pt,left:70pt,right:70pt))
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(center,image("fudan-emblem.png",width:89.85pt,alt:"复旦大学校徽"))
    v(52pt)
    mid(26pt,[复旦大学终身教育学院夜大学本科],font:kai)
    v(48pt)
    mid(60pt,[毕#h(63pt)业#h(63pt)论#h(63pt)文],font:kai)
    let val(x,s:19pt)=block(width:100%,above:0pt,below:0pt,stroke:(bottom:.65pt),inset:(bottom:2pt),
      if has(x) {mid(s,x,font:kai)}else {block(height:s)})
    let labels=(([题　　目],meta.title),([专业年级],p("program_grade")),([学　　号],p("student_id")),([作　　者],all),([指导教师],p("supervisor")))
    let entries=labels.enumerate().map(((i,q))=>{
      let item=if i==0 {stack(spacing:26.8pt,val(q.last()),val(""))}else {val(q.last())}
      (f(22pt,q.first(),font:kai),item)
    }).flatten()
    let fields=pad(left:10pt,right:14pt,grid(columns:(113pt,1fr),row-gutter:24.8pt,align:(left+top,center+top),..entries,
      f(22pt,[完成日期],font:kai),f(22pt,if has(p("submission_date")) {p("submission_date")}else {[二〇　　年　　月　　日]},font:kai)))
    context {
      let extra=calc.max(0pt,measure(block(width:455.3pt,fields)).height - 320pt)
      v(calc.max(22pt,70.25pt - extra))
      fields
    }
    if full {
      br()
      align(center,image("fudan-declaration.png",width:451.9pt,alt:"复旦大学夜大学本科论文撰写人承诺（本人阅读后在原空格手签）"))
      v(8pt)
      pad(left:10pt,f(16pt,[学生联系电话：#p("telephone")],font:kai))
      pad(left:31pt,f(16pt,[E - mail：#p("email")],font:kai))
    }
    br()
  }
  if full {
    v(8pt)
    mid(22pt,meta.title,font:he,bold:true)
    if named and all!="" {v(21pt);mid(14pt,all,font:kai,bold:true);v(21pt)}
    let abstract(body,words,tag,key,english:false)=if has(body) {
      let kw=m(words)
      {
        set text(font:latin-serif,lang:"en") if english
        set par(first-line-indent:0pt)
        par(h(24pt)+f(12pt,tag,font:if english {latin-serif}else {he},bold:true)+body)
        if has(kw) {par(h(24pt)+f(12pt,key,font:if english {latin-serif}else {he},bold:true)+kw.replace(regex("[,;，；] *"),if english {"; "}else {"；"}))}
      }
    }
    abstract(ab,"keywords",[摘要：],[关键词：])
    abstract(en,"keywords_en",[Abstract: ],[Keywords: ],english:true)
    br()
  }
  let ar(..xs)={
    let a=xs.pos()
    if a.len()==4 {numbering("A",a.last())}
    else if a.len()>=5 {numbering("a",a.last())}
    else {a.map(str).join(".")}
  }
  set heading(numbering:ar)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:it=>{
    let d=it.depth
    let sz=(16pt,14pt,12pt).at(calc.min(3,d)-1)
    block(above:if d==5 {4pt}else {8pt},below:if d>=4 {4pt}else {8pt},sticky:true,context {
      let pr=if it.numbering==none {[]}else {[#numbering(it.numbering,..counter(heading).get())#h(.7em)]}
      let cap=f(sz,pr+it.body,font:if d<=3 {he}else {kai},bold:d==4)
      if d>=3 {pad(left:24pt,cap)}else {cap}
    })
  }
  if full {
    context if query(heading.where(outlined:true)).len()>0 {
      v(8pt);mid(16pt,[目录],font:he);v(8pt)
      show outline.entry:z=>context {
        let it=z.element;let at=it.location()
        let b=query(a-mark).first().location().page()
        let n=if it.numbering==none {[]}else {[#numbering(it.numbering,..counter(heading).at(at))#h(.7em)]}
        block(width:100%,above:0pt,below:4pt,link(at,[#h((it.depth - 1)*24pt)#n#it.body#box(width:1fr,repeat([.],gap:.45pt))#str(at.page() - b + 1)]))
      }
      outline(title:none,depth:3)
      br()
    }
  }
  set page(footer-descent:34%,footer:context{
    let a=query(a-mark).first().location().page()
    let n=here().page() - a + 1
    if n>0 {mid(10.5pt,str(n))}
  })
  [#metadata(none)#a-mark]
  show footnote.entry:set text(font:sg,size:7.5pt,top-edge:7.5pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set align(center)
  show figure.caption:set text(font:he,size:9pt,top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  set figure.caption(separator:h(.45em))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  if has(data("body")) {data("body")}
  let bib=data("bib_entries")
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    heading(numbering:none,[参考文献])
    {
      set text(size:10.5pt,top-edge:10.5pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      {render-bib(slots.at("bib_manual",default:none),leading:4pt,entry-spacing:4pt);if bib!=none and bib.len()>0{oni-bib-default(entries:bib)}}
    }
  }
  let app=data("appendix")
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
  if has(app){render-appendix(app)}
  let ack=data("acknowledgements")
  if named and has(ack) {heading(numbering:none,[致谢]);ack}
  if named and full {
    br()
    set page(margin:(top:52pt,bottom:40pt,left:69pt,right:69pt),header:none,footer:none)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    mid(22pt,[毕 业 论 文 评 分 记 录],font:he,bold:true)
    v(12pt)
    let cell-center(x)=table.cell(align:center+horizon,x)
    let label-row(h,x)=cell-center(grid(columns:(0pt,1fr),align:center+horizon,block(height:h),x))
    let textrow(n,body)=table.cell(colspan:n,align:left+top,inset:5pt,body)
    let report(title)=table.cell(colspan:2,inset:5pt,block(width:100%,height:276pt,breakable:false,[
      #f(14pt,title)
      #v(1fr)
      签名：
      #align(right,[年　　月　　日])
    ]))
    table(columns:(68pt,158pt,66pt,1fr),rows:(auto,auto,auto,94pt,auto,34pt,27pt),stroke:.65pt,
      label-row(24pt,[姓　名]),cell-center(all),cell-center([学　号]),cell-center(p("student_id")),
      label-row(24pt,[指导老师]),cell-center(p("supervisor")),cell-center([年级专业]),cell-center(p("program_grade")),
      label-row(28pt,[论文题目]),table.cell(colspan:3,align:center+horizon,meta.title),
      textrow(4,block(width:100%,height:83pt,breakable:false,[
        指导教师对论文学术规范的审查意见： \
        #v(5pt)
        #h(14pt)#f(10pt,[□本人经过尽职审查，未发现毕业论文有学术不端行为。]) \
        #v(4pt)
        #h(14pt)#f(10pt,[□本人经过尽职审查，发现毕业论文有如下学术不端行为：])
        #v(1fr)
        #grid(columns:(1fr,auto),[指导教师签名：],[日期：　年　月　日])
      ])),
      report([指导教师评语：]),report([答辩委员会（小组）或教研室意见：]),
      cell-center([评　分  (百分制)]),table.cell(colspan:3,[]),
      textrow(4,[备注：]))
    v(8pt)
    f(15pt,[说 明],font:he)
    [1. 毕业论文应严格符合写作规范，符合对论文篇幅、结构（如目录、中英文摘要、关键词、引言、正文、注释、参考文献、后记或致谢等）、书写格式、排版和印刷的要求。]
    [2. 毕业论文一律使用 A4 纸打印，并装订成册，按时递交。]
  }
}
