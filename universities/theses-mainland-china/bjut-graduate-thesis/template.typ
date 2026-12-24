#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let named(k)=if blind{""}else{g(k)}
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let phd=g("doctoral")==true
  let prof=g("professional")==true
  let eq=not phd and not prof and g("equivalent")==true
  let deg=if phd{"博士"}else{"硕士"}
  let school="北京工业大学"
  let face=latin-serif+zh-serif
  let sans=latin-sans+zh-sans
  let fs=zh-fangsong
  let sheet=(paper:"a4",margin:(left:31.7mm,right:31.7mm,top:25.4mm,bottom:25.4mm))
  let cn(n)=numbering("一",n)
  let chapter(..xs)=if xs.pos().len()==1{[第 #xs.pos().first() 章]}else{numbering("1.1",..xs.pos())}
  let root(x)=x.func()==heading and x.depth==1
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
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c,m:(left:30mm,right:30mm,top:26mm,bottom:34mm))=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let level=deg+(if prof{"专业"}else{""})+"学位论文"
  let label=g("degree_category")+deg+(if prof{"专业学位"}else{""})
  let school-label=school+label+(if prof{"论文"}else{"学位论文"})
  let field-label=if eq{"学科"}else if prof and phd{"专业学位类别"}else if prof{"专业类别／领域"}else{"学科专业"}
  let meta-lines(rows,f:face,n:14pt)={
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    grid(columns:(8*n,1fr),row-gutter:10pt,column-gutter:6pt,
      ..rows.map(((k,v))=>(text([#k：],font:f,size:n,weight:"bold"),text([#v],font:f,size:n))).flatten())
  }
  let header=context {
    let h=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).at(-1,default:none)
    let b=query(<bjut-body>).at(0,default:none)
    let name=if b!=none and here().page()>=b.location().page() and calc.rem(here().page(),2)==0{school-label} else if h==none{[]} else if h.numbering==none{h.body}else{
      [#numbering(h.numbering,..counter(heading).at(h.location()))　#h.body]
    }
    cen(name,n:9.5pt,font:zh-kai);v(3pt);line(length:100%,stroke:.5pt)
  }
  let stamp(loc)={
    let start=query(<bjut-body>).at(0,default:none)
    if start!=none and loc.page()>=start.location().page(){"1"}else{"I"}
  }
  let folio=context cen([-#counter(page).display(stamp(here()))-],n:10.5pt)
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.6pt,spacing:0pt,justify:true)
  let cover-bg=if phd and prof{rgb("#da600d")}else if phd{rgb("#8c192c")}else if prof{rgb("#009783")}else{rgb("#1678a1")}
  page(..sheet,fill:if blind{white}else{cover-bg},header:none,footer:none,numbering:none,{
    align(right,text(size:10.5pt,[中文图书分类号：#g("class_code")#linebreak()学科代码：#g("subject_code")#linebreak()学科名称：#g("major")]))
    v(.7fr)
    if not blind{align(center,image("wordmark.png",width:49%))}
    v(12pt)
    cen(level,n:32pt,font:zh-serif,w:"bold")
    v(7pt)
    cen((if prof{"PROFESSIONAL "}else{""})+(if phd{if prof{"DOCTOR"}else{"DOCTORAL"}}else{if prof{"MASTER"}else{"MASTERAL"}})+" DISSERTATION",font:latin-serif,n:14pt)
    v(1fr)
    meta-lines((("论文题目",meta.title),("论文作者",ns.join("、")),(if prof{"专业类别／领域"}else{"学科"},g("major")),("指导教师",named("advisor")),("论文提交日期",named("submit_date"))),n:15pt)
    v(.6fr)
  })
  leaf({
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    set text(size:10.5pt)
    grid(columns:(1fr,1fr),row-gutter:3pt,[UDC：#g("udc")],align(right,[学校代码：10005]),
      [中文图书分类号：#g("class_code")],align(right,[学号：#named("student_id")]))
    v(1fr);cen(school+level,n:24pt,font:zh-kai)
    if prof or eq{v(10pt);cen(if eq{"（同等学力人员）"}else if g("part_time")==true{"（非全日制）"}else{"（全日制）"},n:14pt,font:zh-kai)}
    v(1fr)
    meta-lines((("题　目",meta.title),("英文题目",upper(g("title_en")))))
    v(1fr)
    meta-lines((("论文作者",ns.join("、")),(field-label,g("major")),("研究方向",g("research")),
      ("申请学位",label),("指导教师",named("advisor")),("所在单位",named("department")),
      ("答辩日期",named("defense_date")),("授予学位单位",school)),f:fs)
    v(1fr)
  })
  if phd{
    leaf({
      v(1fr);cen(upper(g("title_en")),n:24pt,font:latin-serif,w:"bold");v(1fr)
      meta-lines((("Candidate",ns.join("、")),("Discipline",g("major")),("Supervisor",named("advisor"))),f:latin-serif+zh-serif)
      v(1fr);cen([Beijing University of Technology],n:16pt,font:latin-serif);v(1fr)
    })
  }
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      cen([独 创 性 声 明],n:16pt,w:"bold");v(20pt)
      [本人声明所呈交的论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得北京工业大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      v(20pt);align(right,[签　名：　　　　　　　　　]);v(10pt);align(right,[日　期：　　　年　月　日])
      v(34pt);cen([关于论文使用授权的说明],n:16pt,w:"bold");v(20pt)
      [本人完全了解北京工业大学有关保留、使用学位论文的规定，即：学校有权保留送交论文的复印件，允许论文被查阅和借阅；学校可以公布论文的全部或部分内容，可以采用影印、缩印或其他复制手段保存论文。]
      [（保密的论文在解密后应遵守此规定）]
      v(22pt);[签　名：　　　　　　　　　日　期：　　　年　月　日]
      v(15pt);[导师签名：　　　　　　　　日　期：　　　年　月　日]
    })}
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:if l>=4{zh-kai}else{sans},weight:"bold",size:(16pt,14pt,12pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(inset:(left:if l>3{2em}else{0pt}),
      above:(5pt,8pt,7pt,6pt).at(l - 1,default:6pt),below:(22pt,8pt,7pt,6pt).at(l - 1,default:6pt),sticky:true,it))
  }
  let recto()=pagebreak(weak:true)
  let chapter-start()=pagebreak(weak:true)
  let section(t,c,listed:true)={recto();heading(t,numbering:none,outlined:listed);c}
  let kw(t,x,sep)=if x.len()>0{
    v(2em);block({set par(first-line-indent:0pt);[#strong(t)#x.join(sep)]})
  }
  set par(first-line-indent:(amount:2em,all:true),leading:3.6pt,spacing:3.6pt,justify:true)
  let body=nodes(slots.body)
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #text(it.body(),font:if it.level==1 and it.element.func()==heading{sans}else{face})
    #h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(stamp(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  set page(..sheet,header:header,header-ascent:9mm,footer:folio,footer-descent:7mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{section([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
  if "abstract-en" in slots{
    show heading:set text(font:latin-serif)
    set text(font:latin-serif,lang:"en")
    section([Abstract],{slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,", ")})
  }
  if body.any(root){section([目　录],outline(title:none,depth:3,indent:1em),listed:false)}
  if "symbols" in slots{section([物理量名称及符号表],slots.symbols)}
  chapter-start();counter(page).update(1);[#metadata(none)<bjut-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Tab."}else{"Fig."}
      cen([#zh #n#h(.5em)#cn],n:10.5pt,font:face)
      cen([#english #n#h(.5em)#en],n:10.5pt,font:face)
    }}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt)
        })})
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:.75pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:.75pt))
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
        chapter-start();reset();n+=1
        if appendix{
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else if x.body==[结论]{heading(x.body,numbering:none)}else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A-1"}else{"1-1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let k=xs.position(root)
    if k==none{series((heading(depth:1,[]),)+xs,appendix:true)}
    else{
      let last=xs.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and xs.at(last).func()==(context []).func(){last}else{k}
      let adjusted=xs.slice(at,k)+(xs.at(k),)+xs.slice(0,at)+xs.slice(k+1)
      series(adjusted,appendix:true)
    }
  }
  if "publications" in slots or "achievements-blind" in slots{
    section([攻读#deg 学位期间发表的学术论文],if blind{slots.at("achievements-blind",default:[])}else{slots.publications})
  }
  if not blind and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
  if "index" in slots{section([索　引],slots.index)}
  if not blind and "biography" in slots{section([个人简历],slots.biography)}
}
