#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k)=meta.at(k,default:none)
  let g(k)=if m(k)==none{""}else{m(k)}
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in ([],none)
  let blind=m("is_blind")==true
  let author=if blind{""}else if g("student_name")!=""{g("student_name")}else{g("author")}
  let song=(..latin-serif,..zh-serif)
  let no(c)={set par(first-line-indent:0pt,justify:false);c}
  let mid(c)=align(center,no(c))
  let tx(n,f,c,b:false)=text(size:n,font:f,weight:if b{"bold"}else{"regular"},c)
  let blk(n,c)=tx(n,zh-sans,c,b:true)
  let br()=pagebreak(weak:true)
  let base=11.4pt
  let main=<xlgy-body>
  let ch=counter(heading)
  let chap()=calc.max(1,ch.get().at(0,default:1))
  let obj(n)={numbering("1.1",chap(),n)}
  let formula(n)={numbering("(1.1)",chap(),n)}
  let ready(l)={let k=query(main).at(0,default:none); k!=none and l.page()>=k.location().page()}
  let hcount(..rr)={
    let a=rr.pos()
    numbering(if a.len()==1{"1."}else{"1.1"},..a)
  }
  let row(label,value)=([#label：],block(width:100%,inset:(bottom:2pt),stroke:(bottom:.8pt),align(center,value)))
  let sign=box(width:54pt,stroke:(bottom:.55pt))
  let yr=box(width:30pt,stroke:(bottom:.55pt))
  let md=box(width:19pt,stroke:(bottom:.55pt))
  let ticks=for (i,x) in ("产品","工艺","方案").enumerate(){
    if i>0{[、]}
    [#(x+"设计说明书")#if x==g("design_kind"){[☑]}else{[□]}]
  }
  set document(title:g("title"),author:if author==""{()}else{(author,)})
  set page(paper:"a4",margin:(top:20mm,bottom:20mm,left:30mm,right:20mm),header:none,footer:none)
  set text(font:song,size:12pt,lang:"zh",top-edge:.91em,bottom-edge:-.09em)
  set par(first-line-indent:(amount:24pt,all:true),leading:base,spacing:base,justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page[
      #set par(first-line-indent:0pt,justify:false,leading:10pt,spacing:10pt)
      #v(62pt)
      #mid(blk(36pt,[湖南理工职业技术学院]))
      #v(20pt)
      #mid(blk(36pt,[毕业设计说明书]))
      #v(40pt)
      #mid(blk(16pt,[（#ticks）]))
      #v(69pt)
      #pad(left:72pt,right:17pt,tx(18pt,song,grid(columns:(auto,1fr),column-gutter:10pt,
        row-gutter:14pt,align:(left+horizon,left+horizon),..(
        ("题　　目",g("title")),("年纪专业",g("grade_major")),("学生姓名",author),
        ("指导教师",g("supervisor")),("企业教师",g("enterprise_supervisor"))
        ).map(((k,x))=>row(k,[#x])).flatten())))
      #v(1fr)
       #pad(left:75pt,mid(tx(16pt,zh-sans,if g("completion_date")==""{[年　　 月　　 日]}else{[#g("completion_date")]})))
      #v(100pt)
    ]
    page[
      #set text(size:14pt)
      #set par(leading:19.4pt,spacing:19.4pt,first-line-indent:(amount:28pt,all:true))
      #v(55pt)
      #mid(tx(18pt,song,[毕业设计真实性承诺及指导老师声明],b:true))
      #v(8pt)
      #mid(tx(14pt,song,[学生毕业设计真实性承诺书],b:true))
      #v(8pt)
      本人郑重承诺：所提交的毕业设计是本人在老师的指导下，独立进行研究所取得的成果，内容真实可靠，不存在抄袭、造假等学术不端行为。除文中已经注明引用的内容外，本设计不含其他个人或者集体已经发表或者撰写过的研究成果。对本文的研究做出重要贡献的个人和集体，均已在文中明确注明。如果发现设计中存在抄袭、造假等学术不端行为，本人愿承担相应的法律责任和后果。

      #v(29pt)
      #pad(left:28pt,no([学生（签名）#sign　　#yr 年#md 月#md 日]))
      #v(33pt)
      #mid(tx(18pt,song,[指导老师关于学生毕业设计真实性审核声明],b:true))
      #v(34pt)
      本人郑重声明：已经对该生的毕业设计所涉及内容进行严格审查，确定文中所涉及的成果均由该生在本人的指导下取得，对他人论文及成果的引用已经明确注明，不存在抄袭、造假等学术不端行为。

      #v(29pt)
      #pad(left:56pt,no([指导老师（签名）#sign　　#yr 年#md 月#md 日]))
    ]
  }
  if has("abstract") or has("abstract-en"){
    mid(blk(16pt,[#g("title")]))
    v(12pt)
    if has("abstract"){
      mid(blk(16pt,[摘　　要]))
      v(10pt)
      s("abstract")
      if g("keywords")!=""{no([#blk(12pt,[关键词])　#g("keywords").replace(regex("[,，；;] *"),"　")])}
    }
    if has("abstract-en"){
      v(12pt)
      if g("title_en")!=""{mid(tx(14pt,latin-serif,[#g("title_en")],b:true))}
      mid(tx(16pt,latin-serif,[Abstract],b:true))
      v(10pt)
      tx(12pt,latin-serif,s("abstract-en"))
      if g("keywords_en")!=""{no(tx(12pt,latin-serif,[#text(weight:"bold")[Keywords:] #g("keywords_en")]))}
    }
    br()
  }
  mid(blk(16pt,[目　　录]))
  v(14pt)
  show outline.entry:it=>context{
    let l=it.element.location()
    let key=query(<xlgy-chapter-target>).find(x=>x.value==l)
    let target=if key==none{l}else{key.location()}
    let p=counter(page).at(target).first()
    no(tx(12pt,song,[#link(target,it.indented(it.prefix(),it.element.body+h(.4em)+box(width:1fr,repeat[·])+h(.4em)+str(p)))]))
  }
  outline(title:none,depth:3,indent:1em)
  br()
  set page(
    header:context{if ready(here()){mid(tx(10.5pt,song,[湖南理工技术学院毕业设计]))}},
    footer:context{if ready(here()){mid(tx(9pt,song,str(counter(page).get().first())))}}
  )
  [#metadata(none)#main]
  counter(page).update(1)
  set heading(numbering:hcount,supplement:none)
  show heading:it=>{
    if it.numbering!=none and it.level==1{
      br()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    context{
      if it.numbering!=none and it.level==1{[#metadata(it.location())<xlgy-chapter-target>]}
      let pre=if it.numbering==none{[]}else{numbering(it.numbering,..ch.at(it.location()))+h(.45em)}
      let fmt=if it.numbering==none{mid(blk(14pt,it.body))}else if it.level==1{blk(15pt,pre+it.body)}else if it.level==2{blk(14pt,pre+it.body)}else{tx(14pt,zh-kai,pre+it.body)}
      block(width:100%,sticky:true,above:23.4pt,below:if it.level==1{23.4pt}else{base},no(fmt))
    }
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:obj)
  show figure.where(kind:table):set figure(supplement:[表],numbering:obj)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-sans,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure:set block(above:23.4pt,below:23.4pt)
  show figure.where(kind:table):set text(size:10.5pt)
  set math.equation(numbering:formula,number-align:right)
  let tail(c)=heading(numbering:none,outlined:true,c)
  s("body")
  if has("bibliography"){
    br()
    tail([参考文献])
    no(render-bib(s("bibliography"),size:10.5pt,leading:base,entry-spacing:base))
  }
  if has("acknowledgements") and not blind{
    br()
    tail([致谢])
    s("acknowledgements")
  }
  if has("appendix"){
    br()
    tail([附录])
    {set heading(outlined:false,numbering:none);s("appendix")}
  }
}
