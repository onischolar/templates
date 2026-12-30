#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:28mm,bottom:20mm,x:25mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let anonymous=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if anonymous{""}else{g(k)}
  let names=if anonymous{()}else{meta.authors.map(x=>x.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let split-caption(c)={
    let before=[];let after=none
    for x in nodes(c){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let split-caption(c)={
    let before=[];let after=none
    for x in nodes(c){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let root(x)=x.func()==heading and x.depth==1
  let chapter(..xs)=if xs.pos().len()==1{[第#xs.pos().first()章]}else{numbering("1.1",..xs.pos())}
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#c],size:n,font:f,weight:w)
  })
  let leaf(c,m:margin)=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let phd=g("doctoral")==true
  let deg=if phd{"博士"}else{"硕士"}
  let school="华东理工大学"
  let head=deg+"学位论文"
  let cover=if g("professional")==true{[专业#head]}else{head}
  let number-student=p("student_id")
  if not anonymous and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else if not anonymous{
    leaf({
      v(1fr);cen(school,n:22pt,f:zh-kai,w:"bold")
      v(24pt);cen(cover,n:22pt,w:"bold")
      v(1fr);cen(meta.title,n:14pt,w:"bold")
      v(18pt);cen(names.join("、"),n:12pt)
      if number-student!=""{v(9pt);cen(number-student,n:12pt)}
      v(1.4fr);cen(g("date"),n:12pt)
    })
  }
  if not anonymous and g("title_pdf")!=""{oni-embed-pdf-pages(g("title_pdf"),pages:(1,))}
  else{
    leaf({
      set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
      grid(columns:(1fr,1fr),row-gutter:5pt,[分类号：#g("class_code")],[密级：#g("classification")],
        [U D C：#g("udc")],if number-student!=""{[学号：#number-student]}else{[]})
      v(1fr);cen(school,n:20pt,f:zh-kai,w:"bold");v(10pt);cen([学　位　论　文],n:20pt,w:"bold")
      v(1fr);cen(meta.title,n:14pt,w:"bold");v(12pt);cen(names.join("、"),n:12pt)
      v(1fr)
      [指导教师姓名：　#p("advisor")　#p("advisor_unit")]
      v(1fr)
      grid(columns:(1fr,1fr),row-gutter:10pt,
        [申请学位级别：　#deg],[专 业 名 称：　#g("major")],
        [论文定稿日期：　#p("date")],[论文答辩日期：　#p("defense")],
        [学位授予单位：　#school],[学位授予日期：　#p("award")])
      v(13pt)
      if not anonymous and (g("chair")!="" or g("reviewers")!=""){
        let data=p("reviewers").split("|")
        grid(columns:(47mm,1fr),row-gutter:5pt,[答辩委员会主席：],p("chair"),[评　阅　人：],data.join(linebreak()))
      }
      v(.45fr)
    })
  }
  if not anonymous and g("authorization_pdf")!=""{oni-embed-pdf-pages(g("authorization_pdf"),pages:(1,))}
  else{
    leaf({
      cen([学位论文使用授权声明],n:18pt,f:zh-sans,w:"bold");v(25pt)
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权华东理工大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编学位论文。保密论文在解密后遵守此规定。]
      v(16pt);[论文涉密情况：]
      parbreak();[□ 不保密]
      parbreak();[□ 保密，保密期（　年　月　日至　年　月　日）]
      v(24pt);grid(columns:(1fr,1fr),row-gutter:11pt,[学位论文作者签名：],[指导老师签名：],[日期：　年　月　日],[日期：　年　月　日])
    })
  }
  if not anonymous and g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
  else{
    leaf({
      cen([作者声明],n:18pt,f:zh-sans,w:"bold");v(30pt)
      [我郑重声明：本人恪守学术道德，崇尚严谨学风。所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的结果。除文中明确注明和引用的内容外，本论文不包含任何他人已经发表或撰写过的内容。论文为本人亲自撰写，并对所写内容负责。]
      v(42pt);align(right,[论文作者签名：　　　　　　#linebreak()年　　月　　日])
    })
  }
  let body-start()={
    let h=query(heading.where(level:1)).find(x=>x.numbering!=none)
    if h!=none{h}else{query(<ecust-grad-body>).at(0,default:none)}
  }
  let main(loc)={let q=body-start();q!=none and loc.page()>=q.location().page()}
  let npage(loc)={
    let b=body-start()
    let a=query(<ecust-grad-front>).at(0,default:none)
    let toc=query(<ecust-grad-toc>).at(0,default:none)
    let start=if main(loc){b}else if toc!=none and loc.page()>=toc.location().page(){toc}else{a}
    if start==none{1}else{calc.max(1,loc.page() - start.location().page() + 1)}
  }
  let pg(loc)=numbering(if main(loc){"1"}else{"I"},npage(loc))
  let bar=context {
    let a=[#text(school,font:zh-kai,size:14pt,weight:"bold") #text(head,font:face,size:12pt)]
    let b=[第 #pg(here()) 页]
    set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
    if calc.odd(npage(here())){
      grid(columns:(1fr,auto),a,b)
    }else{
      grid(columns:(auto,1fr),b,align(right,a))
    }
  }
  set page(..sheet,header:bar,header-ascent:8mm,footer:none,numbering:none)
  set heading(numbering:chapter)
  show heading: it=>{
    let n=it.level
    set text(font:if n==1 and it.numbering!=none{zh-sans+latin-serif}else{face},
      weight:if n<=2{"bold"}else{"regular"},size:if n==1{14pt}else{12pt})
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if n==1{center}else{left},block(above:if n==1{17pt}else{8.5pt},below:if n==1{17pt}else{8.5pt},sticky:true,it))
  }
  let kw(t,k,sep)=if k.len()>0{block({set par(first-line-indent:0pt);strong(t);k.join(sep)})}
  let body=nodes(slots.body)
  [#metadata(none)<ecust-grad-front>]
  if "abstract" in slots{
    cen(meta.title,n:14pt,f:zh-sans,w:"bold");v(17pt)
    heading([摘要],numbering:none,outlined:false);slots.abstract;kw([关键词：],meta.keywords_list,"；")
  }
  if "abstract-en" in slots{
    new()
    set text(font:latin-serif,lang:"en")
    cen(g("title_en"),n:14pt,f:latin-serif,w:"bold");v(17pt)
    heading([Abstract],numbering:none,outlined:false);slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ")
  }
  if body.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:if it.level==1{14pt}else{12pt})
      #h(.3em)#box(width:1fr,it.fill)#h(.3em)#context pg(it.element.location())
    ]))
    title([目　录],outline(title:none,depth:3,indent:0pt),listed:false)
  }
  if "symbols" in slots{title([符号、单位及术语说明],slots.symbols)}
  new();counter(page).update(1);[#metadata(none)<ecust-grad-body>];counter(heading).update(0)
  set figure.caption(separator:h(2em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>{
    let (zh,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context{
      let n=it.counter.display(it.numbering)
      let tab=it.kind==table
      cen([#(if tab{"表"}else{""})#n#h(2em)#zh],n:10.5pt,w:"bold")
      cen([#(if tab{"Table"}else{"Fig."}) #n#h(2em)#en],n:10.5pt,f:latin-serif)
    }}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show figure.caption:set text(font:latin-serif.slice(0, -2) + zh-sans)
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt);v(5pt,weak:false)
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        if n>0 or appendix{new()};reset();n+=1
        if appendix{
          [#metadata(n)<njust-app>]
          let h=heading([附录 #numbering("A",n) #linebreak()#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(if appendix{f}else{"1-1"},i,k))])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:12pt,leading:5pt,entry-spacing:0pt))
  }
  if "acknowledgements" in slots or anonymous{title([致谢],if anonymous{[]}else{slots.acknowledgements})}
  if "publications" in slots or "achievements-blind" in slots{
    title([在读期间发表论文情况],if anonymous{slots.at("achievements-blind",default:[])}else{slots.publications})
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    if not xs.any(root){series((heading(depth:1,[]),)+xs,appendix:true)}else{series(xs,appendix:true)}
  }
}
