#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let g(k) = { let v=meta.at(k,default:""); if v==none {""} else {v} }
  let s(k) = { let v=slots.at(k,default:[]); if v==none {[]} else {v} }
  let p(k) = if blind {""} else {g(k)}
  let people = if blind {()} else {meta.authors.map(a=>a.name)}
  let english-people = if blind {()} else {meta.authors.map(a=>a.at("name_en",default:"")).filter(a=>a!=none and a!="")}
  let roman=latin-serif; let song=roman+zh-serif; let black=latin-sans+zh-sans
  let sheet=(paper:"a4",margin:(x:31.7mm,y:25.4mm),header:none,footer:none)
  set page(..sheet)
  set document(title:meta.title,author:people)
  set text(font:song,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:true,first-line-indent:(amount:2em,all:true))
  let pt(n,x,f:song,w:"regular")=text(x,size:n,font:f,weight:w,top-edge:n,bottom-edge:0pt)
  let center-row(n,x,f:black,w:"regular")=align(center,block(width:100%,above:0pt,below:0pt,pt(n,x,f:f,w:w)))
  let next()=pagebreak(weak:true)
  let boxed(val,width)=box(width:width,stroke:(bottom:.55pt),align(center,val))
  let access-check(label, active)=box([#box(width:8pt,height:8pt,stroke:.6pt,align(center+horizon,if active {pt(7pt,[√],f:black)} else {[]})) #label])
  let rows(keys,values,gap:12pt,f:song)={
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    stack(spacing:gap,..keys.zip(values).map(((k,v))=>pt(16pt,[#k #v],f:f)))
  }
  let cover=(paper:"a4",margin:(x:31.7mm,y:0pt),header:none,footer:none)
  page(..cover,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    place(top+left,dy:77.5pt,grid(columns:(1fr,1fr),row-gutter:9.8pt,
      [分类号：#boxed(g("clc"),40pt)],
      [单位代码：#boxed(if blind {""}else{"10395"},40pt)],
      [密　级：#boxed(g("security"),48pt)],
      [学　　号：#boxed(p("student_id"),56pt)],
    ))
    if blind {
      place(top+center,dy:190pt,image("blind-wordmark.png",width:124pt))
    } else {
      place(top+center,dy:180pt,center-row(36pt,[闽江大学]))
    }
    place(top+center,dy:246pt,center-row(36pt,[专业学位硕士学位论文]))
    place(top+center,dy:337.2pt,image("seal.jpeg",width:137.3pt))
    place(top+center,dy:507pt,block(width:368pt,height:95pt,align(center+horizon,center-row(26pt,meta.title,w:"bold"))))
    let cover-info=block(width:350pt,rows(
      ([作者姓名：],[学科专业：],[学　　院：],[导　　师：],[完成时间：]),
      (people.join("、"),[工商管理],if blind {[]}else{[新华都商学院]},p("supervisor"),g("date_cn")),gap:27.5pt,
    ))
    context { let rise=calc.max(0pt,measure(cover-info,width:350pt).height - 192pt); place(top+left,dx:47.2pt,dy:631.5pt - rise,cover-info) }
  })
  page(..cover,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    place(top+center,dy:131pt,center-row(20pt,[Minjiang University],f:roman))
    place(top+center,dy:155pt,center-row(26pt,[A dissertation for master’s degree],f:roman))
    place(top+center,dy:217pt,image("seal.jpeg",width:128pt))
    place(top+center,dy:367pt,block(width:415pt,height:81pt,align(center+horizon,center-row(26pt,g("title_en"),f:roman,w:"bold"))))
    place(top+left,dx:52.2pt,dy:547.5pt,block(width:352pt,rows(
      ([Author:], [Speciality:], [College:], [Supervisor:], [Completion Date:]),
      (english-people.join(", "),[Business Administration],if blind {[]}else{[Newhuadu Business School]},p("supervisor_en"),g("date_en")),gap:14pt,f:roman,
    )))
  })
  if not blind {
    page(..sheet,{
      v(54pt)
      center-row(16pt,[闽江大学学位论文原创性声明],w:"bold");v(20pt)
      [本人声明所呈交的学位论文，是本人在导师指导下进行研究工作所取得的成果。除已特别加以标注和致谢的地方外，论文中不包含任何他人已经发表或撰写过的研究成果。与我一同工作的同志对本研究所做的贡献均已在论文中作了明确的说明。]
      v(41pt)
      block([作者签名：#boxed([],96pt)　　　　签字日期：#boxed([],84pt)])
      v(87pt)
      center-row(16pt,[闽江大学学位论文授权使用声明],w:"bold");v(20pt)
      [作为申请学位的条件之一，学位论文著作权拥有者授权闽江大学拥有学位论文的部分使用权，即：学校有权按有关规定向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅，可以将学位论文编入《中国学位论文全文数据库》等有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。本人提交的电子文档的内容和纸质论文的内容相一致。]
      par([控阅的学位论文在解除后也遵守此规定。])
      v(13pt)
      block([#access-check([公开],g("access_declaration")=="open")　#access-check([控阅],g("access_declaration")=="restricted")（#if g("access_declaration")=="restricted" and g("access_years")!="" {g("access_years")}else{boxed([],25pt)} 年）])
      block([作者签名：#boxed([],90pt)　　　　导师签名：#boxed([],90pt)])
      block([签字日期：#boxed([],90pt)　　　　签字日期：#boxed([],90pt)])
    })
  }
  let header-actual=context {
    let recent=query(<mju-running-title>).filter(x=>x.location().page()<=here().page()).last(default:none)
    let end=query(<mju-front-end>).last(default:none)
    let body-start=query(<mju-body-start>).first(default:none)
    let interlude=end!=none and body-start!=none and (end.location().page() < here().page()) and (here().page() < body-start.location().page())
    if recent!=none and recent.value!=[] and not interlude {
      block(width:100%,stroke:(bottom:.75pt),inset:(bottom:3pt),center-row(10.5pt,recent.value,f:song))
    }
  }
  let footer-with(style)=context center-row(10.5pt,counter(page).display(style),f:roman)
  let hdr=(header:header-actual,header-ascent:14pt,footer-descent:35%)
  let section(c)={
    [#metadata(c)<mju-running-title>]
    v(35pt); block(width:100%,below:26pt,sticky:true,center-row(16pt,c,f:if c==[ABSTRACT] {roman}else{black},w:"bold"))
  }
  let nonempty(x)=x not in ([],(),none,"")
  let kw=en=>{ let a=meta.at(if en {"keywords_en_list"}else{"keywords_list"},default:()); if a==none {()}else{a} }
  let section-as-head(c)=heading(level:1,numbering:none,outlined:true,c)
  let branch=state("mju-prefix",0)
  let in-appendix=state("mju-appendix",false)
  let list-items(kind,label)=context {
    for el in query(figure.where(kind:kind)) {
      if el.caption!=none {
        let loc=el.location(); let ch=calc.max(1,branch.at(loc)); let idx=counter(figure.where(kind:kind)).at(loc).first()
        let no=if in-appendix.at(loc) { numbering("A.1",ch,idx) } else { numbering("1.1",ch,idx) }
        let pg=counter(page).at(loc).first()
        block(width:100%,above:0pt,below:8pt,breakable:false,link(loc,[
          #label #no#h(1em)#el.caption.body#box(width:1fr,repeat[.])#pg
        ]))
      }
    }
  }
  let front=nonempty(s("abstract")) or nonempty(s("abstract-en")) 
  if front {
    set page(..sheet,..hdr,numbering:"I",footer:footer-with("I"));counter(page).update(1)
    if s("abstract")!=[] {
      section([摘要]);s("abstract")
      if kw(false).len()>0 {v(12pt); block({set par(first-line-indent:0pt,hanging-indent:48pt);[*关键词：*#kw(false).join("；")]})}
      next()
    }
    if s("abstract-en")!=[] {
      section([ABSTRACT]);set text(font:roman,lang:"en");s("abstract-en")
      if kw(true).len()>0 {v(12pt);block({set par(first-line-indent:0pt,hanging-indent:69pt);[*KEY WORDS:* #kw(true).join(", ")]})}
      next()
    }
    if s("body")!=[] {
      section([目录])
      set par(first-line-indent:0pt)
      show outline.entry: it=>{
        set text(font:if it.level==1 {black}else{song})
        block(width:100%,above:0pt,below:if it.level==1 {14pt}else{8pt},align(left,it.indented(it.prefix(),it.inner())))
      }
      outline(title:none,depth:3,indent:12pt)
    }
    let mode=g("illustration_lists")
    if mode in ("combined","separate") {
      next()
      if mode=="combined" {
        section([插图和附表清单])
        list-items(image,[图]);list-items(table,[表])
      } else {
        section([插图清单]);list-items(image,[图])
        next()
        section([附表清单]);list-items(table,[表])
      }
    }
    [#metadata(none)<mju-front-end>]
    pagebreak(to:"odd",weak:true)
  }
  set page(..sheet,..hdr,numbering:"1",footer:footer-with("1"))
  counter(page).update(1)
  [#metadata(none)<mju-body-start>]
  counter(heading).update(0)
  let reset-children()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let f-num(n)={
    let idx=calc.max(1,branch.get())
    if in-appendix.get() {numbering("A.1",idx,n)} else {numbering("1.1",idx,n)}
  }
  set math.equation(numbering:n=>[(#f-num(n))],number-align:right+horizon)
  set figure(gap:6pt);set figure.caption(separator:h(1em))
  show figure.where(kind:image):set figure(supplement:[图],numbering:f-num)
  show figure.where(kind:image):it=>{
    if it.placement==none {v(10pt);block(above:0pt,below:0pt,it);v(10pt)}
    else {set place(clearance:10pt); it}
  }
  show figure.where(kind:table):set figure(supplement:[表],numbering:f-num)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  show figure.where(kind:table):set block(above:10pt,below:10pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:11pt,font:song,weight:"bold",top-edge:11pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:set text(size:11pt,font:song,top-edge:11pt,bottom-edge:0pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center)
  let table-titles=g("table_titles_en").split("\n").map(row=>row.split("|")).filter(pair=>pair.len()==2)
  show figure.caption.where(kind:table): it=>context {
    let n=it.counter.display(it.numbering)
    let chapter=calc.max(1,branch.get());let seq=it.counter.get().first()
    let number=if in-appendix.get() {numbering("A.1",chapter,seq)}else{numbering("1.1",chapter,seq)}
    let tr=table-titles.find(pair=>pair.first()==number)
    block(width:100%,sticky:true,align(center,{
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      [#it.supplement #n#h(1em)#it.body]
      if tr!=none {linebreak();text(font:roman)[Table #number#h(1em)#tr.last()]}
    }))
  }
  show table:t=>context {
    let header=t.children.first(default:none)
    if header==none or header.func()!=table.header or t.children.any(x=>x.func()==table.hline) {t} else {
      let table-pos=here().position()
      let continued=context {
        if here().page()>table-pos.page {
          let owner=query(figure.where(kind:table)).filter(e=>{
            let pos=e.location().position()
            pos.page < table-pos.page or (pos.page==table-pos.page and pos.y<=table-pos.y)
          }).last(default:none)
          if owner!=none {
            let loc=owner.location()
            let ch=calc.max(1,branch.at(loc))
            let seq=counter(figure.where(kind:table)).at(loc).first()
            let num=if in-appendix.at(loc) {numbering("A.1",ch,seq)}else{numbering("1.1",ch,seq)}
            let cap=owner.caption; if cap!=none {center-row(11pt,[续表 #num#h(1em)#cap.body],f:song,w:"bold");v(4pt)}
          }
        }
      }
      let args=t.fields();let cs=args.remove("children")
      table(..args,table.header(table.cell(colspan:t.columns.len(),inset:0pt,continued),
        table.hline(stroke:.75pt),..header.children,table.hline(stroke:.5pt),repeat:true),
        ..cs.slice(1),table.hline(stroke:.75pt))
    }
  }
  let scheme(..nn)={
    let ns=nn.pos()
    if ns.len()==1 {[第 #ns.first() 章]} else {numbering("1.1",..ns)}
  }
  set heading(numbering:scheme)
  show heading: it=>context {
    let l=it.level
    let ns=counter(heading).at(it.location())
    let prefix=if it.numbering==none {[]} else {numbering(it.numbering,..ns)}
    let line=if prefix==[] {it.body} else {[#prefix#h(1em)#it.body]}
    if l==1 {
      next()
      if it.numbering!=none {
        branch.update(ns.first())
        reset-children()
      }
      section(line)
    } else {
      let n=(14pt,13pt,12pt).at(l - 2,default:12pt)
      block(width:100%,above:if l==2 {24pt}else{12pt},below:6pt,sticky:true,{
        set par(first-line-indent:0pt,justify:false,leading:20pt - n,spacing:20pt - n)
        pt(n,line,f:black,w:"bold")
      })
    }
  }
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  if not nodes(s("body")).any(x=>x.func()==heading and x.depth==1) { [#metadata([正文])<mju-running-title>] }
  s("body")
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    section-as-head([参考文献])
    render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)
  }
  if s("appendix")!=[] {
    in-appendix.update(true);branch.update(1);reset-children()
    if nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1) {
      counter(heading).update(0)
      set heading(numbering:(..nn)=>{
        let ns=nn.pos()
        if ns.len()==1 {[附录 #numbering("A",ns.first())]} else {numbering("A.1",..ns)}
      })
      s("appendix")
    } else {
      section-as-head([附录 A])
      s("appendix")
    }
  }
  if not blind and s("acknowledgements")!=[] {section-as-head([致谢]);s("acknowledgements")}
  let pub=if blind {s("blind_publications")} else {s("publications")}
  if blind or pub!=[] {
    section-as-head([在读期间取得的科研成果]);if pub!=[] {pub}else{[无]}
  }
}
