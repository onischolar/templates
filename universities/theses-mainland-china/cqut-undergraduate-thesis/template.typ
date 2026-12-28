#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let au=if blind{()}else{meta.authors.map(x=>x.name)}
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0,-2)+zh-sans
  let kai=latin-serif.slice(0,-2)+zh-kai
  let spec=(paper:"a4",margin:(top:25mm,bottom:25mm,x:89pt))
  let press=g("print_duplex")==true
  let new()=pagebreak(weak:true)
  let new-chapter()=new()
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-chapter(x)=x.func()==heading and x.depth==1
  let plain(x)=page(..spec,header:none,footer:none,numbering:none,x)
  let verso()=if press{plain([])}
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    text([#c],font:f,size:n,weight:w)
  })
  let mask(v)=if blind{rect(width:33pt,height:8pt,fill:black,stroke:none)}else{v}
  let key(k)=text(k,font:kai,size:16pt)
  let bar(c,w:"regular")=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),cen(c,n:16pt,f:kai,w:w))
  let long(k,c,w:"regular")=(key(k),grid.cell(colspan:3,bar(c,w:w)))
  show:oni-academic-defaults
  set document(title:meta.title,author:au)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11.4pt,spacing:0pt,justify:true)
  plain({
    if not blind{v(6pt);align(center,image("wordmark.svg",width:100%));v(20pt)}else{v(60pt)}
    cen([本 科 毕 业 论 文],n:36pt,f:sans,w:"bold")
    v(96pt)
    align(center,block(width:100%,grid(columns:(72pt,1fr,72pt,1fr),column-gutter:3pt,row-gutter:11.5pt,
      ..long("院　　系",p("department")),..long("专　　业",p("major")),..long("题　　目",meta.title,w:"bold"),
      key("年　　级"),bar(mask(g("grade"))),key("学　　号"),bar(mask(g("student_id"))),
      ..long("学生姓名",mask(au.join("、"))),
      key("指导教师"),bar(mask(g("advisor"))),key("职　　称"),bar(mask(g("advisor_title"))),
      ..(if not blind and g("advisor2")!=""{(key("第二导师"),bar(g("advisor2")),key("职　　称"),bar(g("advisor2_title")))}else{()}),
      ..long("提交日期",p("completed"))
    )))
  });verso()
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{plain({
      v(6pt);align(center,image("crest.svg",width:19.5mm));v(7pt)
      cen([重庆理工大学本科毕业论文（设计）],n:24pt,f:sans,w:"bold")
      cen([诚信承诺书],n:24pt,f:sans,w:"bold");v(43pt)
      set text(size:15pt);set par(leading:12pt)
      [本人郑重承诺：所呈交的毕业论文（设计）（题目：#meta.title）是在指导教师的指导下严格按照学校和院系有关规定由本人独立完成的。本毕业论文（设计）中引用他人观点及参考资源的内容均已标注引用，如出现侵犯他人知识产权的行为，由本人承担相应法律责任。本人承诺不存在抄袭、伪造、篡改、代写、买卖毕业论文（设计）等违纪行为。]
      v(62pt)
      align(right,block(width:150pt,{set par(first-line-indent:0pt);set text(font:sans);[作者签名：];parbreak();[学号：];parbreak();[日期：]}))
    })};verso()
  }
  let foot(pat)=context cen(counter(page).display(pat),n:10.5pt)
  let label-for(loc)={
    let main=query(<cqut-ug-main>).at(0,default:none)
    if main!=none and loc.page()>=main.location().page(){"1"}else{"I"}
  }
  let num(..q)=if q.pos().len()==1{[第#numbering("一",q.pos().first())章　]}else{numbering("1.1",..q.pos())}
  set heading(numbering:num)
  show heading:it=>{
    let l=it.level
    set text(font:sans,size:14pt)
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    align(if l==1{center}else{left},block(above:22pt,below:if l==1{22pt}else{15pt},sticky:true,it))
  }
  let sec(t,c,list:true)={new();heading(t,numbering:none,outlined:list);c}
  let front-label(kind)=align(center,underline(offset:3pt,underline(offset:1pt,
    text([重庆理工大学本科生毕业论文（设计、作品）#kind],font:kai,size:18pt,weight:"bold"))))
  let abs(k,t,c,words,prefix,sep)={
    new();v(10pt);front-label(k);v(18pt)
    cen(t,n:18pt,f:kai,w:"bold");v(12pt)
    set text(font:kai);c
    if words.len()>0{v(12pt);block({set par(first-line-indent:0pt);[#strong(prefix)#words.join(sep)]})}
  }
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #text(it.body(),font:if it.level==1 and it.element.func()==heading{sans}else{face},size:if it.level==1{14pt}else{12pt})
    #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context numbering(label-for(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  set page(..spec,header:none,footer:foot("I"),footer-descent:6mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:11.4pt,spacing:11.4pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{abs("中文摘要",[摘　要],slots.abstract,meta.keywords_list,"关键词：","；")}
  if "abstract-en" in slots{abs("英文摘要",[ABSTRACT],slots.at("abstract-en"),meta.keywords_en_list,"KEYWORDS: ","; ")}
  let body=nodes(slots.body)
  if body.any(is-chapter){
    new();cen([目　录],n:16pt,w:"bold");v(16pt)
    outline(title:none,depth:3,indent:2em)
    if g("indexes")==true{
      sec([插图目录],outline(title:none,target:figure.where(kind:image)),list:false)
      sec([表格目录],outline(title:none,target:figure.where(kind:table)),list:false)
    }
  }
  new()
  set page(..spec,header:none,footer:foot("1"),footer-descent:6mm,numbering:none)
  counter(page).update(1);[#metadata(none)<cqut-ug-main>]
  counter(heading).update(0)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let r=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(above:0pt,below:0pt,inset:(bottom:6pt),align(right,text([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],size:10.5pt)))
        })
        table(columns:(1fr,)*n,table.header(r,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let restart()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let spread(items,app:false)={
    let k=0
    if app and not items.any(is-chapter){new();restart();k=1;heading([附录 A],numbering:none);counter(heading).update(1)}
    let first=if app{items.position(is-chapter)}else{none}
    for (idx,x) in items.enumerate(){
      if first!=none and idx < first{continue}
      if is-chapter(x){
        new-chapter();restart();k+=1
        if app{
          let prefix=if idx==first{items.slice(0,idx)}else{()}
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          counter(heading).update(k - 1)
          let h=heading(x.body,numbering:n=>[附录 #numbering("A",n)],supplement:[节])
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
          counter(heading).update((k,0))
          {set figure(numbering:n=>numbering("A1",k,n));set math.equation(numbering:n=>[(#numbering("A1",k,n))]);prefix.join()}
        }else{x}
      }else{
        let j=calc.max(1,k)
        set heading(numbering:if app{"A.1"}else{num})
        set figure(numbering:n=>numbering(if app{"A1"}else{"1.1"},j,n))
        set math.equation(numbering:n=>[(#numbering(if app{"A1"}else{"1.1"},j,n))])
        x
      }
    }
  }
  spread(body)
  if slots.bibliography!=none and slots.bibliography!=[]{sec([参考文献],render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:0pt))}
  if not blind and "acknowledgements" in slots{sec([致　谢],slots.acknowledgements)}
  if "appendix" in slots{spread(nodes(slots.appendix),app:true)}
}
