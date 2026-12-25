#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=str(meta.at(k,default:""))
  let opt(k)=meta.at(k,default:false)==true
  let blind=meta.is_blind
  let two=opt("duplex")
  let whole=opt("continuous_floats")
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let en=latin-serif
  let face=if opt("kai_body"){zh-kai}else{zh-serif}
  let black=latin-serif.slice(0,-2)+zh-sans
  let sheet=(paper:"a4",margin:(top:33mm,bottom:23mm,left:28mm,right:23mm))
  let new()=pagebreak(weak:true)
  let recto()=if two{pagebreak(weak:true,to:"odd")}else{new()}
  let blank()=page(..sheet,header:none,footer:none,numbering:none,[])
  let leaf(c)={page(..sheet,header:none,footer:none,numbering:none,c);if two{blank()}}
  let media(c,size:15pt,font:black,weight:"bold")=align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:.45em,justify:false)
    text(c,size:size,font:font,weight:weight)
  }))
  let children(c)=if c.func()==[].func(){c.children}else{(c,)}
  let plain(c)=if c.has("text"){str(c.text)}else if c.has("children"){c.children.map(plain).join()}else if c.has("body"){plain(c.body)}else{""}
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11.4pt,spacing:11.4pt,justify:true)
  leaf({
    set par(first-line-indent:0pt,leading:8pt,justify:false)
    if blind{v(173pt)}else{
      v(35pt);align(center,image("assets/wordmark.jpg",width:121mm));v(2pt)
    }
    media([#underline[#g("session")]届本科生毕业设计（论文）],size:30pt,font:zh-kai)
    v(68pt)
    media(meta.title,size:if meta.title.clusters().len()>34{18pt}else{24pt})
    v(25pt)
    let censored(k,v)=if blind and k!="专　　业"{[██████████]}else{v}
    let fields=(("学　　号",g("student_id")),("姓　　名",authors.join("、")),("学　　院",g("school")),
      ("专　　业",g("major")),("班　　级",g("class_name")),("指导教师",g("advisor")))
    align(center,block(width:114mm,text(font:zh-kai,size:16pt,grid(columns:(26mm,1fr),row-gutter:11pt,column-gutter:9pt,align:left+horizon,
      ..fields.map(((k,v))=>([#k#h(0pt)：],block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),align(center,censored(k,v))))).flatten()))))
    v(1fr);media([完成日期：#g("completion")],size:16pt,font:zh-kai,weight:"regular");v(2mm)
  })
  if not blind and two and g("task_pdf")!=""{
    let count=calc.max(1,int(meta.at("task_pages",default:1)))
    oni-embed-pdf-pages(g("task_pdf"),pages:range(1,count+1))
    if calc.odd(count){blank()}
  }
  if not blind{
    if g("statement_pdf")!=""{
      oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))
      if two{blank()}
    }else{leaf({
      v(24pt);media([声明及论文使用的授权],size:16pt);v(10pt)
      set text(font:zh-serif,size:14pt);set par(leading:13pt,spacing:0pt)
      par([本人郑重声明：所呈交的毕业设计（论文）是本人在指导教师的指导下取得的研究成果，毕业设计（论文）写作严格遵循学术规范。除了文中特别加以标注和致谢的地方外，毕业设计（论文）中不包含其他人已经发表或撰写的研究成果。因本毕业设计（论文）引起的法律结果完全由本人承担。太原理工大学享有本毕业设计（论文）的研究成果。])
      v(45pt);align(left,[论文作者签名：#h(1fr)年　　月　　日#h(23mm)])
      v(58pt)
      par([本毕业设计（论文）作者和指导教师同意太原理工大学保留使用毕业设计（论文）的规定，即：学校有权保留送交毕业设计（论文）的复印件，允许毕业设计（论文）被查阅和借阅；学校可以上网公布全部内容，可以采用影印、缩印或其他复制手段保存毕业设计（论文）。])
      v(44pt)
      grid(columns:(1fr,1fr),row-gutter:22pt,[论文作者签名：],[指导教师签名：],[签字日期：　年　月　日],[签字日期：　年　月　日])
    })}
  }
  let start-front=label("tyut-front-start")
  let end-front=label("tyut-front-end")
  let main=label("tyut-main")
  let front(title,c)={
    [#metadata(title)#start-front]
    c
    [#metadata(none)#end-front]
    recto()
  }
  let front-folio(p)={
    let starts=query(start-front);let ends=query(end-front)
    let total=0
    for (i,t) in starts.enumerate(){
      let a=t.location().page();let b=ends.at(i,default:t).location().page()
      if p>=a and p <= b{return total+p - a+1}
      total+=b - a+1
    }
    0
  }
  let folio(loc)={
    let m=query(main).first().location().page()
    let n=loc.page()
    if n>=m{str(n - m+1)}else{let i=front-folio(n);if i>0{numbering("i",i)}else{""}}
  }
  let chapter-n(..ns)={
    let a=ns.pos()
    if a.len()==1{str(a.first())}else{numbering("1.1",..a)}
  }
  let original-heading(x,body)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-body=fields.remove("body")
    fields.insert("numbering",none)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

  set heading(numbering:chapter-n)
  show heading:it=>context{
    let lev=it.level;let s=(15pt,14pt,12pt).at(lev - 1,default:12pt)
    let body=if it.numbering==none{it.body}else{
      [#numbering(it.numbering,..counter(heading).at(it.location()))#h(if lev==1{2em}else{1em})#it.body]
    }
    set par(first-line-indent:0pt,leading:11.4pt,justify:false)
    align(if lev==1{center}else{left},block(sticky:true,above:if lev==1{22pt}else{9pt},below:if lev==1{21pt}else{9pt},
      text(body,font:black,size:s,weight:"bold")))
  }
  let abstract-head(english)=if english{[Abstract]}else{[摘要]}
  let summary(english,c,ks)={
    let title=if english{g("title_en")}else{meta.title}
    media(title,size:if english{14pt}else{18pt},font:if english{en}else{black})
    v(22pt)
    let abs-title=abstract-head(english)
    {
      show heading:it=>media(if english{it.body}else{[摘#h(1em)要]},size:if english{12pt}else{14pt},font:if english{en}else{black})
      heading(abs-title,numbering:none)
    }
    v(8pt)
    {
      set text(font:if english{en}else{face},lang:if english{"en"}else{"zh"})
      c
      if ks.len()>0{
        par([#text(if english{[Key words: ]}else{[关键词：]},font:if english{en}else{black},size:if english{12pt}else{14pt},weight:"bold")#ks.join(if english{"; "}else{"；"})])
      }
    }
  }
  set page(..sheet,header:none,footer:context align(center,text(folio(here()),font:en,size:9pt)))
  if "abstract" in slots{front([摘要],summary(false,slots.abstract,meta.keywords_list))}
  if "abstract-en" in slots{front([Abstract],summary(true,slots.at("abstract-en"),meta.keywords_en_list))}
  front([目录],{
    media([目　　录],size:15pt);v(23pt)
    show outline.entry:it=>context link(it.element.location(),block(spacing:7pt,par(first-line-indent:0pt,leading:7pt,[
      #h((0pt,18pt,28pt).at(it.level - 1,default:28pt))#it.prefix()#if it.prefix() not in ([],none){h(.42em)}#it.body()
      #h(.28em)#box(width:1fr,repeat[.])#h(.28em)#folio(it.element.location())
    ])))
    outline(title:none,depth:3)
  })
  [#metadata(none)#main]
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10.5pt)
  let app=counter("tyut-app")
  let local(n,loc)={
    let a=app.at(loc).first()
    let h=counter(heading).at(loc).at(0,default:1)
    if a>0{numbering("A-1",a,n)}else if whole or h < 1{str(n)}else{numbering("1.1",h,n)}
  }
  let fnum(n)=local(n,here())
  show figure.where(kind:image):set figure(numbering:fnum,supplement:[图])
  show figure.where(kind:table):set figure(numbering:fnum,supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:black,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure:set block(spacing:9pt)
  let table-end=label("tyut-table-end")
  show figure.where(kind:table):f=>{
    show table:it=>{
      let head=it.children.at(0,default:none)
      if head!=none and head.func()==table.header and not it.children.any(c=>c.func()==table.hline or c.func()==table.footer){
        let n=it.columns.len()
        let loc=f.location()
        let last()={let x=query(table-end).find(x=>x.value==loc);if x==none{loc.page()}else{x.location().page()}}
        let num()=local(counter(figure.where(kind:table)).at(loc).first(),loc)
        let top=table.cell(x:0,colspan:n,inset:0pt,context if here().page()>loc.page(){
          block(above:0pt,below:4pt,align(right,text(size:10.5pt,[表 #num()#if here().page()==last(){[（完）]}else{[（续）]}　接上页])))
        })
        let tail=table.cell(x:0,colspan:n,inset:0pt,context if here().page() < last(){
          block(above:4pt,below:0pt,align(right,text(size:10.5pt,[接下页])))
        })
        table(columns:it.columns,align:center+horizon,inset:it.inset,stroke:none,
          table.header(top,table.hline(y:1,stroke:1pt),..head.children,table.hline(stroke:.55pt)),..it.children.slice(1),
          table.footer(table.hline(stroke:1pt),tail))
        [#metadata(loc)#table-end]
      }else{it}
    }
    f
  }
  show table:set text(size:10.5pt)
  show table:set par(leading:4.5pt,justify:false,first-line-indent:0pt)
  show math.equation.where(block:true):set math.equation(numbering:n=>[(#fnum(n))],number-align:right,supplement:[式])
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let chapter-seen=false
  let title-only=("结论","结束语","总结与展望","结论与展望")
  let attachment-titles=("外文原文","中文翻译")
  let supplement=(:);let key="";let body=()
  for it in children(slots.body){
    if it.func()==heading and it.depth==1{
      let title=plain(it.body)
      key=if attachment-titles.contains(title){title}else{""}
      if key!="" and key not in supplement{supplement.insert(key,())}
    }
    if key==""{body.push(it)}else if it.func()!=heading or it.depth!=1{supplement.at(key).push(it)}
  }
  for it in body{
    if it.func()==heading and it.depth==1{
      if chapter-seen{new()}
      let t=plain(it.body)
      if title-only.contains(t){{set heading(numbering:none);it}}else{if not whole{reset()};it}
      chapter-seen=true
    }else{it}
  }
  let finish(t,c)={new();heading(t,numbering:none);c}
  if slots.bibliography not in (none,[]){finish([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:6pt,entry-spacing:5.5pt))}
  if "appendix" in slots{
    let a=0
    let original=children(slots.appendix)
    let first=original.position(x=>x.func()==heading and x.depth==1)
    let sec=if first==none{original}else{
      let prefix=original.slice(0,first)

      (original.at(first),)+prefix+original.slice(first+1)
    }
    if not sec.any(x=>x.func()==heading and x.depth==1){
      new();a=1;app.update(a);reset();counter(heading).update((a,));heading([附录 A],numbering:none)
    }
    for x in sec{
      if x.func()==heading and x.depth==1{
        a+=1;new();app.update(a);reset();counter(heading).update((a,));original-heading(x,[附录 #numbering("A",a)　#x.body])
      }else if x.func()==heading{{set heading(numbering:(..ns)=>numbering("A.1",..ns.pos()));x}}else{x}
    }
  }
  if not blind and "acknowledgements" in slots{finish([致　　谢],slots.acknowledgements)}
  for t in attachment-titles{if t in supplement{finish(t,supplement.at(t).join())}}
}
