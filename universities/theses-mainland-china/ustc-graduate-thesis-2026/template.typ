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
  let doctor=g("degree_level")=="doctor"; let professional=g("degree_type")=="professional"
  let cn-deg=if doctor {[博士学位论文]} else {[硕士学位论文]}
  let en-deg=if doctor {[Doctoral Dissertation]} else {[Master’s Dissertation]}
  let cn-type=if professional {[（专业学位）]} else {[（学术学位）]}
  let en-type=if professional {[(Professional Degree)]} else {[(Academic Degree)]}
  let roman=latin-serif; let song=roman+zh-serif
  let black=latin-sans+zh-sans
  let sheet=(paper:"a4",margin:(x:31.7mm,y:25.4mm),header:none,footer:none)
  set page(..sheet); set document(title:meta.title,author:people)
  set text(font:song,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:true,first-line-indent:(amount:2em,all:true))
  let pt(n,x,f:song,w:"regular")=text(x,size:n,font:f,weight:w,top-edge:n,bottom-edge:0pt)
  let center-row(n,x,f:black,w:"regular")=align(center,block(width:100%,above:0pt,below:0pt,pt(n,x,f:f,w:w)))
  let next()=pagebreak(weak:true)
  let rows(labels,values,label-width:98pt,n:14pt)={
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    grid(columns:(label-width,1fr),align:(left+top,left+top),row-gutter:11pt,
      ..labels.zip(values).flatten().map(x=>pt(n,x)))
  }
  let mark=align(center,image("wordmark.jpg",width:3930650/36000*1mm))
  let secret(en:false)={
    set par(first-line-indent:0pt)
    grid(columns:(1fr,1fr),row-gutter:10pt,
      [#(if en {[CLC No.:]}else{[中图分类号：]}) #g("clc")],
      align(right,[#(if en {[University Code:]}else{[学校代码：]}) #underline[10358]]),
      [#(if en {[UDC No.:]}else{[UDC 分类号：]}) #g("udc")],
      align(right,[#(if en {[Security Level:]}else{[密　级：]}) #g(if en {"security_en"}else{"security"})]),
    )
  }
  page(..sheet,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    mark;v(14mm)
    center-row(48pt,cn-deg)
    v(11mm);center-row(24pt,cn-type);v(18mm)
    align(center,image("seal.jpg",width:2322276/36000*1mm));v(15mm)
    let labels=([论文题名：],[学生姓名：],[导　　师：])
    let vals=(meta.title,people.join("、"),p("supervisor"))
    if p("practice_supervisor")!="" { labels.push([实践导师：]); vals.push(p("practice_supervisor")) }
    pad(left:40pt,right:34pt,rows(labels,vals,label-width:88pt))
    if g("submission_date")!="" {v(11mm);center-row(14pt,g("submission_date"),f:song)}
  })
  page(..sheet,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    secret();v(10mm);mark;v(10mm)
    center-row(24pt,cn-deg);v(8mm);center-row(24pt,cn-type)
    v(18mm);center-row(24pt,meta.title,w:"bold");v(17mm)
    let labels=([学生姓名：],[学　　号：],[导师姓名：])
    let vals=(people.join("、"),p("student_id"),p("supervisor"))
    if p("practice_supervisor")!="" {labels.push([实践导师姓名：]);vals.push(p("practice_supervisor"))}
    labels+=([院　　系：],[学科专业：],[研究方向：],[论文提交日期：])
    vals+=(g("department"),g("discipline"),g("direction"),g("submission_date"))
    pad(left:34pt,right:24pt,rows(labels,vals,label-width:110pt))
  })
  page(..sheet,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false); set text(font:roman)
    secret(en:true);v(17mm)
    center-row(20pt,[University of Science and Technology of China],f:roman)
    v(15mm);center-row(26pt,en-deg,f:roman,w:"bold")
    v(8mm);center-row(20pt,en-type,f:roman)
    let english-title=g("title_en")
    if english-title!="" {v(22mm);center-row(26pt,english-title,f:roman,w:"bold")}
    v(21mm)
    let labels=([Student Name:],[Student ID:],[Supervisor(s):])
    let vals=(english-people.join(", "),p("student_id"),p("supervisor_en"))
    if p("practice_supervisor_en")!="" {labels.push([Practice Supervisor:]);vals.push(p("practice_supervisor_en"))}
    labels+=([School/Department:],[Discipline & Major:],[Research Direction:],[Dissertation Submission Date:])
    vals+=(g("department_en"),g("discipline_en"),g("direction_en"),g("submission_date_en"))
    pad(left:34pt,right:16pt,rows(labels,vals,label-width:176pt))
  })
  let sign=[作者签名：\_\_\_\_\_\_\_\_\_\_\_\_　　签字日期：\_\_\_\_\_\_\_\_\_\_\_\_]
  if not blind {
    page(..sheet,{
      v(22pt); center-row(16pt,[中国科学技术大学学位论文原创性声明]);v(24pt)
      [本人声明所呈交的学位论文，是本人在导师指导下进行研究工作所取得的成果。除已特别加以标注和致谢的地方外，论文中不包含任何他人已经发表或撰写过的研究成果。与我一同工作的同志对本研究所做的贡献均已在论文中作了明确的说明。]
      v(36pt);align(left,sign);v(43pt)
      center-row(16pt,[中国科学技术大学学位论文使用授权声明]);v(24pt)
      [作为申请学位的条件之一，学位论文著作权拥有者授权中国科学技术大学拥有学位论文的部分使用权，即：学校有权按有关规定向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅，可以将学位论文编入《中国学位论文全文数据库》等有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。本人提交的电子文档的内容和纸质论文的内容相一致，如因不符而引起的学术声誉损失由本人自负。]
      [控阅的学位论文在解除控阅后也遵守此规定。]
      v(14pt);align(left,[□ 公开　　□ 控阅（□1 年　□2 年　□3 年）])
      v(33pt);align(left,[作者签名：\_\_\_\_\_\_\_\_\_\_\_\_　　导师签名：\_\_\_\_\_\_\_\_\_\_\_\_])
      align(left,[签字日期：\_\_\_\_\_\_\_\_\_\_\_\_　　签字日期：\_\_\_\_\_\_\_\_\_\_\_\_])
    })
    let ai=g("ai_declaration")
    if ai in ("used","not-used") {
      page(..sheet,{
        v(24pt); center-row(16pt,[研究生学位论文（实践成果报告）#(if ai=="used" {[使用]}else{[未使用]})人工智能工具声明])
        v(23pt)
        if ai=="used" {
          [本学位论文（实践成果报告）的研究与撰写过程，使用了生成式人工智能辅助工具。现按照要求披露如下：]
          [1. 使用人工智能工具的部分和用途]
          [具体用途：#(if g("ai_purpose")=="" {[\_\_\_\_\_\_\_]}else{g("ai_purpose")})]
          [2. 使用边界与责任说明]
          [本学位论文（实践成果报告）的核心观点、研究设计、实验方案、论证过程均由本人独立完成；人工智能生成内容均经过本人人工审核、修改与验证，并对其内容负责。本人对论文全部内容的原创性、真实性、学术规范性承担全部责任，不存在由人工智能代写、伪造等学术不端行为。]
          [3. 承诺]
          [本人承诺人工智能工具在学位论文（实践成果报告）中的使用符合国家相关法律法规及学校具体细则要求，不存在不当使用行为，愿意接受审查与监督并独立承担相应责任和后果。]
        } else {
          [本学位论文（实践成果报告）的研究与撰写过程未使用任何生成式人工智能工具（指能够根据提示自动生成文本、代码、图表等内容的大模型及其衍生工具）。]
          [所有内容均基于个人研究、文献阅读及实验数据完成，本人承诺符合学术诚信要求，论文中不存在任何人工智能辅助生成内容。违反本声明所产生的责任与后果，由本人独立承担。]
        }
        v(38pt)
        align(right,[作者签名：\_\_\_\_\_\_\_\_\_\_\_\_\_])
        align(right,[日期：\_\_\_\_\_年\_\_\_月\_\_\_日])
      })
    }
  }
  if doctor {
    page(..sheet,{
      v(24pt); center-row(16pt,if professional {[创新性及应用性说明]}else{[创新性说明]})
      v(24pt);s("innovation")
    })
  }
  let header-actual=context {
    let recent=query(<ustc-running-title>).filter(x=>x.location().page()<=here().page()).last(default:none)
    let end=query(<ustc-front-end>).last(default:none)
    let body-start=query(<ustc-body-start>).first(default:none)
    let interlude=end!=none and body-start!=none and (end.location().page() < here().page()) and (here().page() < body-start.location().page())
    if recent!=none and recent.value!=[] and not interlude {
      block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),center-row(10.5pt,recent.value,f:song))
    }
  }
  let footer-with(style)=context {let end=query(<ustc-front-end>).last(default:none);let start=query(<ustc-body-start>).first(default:none);if not (end!=none and start!=none and end.location().page() < here().page() and here().page() < start.location().page()){center-row(10.5pt,counter(page).display(style),f:roman)}}
  let hdr=(header:header-actual,header-ascent:4.5mm,footer-descent:3.7mm)
  let section(c)={
    [#metadata(c)<ustc-running-title>]
    v(24pt); block(width:100%,below:18pt,sticky:true,center-row(16pt,c))
  }
  let nonempty(x)=x not in ([],(),none,"")
  let kw=en=>{ let a=meta.at(if en {"keywords_en_list"}else{"keywords_list"},default:()); if a==none {()}else{a} }
  let section-as-head(c)=heading(level:1,numbering:none,outlined:true,c)
  let front=nonempty(s("abstract")) or nonempty(s("abstract-en")) or nonempty(s("symbols")) or nonempty(g("illustration_lists"))
  if front {
    set page(..sheet,..hdr,numbering:"I",footer:footer-with("I"));counter(page).update(1)
    if s("abstract")!=[] {
      section([摘要]);s("abstract")
      if kw(false).len()>0 {v(12pt); block([*关键词：*#kw(false).join("；")])}
      next()
    }
    if s("abstract-en")!=[] {
      section([ABSTRACT]);set text(font:roman,lang:"en");s("abstract-en")
      if kw(true).len()>0 {v(12pt);block([*KEYWORDS:* #kw(true).join("; ")])}
      next()
    }
    if s("body")!=[] {
      section([目录])
      set par(first-line-indent:0pt)
      show outline.entry: it=>{
        set text(font:if it.level==1 {black}else{song})
        block(width:100%,above:0pt,below:8pt,align(left,it.indented(it.prefix(),it.inner())))
      }
      outline(title:none,depth:4,indent:12pt)
    }
    let mode=g("illustration_lists")
    if mode!="" {
      next()
      if mode=="combined" {
        section([插图和附表清单])
        outline(title:none,target:figure.where(kind:image))
        outline(title:none,target:figure.where(kind:table))
      } else {
        section([插图清单])
        outline(title:none,target:figure.where(kind:image))
        next()
        section([附表清单])
        outline(title:none,target:figure.where(kind:table))
      }
    }
    if s("symbols")!=[] {
      next();section([符号和缩略语说明]);s("symbols")
    }
    [#metadata(none)<ustc-front-end>]
    pagebreak(to:"odd",weak:true)
  }
  set page(..sheet,..hdr,numbering:"1",footer:footer-with("1"))
  counter(page).update(1)
  [#metadata(none)<ustc-body-start>]
  counter(heading).update(0)
  let branch=state("ustc-prefix",0)
  let in-appendix=state("ustc-appendix",false)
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
            let cap=owner.caption; if cap!=none {center-row(11pt,[续表 #num#h(1em)#cap.body],f:song,w:"bold")}
          }
        }
      }
      let args=t.fields();let cs=args.remove("children")
      table(..args,table.header(table.cell(colspan:t.columns.len(),inset:0pt,block(height:16pt,width:100%,continued)),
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
        pt(n,line,f:black)
      })
    }
  }
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)};if not nodes(s("body")).any(x=>x.func()==heading and x.depth==1) { [#metadata([正文])<ustc-running-title>] }
  s("body")
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    section-as-head([参考文献])
    render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)
  }
  if s("appendix")!=[] {
    in-appendix.update(true);branch.update(1);reset-children();let original=nodes(s("appendix"))
    let first=original.position(x=>x.func()==heading and x.depth==1);if first!=none {
      let prefix=original.slice(0,first);let anchor=prefix.last(default:none)
      let anchored=anchor!=none and anchor.func()==(context {}).func();let ordered=(if anchored{(anchor,)}else{()})+(original.at(first),)+(if anchored{prefix.slice(0,-1)}else{prefix})+original.slice(first+1)
      counter(heading).update(0)
      set heading(numbering:(..nn)=>{
        let ns=nn.pos()
        if ns.len()==1 {[附录 #numbering("A",ns.first())]} else {numbering("A.1",..ns)}
      });ordered.join()
    } else {
      section-as-head([附录 A])
      s("appendix")
    }
  }
  if not blind {
    if s("acknowledgements")!=[] {section-as-head([致谢]);s("acknowledgements")}
    if s("publications")!=[] {section-as-head([在读期间取得的科研成果]);s("publications")}
  }
}
