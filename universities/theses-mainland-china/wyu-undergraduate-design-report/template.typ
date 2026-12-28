#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
// A bare appendix still needs a semantic title. Its visible label is already the numbering.
#let oni-bare-app-cn = [附录#metadata("oni-bare-appendix")]
#let oni-bare-app-en = [Appendix#metadata("oni-bare-appendix")]
#let oni-is-bare-app(body) = body == oni-bare-app-cn or body == oni-bare-app-en
#let oni-app-visible(body) = if oni-is-bare-app(body) { [] } else { body }
#let oni-app-outline(it) = if it.element.func() == heading and oni-is-bare-app(it.element.body) {
  show link: set text(fill: black)
  link(it.element.location(), it.indented(it.prefix(), [#text(" ")#box(width:1fr,it.fill) #text("\u{2060}")#it.page()]))
} else { it }
#let oni-app-label(it, gap: 0pt) = { context numbering(it.numbering, ..counter(heading).at(it.location())); if gap > 0pt { v(gap) } }
#let oni-template(meta:(:),slots:(:))={
  let m(k)={let x=meta.at(k,default:none);if x == none{""}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in ([],none)
  let blind=m("is_blind") == true
  let g(k)=if blind{""}else{m(k)}
  let student=if g("student_name")!=""{g("student_name")}else{g("author")}
  let song=(..latin-serif,..zh-serif)
  let headfont=zh-sans
  let no(c)={set par(first-line-indent:0pt,justify:false);c}
  let mid(c)=align(center,no(c))
  let tx(n,f,c,b:false)={
    if f==headfont{show regex("[A-Za-z0-9]+"): set text(font:latin-serif);text(font:f,size:n,weight:if b{"bold"}else{"regular"},c)}
    else{text(font:f,size:n,weight:if b{"bold"}else{"regular"},c)}
  }
  let br()=pagebreak(weak:true)
  let patch(c)=[#metadata(none)#c]
  let a-tag=<wyu-abstract>
  let e-tag=<wyu-english>
  let main-tag=<wyu-body>
  let app-tag=<wyu-appendix>
  let record(q)=query(q).at(0,default:none)
  let phase(p)={
    let h=query(heading.where(level:1)).filter(q=>q.location().page() <= p).at(-1,default:none)
    let b=record(main-tag)
    let safe(x)=x != none and x.location().page() <= p
    if safe(b){if h == none{[绪论]}else{oni-app-visible(h.body)}}else if safe(record(<wyu-contents>)){[目录]}else if safe(record(e-tag)){[Abstract]}else{[摘要]}
  }
  set document(title:m("title"),author:if student==""{()}else{(student,)})
  set page(paper:"a4",margin:(top:30mm,bottom:25mm,left:25mm,right:25mm))
  set text(font:song,size:12pt,lang:"zh",top-edge:.91em,bottom-edge:-.09em)
  set par(first-line-indent:(amount:24pt,all:true),leading:10pt,spacing:10pt,justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page(header:none,footer:none)[
      #set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
      #v(10pt)
      #mid(text(font:zh-kai,size:26pt,tracking:13pt)[五邑大学])
      #v(16pt)
      #mid(tx(55pt,zh-kai,[毕业设计说明书],b:true))
      #v(74pt)
      #pad(left:14pt,tx(22pt,headfont,[毕业设计题目：],b:true))
      #v(23pt)
      #block(width:100%,height:if m("subtitle")==""{87pt}else{109pt},mid(block(width:91%,tx(22pt,headfont,
         [#m("title")#if m("subtitle")!=""{[ #linebreak()#m("subtitle")]}],b:true))))
      #pad(left:99pt,grid(columns:(79pt,177pt),column-gutter:8pt,row-gutter:20pt,align:(left,center),
        ..(([学院（部）],g("school")),([专#h(32pt)业],g("major")),([学#h(32pt)号],g("student_id")),
        ([学生姓名],student),([指导教师],g("supervisor")+"　"+g("supervisor_title")),([完成日期],g("completion_date"))).map(((k,x))=>(
          tx(16pt,headfont,k,b:true),
          block(width:100%,inset:(bottom:3pt),stroke:(bottom:.65pt),mid(tx(16pt,headfont,[#x],b:true)))
        )).flatten()))
      #v(1fr)
      #mid(tx(18pt,zh-kai,[五邑大学教务处制],b:true))
      #v(19pt)
    ]
  }
  let header=context{
    let p=here().page()
    move(dy:-27pt,block(width:100%,stroke:(bottom:.75pt),inset:(bottom:3pt),
      no(tx(10.5pt,zh-kai,[五邑大学本科生毕业设计（论文）#h(1fr)#phase(p)]))))
  }
  let footer=context{
    let b=record(main-tag)
    let n=counter(page).get().first()
    move(dy:9pt,block(width:100%,mid(tx(9pt,latin-serif,[#if b != none and here().page() >= b.location().page(){n}else{numbering("I",n)}]))))
  }
  set page(header:header,footer:footer,header-ascent:0pt,footer-descent:0pt)
  counter(page).update(1)
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len() == 1{[第 #a.first() 章]}else if a.len() <= 3{numbering("1.1",..a)}
    else if a.len() == 4{[#a.last().]}else{[（#a.last()）]}
  },supplement:none)
  show heading:it=>context{
    let n=it.level
    let ntext=if it.numbering == none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))+h(12pt)}
    let c=tx(if n == 1{16pt}else{12pt},if n <= 3{headfont}else{song},ntext+oni-app-visible(it.body),b:n <= 2)
    if n == 1{v(28pt);block(width:100%,above:0pt,below:19pt,sticky:true,mid(c))}
    else{block(width:100%,above:11pt,below:11pt,sticky:true,no(c))}
  }
  let abs(k,tag,label,kw-key,kw-label,en:false)={
    patch(tag)
    v(38pt)
    show heading:it=>block(width:100%,below:36.8pt,sticky:true,mid(tx(16pt,if en{latin-serif}else{zh-sans},it.body,b:true)))
    heading(numbering:none,label)
    {
      set text(font:if en{latin-serif}else{song},lang:if en{"en"}else{"zh"})
      set par(leading:11.4pt,spacing:11.4pt)
      s(k)
      if m(kw-key)!=""{v(11.4pt);[#tx(14pt,if en{latin-serif}else{zh-sans},kw-label,b:true)#m(kw-key).replace(regex("[,，；;] *"),if en{"; "}else{"；"})]}
    }
    br()
  }
  if has("abstract"){abs("abstract",a-tag,[摘#h(10pt)要],"keywords",[关键词：])}
  if has("abstract-en"){abs("abstract-en",e-tag,[Abstract],"keywords_en",[Key words: #h(4pt)],en:true)}
  patch(<wyu-contents>)
  v(29pt)
  mid(tx(16pt,zh-sans,[目#h(30pt)录],b:true))
  v(33pt)
  show outline.entry:it=>context{
    let q=it.element.location().page()
    let b=record(main-tag)
    let n=counter(page).at(it.element.location()).first()
    let vnum=if b != none and q >= b.location().page(){str(n)}else{numbering("I",n)}
    let role=if it.level == 1{headfont}else{song}
    no(tx(12pt,role,[#link(it.element.location(),it.indented(it.prefix(),oni-app-visible(it.element.body)+h(5pt)+box(width:1fr,repeat[·])+h(5pt)+vnum))]))
  }
  outline(title:none,depth:3,indent:1em)
  br()
  patch(main-tag)
  counter(page).update(1)
  show heading.where(level:1):it=>{if it.numbering != none{br()};it}
  let seq(sel,n)={
    let at=here().position()
    let ch=query(heading.where(level:1)).filter(x=>{
      let k=x.location().position()
      x.numbering != none and (k.page < at.page or (k.page == at.page and k.y <= at.y))
    }).at(-1,default:none)
    let a=record(app-tag)
    let in-app=a!=none and a.location().page() <= at.page
    let app-ch=if in-app and ch!=none and ch.location().page() >= a.location().page(){ch}else{none}
    let start=if app-ch!=none{app-ch.location().position()}else if in-app{a.location().position()}else if ch!=none{ch.location().position()}else if record(main-tag)!=none{record(main-tag).location().position()}else{at}
    let before=query(sel).filter(x=>{let k=x.location().position();k.page < start.page or (k.page==start.page and k.y < start.y)}).len()
    if in-app{[#numbering("A",if app-ch==none{1}else{counter(heading).at(app-ch.location()).first()})#(n - before)]}
    else{[#(if ch==none{1}else{counter(heading).at(ch.location()).first()}).#(n - before)]}
  }
  let pic=figure.where(kind:image)
  let tab=figure.where(kind:table)
  show figure.where(kind:image):set figure(numbering:n=>seq(pic,n),supplement:[图])
  show figure.where(kind:table):set figure(numbering:n=>seq(tab,n),supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:song,size:10.5pt)
  show figure.caption.where(kind:table):set text(font:headfont,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set table(stroke:(x,y)=>(top:if y==0{.8pt},bottom:if y==0{.45pt}),align:center+horizon)
  show table:it=>block(breakable:true,stroke:(bottom:.8pt),it)
  show table.cell:set text(font:song,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set math.equation(numbering:n=>[(#seq(math.equation.where(block:true),n))],number-align:right+horizon,supplement:[式])
  s("body")
  let closing(label,x)={br();heading(numbering:none,label);x}
  if has("bibliography"){closing([参考文献],render-bib(s("bibliography"),size:12pt,leading:10pt,entry-spacing:10pt))}
  if not blind and has("acknowledgements"){closing([致谢],s("acknowledgements"))}
  if has("appendix"){
    br()
    patch(app-tag)
    counter(heading).update(0)
    show heading:set heading(numbering:(..xs)=>{
      let a=xs.pos()
      if a.len()==1{[附录 #numbering("A",a.first())]}else{[#numbering("A",a.first())#numbering("1.1",..a.slice(1))]}
    })
    let ap=s("appendix")
    let nodes=if ap.func()==[].func(){ap.children}else{(ap,)}
    let first=nodes.position(x=>x.func()==heading and x.at("depth",default:1)==1)
    if first==none{heading(depth:1,oni-bare-app-cn);ap}
    else{
      let prefix=nodes.slice(0,first)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      nodes.at(first);prefix.join();nodes.slice(first+1).join()
    }
  }
}
