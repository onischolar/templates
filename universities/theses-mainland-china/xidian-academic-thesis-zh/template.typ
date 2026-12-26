#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let academic=true
  let get(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let doctor=academic and get("doctoral",d:false)
  let degree=if doctor{"博士"}else{"硕士"}
  let institute="西安电子科技大学"
  let fixed-head=[#institute#degree#[]学位论文]
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let author=if names.len()>0 {names.join("、")}else{""}
  let priv(k)=if blind{""}else{get(k)}
  let margin=(inside:30mm,outside:25mm,top:30mm,bottom:20mm)
  let new()=pagebreak(weak:true)
  let rectify()={
    [#metadata(none)<xidian-recto-tail>]
    pagebreak(to:"odd",weak:true)
    [#metadata(none)<xidian-recto-start>]
  }
  let blank-page(p)=(
    query(<xidian-recto-tail>).any(e=>e.location().page()==p - 1) and
    query(<xidian-recto-start>).any(e=>e.location().page()==p + 1) and
    not query(<xidian-recto-start>).any(e=>e.location().page()==p)
  )
  let center-text(c,n:12pt,f:zh-serif,w:"regular")=align(center,text(c,font:f,size:n,weight:w))
  let leaf(c)=page(paper:"a4",margin:(left:30mm,right:25mm,top:30mm,bottom:20mm),
    header:none,footer:none,numbering:none,c)
  let join(a,b)=if a=="" {b}else if b=="" {a}else{a+"　"+b}
  let supervisor=join(priv("supervisor"),priv("supervisor_title"))
  let company=join(priv("enterprise_supervisor"),priv("enterprise_title"))
  let sname=if academic{[指导教师姓名、职称]}else{[学校导师姓名、职称]}
  let fields(ls,w:106mm,labels:49mm,base:32pt,bold:false)={
    let lines=ls.filter(x=>x.last()!="")
    if lines.len()>0 {
      align(center,block(width:w,{
        set text(size:14pt,top-edge:14pt,bottom-edge:0pt)
        set par(leading:6pt,spacing:0pt,first-line-indent:0pt,justify:false)
        grid(columns:(labels,1fr),row-gutter:base - 14pt,column-gutter:1.3mm,
          ..lines.map(((k,v))=>(text(k,font:if bold{zh-sans}else{zh-serif},weight:"bold"),
            text(v,weight:if bold{"bold"}else{"regular"}))).flatten())
      }))
    }
  }
  let title(t,f:zh-serif)={
    set text(size:22pt,top-edge:22pt,bottom-edge:0pt,font:f,weight:"bold")
    set par(leading:8pt,spacing:0pt,first-line-indent:0pt,justify:false)
    align(center,t)
  }
  set document(title:meta.title,author:names)
  set text(size:12pt,font:zh-serif,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  leaf({
    v(3.25fr)
    title(meta.title)
    v(.55fr)
    fields((([作者姓名],author),(sname,supervisor),([企业导师姓名、职称],company),([申请学位类别],priv("degree_category"))),w:106mm,base:30pt,bold:true)
    v(.44fr)
  })
  if get("cover_only",d:false) {return}
  rectify()
  leaf({
    set par(first-line-indent:0pt,justify:false,leading:3pt)
    set text(size:10.5pt,weight:"bold")
    let left=(("学校代码","10701"),("分类号",if academic{priv("classification")}else{""})).filter(x=>x.last()!="")
    let right-meta=(("学　号",priv("student_id")),("密　级",if academic{priv("secrecy")}else{""})).filter(x=>x.last()!="")
    let pair(xs)=stack(spacing:4pt,..xs.map(((k,v))=>[#k　　#v]))
    grid(columns:(1fr,1fr),pair(left),align(right,pair(right-meta)))
    v(.8fr)
    center-text(institute,n:26pt,w:"bold")
    v(.54fr)
    center-text([#degree#[]学位论文],n:24pt,w:"bold")
    v(.73fr)
    title(meta.title)
    v(.68fr)
    let discipline=if academic{[一级学科：]}else{[领　　域：]}
    fields((([作者姓名：],author),(discipline,priv("discipline")),([二级学科（研究方向）：],priv("study_area")),
      ([学位类别：],priv("degree_category")),([#sname：],supervisor),([企业导师姓名、职称：],company),([学　　院：],priv("school")),([提交日期：],priv("submitted"))),
      w:136mm,labels:61mm)
    v(.28fr)
  })
  rectify()
  leaf({
    set text(font:latin-serif,size:16pt,top-edge:16pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:false,leading:14pt,spacing:0pt)
    if get("title_en")!="" {title(get("title_en"),f:latin-serif)}
    v(1.05fr)
    align(center,[
      #if doctor { [A dissertation submitted to] } else { [A thesis submitted to] } \
      #strong[XIDIAN UNIVERSITY] \
      in partial fulfillment of the requirements
      #if priv("degree_en")!=""{linebreak();[for the degree of #priv("degree_en")]}
      #if priv("discipline_en")!=""{linebreak();[in #priv("discipline_en")]}
    ])
    v(1.66fr)
    let sup-en(name,rank)=if priv(name)!=""{[Supervisor: #priv(name)#if priv(rank)!="" { [　Title: #priv(rank)] }]}else{[]}
    align(center,{
      if priv("author_en")!=""{stack(spacing:14pt,[By],priv("author_en"))}
      if priv("supervisor_en")!=""{v(14pt);sup-en("supervisor_en","supervisor_title_en")}
      if priv("enterprise_en")!=""{v(14pt);sup-en("enterprise_en","enterprise_title_en")}
      if priv("submitted_en")!=""{v(14pt);priv("submitted_en")}
    })
    v(.27fr)
  })
  rectify()
  if not blind and get("statement_pdf")!="" {
    oni-embed-pdf-pages(get("statement_pdf"),pages:range(1,calc.max(1,calc.floor(get("statement_pdf_pages",d:1)))+1))
  }else{
    leaf({
      let form(c)=stack(spacing:6pt,center-text(institute,n:14pt,w:"bold"),center-text(c,n:14pt,w:"bold"))
      form([学位论文独创性（或创新性）声明])
      v(20pt)
      [秉承学校严谨的学风和优良的科学道德，本人声明所呈交的论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢中所罗列的内容以外，论文中不包含其他人已经发表或撰写过的研究成果；也不包含为获得西安电子科技大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同事对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      parbreak()
      [学位论文若有不实之处，本人承担一切法律责任。]
      v(20pt)
      block([本人签名：　　　　　　　　　日　期：])
      v(1fr)
      form([关于论文使用授权的说明])
      v(20pt)
      [本人完全了解西安电子科技大学有关保留和使用学位论文的规定，即：研究生在校攻读学位期间论文工作的知识产权属于西安电子科技大学。学校有权保留并向国家有关部门或机构送交学位论文的复印件和电子版，以学术交流为目的赠送和交换学位论文，允许学位论文被查阅、借阅和复印，将学位论文的全部或部分内容编入有关数据库进行检索和提供相应阅览服务；允许采用影印、缩印或其它复制手段保存学位论文。同时本人保证，结合学位论文研究成果完成的论文、发明专利等成果，署名单位为西安电子科技大学。]
      parbreak()
      [本人保证遵守上述规定。]
      parbreak()
      [（保密的论文在解密后遵守此规定）]
      v(16pt)
      block([本人签名：　　　　　　　　　导师签名：])
      v(13pt)
      block([日　期：　　　　　　　　　　日　期：])
      v(.75fr)
    })
  }
  rectify()
  show ref:it=>{
    let target=it.element
    if target!=none and target.func()==heading and target.numbering==none {
      link(target.location(),target.body)
    }else{it}
  }
  let prenums="I"
  let header=context {
    if blank-page(here().page()){return}
    set par(first-line-indent:0pt,spacing:0pt,leading:0pt)
    let hp=here().page()
    let latest=query(heading.where(level:1).before(here())).at(-1,default:none)
    if calc.odd(hp) {
      let on-page=query(heading.where(level:1)).filter(h=>h.location().page()==hp)
      let h=if on-page.len()>0{on-page.first()}else{latest}
      let prefix=if h!=none and h.numbering!=none{counter(heading).at(h.location()).len()>0}else{false}
      center-text(if h==none{fixed-head}else if prefix{[#numbering(h.numbering,..counter(heading).at(h.location()))　#h.body]}else{h.body},n:10.5pt)
    }else{center-text(fixed-head,n:10.5pt)}
    v(1pt)
    line(length:100%,stroke:.5pt)
    v(1pt)
    line(length:100%,stroke:.5pt)
  }
  let footer(fmt,f)=context {
    if blank-page(here().page()){return}
    set par(first-line-indent:0pt,spacing:0pt,leading:0pt)
    center-text(counter(page).display(fmt),n:9pt,f:f)
  }
  set page(paper:"a4",margin:margin,header:header,header-ascent:4mm,numbering:prenums,footer:footer(prenums,latin-serif),footer-descent:-5pt)
  counter(page).update(1)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==0{[]}else if a.len()==1{[第#numbering("一",a.first())章]}else if a.len()==4{numbering("（1）",a.last())}else{numbering("1.1",..a)}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
  show heading:set block(sticky:true)
  show heading.where(level:1):set text(font:zh-sans,size:16pt,top-edge:16pt,bottom-edge:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:24pt,below:18pt)
  show heading.where(level:2):set text(font:zh-serif,size:15pt,weight:"bold",top-edge:15pt,bottom-edge:0pt)
  show heading.where(level:2):set block(above:18pt,below:12pt); show heading.where(level:2):set par(leading:5pt)
  show heading.where(level:3):set text(font:zh-serif,size:14pt,weight:"bold",top-edge:14pt,bottom-edge:0pt)
  show heading.where(level:3):set block(above:12pt,below:6pt); show heading.where(level:3):set par(leading:6pt); show heading.where(level:3): it=>pad(left:28pt,it)
  show heading.where(level:4):set block(inset:(left:24pt))
  let front(t,b,listed:true)={
    rectify()
    heading(t,numbering:none,outlined:listed)
    b
  }
  let words(t,w,sep)=if w.len()>0 {
    v(20pt);block({set par(first-line-indent:0pt);strong(t);w.join(sep)})
  }
  if "abstract" in slots {front([摘要],{slots.abstract;words([关 键 词：],meta.keywords_list,"， ")})}
  if "abstract-en" in slots {
    show heading:set text(font:latin-serif)
    set text(font:latin-serif,lang:"en")
    set par(first-line-indent:0pt,leading:8pt,spacing:28pt)
    front([ABSTRACT],{slots.at("abstract-en");words([Keywords: ],meta.keywords_en_list,", ")})
  }
  context {
    if query(figure.where(kind:image)).len()>0 {front([插图索引],outline(target:figure.where(kind:image),title:none))}
    if query(figure.where(kind:table)).len()>0 {front([表格索引],outline(target:figure.where(kind:table),title:none))}
  }
  if "symbols" in slots {front([符号对照表],slots.symbols)}
  if "abbreviations" in slots {front([缩略语对照表],slots.abbreviations)}
  let doc=slots.body
  let entries=if doc.func()==[].func(){doc.children}else{(doc,)}
  if entries.any(x=>x.func()==heading) or "abstract" in slots {
    show outline.entry:it=>link(it.element.location(),
      it.indented(it.prefix(),[#text(it.body(),font:if it.level==1{zh-sans}else{zh-serif}) #box(width:1fr,it.fill) #it.page()]))
    front([目录],outline(title:none,depth:3,indent:2em),listed:false)
  }
  rectify()
  let has-note(x)=if x==none{false}else if x.func()==footnote{true}else if x.has("children"){x.children.any(has-note)}else if x.has("body") and x.func() not in (text,raw){has-note(x.body)}else{false}
  let reserve=if has-note(slots.body) or has-note(slots.at("appendix",default:none)){18pt}else{0pt}
  set page(margin:margin+(bottom:20mm+reserve),numbering:"1",footer:footer("1",zh-serif),footer-descent:-9pt+reserve)
  counter(page).update(1)
  counter(heading).update(0)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  show table:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:9.5pt)
  set table(stroke:.5pt,align:center+horizon)
  let chapter-run(run,k)=if run.len()>0 {
    set figure(numbering:n=>[#k.#n])
    set math.equation(numbering:n=>[(#k#[-]#n)],supplement:[式])
    run.join()
  }
  let resets()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let run=()
  let chapter=0
  for x in entries {
    if x.func()==heading and x.at("depth",default:x.at("level",default:1))==1 and x.at("outlined",default:true){
      chapter-run(run,calc.max(1,chapter))
      run=()
      rectify()
      resets()
      chapter+=1
      x
    }else{run.push(x)}
  }
  chapter-run(run,calc.max(1,chapter))
  if "appendix" in slots {
    let d=slots.appendix
    let xs=if d.func()==[].func(){d.children}else{(d,)}
    let pending=()
    let no=0
    let ap(k,c,target:none)={
      rectify()
      resets()
      let key=numbering("A",k)
      let h=heading(if c==none{[附录 #key]}else{[附录 #key　#c]},numbering:none)
      if target==none{h}else{[#h#target]}
    }
    for x in xs {
      if x.func()==heading and x.at("depth",default:x.at("level",default:1))==1 {
        let anchor=if pending.len()>0 and repr(pending.last().func())=="context"{(pending.pop(),)}else{()}
        if no>0 {chapter-run(pending,numbering("A",no));pending=()}
        anchor.join()
        no+=1
        ap(no,x.body,target:x.at("label",default:none))
      }else{pending.push(x)}
    }
    if pending.len()>0 {
      if no==0{no=1;ap(no,none)}
      chapter-run(pending,numbering("A",no))
    }
  }
  if slots.bibliography!=none and slots.bibliography!=[] {
    front([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:0pt))
  }
  if blind or "acknowledgements" in slots {
    front([致谢],if blind{[]}else{slots.acknowledgements})
  }
  let results=[攻读#degree#[]学位期间的研究成果]
  let part(i,t,k)=if k in slots{heading([#i#if i.len()==1 { [.] } #t],level:2,numbering:none,outlined:false);slots.at(k)}
  if blind {
    if "anonymous-results" in slots {front(results,slots.at("anonymous-results"))}
  }else if ("biography","education","research-papers","research-patents","research-projects-awards").any(k=>k in slots){
    front([作者简介],{
      part("1",[基本情况],"biography")
      part("2",[教育背景],"education")
      if ("research-papers","research-patents","research-projects-awards").any(k=>k in slots){
        heading([3\. #results],level:2,numbering:none,outlined:false)
        part("3.1",[发表学术论文],"research-papers")
        part("3.2",[申请（授权）专利],"research-patents")
        part("3.3",[参与科研项目及获奖],"research-projects-awards")
      }
    })
  }
}
