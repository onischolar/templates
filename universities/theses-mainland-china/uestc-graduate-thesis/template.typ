#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let degree=meta.at("degree_type",default:"academic-master")
  let level=if degree.ends-with("-doctoral"){"博士"}else{"硕士"}
  let pro=degree.starts-with("professional-")
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if blind{""}else{g(k)}
  let s(k)=slots.at(k,default:[])
  let author=if blind{""}else{meta.authors.map(a=>a.name).join("、")}
  let auth-en=if blind{""}else if p("author_en")!=""{p("author_en")}else{meta.authors.map(a=>a.at("name_en",default:a.name)).join(", ")}
  let margins=(x:30mm,y:30mm)
  let title(t,n,font:zh-sans,weight:"bold")=align(center,text(t,size:n,font:font,weight:weight))
  let mark(s)=[#metadata(s)<tj-head>]
  let head-start()=query(<ue-body>).first().location().page()
  let header=context{
    let h=query(<tj-head>).filter(m=>m.location().page()<=here().page())
    let start=query(<ue-body>)
    if h.len()>0{
      let x=if start.len()>0 and start.first().location().page()<=here().page() and calc.even(here().page() - head-start() + 1){[电子科技大学#level 学位论文]}else{h.last().value}
      align(center,text(x,size:10.5pt,font:if x==[ABSTRACT]{latin-serif}else{zh-serif}))
      v(1pt);line(length:100%,stroke:.75pt)
    }
  }
  let footer(f)=context align(center,text(size:9pt,font:latin-serif,counter(page).display(f)))
  set document(title:meta.title,author:if blind{()}else{meta.authors.map(a=>a.name)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt,justify:true)
  let naked(c)=page(paper:"a4",margin:margins,header:none,footer:none,c)
  let declaration-title(x)={v(13pt);title(x,18pt,font:zh-sans)}
  let line-row(k,value,underlined:true)=(align(right,k),block(width:100%,{
    align(center,value)
    if underlined{line(length:100%,stroke:.5pt)}
  }))
  if not blind{
    naked({
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      if g("secret")!=""{align(right,g("secret"))}
      v(17pt);title([电 子 科 技 大 学],16pt,font:zh-serif,weight:"regular")
      v(4pt);title([UNIVERSITY OF ELECTRONIC SCIENCE AND TECHNOLOGY OF CHINA],10.5pt,font:latin-serif,weight:"regular")
      v(33pt);title(if pro{[专业学位#level 学位论文]}else{[#level 学位论文]},30pt,font:zh-serif,weight:"regular")
      v(7pt);title(if level=="博士"{if pro{[DOCTORAL DISSERTATION FOR PROFESSIONAL DEGREE]}else{[DOCTORAL DISSERTATION]}}else{if pro{[MASTER THESIS FOR PROFESSIONAL DEGREE]}else{[MASTER THESIS]}},14pt,font:latin-serif,weight:"regular")
      v(28pt);align(center,image("assets/seal.png",width:51mm));v(24pt)
      text(size:18pt,font:zh-serif,weight:"bold",grid(columns:(34mm,1fr),column-gutter:5pt,
        ..line-row([论文题目],meta.title)))
      v(1fr)
      let fields=((if pro{[专业学位类别]}else{[学科专业]},g("major")),([学　　号],p("student_id")),([作者姓名],author),([指导教师],p("supervisor")),([学　　院],p("school")))
      align(center,block(width:115mm,text(font:zh-serif,size:14pt,weight:"bold",
        grid(columns:(35mm,1fr),row-gutter:5pt,column-gutter:7pt,..fields.map(((k,x))=>line-row(k,x)).flatten()))))
      v(26pt)
    })
    naked({
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
      grid(columns:(1fr,1fr),row-gutter:7pt,[分类号　#g("clc")],align(right,[密级　#if g("secret")==""{[公开]}else{g("secret")}]),[UDC　#g("udc")],[])
      v(50pt);title([学　位　论　文],24pt,font:zh-serif);v(25pt);title(meta.title,18pt,font:zh-serif)
      v(25pt);title(author,16pt,font:zh-serif)
      v(1fr)
      let vals=((([指导教师],p("supervisor")),
        ([单位及城市],p("institution_line")),
        ([合作导师],p("additional")),
        ([申请学位级别],level),
        ((if pro{[专业学位类别]}else{[学科专业]}),g("major"))) +
         (if pro and g("subdivision")!=""{(([专业学位领域],g("subdivision")),)}else{()}) +
         (([提交论文日期],p("submission")),
        ([论文答辩日期],p("defence")),
        ([学位授予单位和日期],p("confer")),
        ([答辩委员会主席],p("chair"))))
      align(center,block(width:133mm,text(size:14pt,grid(columns:(55mm,1fr),row-gutter:6pt,
        ..vals.map(((k,x))=>line-row(k,x)).flatten()))))
      v(23pt)
    })
    if g("title_en")!="" or s("abstract-en")!=[]{
      naked({
        set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
        v(65pt);title(if level=="博士"{[Doctoral Dissertation]}else{[Master Thesis]},21pt,font:latin-serif);v(32pt)
        title(g("title_en"),18pt,font:latin-serif);v(1fr)
        let fields=(([Author],auth-en),(if pro{[Degree Category]}else{[Discipline]},g("major_en")),([Student ID],p("student_id")),([Supervisor],p("supervisor_en")),([Co-supervisor],p("additional_en")),([School],p("school_en")))
        align(center,block(width:123mm,text(font:latin-serif,size:14pt,
          grid(columns:(37mm,1fr),row-gutter:8pt,column-gutter:7pt,..fields.map(((k,x))=>line-row(k,x)).flatten()))))
        v(67pt)
      })
    }
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:if meta.at("two_page_statement",default:false){(1,2)}else{(1,)})}
    else{naked({
      v(18pt);declaration-title([独创性声明]);v(16pt)
      [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得电子科技大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]
      v(15pt);align(center,[作者签名：　　　　　　　　　日期：　　年　月　日]);v(25pt)
      declaration-title([论文使用授权]);v(16pt)
      [本学位论文作者完全了解电子科技大学有关保留、使用学位论文的规定，有权保留并向国家有关部门或机构送交论文的复印件和磁盘，允许论文被查阅和借阅。本人授权电子科技大学可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。]
      parbreak();[（保密的学位论文在解密后应遵守此规定）]
      v(15pt);align(center,[作者签名：　　　　　　　　　导师签名：　　　　　]);v(8pt);align(right,[日期：　　年　月　日])
    })}
  }
  set page(paper:"a4",margin:margins,header:header,footer:footer("I"),numbering:"I",header-ascent:10mm,footer-descent:10mm)
  counter(page).update(1)
  show heading: it=>context{
    let d=calc.min(4,it.level)
    let nums=counter(heading).at(it.location())
    let prefix=if it.numbering==none{[]}else{[#numbering(it.numbering,..nums)#h(1em)]}
    let sz=(15pt,14pt,14pt,12pt).at(d - 1)
    let a=(24pt,18pt,12pt,12pt).at(d - 1)
    let b=(18pt,6pt,6pt,6pt).at(d - 1)
    set par(first-line-indent:0pt,justify:false,leading:.15em,spacing:.15em)
    block(width:100%,above:a,below:b,sticky:true,align(if d==1{center}else{left},
        text([#prefix#it.body],font:if it.body==[ABSTRACT]{latin-sans}else{zh-sans},size:sz,weight:if d==1{"bold"}else{"regular"})))
  }
  let section(k,v,outlined:true,new:true)={
    if new{pagebreak(weak:true)}
    mark(k);heading(k,numbering:none,outlined:outlined);v
  }
  let words(en,w)=if w.len()>0{
    v(8pt)
    block(width:100%,{
      set par(first-line-indent:0pt,justify:false)
      grid(columns:(auto,1fr),align:left+top,column-gutter:if en{3pt}else{0pt},
        strong(if en{[Keywords:]}else{[关键词：]}),
        w.join(if en{"; "}else{"；"}))
    })
  }
  if s("abstract")!=[]{section([摘要],{s("abstract");words(false,meta.keywords_list)},outlined:false)}
  if s("abstract-en")!=[]{section([ABSTRACT],{set text(font:latin-serif);s("abstract-en");words(true,meta.keywords_en_list)},outlined:false)}
  let contains-heading(c)=if c.func()==heading{c.fields().at("outlined",default:true)}else if c.has("children"){c.children.any(contains-heading)}else{false}
  let toc-present=contains-heading(s("body")) or ("conclusions","appendix").any(k=>s(k) not in (none,[],[ ])) or (not blind and ("acknowledgements","publications").any(k=>s(k) not in (none,[],[ ]))) or s("bibliography") not in (none,[],[ ])
  if toc-present{section([目录],{
    show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    outline(title:none,depth:3,indent:24pt)
  },outlined:false)}
  if meta.at("list_figures",default:false){
    section([图目录],outline(title:none,target:figure.where(kind:image)),outlined:false)
  }
  if meta.at("list_tables",default:false){
    section([表目录],outline(title:none,target:figure.where(kind:table)),outlined:false)
  }
  if s("symbols")!=[]{section([符号说明],{set text(size:10.5pt,top-edge:1em,bottom-edge:0pt);set par(leading:5.5pt,spacing:5.5pt);s("symbols")},outlined:false)}
  pagebreak(weak:true);set page(numbering:"1",footer:footer("1"));counter(page).update(1);[#metadata(none)<ue-body>]
  let original-heading(x,body)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-body=fields.remove("body")
    fields.insert("numbering",none)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

  set heading(numbering:(..ns)=>if ns.pos().len()==1{[第#numbering("一",ns.pos().first())章]}else{numbering("1.1",..ns.pos())})
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  set figure.caption(separator:h(1em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(gap:6pt)
  show figure.where(kind:image):set figure(gap:6pt)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let front=t.children.at(0,default:none)
    if front!=none and front.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,stroke:none,align:t.align,
        table.header(table.hline(stroke:1pt),..front.children,table.hline(stroke:.6pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  let chapters(c,appendix:false)={
    let xs=if c.func()==[].func(){c.children}else{(c,)}
    let is-top(x)=x.func()==heading and {let lv=x.fields().at("level",default:auto);if lv==auto{x.fields().at("depth",default:1)==1}else{lv==1}}
    let main=xs.enumerate().filter(((i,x))=>is-top(x)).map(q=>q.first())
    let unit(a,n)={
      let part(i)=if appendix{numbering("A-1",n,i)}else{numbering("1-1",n,i)}
      show figure.where(kind:image):set figure(supplement:[图],numbering:part)
      show figure.where(kind:table):set figure(supplement:[表],numbering:part)
      set math.equation(numbering:i=>[(#part(i))],supplement:[式])
      a.join()
    }
    if main.len()==0{if appendix{mark([附录]);heading([附录],numbering:none)};unit(xs,1)}
    else{
      if main.first()>0 and not appendix{unit(xs.slice(0,main.first()),1)}
      for (k,i) in main.enumerate(){
        if k>0{pagebreak(weak:true)}
        let h=xs.at(i)
        let n=k + 1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let prefix=if appendix and k==0{xs.slice(0,i)}else{()}

        if appendix{mark([附录 #numbering("A",n) #h.body]);original-heading(h,[附录 #numbering("A",n) #h.body])}
        else{mark([第#numbering("一",n)章　#h.body]);h}
        unit(prefix+xs.slice(i+1,main.at(k+1,default:xs.len())),n)
      }
    }
  }
  chapters(s("body"))
  if s("conclusions")!=[]{let section-content=s("conclusions")
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      pagebreak(weak:true);mark([结论]);
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:true);it}}else{it}
      }
    } else { section([结论],s("conclusions")) }}
  if not blind and s("acknowledgements")!=[]{section([致谢],s("acknowledgements"))}
  if s("bibliography") not in (none,[],[ ]){section([参考文献],render-bib(s("bibliography"),size:10.5pt,leading:5.5pt,entry-spacing:5.5pt,hanging-indent:21pt))}
  if s("appendix")!=[]{pagebreak(weak:true);chapters(s("appendix"),appendix:true)}
  if not blind and s("publications")!=[]{section([攻读学位期间取得的成果],s("publications"))}
}
