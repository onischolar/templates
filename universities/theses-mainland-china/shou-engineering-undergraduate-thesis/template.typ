#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind {()} else {meta.authors.map(a=>a.name)}
  let g(k,default:"")=meta.at(k,default:default)
  let person(k)=if blind {""}else{g(k)}
  let part(k)=slots.at(k,default:[])
  let ser=zh-serif+latin-serif
  let sans=zh-sans+latin-sans
  let sheet=(paper:"a4",margin:(top:20mm,bottom:25mm,left:30mm,right:20mm),numbering:none)
  let skip()=pagebreak(weak:true)
  let folio(style)=context align(center,text(font:ser,size:9pt,counter(page).display(style)))
  let header=align(center,block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),
    align(center,text(font:ser,size:9pt)[上海海洋大学本科毕业论文（设计）])))
  set document(title:meta.title,author:names)
  set text(font:ser,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:18.5pt,spacing:18.5pt,justify:true,first-line-indent:(amount:21pt,all:true))
  page(..sheet,header:none,footer:none,{
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
    v(20.15pt)
    align(center,image("wordmark.jpeg",width:338.85pt,alt:"上海海洋大学"))
    v(43pt)
    align(center,text(font:sans,size:26pt,weight:"bold")[毕业论文（设计）])
    v(23pt)
    align(center,text(font:sans,size:14pt,weight:"bold")[（#g("cohort",default:"2027") 届本科）])
    v(42pt)
    for (label,title) in (([中文题目：],meta.title),([外文题目：],g("title_en"))) {
      block(width:100%,above:0pt,below:0pt,{
        text(font:sans,size:16pt,weight:"bold",label)
        v(13pt)
        block(width:100%,inset:(bottom:3pt),stroke:(bottom:.7pt),text(size:16pt,if title=="" {[#h(1em)]}else{title}))
      })
      v(19pt)
    }
    for (label,value) in (
      ([学 院：],[工程学院]),([专 业：],g("major")),([班 级：],person("student_class")),
      ([姓 名：],names.join("　")),([学 号：],person("student_id")),([指导教师：],person("advisor")),
    ) {
      block(above:0pt,below:0pt,text(font:sans,size:16pt,weight:"bold")[#label#value])
      v(15pt)
    }
    v(8pt)
    align(center,text(font:sans,size:15pt,weight:"bold",if person("date")=="" {[　年　月]}else{person("date")}))
  })
  if not blind {
    page(..sheet,header:none,footer:none,{
      set text(size:14pt)
      set par(leading:8.4pt,spacing:8.4pt,first-line-indent:(amount:28pt,all:true))
      let st(t)={
        align(center,image("declaration-mark.jpeg",width:140.85pt,alt:"上海海洋大学"))
        v(14pt)
        align(center,text(font:sans,size:15pt,weight:"bold",t))
        v(15pt)
      }
      v(28pt)
      st([本科毕业论文（设计）原创性声明])
      [本人郑重申明：所呈交的毕业论文（设计）是在指导教师的指导下独立进行研究所取得的成果。]
      parbreak()
      [除文中已经明确注明和引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品及成果的内容。论文为本人亲自撰写，我对所写的内容负责，并完全意识到本声明的法律结果由本人承担。]
      v(21pt)
      [学位论文作者签名：　　　　　日期：　　年　　月　　日]
      v(33pt)
      st([本科毕业论文（设计）版权使用授权声明])
      [本人完全了解学校有关保留、使用毕业论文（设计）的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅或借阅。]
      parbreak()
      [本人授权上海海洋大学可以将本毕业论文（设计）的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本毕业论文（设计）。]
      v(21pt)
      [学位论文作者签名：　　　　　指导教师签名：]
      parbreak()
      [日期：　　年　　月　　日　　 日期：　　年　　月　　日]
    })
  }
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  if nodes(slots.body).any(c=>c.func()==heading) or part("abstract")!=[] or part("abstract-en")!=[] {
    set page(..sheet,header:none,footer:folio("I"),footer-descent:23%)
    counter(page).update(1)
    align(center,text(font:sans,size:16pt)[目　　录])
    v(16pt)
    show outline.entry:set text(font:ser,size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:7pt,spacing:18.5pt)
    show outline.entry:it=>link(it.element.location(),[#h((it.level - 1)*12pt)#it.prefix() #it.body() #h(1fr) #it.page()])
    outline(title:none,depth:3,indent:12pt)
    skip()
  }
  set page(..sheet,header-ascent:6%,header:header,footer-descent:16%,
    footer:context align(center,text(font:ser,size:9pt)[第 #counter(page).display("1") 页 共 #counter(page).final().first() 页]))
  counter(page).update(1)
  let number(..a)={
    let n=a.pos()
    if n.len()==5{numbering("A",n.last())}else if n.len()>=6{numbering("a",n.last())}else{numbering("1.1",..n)}
  }
  set heading(numbering:number)
  show heading:it=>{
    let n=context if it.numbering!=none { [#counter(heading).display(it.numbering)#h(.5em)] }
    if it.level==1 and it.numbering!=none {
      skip()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    block(width:100%,sticky:true,above:6.2pt,below:6.2pt,
      text(font:sans,size:(14pt,12pt,10.5pt).at(calc.min(2,it.level - 1)),weight:if it.level==1 {"bold"}else{"regular"})[#n#it.body])
  }
  let caption-number(n)=[#calc.max(1,counter(heading).get().at(0,default:0))-#n]
  show figure.where(kind:image):set figure(supplement:[图],numbering:caption-number)
  show figure.where(kind:table):set figure(supplement:[表],numbering:caption-number)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:sans,size:10.5pt)
  show figure.caption:set par(leading:18.5pt,spacing:18.5pt,first-line-indent:0pt)
  show figure.caption:set align(center)
  show table:set text(size:9pt)
  set math.equation(numbering:n=>[(#calc.max(1,counter(heading).get().at(0,default:0))-#n)])
  for (is-en,k,cap,title,kw) in (
    (false,"abstract",[摘要],meta.title,meta.keywords_list),
    (true,"abstract-en",[Abstract],g("title_en"),meta.keywords_en_list),
  ) {
    if part(k)!=[] {
      show heading.where(numbering:none):it=>block(height:0pt,width:100%,above:0pt,below:0pt)
      heading(cap,numbering:none)
      v(16pt)
      align(center,par(justify: false, first-line-indent: 0pt, text(font:sans,size:16pt,weight:"bold",if title=="" {meta.title} else {title})))
      v(18pt)
      {
        set text(font:if is-en {latin-serif+zh-serif} else {ser},size:9pt)
        set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt)
        text(font:if is-en {latin-serif} else {sans},size:10.5pt,weight:"bold",if is-en {[Abstract: ]}else{[摘要：]})
        part(k)
        if kw.len()>0 {
          parbreak()
          text(font:if is-en {latin-serif} else {sans},size:10.5pt,weight:"bold",if is-en {[Key words: ]}else{[关键词：]})
          kw.join(if is-en {"; "}else{"；"})
        }
      }
      skip()
    }
  }
  slots.body
  if slots.bibliography not in (none,[]) {
    skip()
    show heading.where(numbering:none):it=>block(sticky:true,width:100%,text(font:sans,size:10.5pt,weight:"bold",it.body))
    heading([参考文献],numbering:none)
    set text(size:9pt)
    {set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt);slots.at("bib_manual", default: none)};oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5.3pt,entry-spacing:5.3pt)
  }
  if not blind and part("acknowledgements")!=[] {
    skip()
    heading([致谢],numbering:none)
    text(size:9pt,part("acknowledgements"))
  }
  if part("appendix")!=[] {
    skip()
    heading([附录],numbering:none)
    set heading(numbering:(..a)=>{
      let ns=a.pos()
      if ns.len()==1 {[附录 #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
    })
    show heading.where(level:1):it=>block(sticky:true,{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context text(font:sans,size:12pt,weight:"bold")[#counter(heading).display(it.numbering) #it.body]
    })
    let appendix-number(n)=[#numbering("A",calc.max(1,counter(heading).get().first()))-#n]
    show figure.where(kind:image):set figure(numbering:appendix-number)
    show figure.where(kind:table):set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))-#n)])
    counter(heading).update(0)
    part("appendix")
  }
}
